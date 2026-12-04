; Taraheeb 3D village (stage.html, Three.js PCF shadow map, MeshStandardMaterial): the fragment module Chrome's ANGLE Metal
; built and NullMoth 3.2 refused through nvmtl_translate_fc (function constants 2=1, 4=1, 5=0), killing the GPU process
; (exit 8704). Captured 2026-12-05 with NVMTL_PROCESS_ENV=1 NVMTL_FC_FAIL_DUMP=<dir> on a headless Chrome.
; ModuleID = 'nvmtl-air'
source_filename = "main0"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-macosx15.8.0"

%struct.ANGLE_FragmentOut = type { <4 x float>, i32, [12 x i8] }
%struct.ANGLE_FragmentIn = type { <3 x float>, %"struct.metal::array.2" }
%"struct.metal::array.2" = type { [1 x <4 x float>] }
%struct.ANGLE_TextureEnvs = type { %"struct.metal::array.3" }
%"struct.metal::array.3" = type { [1 x %struct.ANGLE_TextureEnv] }
%struct.ANGLE_TextureEnv = type { ptr, ptr }
%struct.ANGLEUniformBlock = type { <2 x float>, i32, i32, i32, i32, <2 x i32>, <4 x i32>, i32, i32, <2 x i32> }
%struct.ANGLE_UserUniforms = type { i8, i8, %"struct.metal::array", %"struct.metal::array.0", %"struct.metal::array.1", float, <3 x float>, <3 x float>, float, float, float, <3 x float> }
%"struct.metal::array" = type { [2 x %struct._uDirectionalLight_0] }
%struct._uDirectionalLight_0 = type { <3 x float>, <3 x float> }
%"struct.metal::array.0" = type { [1 x %struct._uHemisphereLight_0] }
%struct._uHemisphereLight_0 = type { <3 x float>, <3 x float>, <3 x float> }
%"struct.metal::array.1" = type { [1 x %struct._uDirectionalLightShadow_0] }
%struct._uDirectionalLightShadow_0 = type { float, float, float, float, <2 x float> }
%"struct.metal::sampler" = type { ptr addrspace(2) }
%"struct.metal::texture2d" = type { ptr addrspace(1) }

@__metal_implicit_fc_pred_0 = internal addrspace(2) global i8 0, align 1
@llvm.global_ctors = appending global [1 x { i32, ptr, ptr }] [{ i32, ptr, ptr } { i32 65535, ptr @_GLOBAL__sub_I_program_source, ptr null }]
@_ZL26ANGLEWriteHelperSampleMask = internal unnamed_addr addrspace(2) global i8 undef, align 1
@_Z26ANGLEWriteHelperSampleMask.MTL_FC_INIT_5_b = internal unnamed_addr addrspace(2) externally_initialized constant i8 undef, section "air.fc_initializer", align 1
@_ZL27ANGLEEmulateAlphaToCoverage = internal unnamed_addr addrspace(2) global i8 undef, align 1
@_Z27ANGLEEmulateAlphaToCoverage.MTL_FC_INIT_4_b = internal unnamed_addr addrspace(2) externally_initialized constant i8 undef, section "air.fc_initializer", align 1
@_ZL26ANGLEMultisampledRendering = internal unnamed_addr addrspace(2) global i8 undef, align 1
@_Z26ANGLEMultisampledRendering.MTL_FC_INIT_2_b = internal unnamed_addr addrspace(2) externally_initialized constant i8 undef, section "air.fc_initializer", align 1
@llvm.compiler.used = appending global [1 x ptr] [ptr addrspacecast (ptr addrspace(2) @__metal_implicit_fc_pred_0 to ptr)], section "llvm.metadata"

; Function Attrs: mustprogress nofree nosync nounwind willreturn
define internal void @_GLOBAL__sub_I_program_source() #0 section "air.static_init" {
entry:
  %0 = load i8, ptr addrspace(2) @_Z26ANGLEMultisampledRendering.MTL_FC_INIT_2_b, align 1, !tbaa !38, !range !42
  store i8 %0, ptr addrspace(2) @_ZL26ANGLEMultisampledRendering, align 1, !tbaa !38
  %1 = load i8, ptr addrspace(2) @_Z27ANGLEEmulateAlphaToCoverage.MTL_FC_INIT_4_b, align 1, !tbaa !38, !range !42
  store i8 %1, ptr addrspace(2) @_ZL27ANGLEEmulateAlphaToCoverage, align 1, !tbaa !38
  %2 = load i8, ptr addrspace(2) @_Z26ANGLEWriteHelperSampleMask.MTL_FC_INIT_5_b, align 1, !tbaa !38, !range !42
  store i8 %2, ptr addrspace(2) @_ZL26ANGLEWriteHelperSampleMask, align 1, !tbaa !38
  %tobool.i = icmp ne i8 %0, 0
  %tobool1.i = icmp ne i8 %2, 0
  %3 = select i1 %tobool.i, i1 true, i1 %tobool1.i
  %frombool.i = zext i1 %3 to i8
  %4 = tail call i8 @air.normalize_function_constant_predicate.i8(i8 %frombool.i) #8
  store i8 %4, ptr addrspace(2) @__metal_implicit_fc_pred_0, align 1
  ret void
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i8 @air.normalize_function_constant_predicate.i8(i8) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
define <{ <4 x float>, i32 }> @main0(<3 x float> %ANGLE_fragmentInMod.0, <4 x float> %ANGLE_fragmentInMod.1, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(224) "air-buffer-no-alias" %ANGLE_userUniforms, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) "air-buffer-no-alias" %ANGLE_angleUniforms, ptr byval([1 x ptr addrspace(1)]) %ANGLE__6_directionalShadowMap_texture, ptr byval([1 x ptr addrspace(2)]) %ANGLE__7_directionalShadowMap_sampler, <4 x float> noundef %gl_FragCoord) local_unnamed_addr #2 {
entry:
  %retval = alloca %struct.ANGLE_FragmentOut, align 16
  %ANGLE_fragmentIn = alloca %struct.ANGLE_FragmentIn, align 16
  %ANGLE_textureEnvs = alloca %struct.ANGLE_TextureEnvs, align 8
  %0 = bitcast ptr %ANGLE_fragmentIn to ptr
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %0) #9
  %_uvViewPosition1.i = getelementptr inbounds %struct.ANGLE_FragmentIn, ptr %ANGLE_fragmentIn, i64 0, i32 0
  store <3 x float> %ANGLE_fragmentInMod.0, ptr %_uvViewPosition1.i, align 16, !tbaa !43
  %arrayidx.i.i = getelementptr inbounds %struct.ANGLE_FragmentIn, ptr %ANGLE_fragmentIn, i64 0, i32 1, i32 0, i64 0
  store <4 x float> %ANGLE_fragmentInMod.1, ptr %arrayidx.i.i, align 16, !tbaa !43
  %1 = bitcast ptr %ANGLE_textureEnvs to ptr
  call void @llvm.lifetime.start.p0(i64 16, ptr nonnull %1) #9
  %2 = bitcast ptr %ANGLE_textureEnvs to ptr
  store ptr %ANGLE__6_directionalShadowMap_texture, ptr %2, align 8, !tbaa !44
  %sampler = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 0, i32 0, i64 0, i32 1
  %3 = bitcast ptr %sampler to ptr
  store ptr %ANGLE__7_directionalShadowMap_sampler, ptr %3, align 8, !tbaa !47
  %4 = load i8, ptr addrspace(2) @_ZL26ANGLEWriteHelperSampleMask, align 1, !tbaa !38, !range !42
  %tobool.not = icmp eq i8 %4, 0
  br i1 %tobool.not, label %if.end, label %if.then

if.then:                                          ; preds = %entry
  %ANGLE_metal_SampleMask = getelementptr inbounds %struct.ANGLE_FragmentOut, ptr %retval, i64 0, i32 1
  store i32 -1, ptr %ANGLE_metal_SampleMask, align 16, !tbaa !48
  br label %if.end

if.end:                                           ; preds = %if.then, %entry
  call fastcc void @_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsRU11MTLconstantK17ANGLEUniformBlockR17ANGLE_TextureEnvs(ptr noundef nonnull align 16 dereferenceable(32) %retval, ptr noundef nonnull align 16 dereferenceable(32) %ANGLE_fragmentIn, ptr addrspace(2) noundef align 16 dereferenceable(224) %ANGLE_userUniforms, ptr addrspace(2) noundef align 16 dereferenceable(64) %ANGLE_angleUniforms, ptr noundef nonnull align 8 dereferenceable(16) %ANGLE_textureEnvs) #10
  %5 = load i8, ptr addrspace(2) @_ZL26ANGLEMultisampledRendering, align 1, !tbaa !38, !range !42
  %tobool24.not = icmp eq i8 %5, 0
  br i1 %tobool24.not, label %if.end.if.end68_crit_edge, label %if.then25

if.end.if.end68_crit_edge:                        ; preds = %if.end
  %ANGLE_metal_SampleMask70.phi.trans.insert = getelementptr inbounds %struct.ANGLE_FragmentOut, ptr %retval, i64 0, i32 1
  %.pre = load i32, ptr %ANGLE_metal_SampleMask70.phi.trans.insert, align 16, !tbaa !48
  br label %if.end68

