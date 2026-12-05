use super::*;

impl LlModule {
    pub(in crate::native) fn infer_local_alloca_pointees(&mut self) {
        let mut byte_param_views: Vec<((String, String), LlType)> = Vec::new();
        for f in &self.functions {
            let allocas = self.local_allocas(f);
            if allocas.is_empty() {
                continue;
            }

            let mut roots: HashMap<String, String> = allocas
                .keys()
                .map(|name| (name.clone(), name.clone()))
                .collect();
            let mut alias_roots: HashMap<String, String> = roots.clone();
            let mut sources: HashMap<String, HashSet<LlType>> = HashMap::default();
            let mut changed = true;
            while changed {
                changed = false;
                for inst in f.carrier_insts() {
                    if let Some((res, base)) = inst.identity_ptr_bitcast() {
                        if let Some(root) = roots.get(base).cloned() {
                            if roots.insert(res.to_string(), root).is_none() {
                                changed = true;
                            }
                        }
                        if let Some(root) = alias_roots.get(base).cloned() {
                            if alias_roots.insert(res.to_string(), root).is_none() {
                                changed = true;
                            }
                        }
                        continue;
                    }

                    let Some(res) = &inst.result else {
                        continue;
                    };
                    if let Some(gep) = &inst.gep() {
                        let LlValue::Local(base) = &gep.base.value else {
                            continue;
                        };
                        let Some(root) = roots.get(base).cloned() else {
                            continue;
                        };
                        sources
                            .entry(root.clone())
                            .or_default()
                            .insert(gep.source_ty.clone());
                        if roots.insert(res.clone(), root).is_none() {
                            changed = true;
                        }
                        continue;
                    }

                    if let Some(incoming) = inst.phi_values() {
                        let mut root: Option<String> = None;
                        for value in incoming {
                            let LlValue::Local(name) = value else {
                                continue;
                            };
                            let Some(candidate) = roots.get(name).cloned() else {
                                continue;
                            };
                            match &root {
                                Some(existing) if existing != &candidate => {
                                    root = None;
                                    break;
                                }
                                None => root = Some(candidate),
                                _ => {}
                            }
                        }
                        if let Some(root) = root {
                            if roots.insert(res.clone(), root).is_none() {
                                changed = true;
                            }
                        }
                        continue;
                    }
                }
            }

            for inst in f.carrier_insts() {
                let (ptr, accessed) = if let Some(load) = inst.load().as_deref() {
                    (&load.ptr, load.result_ty.clone())
                } else if let Some((object, ptr)) = inst.store().as_deref() {
                    (ptr, object.ty.clone())
                } else {
                    continue;
                };
                let LlValue::Local(ptr_name) = &ptr.value else {
                    continue;
                };
                let Some(root) = alias_roots.get(ptr_name) else {
                    continue;
                };
                let Some(declared) = allocas.get(root) else {
                    continue;
                };
                let (declared_resolved, accessed_resolved) = (
                    self.resolve_known_type(declared),
                    self.resolve_known_type(&accessed),
                );
                let widens_padding = match (&declared_resolved, &accessed_resolved) {
                    (LlType::Vector(from_elem, from_lanes), LlType::Vector(to_elem, to_lanes)) => {
                        from_elem == to_elem && to_lanes > from_lanes
                    }
                    _ => false,
                };
                let padded_rows =
                    padded_float3_rows_viewed_wide(&declared_resolved, &accessed_resolved);
                if !widens_padding && !padded_rows {
                    continue;
                }
                sources.entry(root.clone()).or_default().insert(accessed);
            }

            for inst in f.carrier_insts() {
                let Some(call) = inst.call().as_deref() else {
                    continue;
                };
                let Some(callee) = self.functions.iter().find(|g| g.name == call.callee) else {
                    continue;
                };
                for (arg, (param_name, _param_ty)) in call.args.iter().zip(callee.params.iter()) {
                    let LlValue::Local(arg_name) = &arg.value else {
                        continue;
                    };
                    let Some(root) = alias_roots.get(arg_name) else {
                        continue;
                    };
                    let Some(declared) = allocas.get(root) else {
                        continue;
                    };
                    let Some(param_pointee) = self
                        .ptr_pointees
                        .get(&(callee.name.clone(), param_name.clone()))
                    else {
                        continue;
                    };
                    let (d, p) = (
                        self.resolve_known_type(declared),
                        self.resolve_known_type(param_pointee),
                    );
                    let widens = matches!(
                        (&d, &p),
                        (LlType::Vector(de, dl), LlType::Vector(pe, pl)) if de == pe && pl > dl
                    ) || padded_float3_rows_viewed_wide(&d, &p);
                    if widens {
                        sources
                            .entry(root.clone())
                            .or_default()
                            .insert(param_pointee.clone());
                    }
                }
            }

            // A helper that reads the local through a byte pointer (`gep i8, ptr %param, i64 %dynamic`), directly or
            // further down its own calls, needs the same byte storage a byte GEP in this function would get. Without
            // it the helper's byte offsets index the local's declared struct as member numbers (the iOS Simulator's
            // ASTC decoder reads its `union { uint4 }` block through `const uchar *`: "struct member index must be an
            // OpConstant").
            for inst in f.carrier_insts() {
                let Some(call) = inst.call().as_deref() else {
                    continue;
                };
                for (index, arg) in call.args.iter().enumerate() {
                    let LlValue::Local(arg_name) = &arg.value else {
                        continue;
                    };
                    let Some(root) = alias_roots.get(arg_name) else {
                        continue;
                    };
                    if !allocas.contains_key(root) {
                        continue;
                    }
                    let mut visited = HashSet::default();
                    let mut path = Vec::new();
                    if self.param_reaches_byte_gep(&call.callee, index, &mut visited, &mut path) {
                        sources.entry(root.clone()).or_default().insert(LlType::Int(8));
                        // The helpers on the way see the same bytes: their parameter's pointee becomes the byte array
                        // too, so a typed GEP inside them is lowered as a byte offset into it (as it is for the local
                        // itself) instead of as a member path into a struct the storage no longer has.
                        let declared = &allocas[root];
                        if let Some((size, _)) = self.native_memcpy_type_size_align(declared) {
                            if let Ok(size) = u32::try_from(size) {
                                for (func, param) in path {
                                    let key = (func, param);
                                    let same_size = self.ptr_pointees.get(&key).is_none_or(|ty| {
                                        !self.is_pure_byte_image(ty)
                                            && self.native_memcpy_type_size_align(ty).map(|(s, _)| s)
                                                == Some(u64::from(size))
                                    });
                                    if same_size && !self.type_contains_pointer(declared) {
                                        byte_param_views
                                            .push((key, LlType::Array(Box::new(LlType::Int(8)), size)));
                                    }
                                }
                            }
                        }
                    }
                }
            }

            for (name, seen) in sources {
                let Some(original) = allocas.get(&name) else {
                    continue;
                };
                let original_resolved = self.resolve_known_type(original);
                let padded_rows_viewed_wide = seen.iter().any(|ty| {
                    padded_float3_rows_viewed_wide(&original_resolved, &self.resolve_known_type(ty))
                });
                if (padded_rows_viewed_wide
                    || seen
                        .iter()
                        .any(|ty| self.resolve_known_type(ty) == LlType::Int(8)))
                    && !self.type_contains_pointer(original)
                {
                    if let Some((size, _)) = self.native_memcpy_type_size_align(original) {
                        if let Ok(size) = u32::try_from(size) {
                            if size > 1 {
                                self.local_alloca_pointees.insert(
                                    (f.name.clone(), name.clone()),
                                    LlType::Array(Box::new(LlType::Int(8)), size),
                                );
                                continue;
                            }
                        }
                    }
                }
                if seen.contains(original)
                    && !self.is_pure_byte_image(&original_resolved)
                    && !self.type_contains_pointer(original)
                    && seen.iter().any(|ty| {
                        ty != original
                            && self.is_pure_byte_image(ty)
                            && self.is_local_alloca_reinterpret_candidate(original, ty)
                    })
                {
                    if let Some((size, _)) = self.native_memcpy_type_size_align(original) {
                        if let Ok(size) = u32::try_from(size) {
                            if size > 1 {
                                self.local_alloca_pointees.insert(
                                    (f.name.clone(), name.clone()),
                                    LlType::Array(Box::new(LlType::Int(8)), size),
                                );
                                continue;
                            }
                        }
                    }
                }
                let candidates = seen
                    .into_iter()
                    .filter(|ty| ty != original)
                    .filter(|ty| self.is_local_alloca_reinterpret_candidate(original, ty))
                    .collect::<Vec<_>>();
                if let [candidate] = candidates.as_slice() {
                    self.local_alloca_pointees
                        .insert((f.name.clone(), name), candidate.clone());
                } else if candidates.len() > 1 {
                    let byte_view = candidates.iter().find(|ty| {
                        matches!(self.resolve_known_type(ty),
                                 LlType::Array(elem, _) if *elem == LlType::Int(8))
                    });
                    if let Some(byte_view) = byte_view {
                        self.local_alloca_pointees
                            .insert((f.name.clone(), name), byte_view.clone());
                    }
                }
            }
        }
        for (key, ty) in byte_param_views {
            self.ptr_pointees.insert(key, ty);
        }
    }