if.then25:                                        ; preds = %if.end
  %ANGLE_coverageMask = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 8
  %6 = load i32, ptr addrspace(2) %ANGLE_coverageMask, align 4, !tbaa !51, !alias.scope !53, !noalias !56
  %ANGLE_metal_SampleMask26 = getelementptr inbounds %struct.ANGLE_FragmentOut, ptr %retval, i64 0, i32 1
  %7 = load i8, ptr addrspace(2) @_ZL27ANGLEEmulateAlphaToCoverage, align 1, !tbaa !38, !range !42
  %tobool27.not = icmp eq i8 %7, 0
  br i1 %tobool27.not, label %if.end68, label %if.then28

if.then28:                                        ; preds = %if.then25
  %ANGLE_misc = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 3
  %8 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60, !alias.scope !53, !noalias !56
  %9 = and i32 %8, 2097152
  %tobool31.not = icmp eq i32 %9, 0
  br i1 %tobool31.not, label %if.end68, label %if.then33

if.then33:                                        ; preds = %if.then28
  %10 = extractelement <4 x float> %gl_FragCoord, i64 0
  %11 = call i32 @air.convert.s.i32.f.f32(float %10) #8
  %12 = extractelement <4 x float> %gl_FragCoord, i64 1
  %13 = call i32 @air.convert.s.i32.f.f32(float %12) #8
  %shl.i141 = shl i32 %11, 1
  %and35 = and i32 %13, 1
  %sub.i144 = sub i32 %shl.i141, %and35
  %and37 = and i32 %sub.i144, 3
  %_upc_fragColor = getelementptr inbounds %struct.ANGLE_FragmentOut, ptr %retval, i64 0, i32 0
  %14 = load <4 x float>, ptr %_upc_fragColor, align 16
  %15 = extractelement <4 x float> %14, i64 3
  %16 = call fast float @air.fast_saturate.f32(float %15) #8
  %mul39 = fmul fast float %16, 5.100000e+02
  %17 = call fast float @air.fast_clamp.f32(float %mul39, float 0xC1E0000000000000, float 0x41DFFFFFE0000000) #8
  %18 = call i32 @air.convert.s.i32.f.f32(float %17) #8
  %19 = call i32 @air.get_num_samples.i32(i32 0) #8
  switch i32 %19, label %sw.epilog [
    i32 2, label %sw.bb
    i32 4, label %sw.bb48
    i32 8, label %sw.bb55
  ]

sw.bb:                                            ; preds = %if.then33
  %shl.i140.neg = mul nsw i32 %and37, -64
  %add.i146 = add i32 %18, 225
  %sub.i143 = add i32 %add.i146, %shl.i140.neg
  %shr.i151 = ashr i32 %sub.i143, 8
  %mul.i152 = mul nsw i32 %shr.i151, 3
  %shr.i150 = ashr i32 %mul.i152, 1
  br label %sw.epilog

sw.bb48:                                          ; preds = %if.then33
  %shl.i139.neg = mul nuw nsw i32 %and37, 992
  %add.i145 = add i32 %18, 113
  %sub.i142 = add i32 %add.i145, %shl.i139.neg
  %20 = lshr i32 %sub.i142, 5
  %and.i = and i32 %20, 28
  %shr.i148 = lshr i32 1030416, %and.i
  br label %sw.epilog

sw.bb55:                                          ; preds = %if.then33
  %shl.i.neg = mul nuw nsw i32 %and37, 2032
  %add.i = add i32 %18, 57
  %sub.i = add i32 %add.i, %shl.i.neg
  %21 = lshr i32 %sub.i, 6
  %and.i153 = and i32 %21, 31
  %shl.i154 = shl nsw i32 -1, %and.i153
  %neg = xor i32 %shl.i154, -1
  br label %sw.epilog

sw.epilog:                                        ; preds = %sw.bb55, %sw.bb48, %sw.bb, %if.then33
  %ANGLE_sd93.0 = phi i32 [ %18, %if.then33 ], [ %neg, %sw.bb55 ], [ %shr.i148, %sw.bb48 ], [ %shr.i150, %sw.bb ]
  %and62 = and i32 %ANGLE_sd93.0, %6
  store i32 %and62, ptr %ANGLE_metal_SampleMask26, align 16, !tbaa !48
  br label %if.end68

if.end68:                                         ; preds = %sw.epilog, %if.then28, %if.then25, %if.end.if.end68_crit_edge
  %22 = phi i32 [ %.pre, %if.end.if.end68_crit_edge ], [ %and62, %sw.epilog ], [ %6, %if.then28 ], [ %6, %if.then25 ]
  call void @llvm.lifetime.end.p0(i64 16, ptr nonnull %1) #9
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %0) #9
  %_upc_fragColor69 = getelementptr inbounds %struct.ANGLE_FragmentOut, ptr %retval, i64 0, i32 0
  %23 = load <4 x float>, ptr %_upc_fragColor69, align 16, !tbaa !43
  %24 = insertvalue <{ <4 x float>, i32 }> undef, <4 x float> %23, 0
  %25 = insertvalue <{ <4 x float>, i32 }> %24, i32 %22, 1
  ret <{ <4 x float>, i32 }> %25
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.get_num_samples.i32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_saturate.f32(float) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nounwind willreturn
define internal fastcc void @_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsRU11MTLconstantK17ANGLEUniformBlockR17ANGLE_TextureEnvs(ptr noundef nonnull align 16 captures(none) dereferenceable(32) %ANGLE_fragmentOut, ptr noundef nonnull readonly align 16 captures(none) dereferenceable(32) %ANGLE_fragmentIn, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(224) %ANGLE_userUniforms, ptr addrspace(2) noundef readonly align 16 captures(none) dereferenceable(64) %ANGLE_angleUniforms, ptr noundef nonnull readonly align 8 captures(none) dereferenceable(16) %ANGLE_textureEnvs) unnamed_addr #2 {
entry:
  %_upc_fragColor = getelementptr inbounds %struct.ANGLE_FragmentOut, ptr %ANGLE_fragmentOut, i64 0, i32 0
  store <4 x float> zeroinitializer, ptr %_upc_fragColor, align 16, !tbaa !43
  %_udiffuse = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 6
  %0 = load <3 x float>, ptr addrspace(2) %_udiffuse, align 16, !tbaa !43
  %_uemissive = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 7
  %1 = load <3 x float>, ptr addrspace(2) %_uemissive, align 16, !tbaa !43
  %_uroughness = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 8
  %2 = load float, ptr addrspace(2) %_uroughness, align 16, !tbaa !61
  %_umetalness = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 9
  %3 = load float, ptr addrspace(2) %_umetalness, align 4, !tbaa !67
  %_uvViewPosition = getelementptr inbounds %struct.ANGLE_FragmentIn, ptr %ANGLE_fragmentIn, i64 0, i32 0
  %4 = load <3 x float>, ptr %_uvViewPosition, align 16, !tbaa !43
  %5 = tail call fast <3 x float> @air.dfdx.v3f32(<3 x float> %4) #11
  %ANGLE_misc = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 3
  %6 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %and = and i32 %6, 1
  %tobool.not = icmp eq i32 %and, 0
  %7 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool.not) #8
  %ANGLE_flipXY = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 2
  %8 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %9 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %8) #8
  %10 = extractelement <4 x float> %9, i64 0
  %mul = fmul fast float %10, %7
  %splat.splatinsert = insertelement <3 x float> poison, float %mul, i64 0
  %splat.splat = shufflevector <3 x float> %splat.splatinsert, <3 x float> poison, <3 x i32> zeroinitializer
  %mul6 = fmul fast <3 x float> %splat.splat, %5
  %11 = load <3 x float>, ptr %_uvViewPosition, align 16, !tbaa !43
  %12 = tail call fast <3 x float> @air.dfdy.v3f32(<3 x float> %11) #11
  %13 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %and10 = and i32 %13, 1
  %tobool11 = icmp ne i32 %and10, 0
  %14 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool11) #8
  %15 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %16 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %15) #8
  %17 = extractelement <4 x float> %16, i64 1
  %mul16 = fmul fast float %17, %14
  %splat.splatinsert17 = insertelement <3 x float> poison, float %mul16, i64 0
  %splat.splat18 = shufflevector <3 x float> %splat.splatinsert17, <3 x float> poison, <3 x i32> zeroinitializer
  %mul19 = fmul fast <3 x float> %splat.splat18, %12
  %add = fadd fast <3 x float> %mul19, %mul6
  %18 = load <3 x float>, ptr %_uvViewPosition, align 16, !tbaa !43
  %19 = tail call fast <3 x float> @air.dfdx.v3f32(<3 x float> %18) #11
  %20 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %and23 = and i32 %20, 1
  %tobool24 = icmp ne i32 %and23, 0
  %21 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool24) #8
  %22 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %23 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %22) #8
  %24 = extractelement <4 x float> %23, i64 0
  %mul29 = fmul fast float %24, %21
  %splat.splatinsert30 = insertelement <3 x float> poison, float %mul29, i64 0
  %splat.splat31 = shufflevector <3 x float> %splat.splatinsert30, <3 x float> poison, <3 x i32> zeroinitializer
  %mul32 = fmul fast <3 x float> %splat.splat31, %19
  %25 = load <3 x float>, ptr %_uvViewPosition, align 16, !tbaa !43
  %26 = tail call fast <3 x float> @air.dfdy.v3f32(<3 x float> %25) #11
  %27 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %and36 = and i32 %27, 1
  %tobool37.not = icmp eq i32 %and36, 0
  %28 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool37.not) #8
  %29 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %30 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %29) #8
  %31 = extractelement <4 x float> %30, i64 1
  %mul45 = fmul fast float %31, %28
  %splat.splatinsert46 = insertelement <3 x float> poison, float %mul45, i64 0
  %splat.splat47 = shufflevector <3 x float> %splat.splatinsert46, <3 x float> poison, <3 x i32> zeroinitializer
  %mul48 = fmul fast <3 x float> %splat.splat47, %26
  %add49 = fadd fast <3 x float> %mul48, %mul32
  %vecext.i = extractelement <3 x float> %add, i64 1
  %vecext1.i = extractelement <3 x float> %add49, i64 2
  %mul.i591 = fmul fast float %vecext1.i, %vecext.i
  %vecext2.i = extractelement <3 x float> %add49, i64 1
  %vecext3.i = extractelement <3 x float> %add, i64 2
  %mul4.i = fmul fast float %vecext2.i, %vecext3.i
  %sub.i = fsub fast float %mul.i591, %mul4.i
  %vecinit.i = insertelement <3 x float> undef, float %sub.i, i64 0
  %vecext6.i = extractelement <3 x float> %add49, i64 0
  %mul7.i = fmul fast float %vecext6.i, %vecext3.i
  %vecext9.i = extractelement <3 x float> %add, i64 0
  %mul10.i = fmul fast float %vecext1.i, %vecext9.i
  %sub11.i = fsub fast float %mul7.i, %mul10.i
  %vecinit12.i = insertelement <3 x float> %vecinit.i, float %sub11.i, i64 1
  %mul15.i = fmul fast float %vecext2.i, %vecext9.i
  %mul18.i = fmul fast float %vecext6.i, %vecext.i
  %sub19.i = fsub fast float %mul15.i, %mul18.i
  %vecinit20.i = insertelement <3 x float> %vecinit12.i, float %sub19.i, i64 2
  %32 = tail call fast float @air.dot.v3f32(<3 x float> %vecinit20.i, <3 x float> %vecinit20.i) #8
  %33 = tail call fast float @air.fast_rsqrt.f32(float %32) #8
  %splat.splatinsert.i588 = insertelement <3 x float> poison, float %33, i64 0
  %splat.splat.i589 = shufflevector <3 x float> %splat.splatinsert.i588, <3 x float> poison, <3 x i32> zeroinitializer
  %mul.i590 = fmul fast <3 x float> %vecinit20.i, %splat.splat.i589
  %34 = tail call fast <3 x float> @air.dfdx.v3f32(<3 x float> %mul.i590) #11
  %35 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %36 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %37 = tail call fast <3 x float> @air.dfdy.v3f32(<3 x float> %mul.i590) #11
  %38 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %39 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %40 = tail call fast <3 x float> @air.dfdx.v3f32(<3 x float> %mul.i590) #11
  %41 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %42 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %43 = tail call fast <3 x float> @air.dfdy.v3f32(<3 x float> %mul.i590) #11
  %44 = load i32, ptr addrspace(2) %ANGLE_misc, align 16, !tbaa !60
  %45 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !68
  %_uisOrthographic = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0
  %46 = load i8, ptr addrspace(2) %_uisOrthographic, align 16, !tbaa !69, !range !42
  %tobool128.not = icmp eq i8 %46, 0
  br i1 %tobool128.not, label %if.else, label %if.end

if.else:                                          ; preds = %entry
  %47 = load <3 x float>, ptr %_uvViewPosition, align 16, !tbaa !43
  %48 = tail call fast float @air.dot.v3f32(<3 x float> %47, <3 x float> %47) #8
  %49 = tail call fast float @air.fast_rsqrt.f32(float %48) #8
  %splat.splatinsert.i = insertelement <3 x float> poison, float %49, i64 0
  %splat.splat.i = shufflevector <3 x float> %splat.splatinsert.i, <3 x float> poison, <3 x i32> zeroinitializer
  %mul.i = fmul fast <3 x float> %splat.splat.i, %47
  br label %if.end

if.end:                                           ; preds = %if.else, %entry
  %ANGLE_sf24.0 = phi <3 x float> [ %mul.i, %if.else ], [ <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>, %entry ]
  %_udirectionalLight.sroa.0.0..sroa_idx = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 2, i32 0, i64 0, i32 0
  %_udirectionalLight.sroa.0.0.copyload = load <3 x float>, ptr addrspace(2) %_udirectionalLight.sroa.0.0..sroa_idx, align 16, !tbaa.struct !70
  %_udirectionalLight.sroa.9.0..sroa_idx340 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 2, i32 0, i64 0, i32 1
  %_udirectionalLight.sroa.9.0.copyload = load <3 x float>, ptr addrspace(2) %_udirectionalLight.sroa.9.0..sroa_idx340, align 16, !tbaa.struct !71
  %_ureceiveShadow = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 1
  %50 = load i8, ptr addrspace(2) %_ureceiveShadow, align 1
  %tobool141.not = icmp eq i8 %50, 0
  br i1 %tobool141.not, label %if.end148, label %if.then142

if.then142:                                       ; preds = %if.end
  %arrayidx.i599 = getelementptr inbounds %struct.ANGLE_FragmentIn, ptr %ANGLE_fragmentIn, i64 0, i32 1, i32 0, i64 0
  %agg.tmp143.sroa.2.0..sroa_idx301 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 0, i32 0, i64 0, i32 1
  %agg.tmp143.sroa.0.0..sroa_idx = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 0, i32 0, i64 0, i32 0
  %_udirectionalLightShadow.sroa.7.0..sroa_idx320 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 4, i32 0, i64 0, i32 4
  %_udirectionalLightShadow.sroa.7.0.copyload = load <2 x float>, ptr addrspace(2) %_udirectionalLightShadow.sroa.7.0..sroa_idx320, align 16, !tbaa.struct !72
  %_udirectionalLightShadow.sroa.6316.0..sroa_idx318 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 4, i32 0, i64 0, i32 3
  %_udirectionalLightShadow.sroa.6316.0.copyload = load float, ptr addrspace(2) %_udirectionalLightShadow.sroa.6316.0..sroa_idx318, align 4, !tbaa.struct !73
  %_udirectionalLightShadow.sroa.5.0..sroa_idx311 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 4, i32 0, i64 0, i32 1
  %_udirectionalLightShadow.sroa.5.0.copyload = load float, ptr addrspace(2) %_udirectionalLightShadow.sroa.5.0..sroa_idx311, align 4, !tbaa.struct !75
  %_udirectionalLightShadow.sroa.0.0..sroa_idx = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 4, i32 0, i64 0, i32 0
  %_udirectionalLightShadow.sroa.0.0.copyload = load float, ptr addrspace(2) %_udirectionalLightShadow.sroa.0.0..sroa_idx, align 16, !tbaa.struct !76
  %agg.tmp143.sroa.0.0.copyload = load ptr, ptr %agg.tmp143.sroa.0.0..sroa_idx, align 8, !tbaa.struct !77
  %agg.tmp143.sroa.2.0.copyload = load ptr, ptr %agg.tmp143.sroa.2.0..sroa_idx301, align 8, !tbaa.struct !79
  %51 = load <4 x float>, ptr %arrayidx.i599, align 16, !tbaa !43
  %call146 = tail call fast fastcc float @_Z11_ugetShadow16ANGLE_TextureEnvIN5metal9texture2dIfLNS0_6accessE0ELNS0_16memory_coherenceE0EvEEEDv2_ffffDv4_f(ptr %agg.tmp143.sroa.0.0.copyload, ptr %agg.tmp143.sroa.2.0.copyload, <2 x float> noundef %_udirectionalLightShadow.sroa.7.0.copyload, float noundef %_udirectionalLightShadow.sroa.0.0.copyload, float noundef %_udirectionalLightShadow.sroa.5.0.copyload, float noundef %_udirectionalLightShadow.sroa.6316.0.copyload, <4 x float> noundef %51) #10
  br label %if.end148