    /// Whether parameter `index` of `callee` is used as a byte address: a GEP whose source element is `i8` (or an
    /// array of `i8`) is based on it, through identity bitcasts, GEPs and phis, in `callee` or in a function it
    /// passes the pointer to. `visited` bounds recursion.
    fn param_reaches_byte_gep(
        &self,
        callee: &str,
        index: usize,
        visited: &mut HashSet<(String, usize)>,
        path: &mut Vec<(String, String)>,
    ) -> bool {
        if !visited.insert((callee.to_string(), index)) || visited.len() > 64 {
            return false;
        }
        let Some(g) = self.functions.iter().find(|g| g.name == callee) else {
            return false;
        };
        let Some((param, _)) = g.params.get(index) else {
            return false;
        };
        path.push((callee.to_string(), param.clone()));
        let mut derived: HashSet<String> = HashSet::default();
        derived.insert(param.clone());
        let mut changed = true;
        while changed {
            changed = false;
            for inst in g.carrier_insts() {
                if let Some((res, base)) = inst.identity_ptr_bitcast() {
                    if derived.contains(base) && derived.insert(res.to_string()) {
                        changed = true;
                    }
                    continue;
                }
                let Some(res) = &inst.result else {
                    continue;
                };
                if let Some(gep) = &inst.gep() {
                    // Only byte GEPs keep pointing into the caller's local as raw bytes. A typed GEP selects a member
                    // (a byte-array member is indexed as its own type), so what the helper does past it is not a byte
                    // view of the whole local.
                    if let LlValue::Local(base) = &gep.base.value {
                        if derived.contains(base)
                            && self.is_byte_gep_source(&gep.source_ty)
                            && derived.insert(res.clone())
                        {
                            changed = true;
                        }
                    }
                    continue;
                }
                if let Some(incoming) = inst.phi_values() {
                    let mut incoming = incoming;
                    if incoming.any(|v| matches!(v, LlValue::Local(n) if derived.contains(n.as_str())))
                        && derived.insert(res.clone())
                    {
                        changed = true;
                    }
                }
            }
        }
        for inst in g.carrier_insts() {
            if let Some(gep) = &inst.gep() {
                if let LlValue::Local(base) = &gep.base.value {
                    if derived.contains(base) {
                        if self.is_byte_gep_source(&gep.source_ty) {
                            return true;
                        }
                    }
                }
            }
            if let Some(call) = inst.call().as_deref() {
                for (i, arg) in call.args.iter().enumerate() {
                    if matches!(&arg.value, LlValue::Local(n) if derived.contains(n)) {
                        let mark = path.len();
                        if self.param_reaches_byte_gep(&call.callee, i, visited, path) {
                            return true;
                        }
                        path.truncate(mark);
                    }
                }
            }
        }
        path.pop();
        false
    }

    fn is_byte_gep_source(&self, ty: &LlType) -> bool {
        match self.resolve_known_type(ty) {
            LlType::Int(8) => true,
            LlType::Array(elem, _) => *elem == LlType::Int(8),
            _ => false,
        }
    }

    pub(in crate::native) fn local_allocas(&self, f: &LlFunction) -> HashMap<String, LlType> {
        let mut allocas = HashMap::default();
        for inst in f.carrier_insts() {
            let (Some(name), Some(ty)) = (&inst.result, &inst.alloca_ty()) else {
                continue;
            };
            allocas.insert(name.clone(), ty.clone());
        }
        allocas
    }

    pub(in crate::native) fn is_local_alloca_reinterpret_candidate(
        &self,
        original: &LlType,
        candidate: &LlType,
    ) -> bool {
        let original = self.resolve_known_type(original);
        let candidate = self.resolve_known_type(candidate);
        if self.type_contains_pointer(&original) || self.type_contains_pointer(&candidate) {
            return false;
        }
        if matches!(&original, LlType::Struct(fields) if fields.as_slice() == std::slice::from_ref(&candidate)) {
            return false;
        }
        let Some((original_size, _)) = self.native_memcpy_type_size_align(&original) else {
            return false;
        };
        let Some((candidate_size, _)) = self.native_memcpy_type_size_align(&candidate) else {
            return false;
        };
        original_size == candidate_size
    }

    pub(in crate::native) fn is_pure_byte_image(&self, ty: &LlType) -> bool {
        match self.resolve_known_type(ty) {
            LlType::Int(8) => true,
            LlType::Array(elem, len) => len > 0 && self.is_pure_byte_image(&elem),
            LlType::Struct(fields) => {
                !fields.is_empty() && fields.iter().all(|f| self.is_pure_byte_image(f))
            }
            _ => false,
        }
    }

    pub(crate) fn resolve_known_type(&self, ty: &LlType) -> LlType {
        match ty {
            LlType::Int(1) => LlType::Bool,
            LlType::Named(name) => self
                .types
                .get(name)
                .map(|ty| self.resolve_known_type(ty))
                .unwrap_or_else(|| ty.clone()),
            LlType::Vector(elem, 1) => self.resolve_known_type(elem),
            LlType::Vector(elem, lanes) => {
                LlType::Vector(Box::new(self.resolve_known_type(elem)), *lanes)
            }
            LlType::Array(elem, len) => {
                LlType::Array(Box::new(self.resolve_known_type(elem)), *len)
            }
            LlType::Struct(fields) => LlType::Struct(
                fields
                    .iter()
                    .map(|field| self.resolve_known_type(field))
                    .collect(),
            ),
            _ => ty.clone(),
        }
    }
}

fn padded_float3_rows_viewed_wide(original: &LlType, view: &LlType) -> bool {
    let LlType::Vector(view_elem, 4) = view else {
        return false;
    };
    let rows = match original {
        LlType::Array(elem, _) => elem.as_ref(),
        _ => return false,
    };
    matches!(rows, LlType::Vector(row_elem, 3) if row_elem == view_elem)
}