if.end148:                                        ; preds = %if.then142, %if.end
  %ANGLE_sf2a.0 = phi float [ %call146, %if.then142 ], [ 1.000000e+00, %if.end ]
  %splat.splatinsert124 = insertelement <3 x float> poison, float %3, i64 0
  %splat.splat125 = shufflevector <3 x float> %splat.splatinsert124, <3 x float> poison, <3 x i32> zeroinitializer
  %52 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> splat (float 0x3FA47AE140000000), <3 x float> %0, <3 x float> %splat.splat125) #8
  %53 = tail call fast float @air.fast_fmax.f32(float %2, float 0x3FAAE147A0000000) #8
  %and58 = and i32 %35, 1
  %tobool59.not = icmp eq i32 %and58, 0
  %54 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool59.not) #8
  %55 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %36) #8
  %56 = extractelement <4 x float> %55, i64 0
  %mul67 = fmul fast float %56, %54
  %splat.splatinsert68 = insertelement <3 x float> poison, float %mul67, i64 0
  %splat.splat69 = shufflevector <3 x float> %splat.splatinsert68, <3 x float> poison, <3 x i32> zeroinitializer
  %mul70 = fmul fast <3 x float> %splat.splat69, %34
  %and73 = and i32 %38, 1
  %tobool74 = icmp ne i32 %and73, 0
  %57 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool74) #8
  %58 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %39) #8
  %59 = extractelement <4 x float> %58, i64 1
  %mul79 = fmul fast float %59, %57
  %splat.splatinsert80 = insertelement <3 x float> poison, float %mul79, i64 0
  %splat.splat81 = shufflevector <3 x float> %splat.splatinsert80, <3 x float> poison, <3 x i32> zeroinitializer
  %mul82 = fmul fast <3 x float> %splat.splat81, %37
  %add83 = fadd fast <3 x float> %mul82, %mul70
  %60 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %add83) #8
  %and87 = and i32 %41, 1
  %tobool88 = icmp ne i32 %and87, 0
  %61 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool88) #8
  %62 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %42) #8
  %63 = extractelement <4 x float> %62, i64 0
  %mul93 = fmul fast float %63, %61
  %splat.splatinsert94 = insertelement <3 x float> poison, float %mul93, i64 0
  %splat.splat95 = shufflevector <3 x float> %splat.splatinsert94, <3 x float> poison, <3 x i32> zeroinitializer
  %mul96 = fmul fast <3 x float> %splat.splat95, %40
  %and99 = and i32 %44, 1
  %tobool100.not = icmp eq i32 %and99, 0
  %64 = tail call fast float @air.convert.f.f32.u.i1(i1 %tobool100.not) #8
  %65 = tail call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %45) #8
  %66 = extractelement <4 x float> %65, i64 1
  %mul108 = fmul fast float %66, %64
  %splat.splatinsert109 = insertelement <3 x float> poison, float %mul108, i64 0
  %splat.splat110 = shufflevector <3 x float> %splat.splatinsert109, <3 x float> poison, <3 x i32> zeroinitializer
  %mul111 = fmul fast <3 x float> %splat.splat110, %43
  %add112 = fadd fast <3 x float> %mul111, %mul96
  %67 = tail call fast <3 x float> @air.fast_fabs.v3f32(<3 x float> %add112) #8
  %68 = tail call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %60, <3 x float> %67) #8
  %69 = extractelement <3 x float> %68, i64 0
  %70 = extractelement <3 x float> %68, i64 1
  %71 = tail call fast float @air.fast_fmax.f32(float %69, float %70) #8
  %72 = extractelement <3 x float> %68, i64 2
  %73 = tail call fast float @air.fast_fmax.f32(float %71, float %72) #8
  %add120 = fadd fast float %73, %53
  %74 = tail call fast float @air.fast_fmin.f32(float %add120, float 1.000000e+00) #8
  %sub = fsub fast float 1.000000e+00, %3
  %splat.splatinsert52 = insertelement <3 x float> poison, float %sub, i64 0
  %splat.splat53 = shufflevector <3 x float> %splat.splatinsert52, <3 x float> poison, <3 x i32> zeroinitializer
  %splat.splatinsert149 = insertelement <3 x float> poison, float %ANGLE_sf2a.0, i64 0
  %splat.splat150 = shufflevector <3 x float> %splat.splatinsert149, <3 x float> poison, <3 x i32> zeroinitializer
  %mul151 = fmul fast <3 x float> %splat.splat150, %_udirectionalLight.sroa.9.0.copyload
  %75 = tail call fast float @air.dot.v3f32(<3 x float> %mul.i590, <3 x float> %_udirectionalLight.sroa.0.0.copyload) #8
  %76 = tail call fast float @air.fast_clamp.f32(float %75, float 0.000000e+00, float 1.000000e+00) #8
  %splat.splatinsert.i603 = insertelement <3 x float> poison, float %76, i64 0
  %splat.splat.i604 = shufflevector <3 x float> %splat.splatinsert.i603, <3 x float> poison, <3 x i32> zeroinitializer
  %mul.i605 = fmul fast <3 x float> %mul151, %splat.splat.i604
  %call3.i = tail call fast fastcc <3 x float> @_Z10_uBRDF_GGXDv3_fS_S_20_uPhysicalMaterial_0(<3 x float> noundef %_udirectionalLight.sroa.0.0.copyload, <3 x float> noundef %ANGLE_sf24.0, <3 x float> noundef %mul.i590, <3 x float> undef, float %74, <3 x float> %52, float 1.000000e+00, float undef, [8 x i8] undef) #12
  %mul4.i606 = fmul fast <3 x float> %mul.i605, %call3.i
  %_udirectionalLight.sroa.0.0..sroa_idx331 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 2, i32 0, i64 1, i32 0
  %_udirectionalLight.sroa.0.0.copyload332 = load <3 x float>, ptr addrspace(2) %_udirectionalLight.sroa.0.0..sroa_idx331, align 16, !tbaa.struct !70
  %_udirectionalLight.sroa.9.0..sroa_idx341 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 2, i32 0, i64 1, i32 1
  %_udirectionalLight.sroa.9.0.copyload342 = load <3 x float>, ptr addrspace(2) %_udirectionalLight.sroa.9.0..sroa_idx341, align 16, !tbaa.struct !71
  %77 = tail call fast float @air.dot.v3f32(<3 x float> %mul.i590, <3 x float> %_udirectionalLight.sroa.0.0.copyload332) #8
  %78 = tail call fast float @air.fast_clamp.f32(float %77, float 0.000000e+00, float 1.000000e+00) #8
  %splat.splatinsert.i610 = insertelement <3 x float> poison, float %78, i64 0
  %splat.splat.i611 = shufflevector <3 x float> %splat.splatinsert.i610, <3 x float> poison, <3 x i32> zeroinitializer
  %mul.i612 = fmul fast <3 x float> %splat.splat.i611, %_udirectionalLight.sroa.9.0.copyload342
  %call3.i613 = tail call fast fastcc <3 x float> @_Z10_uBRDF_GGXDv3_fS_S_20_uPhysicalMaterial_0(<3 x float> noundef %_udirectionalLight.sroa.0.0.copyload332, <3 x float> noundef %ANGLE_sf24.0, <3 x float> noundef %mul.i590, <3 x float> undef, float %74, <3 x float> %52, float 1.000000e+00, float undef, [8 x i8] undef) #12
  %mul4.i614 = fmul fast <3 x float> %mul.i612, %call3.i613
  %_uambientLightColor = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 11
  %79 = load <3 x float>, ptr addrspace(2) %_uambientLightColor, align 16, !tbaa !43
  %agg.tmp160.sroa.0.0..sroa_idx = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 3, i32 0, i64 0, i32 0
  %agg.tmp160.sroa.0.0.copyload = load <3 x float>, ptr addrspace(2) %agg.tmp160.sroa.0.0..sroa_idx, align 16, !tbaa.struct !80
  %agg.tmp160.sroa.2217.0..sroa_idx218 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 3, i32 0, i64 0, i32 1
  %agg.tmp160.sroa.2217.0.copyload = load <3 x float>, ptr addrspace(2) %agg.tmp160.sroa.2217.0..sroa_idx218, align 16, !tbaa.struct !70
  %agg.tmp160.sroa.3220.0..sroa_idx221 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 3, i32 0, i64 0, i32 2
  %agg.tmp160.sroa.3220.0.copyload = load <3 x float>, ptr addrspace(2) %agg.tmp160.sroa.3220.0..sroa_idx221, align 16, !tbaa.struct !71
  %80 = tail call fast float @air.dot.v3f32(<3 x float> %mul.i590, <3 x float> %agg.tmp160.sroa.0.0.copyload) #8
  %mul.i621 = fmul fast float %80, 5.000000e-01
  %add.i622 = fadd fast float %mul.i621, 5.000000e-01
  %splat.splatinsert.i623 = insertelement <3 x float> poison, float %add.i622, i64 0
  %splat.splat.i624 = shufflevector <3 x float> %splat.splatinsert.i623, <3 x float> poison, <3 x i32> zeroinitializer
  %81 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %agg.tmp160.sroa.3220.0.copyload, <3 x float> %agg.tmp160.sroa.2217.0.copyload, <3 x float> %splat.splat.i624) #8
  %add163 = fadd fast <3 x float> %79, %mul.i605
  %82 = fadd fast <3 x float> %add163, %mul.i612
  %reass.add693 = fadd fast <3 x float> %82, %81
  %mul54 = fmul fast <3 x float> %0, splat (float 0x3FD45F3060000000)
  %reass.mul694 = fmul fast <3 x float> %mul54, %splat.splat53
  %reass.mul = fmul fast <3 x float> %reass.mul694, %reass.add693
  %add.i616 = fadd fast <3 x float> %mul4.i606, %1
  %add168 = fadd fast <3 x float> %add.i616, %mul4.i614
  %add169 = fadd fast <3 x float> %add168, %reass.mul
  %_utoneMappingExposure.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 5
  %83 = load float, ptr addrspace(2) %_utoneMappingExposure.i.i, align 8, !tbaa !81
  %splat.splatinsert.i.i = insertelement <3 x float> poison, float %83, i64 0
  %splat.splat.i.i638 = shufflevector <3 x float> %splat.splatinsert.i.i, <3 x float> poison, <3 x i32> zeroinitializer
  %mul.i.i639 = fmul fast <3 x float> %add169, %splat.splat.i.i638
  %84 = extractelement <3 x float> %mul.i.i639, i64 1
  %85 = extractelement <3 x float> %mul.i.i639, i64 2
  %86 = tail call fast float @air.fast_fmin.f32(float %84, float %85) #8
  %87 = extractelement <3 x float> %mul.i.i639, i64 0
  %88 = tail call fast float @air.fast_fmin.f32(float %87, float %86) #8
  %cmp.i.i = fcmp fast olt float %88, 0x3FB47AE140000000
  %89 = fmul fast float %88, %88
  %mul3.i.i = fmul fast float %89, 6.250000e+00
  %sub.i.i640 = fsub fast float %88, %mul3.i.i
  %ANGLE_sdf7.0.i.i = select i1 %cmp.i.i, float %sub.i.i640, float 0x3FA47AE140000000
  %splat.splatinsert4.i.i = insertelement <3 x float> poison, float %ANGLE_sdf7.0.i.i, i64 0
  %splat.splat5.i.i = shufflevector <3 x float> %splat.splatinsert4.i.i, <3 x float> poison, <3 x i32> zeroinitializer
  %sub6.i.i = fsub fast <3 x float> %mul.i.i639, %splat.splat5.i.i
  %90 = extractelement <3 x float> %sub6.i.i, i64 1
  %91 = extractelement <3 x float> %sub6.i.i, i64 2
  %92 = tail call fast float @air.fast_fmax.f32(float %90, float %91) #8
  %93 = extractelement <3 x float> %sub6.i.i, i64 0
  %94 = tail call fast float @air.fast_fmax.f32(float %93, float %92) #8
  %cmp9.i.i = fcmp fast olt float %94, 0x3FE851EB80000000
  br i1 %cmp9.i.i, label %_Z13_utoneMappingRU11MTLconstantK18ANGLE_UserUniformsDv3_f.exit, label %if.end12.i.i

if.end12.i.i:                                     ; preds = %if.end148
  %sub14.i.i = fadd fast float %94, 0xBFE0A3D700000000
  %div.i.i = fdiv fast float 0x3FAD7DBF60000000, %sub14.i.i
  %sub15.i.i = fsub fast float 1.000000e+00, %div.i.i
  %div16.i.i = fdiv fast float %sub15.i.i, %94
  %splat.splatinsert17.i.i = insertelement <3 x float> poison, float %div16.i.i, i64 0
  %splat.splat18.i.i = shufflevector <3 x float> %splat.splatinsert17.i.i, <3 x float> poison, <3 x i32> zeroinitializer
  %mul19.i.i = fmul fast <3 x float> %splat.splat18.i.i, %sub6.i.i
  %sub20.i.i = fsub fast float %94, %sub15.i.i
  %mul21.i.i = fmul fast float %sub20.i.i, 0x3FC3333340000000
  %add22.i.i = fadd fast float %mul21.i.i, 1.000000e+00
  %div23.i.i = fdiv fast float 1.000000e+00, %add22.i.i
  %sub24.i.i = fsub fast float 1.000000e+00, %div23.i.i
  %vecinit.i.i.i = insertelement <3 x float> undef, float %sub15.i.i, i64 0
  %vecinit2.i.i.i = shufflevector <3 x float> %vecinit.i.i.i, <3 x float> poison, <3 x i32> zeroinitializer
  %splat.splatinsert26.i.i = insertelement <3 x float> poison, float %sub24.i.i, i64 0
  %splat.splat27.i.i = shufflevector <3 x float> %splat.splatinsert26.i.i, <3 x float> poison, <3 x i32> zeroinitializer
  %95 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %mul19.i.i, <3 x float> %vecinit2.i.i.i, <3 x float> %splat.splat27.i.i) #8
  br label %_Z13_utoneMappingRU11MTLconstantK18ANGLE_UserUniformsDv3_f.exit

_Z13_utoneMappingRU11MTLconstantK18ANGLE_UserUniformsDv3_f.exit: ; preds = %if.end12.i.i, %if.end148
  %retval.0.i.i = phi <3 x float> [ %95, %if.end12.i.i ], [ %sub6.i.i, %if.end148 ]
  %96 = tail call fast float @air.dot.v3f32(<3 x float> %retval.0.i.i, <3 x float> <float 1.000000e+00, float -0.000000e+00, float -0.000000e+00>) #8
  %97 = tail call fast float @air.dot.v3f32(<3 x float> %retval.0.i.i, <3 x float> <float -0.000000e+00, float 1.000000e+00, float 0.000000e+00>) #8
  %98 = tail call fast float @air.dot.v3f32(<3 x float> %retval.0.i.i, <3 x float> <float 0.000000e+00, float 0.000000e+00, float 1.000000e+00>) #8
  %99 = insertelement <3 x float> undef, float %96, i64 0
  %100 = insertelement <3 x float> %99, float %97, i64 1
  %101 = insertelement <3 x float> %100, float %98, i64 2
  %102 = tail call fast <3 x float> @air.fast_powr.v3f32(<3 x float> %101, <3 x float> splat (float 0x3FDAAA8EC0000000)) #8
  %mul.i.i641 = fmul fast <3 x float> %102, splat (float 0x3FF0E147A0000000)
  %sub.i.i642 = fadd fast <3 x float> %mul.i.i641, splat (float 0xBFAC28F5C0000000)
  %mul1.i.i = fmul fast <3 x float> %101, splat (float 0x4029D70A40000000)
  %cmp.i.i643 = fcmp fast ole <3 x float> %101, splat (float 0x3F69A5C380000000)
  %103 = tail call fast <3 x float> @air.convert.f.v3f32.u.v3i1(<3 x i1> %cmp.i.i643) #8
  %104 = tail call fast <3 x float> @air.mix.v3f32(<3 x float> %sub.i.i642, <3 x float> %mul1.i.i, <3 x float> %103) #8
  %vecinit2.i.i.i644 = shufflevector <3 x float> %104, <3 x float> undef, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %vecinit3.i.i.i692 = insertelement <4 x float> %vecinit2.i.i.i644, float 1.000000e+00, i64 3
  store <4 x float> %vecinit3.i.i.i692, ptr %_upc_fragColor, align 16, !tbaa !43
  ret void
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.mix.v3f32(<3 x float>, <3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.convert.f.v3f32.u.v3i1(<3 x i1>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_powr.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
define internal fastcc <3 x float> @_Z10_uBRDF_GGXDv3_fS_S_20_uPhysicalMaterial_0(<3 x float> noundef %_ulightDir, <3 x float> noundef %_uviewDir, <3 x float> noundef %_unormal, <3 x float> %_umaterial.coerce0, float %_umaterial.coerce1, <3 x float> %_umaterial.coerce2, float %_umaterial.coerce3, float %_umaterial.coerce4, [8 x i8] %_umaterial.coerce5) unnamed_addr #3 {
entry:
  %mul.i46 = fmul fast float %_umaterial.coerce1, %_umaterial.coerce1
  %add = fadd fast <3 x float> %_uviewDir, %_ulightDir
  %0 = tail call fast float @air.dot.v3f32(<3 x float> %add, <3 x float> %add) #8
  %1 = tail call fast float @air.fast_rsqrt.f32(float %0) #8
  %splat.splatinsert.i = insertelement <3 x float> poison, float %1, i64 0
  %splat.splat.i = shufflevector <3 x float> %splat.splatinsert.i, <3 x float> poison, <3 x i32> zeroinitializer
  %mul.i = fmul fast <3 x float> %splat.splat.i, %add
  %2 = tail call fast float @air.dot.v3f32(<3 x float> %_unormal, <3 x float> %_ulightDir) #8
  %3 = tail call fast float @air.fast_clamp.f32(float %2, float 0.000000e+00, float 1.000000e+00) #8
  %4 = tail call fast float @air.dot.v3f32(<3 x float> %_unormal, <3 x float> %_uviewDir) #8
  %5 = tail call fast float @air.fast_clamp.f32(float %4, float 0.000000e+00, float 1.000000e+00) #8
  %6 = tail call fast float @air.dot.v3f32(<3 x float> %_unormal, <3 x float> %mul.i) #8
  %7 = tail call fast float @air.fast_clamp.f32(float %6, float 0.000000e+00, float 1.000000e+00) #8
  %8 = tail call fast float @air.dot.v3f32(<3 x float> %_uviewDir, <3 x float> %mul.i) #8
  %9 = tail call fast float @air.fast_clamp.f32(float %8, float 0.000000e+00, float 1.000000e+00) #8
  %mul.i47 = fmul fast float %9, 0x4016380B20000000
  %10 = fsub fast float 0xC01BEEC180000000, %mul.i47
  %mul1.i = fmul fast float %10, %9
  %11 = tail call fast float @air.fast_exp2.f32(float %mul1.i) #8
  %sub2.i = fsub fast float 1.000000e+00, %11
  %splat.splatinsert.i48 = insertelement <3 x float> poison, float %sub2.i, i64 0
  %splat.splat.i49 = shufflevector <3 x float> %splat.splatinsert.i48, <3 x float> poison, <3 x i32> zeroinitializer
  %mul3.i = fmul fast <3 x float> %splat.splat.i49, %_umaterial.coerce2
  %mul4.i = fmul fast float %11, %_umaterial.coerce3
  %splat.splatinsert5.i = insertelement <3 x float> poison, float %mul4.i, i64 0
  %splat.splat6.i = shufflevector <3 x float> %splat.splatinsert5.i, <3 x float> poison, <3 x i32> zeroinitializer
  %add.i = fadd fast <3 x float> %mul3.i, %splat.splat6.i
  %mul.i.i = fmul fast float %mul.i46, %mul.i46
  %sub.i = fsub fast float 1.000000e+00, %mul.i.i
  %12 = fmul fast float %5, %5
  %mul.i50 = fmul fast float %12, %sub.i
  %add.i51 = fadd fast float %mul.i50, %mul.i.i
  %13 = tail call fast float @air.fast_sqrt.f32(float %add.i51) #8
  %mul3.i52 = fmul fast float %13, %3
  %14 = fmul fast float %3, %3
  %mul6.i = fmul fast float %14, %sub.i
  %add7.i = fadd fast float %mul6.i, %mul.i.i
  %15 = tail call fast float @air.fast_sqrt.f32(float %add7.i) #8
  %mul9.i = fmul fast float %15, %5
  %add10.i = fadd fast float %mul9.i, %mul3.i52
  %16 = tail call fast float @air.fast_fmax.f32(float %add10.i, float 0x3EB0C6F7A0000000) #8
  %sub.i54 = fadd fast float %mul.i.i, -1.000000e+00
  %17 = fmul fast float %7, %7
  %mul.i55 = fmul fast float %17, %sub.i54
  %add.i56 = fadd fast float %mul.i55, 1.000000e+00
  %mul.i14.i = fmul fast float %add.i56, %add.i56
  %18 = fmul fast float %mul.i.i, 0x3FC45F3060000000
  %19 = fmul fast float %mul.i14.i, %16
  %mul = fdiv fast float %18, %19
  %splat.splatinsert = insertelement <3 x float> poison, float %mul, i64 0
  %splat.splat = shufflevector <3 x float> %splat.splatinsert, <3 x float> poison, <3 x i32> zeroinitializer
  %mul14 = fmul fast <3 x float> %splat.splat, %add.i
  ret <3 x float> %mul14
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_exp2.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <3 x float> @air.fast_fabs.v3f32(<3 x float>) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.unpack.snorm4x8.v4f32(i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.convert.f.f32.u.i1(i1) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(read)
define internal fastcc float @_Z11_ugetShadow16ANGLE_TextureEnvIN5metal9texture2dIfLNS0_6accessE0ELNS0_16memory_coherenceE0EvEEEDv2_ffffDv4_f(ptr readonly captures(none) %_ushadowMap.coerce0, ptr readonly captures(none) %_ushadowMap.coerce1, <2 x float> noundef %_ushadowMapSize, float noundef %_ushadowIntensity, float noundef %_ushadowBias, float noundef %_ushadowRadius, <4 x float> noundef %_ushadowCoord) unnamed_addr #4 {
entry:
  %0 = shufflevector <4 x float> %_ushadowCoord, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %splat.splat = shufflevector <4 x float> %_ushadowCoord, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %div = fdiv fast <3 x float> %0, %splat.splat
  %1 = extractelement <3 x float> %div, i64 2
  %add = fadd fast float %1, %_ushadowBias
  %2 = extractelement <3 x float> %div, i64 0
  %cmp = fcmp fast ult float %2, 0.000000e+00
  %cmp1 = fcmp fast ugt float %2, 1.000000e+00
  %or.cond = select i1 %cmp, i1 true, i1 %cmp1
  br i1 %or.cond, label %if.end18, label %if.then4

if.then4:                                         ; preds = %entry
  %3 = extractelement <3 x float> %div, i64 1
  %cmp5 = fcmp fast oge float %3, 0.000000e+00
  %cmp9 = fcmp fast ole float %3, 1.000000e+00
  %ANGLE__1.0.in = select i1 %cmp5, i1 %cmp9, i1 false
  br label %if.end18

if.end18:                                         ; preds = %if.then4, %entry
  %ANGLE__3.0.in = phi i1 [ false, %entry ], [ %ANGLE__1.0.in, %if.then4 ]
  %cmp25 = fcmp fast ole float %add, 1.000000e+00
  %spec.select = select i1 %ANGLE__3.0.in, i1 %cmp25, i1 false
  br i1 %spec.select, label %if.then32, label %if.end124

if.then32:                                        ; preds = %if.end18
  %div33 = fdiv fast <2 x float> splat (float 1.000000e+00), %_ushadowMapSize
  %4 = extractelement <2 x float> %div33, i64 0
  %fneg = fneg fast float %4
  %mul = fmul fast float %fneg, %_ushadowRadius
  %5 = extractelement <2 x float> %div33, i64 1
  %fneg34 = fneg fast float %5
  %mul35 = fmul fast float %fneg34, %_ushadowRadius
  %mul36 = fmul fast float %4, %_ushadowRadius
  %mul37 = fmul fast float %5, %_ushadowRadius
  %div38 = fmul fast float %mul, 5.000000e-01
  %div39 = fmul fast float %mul35, 5.000000e-01
  %div40 = fmul fast float %mul36, 5.000000e-01
  %div41 = fmul fast float %mul37, 5.000000e-01
  %vecinit.i = insertelement <2 x float> undef, float %mul, i64 0
  %vecinit1.i = insertelement <2 x float> %vecinit.i, float %mul35, i64 1
  %6 = shufflevector <3 x float> %div, <3 x float> poison, <2 x i32> <i32 0, i32 1>
  %add42 = fadd fast <2 x float> %6, %vecinit1.i
  %agg.tmp.sroa.0.0..sroa_idx.i.i = getelementptr inbounds %"struct.metal::sampler", ptr %_ushadowMap.coerce1, i64 0, i32 0
  %agg.tmp.sroa.0.0.copyload.i.i = load ptr addrspace(2), ptr %agg.tmp.sroa.0.0..sroa_idx.i.i, align 8, !tbaa.struct !82
  %t.i.i = getelementptr inbounds %"struct.metal::texture2d", ptr %_ushadowMap.coerce0, i64 0, i32 0
  %7 = load ptr addrspace(1), ptr %t.i.i, align 8, !tbaa !85
  %8 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add42, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %9 = extractvalue { <4 x float>, i8 } %8, 0
  %10 = tail call fast float @air.dot.v4f32(<4 x float> %9, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i = fcmp fast oge float %10, %add
  %11 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i) #8
  %vecinit1.i297 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %mul35, i64 1
  %add45 = fadd fast <2 x float> %6, %vecinit1.i297
  %12 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add45, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %13 = extractvalue { <4 x float>, i8 } %12, 0
  %14 = tail call fast float @air.dot.v4f32(<4 x float> %13, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i301 = fcmp fast oge float %14, %add
  %15 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i301) #8
  %add48 = fadd fast float %15, %11
  %vecinit.i302 = insertelement <2 x float> undef, float %mul36, i64 0
  %vecinit1.i303 = insertelement <2 x float> %vecinit.i302, float %mul35, i64 1
  %add50 = fadd fast <2 x float> %6, %vecinit1.i303
  %16 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add50, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %17 = extractvalue { <4 x float>, i8 } %16, 0
  %18 = tail call fast float @air.dot.v4f32(<4 x float> %17, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i307 = fcmp fast oge float %18, %add
  %19 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i307) #8
  %add53 = fadd fast float %add48, %19
  %vecinit.i308 = insertelement <2 x float> undef, float %div38, i64 0
  %vecinit1.i309 = insertelement <2 x float> %vecinit.i308, float %div39, i64 1
  %add55 = fadd fast <2 x float> %6, %vecinit1.i309
  %20 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add55, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %21 = extractvalue { <4 x float>, i8 } %20, 0
  %22 = tail call fast float @air.dot.v4f32(<4 x float> %21, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i313 = fcmp fast oge float %22, %add
  %23 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i313) #8
  %add58 = fadd fast float %add53, %23
  %vecinit1.i314 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %div39, i64 1
  %add60 = fadd fast <2 x float> %6, %vecinit1.i314
  %24 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add60, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %25 = extractvalue { <4 x float>, i8 } %24, 0
  %26 = tail call fast float @air.dot.v4f32(<4 x float> %25, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i318 = fcmp fast oge float %26, %add
  %27 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i318) #8
  %add63 = fadd fast float %add58, %27
  %vecinit.i319 = insertelement <2 x float> undef, float %div40, i64 0
  %vecinit1.i320 = insertelement <2 x float> %vecinit.i319, float %div39, i64 1
  %add65 = fadd fast <2 x float> %6, %vecinit1.i320
  %28 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add65, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %29 = extractvalue { <4 x float>, i8 } %28, 0
  %30 = tail call fast float @air.dot.v4f32(<4 x float> %29, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i324 = fcmp fast oge float %30, %add
  %31 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i324) #8
  %add68 = fadd fast float %add63, %31
  %vecinit1.i326 = insertelement <2 x float> %vecinit.i, float 0.000000e+00, i64 1
  %add70 = fadd fast <2 x float> %6, %vecinit1.i326
  %32 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add70, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %33 = extractvalue { <4 x float>, i8 } %32, 0
  %34 = tail call fast float @air.dot.v4f32(<4 x float> %33, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i330 = fcmp fast oge float %34, %add
  %35 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i330) #8
  %add73 = fadd fast float %add68, %35
  %vecinit1.i332 = insertelement <2 x float> %vecinit.i308, float 0.000000e+00, i64 1
  %add75 = fadd fast <2 x float> %6, %vecinit1.i332
  %36 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add75, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %37 = extractvalue { <4 x float>, i8 } %36, 0
  %38 = tail call fast float @air.dot.v4f32(<4 x float> %37, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i336 = fcmp fast oge float %38, %add
  %39 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i336) #8
  %add78 = fadd fast float %add73, %39
  %40 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %6, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %41 = extractvalue { <4 x float>, i8 } %40, 0
  %42 = tail call fast float @air.dot.v4f32(<4 x float> %41, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i340 = fcmp fast oge float %42, %add
  %43 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i340) #8
  %add81 = fadd fast float %add78, %43
  %vecinit1.i342 = insertelement <2 x float> %vecinit.i319, float 0.000000e+00, i64 1
  %add83 = fadd fast <2 x float> %6, %vecinit1.i342
  %44 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add83, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %45 = extractvalue { <4 x float>, i8 } %44, 0
  %46 = tail call fast float @air.dot.v4f32(<4 x float> %45, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i346 = fcmp fast oge float %46, %add
  %47 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i346) #8
  %add86 = fadd fast float %add81, %47
  %vecinit1.i348 = insertelement <2 x float> %vecinit.i302, float 0.000000e+00, i64 1
  %add88 = fadd fast <2 x float> %6, %vecinit1.i348
  %48 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add88, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %49 = extractvalue { <4 x float>, i8 } %48, 0
  %50 = tail call fast float @air.dot.v4f32(<4 x float> %49, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i352 = fcmp fast oge float %50, %add
  %51 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i352) #8
  %add91 = fadd fast float %add86, %51
  %vecinit1.i354 = insertelement <2 x float> %vecinit.i308, float %div41, i64 1
  %add93 = fadd fast <2 x float> %6, %vecinit1.i354
  %52 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add93, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %53 = extractvalue { <4 x float>, i8 } %52, 0
  %54 = tail call fast float @air.dot.v4f32(<4 x float> %53, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i358 = fcmp fast oge float %54, %add
  %55 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i358) #8
  %add96 = fadd fast float %add91, %55
  %vecinit1.i359 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %div41, i64 1
  %add98 = fadd fast <2 x float> %6, %vecinit1.i359
  %56 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add98, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %57 = extractvalue { <4 x float>, i8 } %56, 0
  %58 = tail call fast float @air.dot.v4f32(<4 x float> %57, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i363 = fcmp fast oge float %58, %add
  %59 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i363) #8
  %add101 = fadd fast float %add96, %59
  %vecinit1.i365 = insertelement <2 x float> %vecinit.i319, float %div41, i64 1
  %add103 = fadd fast <2 x float> %6, %vecinit1.i365
  %60 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add103, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %61 = extractvalue { <4 x float>, i8 } %60, 0
  %62 = tail call fast float @air.dot.v4f32(<4 x float> %61, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i369 = fcmp fast oge float %62, %add
  %63 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i369) #8
  %add106 = fadd fast float %add101, %63
  %vecinit1.i371 = insertelement <2 x float> %vecinit.i, float %mul37, i64 1
  %add108 = fadd fast <2 x float> %6, %vecinit1.i371
  %64 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add108, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %65 = extractvalue { <4 x float>, i8 } %64, 0
  %66 = tail call fast float @air.dot.v4f32(<4 x float> %65, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i375 = fcmp fast oge float %66, %add
  %67 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i375) #8
  %add111 = fadd fast float %add106, %67
  %vecinit1.i376 = insertelement <2 x float> <float 0.000000e+00, float poison>, float %mul37, i64 1
  %add113 = fadd fast <2 x float> %6, %vecinit1.i376
  %68 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add113, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %69 = extractvalue { <4 x float>, i8 } %68, 0
  %70 = tail call fast float @air.dot.v4f32(<4 x float> %69, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i380 = fcmp fast oge float %70, %add
  %71 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i380) #8
  %add116 = fadd fast float %add111, %71
  %vecinit1.i382 = insertelement <2 x float> %vecinit.i302, float %mul37, i64 1
  %add118 = fadd fast <2 x float> %6, %vecinit1.i382
  %72 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %7, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i, <2 x float> %add118, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #13
  %73 = extractvalue { <4 x float>, i8 } %72, 0
  %74 = tail call fast float @air.dot.v4f32(<4 x float> %73, <4 x float> <float 0x3FEFE00000000000, float 0x3F6FE00000000000, float 0x3EEFE00000000000, float 0x3E70000000000000>) #8
  %cmp.i.i386 = fcmp fast oge float %74, %add
  %75 = tail call fast float @air.convert.f.f32.u.i1(i1 %cmp.i.i386) #8
  %add121 = fadd fast float %add116, %75
  %mul122 = fmul fast float %add121, 0x3FAE1E1E20000000
  br label %if.end124

if.end124:                                        ; preds = %if.then32, %if.end18
  %_ushadow.0 = phi float [ %mul122, %if.then32 ], [ 1.000000e+00, %if.end18 ]
  %76 = tail call fast float @air.mix.f32(float 1.000000e+00, float %_ushadow.0, float %_ushadowIntensity) #8
  ret float %76
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.mix.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare float @air.dot.v4f32(<4 x float>, <4 x float>) local_unnamed_addr #1

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #5

; Function Attrs: convergent mustprogress nounwind willreturn
declare <3 x float> @air.dfdy.v3f32(<3 x float>) local_unnamed_addr #6

; Function Attrs: convergent mustprogress nounwind willreturn
declare <3 x float> @air.dfdx.v3f32(<3 x float>) local_unnamed_addr #6

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr captures(none)) #7

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr captures(none)) #7

attributes #0 = { mustprogress nofree nosync nounwind willreturn "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="0" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #2 = { convergent mustprogress nounwind willreturn "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #3 = { mustprogress nofree nosync nounwind willreturn memory(none) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #4 = { convergent mustprogress nofree nounwind willreturn memory(read) "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #5 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #6 = { convergent mustprogress nounwind willreturn }
attributes #7 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #8 = { nounwind willreturn memory(none) }
attributes #9 = { nounwind }
attributes #10 = { convergent nobuiltin "no-builtins" }
attributes #11 = { convergent nounwind willreturn }
attributes #12 = { nobuiltin nounwind "no-builtins" }
attributes #13 = { convergent nounwind willreturn memory(argmem: read) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}
!air.version = !{!9}
!air.language_version = !{!10}
!air.compile_options = !{!11, !12, !13}
!air.fragment = !{!14}
!air.function_constants = !{!35, !36, !37}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{i32 7, !"frame-pointer", i32 2}
!2 = !{i32 7, !"air.max_device_buffers", i32 31}
!3 = !{i32 7, !"air.max_constant_buffers", i32 31}
!4 = !{i32 7, !"air.max_threadgroup_buffers", i32 31}
!5 = !{i32 7, !"air.max_textures", i32 128}
!6 = !{i32 7, !"air.max_read_write_textures", i32 8}
!7 = !{i32 7, !"air.max_samplers", i32 16}
!8 = !{!"Apple metal version 32023.622 (metalfe-32023.622)"}
!9 = !{i32 2, i32 7, i32 0}
!10 = !{!"Metal", i32 3, i32 2, i32 0}
!11 = !{!"air.compile.denorms_disable"}
!12 = !{!"air.compile.fast_math_enable"}
!13 = !{!"air.compile.framebuffer_fetch_enable"}
!14 = !{ptr @main0, !15, !19}
!15 = !{!16, !17}
!16 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4", !"air.arg_name", !"_upc_fragColor"}
!17 = !{!"air.function_constant", !18, !"air.sample_mask", !"air.arg_type_name", !"uint", !"air.arg_name", !"ANGLE_metal_SampleMask"}
!18 = !{ptr addrspace(2) @__metal_implicit_fc_pred_0, !"bool", !"ANGLESampleMaskWriteEnabled"}
!19 = !{!20, !21, !22, !30, !32, !33, !34}
!20 = !{i32 0, !"air.fragment_input", !"generated(15_uvViewPositionDv3_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float3", !"air.arg_name", !"_uvViewPosition"}
!21 = !{i32 1, !"air.fragment_input", !"generated(31ANGLE_vDirectionalShadowCoord_0Dv4_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"ANGLE_vDirectionalShadowCoord_0"}
!22 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 224, !"air.location_index", i32 19, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !23, !"air.arg_type_size", i32 224, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"ANGLE_UserUniforms", !"air.arg_name", !"ANGLE_userUniforms"}
!23 = !{i32 0, i32 1, i32 0, !"bool", !"_uisOrthographic", i32 1, i32 1, i32 0, !"bool", !"_ureceiveShadow", !"air.struct_type_info", !24, i32 16, i32 64, i32 0, !"metal::array", !"_udirectionalLights", !"air.struct_type_info", !26, i32 80, i32 48, i32 0, !"metal::array", !"_uhemisphereLights", !"air.struct_type_info", !28, i32 128, i32 24, i32 0, !"metal::array", !"_udirectionalLightShadows", i32 152, i32 4, i32 0, !"float", !"_utoneMappingExposure", i32 160, i32 16, i32 0, !"float3", !"_udiffuse", i32 176, i32 16, i32 0, !"float3", !"_uemissive", i32 192, i32 4, i32 0, !"float", !"_uroughness", i32 196, i32 4, i32 0, !"float", !"_umetalness", i32 200, i32 4, i32 0, !"float", !"_uopacity", i32 208, i32 16, i32 0, !"float3", !"_uambientLightColor"}
!24 = !{!"air.struct_type_info", !25, i32 0, i32 32, i32 2, !"_uDirectionalLight_0", !"__elems"}
!25 = !{i32 0, i32 16, i32 0, !"float3", !"_udirection", i32 16, i32 16, i32 0, !"float3", !"_ucolor"}
!26 = !{!"air.struct_type_info", !27, i32 0, i32 48, i32 1, !"_uHemisphereLight_0", !"__elems"}
!27 = !{i32 0, i32 16, i32 0, !"float3", !"_udirection", i32 16, i32 16, i32 0, !"float3", !"_uskyColor", i32 32, i32 16, i32 0, !"float3", !"_ugroundColor"}
!28 = !{!"air.struct_type_info", !29, i32 0, i32 24, i32 1, !"_uDirectionalLightShadow_0", !"__elems"}
!29 = !{i32 0, i32 4, i32 0, !"float", !"_ushadowIntensity", i32 4, i32 4, i32 0, !"float", !"_ushadowBias", i32 8, i32 4, i32 0, !"float", !"_ushadowNormalBias", i32 12, i32 4, i32 0, !"float", !"_ushadowRadius", i32 16, i32 8, i32 0, !"float2", !"_ushadowMapSize"}
!30 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 17, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !31, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"ANGLEUniformBlock", !"air.arg_name", !"ANGLE_angleUniforms"}
!31 = !{i32 0, i32 8, i32 0, !"float2", !"ANGLE_depthRange", i32 8, i32 4, i32 0, !"uint", !"ANGLE_renderArea", i32 12, i32 4, i32 0, !"uint", !"ANGLE_flipXY", i32 16, i32 4, i32 0, !"uint", !"ANGLE_misc", i32 20, i32 4, i32 0, !"int", !"ANGLE_baseInstance", i32 24, i32 8, i32 0, !"uint2", !"ANGLE_acbBufferOffsets", i32 32, i32 16, i32 0, !"int4", !"ANGLE_xfbBufferOffsets", i32 48, i32 4, i32 0, !"int", !"ANGLE_xfbVerticesPerInstance", i32 52, i32 4, i32 0, !"uint", !"ANGLE_coverageMask", i32 56, i32 8, i32 0, !"uint2", !"ANGLE_unused"}
!32 = !{i32 4, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"array<texture2d<float, sample>, 1>", !"air.arg_name", !"ANGLE__6_directionalShadowMap_texture"}
!33 = !{i32 5, !"air.sampler", !"air.location_index", i32 0, i32 1, !"air.arg_type_name", !"array<sampler, 1>", !"air.arg_name", !"ANGLE__7_directionalShadowMap_sampler"}
!34 = !{i32 6, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"gl_FragCoord"}
!35 = !{ptr addrspace(2) @_Z26ANGLEMultisampledRendering.MTL_FC_INIT_2_b, !"bool", !"ANGLEMultisampledRendering", i32 2, i1 true}
!36 = !{ptr addrspace(2) @_Z27ANGLEEmulateAlphaToCoverage.MTL_FC_INIT_4_b, !"bool", !"ANGLEEmulateAlphaToCoverage", i32 4, i1 true}
!37 = !{ptr addrspace(2) @_Z26ANGLEWriteHelperSampleMask.MTL_FC_INIT_5_b, !"bool", !"ANGLEWriteHelperSampleMask", i32 5, i1 true}
!38 = !{!39, !39, i64 0}
!39 = !{!"bool", !40, i64 0}
!40 = !{!"omnipotent char", !41, i64 0}
!41 = !{!"Simple C++ TBAA"}
!42 = !{i8 0, i8 2}
!43 = !{!40, !40, i64 0}
!44 = !{!45, !46, i64 0}
!45 = !{!"_ZTS16ANGLE_TextureEnvIN5metal9texture2dIfLNS0_6accessE0ELNS0_16memory_coherenceE0EvEEE", !46, i64 0, !46, i64 8}
!46 = !{!"any pointer", !40, i64 0}
!47 = !{!45, !46, i64 8}
!48 = !{!49, !50, i64 16}
!49 = !{!"_ZTS17ANGLE_FragmentOut", !40, i64 0, !50, i64 16}
!50 = !{!"int", !40, i64 0}
!51 = !{!52, !50, i64 52}
!52 = !{!"_ZTS17ANGLEUniformBlock", !40, i64 0, !50, i64 8, !50, i64 12, !50, i64 16, !50, i64 20, !40, i64 24, !40, i64 32, !50, i64 48, !50, i64 52, !40, i64 56}
!53 = !{!54}
!54 = distinct !{!54, !55, !"air-alias-scope-arg(3)"}
!55 = distinct !{!55, !"air-alias-scopes(main0)"}
!56 = !{!57, !58, !59}
!57 = distinct !{!57, !55, !"air-alias-scope-arg(2)"}
!58 = distinct !{!58, !55, !"air-alias-scope-textures"}
!59 = distinct !{!59, !55, !"air-alias-scope-samplers"}
!60 = !{!52, !50, i64 16}
!61 = !{!62, !66, i64 192}
!62 = !{!"_ZTS18ANGLE_UserUniforms", !39, i64 0, !39, i64 1, !63, i64 16, !64, i64 80, !65, i64 128, !66, i64 152, !40, i64 160, !40, i64 176, !66, i64 192, !66, i64 196, !66, i64 200, !40, i64 208}
!63 = !{!"_ZTSN5metal5arrayI20_uDirectionalLight_0Lm2EEE", !40, i64 0}
!64 = !{!"_ZTSN5metal5arrayI19_uHemisphereLight_0Lm1EEE", !40, i64 0}
!65 = !{!"_ZTSN5metal5arrayI26_uDirectionalLightShadow_0Lm1EEE", !40, i64 0}
!66 = !{!"float", !40, i64 0}
!67 = !{!62, !66, i64 196}
!68 = !{!52, !50, i64 12}
!69 = !{!62, !39, i64 0}
!70 = !{i64 0, i64 16, !43, i64 16, i64 16, !43}
!71 = !{i64 0, i64 16, !43}
!72 = !{i64 0, i64 8, !43}
!73 = !{i64 0, i64 4, !74, i64 4, i64 8, !43}
!74 = !{!66, !66, i64 0}
!75 = !{i64 0, i64 4, !74, i64 4, i64 4, !74, i64 8, i64 4, !74, i64 12, i64 8, !43}
!76 = !{i64 0, i64 4, !74, i64 4, i64 4, !74, i64 8, i64 4, !74, i64 12, i64 4, !74, i64 16, i64 8, !43}
!77 = !{i64 0, i64 8, !78, i64 8, i64 8, !78}
!78 = !{!46, !46, i64 0}
!79 = !{i64 0, i64 8, !78}
!80 = !{i64 0, i64 16, !43, i64 16, i64 16, !43, i64 32, i64 16, !43}
!81 = !{!62, !66, i64 152}
!82 = !{i64 0, i64 8, !83}
!83 = !{!84, !84, i64 0}
!84 = !{!"__metal_sampler_t", !40, i64 0}
!85 = !{!86, !87, i64 0}
!86 = !{!"_ZTSN5metal9texture2dIfLNS_6accessE0ELNS_16memory_coherenceE0EvEE", !87, i64 0}
!87 = !{!"__metal_texture_2d_t", !40, i64 0}
