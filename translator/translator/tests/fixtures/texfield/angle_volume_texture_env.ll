; translator refusal (fragment): air.sample_texture_3d.v4f32: the texture operand is a pointer placeholder for a field of a local object whose store was not forwarded to the load; folding the call to zero would hide a texture that may be bound; retry with helpers inlined and object fields forwarded: air.sample_texture_3d.v4f32: the texture operand is a pointer placeholder for a field of a local object whose store was not forward
; ModuleID = 'nvmtl-air'
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-ios13.0.0-simulator"

%"struct.metal::texture2d" = type { ptr addrspace(1) }
%"struct.metal::sampler" = type { ptr addrspace(2) }
%struct.ANGLE_TextureEnvs = type { %"struct.metal::array", %struct.ANGLE_TextureEnv.0, %struct.ANGLE_TextureEnv.0, %struct.ANGLE_TextureEnv.0 }
%"struct.metal::array" = type { [1 x %struct.ANGLE_TextureEnv] }
%struct.ANGLE_TextureEnv = type { ptr, ptr }
%struct.ANGLE_TextureEnv.0 = type { ptr, ptr }
%struct.ANGLEUniformBlock = type { <2 x i32>, <2 x float>, i32, i32, i32, i32, <4 x i32>, i32, i32, <2 x i32> }
%struct.ANGLE_UserUniforms = type { %struct._uVolume, float, i32, float, [4 x i8] }
%struct._uVolume = type <{ <3 x float>, <3 x float>, <3 x float>, <3 x i32>, <3 x float>, %"struct.metal::matrix", %"struct.metal::matrix", %"struct.metal::matrix.4", %"struct.metal::matrix.4", float, [12 x i8], <4 x float>, <4 x float>, <4 x float>, <4 x float>, <4 x float>, <4 x float>, <4 x float>, <4 x float>, float, float, float, float, i32, [12 x i8], <4 x float>, <4 x float>, <4 x float>, <4 x float>, float, float, float, float, i32, i32, float, [4 x i8] }>
%"struct.metal::matrix" = type { [3 x <3 x float>] }
%"struct.metal::matrix.4" = type { [4 x <4 x float>] }
%"struct.metal::texture3d" = type { ptr addrspace(1) }

@llvm.global_ctors = appending global [0 x { i32, ptr, ptr }] zeroinitializer

; Function Attrs: convergent nounwind
define <{ <4 x float>, i32 }> @main0(<3 x float> %ANGLE_fragmentIn.0, ptr addrspace(2) readonly align 16 captures(none) dereferenceable(588) "air-buffer-no-alias" %ANGLE_userUniforms, ptr addrspace(2) readonly captures(none) dereferenceable(64) "air-buffer-no-alias" %ANGLE_angleUniforms, ptr byval([1 x ptr addrspace(1)]) %ANGLE__3_volumeTexture_texture, ptr byval([1 x ptr addrspace(2)]) %ANGLE__4_volumeTexture_sampler, ptr addrspace(1) %ANGLE__5_colorTexture_texture.coerce, ptr addrspace(2) %ANGLE__6_colorTexture_sampler.coerce, ptr addrspace(1) %ANGLE__7_opacityTexture_texture.coerce, ptr addrspace(2) %ANGLE__8_opacityTexture_sampler.coerce, ptr addrspace(1) %ANGLE__9_jtexture_texture.coerce, ptr addrspace(2) %ANGLE__10_jtexture_sampler.coerce, <4 x float> %gl_FragCoord) local_unnamed_addr #0 {
entry:
  %ANGLE_p.i.i = alloca i8, align 1
  %ANGLE__5_colorTexture_texture = alloca %"struct.metal::texture2d", align 8
  %ANGLE__6_colorTexture_sampler = alloca %"struct.metal::sampler", align 8
  %ANGLE__7_opacityTexture_texture = alloca %"struct.metal::texture2d", align 8
  %ANGLE__8_opacityTexture_sampler = alloca %"struct.metal::sampler", align 8
  %ANGLE__9_jtexture_texture = alloca %"struct.metal::texture2d", align 8
  %ANGLE__10_jtexture_sampler = alloca %"struct.metal::sampler", align 8
  %ANGLE_textureEnvs = alloca %struct.ANGLE_TextureEnvs, align 8
  %coerce.dive = getelementptr inbounds %"struct.metal::texture2d", ptr %ANGLE__5_colorTexture_texture, i64 0, i32 0
  store ptr addrspace(1) %ANGLE__5_colorTexture_texture.coerce, ptr %coerce.dive, align 8
  %coerce.dive1 = getelementptr inbounds %"struct.metal::sampler", ptr %ANGLE__6_colorTexture_sampler, i64 0, i32 0
  store ptr addrspace(2) %ANGLE__6_colorTexture_sampler.coerce, ptr %coerce.dive1, align 8
  %coerce.dive2 = getelementptr inbounds %"struct.metal::texture2d", ptr %ANGLE__7_opacityTexture_texture, i64 0, i32 0
  store ptr addrspace(1) %ANGLE__7_opacityTexture_texture.coerce, ptr %coerce.dive2, align 8
  %coerce.dive3 = getelementptr inbounds %"struct.metal::sampler", ptr %ANGLE__8_opacityTexture_sampler, i64 0, i32 0
  store ptr addrspace(2) %ANGLE__8_opacityTexture_sampler.coerce, ptr %coerce.dive3, align 8
  %coerce.dive4 = getelementptr inbounds %"struct.metal::texture2d", ptr %ANGLE__9_jtexture_texture, i64 0, i32 0
  store ptr addrspace(1) %ANGLE__9_jtexture_texture.coerce, ptr %coerce.dive4, align 8
  %coerce.dive5 = getelementptr inbounds %"struct.metal::sampler", ptr %ANGLE__10_jtexture_sampler, i64 0, i32 0
  store ptr addrspace(2) %ANGLE__10_jtexture_sampler.coerce, ptr %coerce.dive5, align 8
  %0 = bitcast ptr %ANGLE_textureEnvs to ptr
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull %0) #3
  %1 = bitcast ptr %ANGLE_textureEnvs to ptr
  store ptr %ANGLE__3_volumeTexture_texture, ptr %1, align 8, !tbaa !27
  %sampler = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 0, i32 0, i64 0, i32 1
  %2 = bitcast ptr %sampler to ptr
  store ptr %ANGLE__4_volumeTexture_sampler, ptr %2, align 8, !tbaa !32
  %texture16 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 1, i32 0
  store ptr %ANGLE__5_colorTexture_texture, ptr %texture16, align 8, !tbaa !33
  %sampler19 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 1, i32 1
  store ptr %ANGLE__6_colorTexture_sampler, ptr %sampler19, align 8, !tbaa !37
  %texture21 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 2, i32 0
  store ptr %ANGLE__7_opacityTexture_texture, ptr %texture21, align 8, !tbaa !38
  %sampler24 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 2, i32 1
  store ptr %ANGLE__8_opacityTexture_sampler, ptr %sampler24, align 8, !tbaa !39
  %texture26 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 3, i32 0
  store ptr %ANGLE__9_jtexture_texture, ptr %texture26, align 8, !tbaa !40
  %sampler29 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 3, i32 1
  store ptr %ANGLE__10_jtexture_sampler, ptr %sampler29, align 8, !tbaa !41
  %ANGLE_renderArea = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 2
  %3 = load i32, ptr addrspace(2) %ANGLE_renderArea, align 16, !tbaa !42, !alias.scope !45, !noalias !52
  %and = and i32 %3, 65535
  %4 = call fast float @air.convert.f.f32.u.i32(i32 %and) #1
  %shr.i156 = lshr i32 %3, 16
  %5 = call fast float @air.convert.f.f32.u.i32(i32 %shr.i156) #1
  %vecinit.i = insertelement <2 x float> undef, float %4, i64 0
  %vecinit1.i = insertelement <2 x float> %vecinit.i, float %5, i64 1
  %mul = fmul fast <2 x float> %vecinit1.i, splat (float 5.000000e-01)
  %6 = shufflevector <4 x float> %gl_FragCoord, <4 x float> undef, <2 x i32> <i32 0, i32 1>
  %sub = fsub fast <2 x float> %6, %mul
  %ANGLE_flipXY = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 3
  %7 = load i32, ptr addrspace(2) %ANGLE_flipXY, align 4, !tbaa !62, !alias.scope !45, !noalias !52
  %8 = call fast <4 x float> @air.unpack.snorm4x8.v4f32(i32 %7) #1
  %9 = shufflevector <4 x float> %8, <4 x float> undef, <2 x i32> <i32 0, i32 1>
  %mul36 = fmul fast <2 x float> %sub, %9
  %add = fadd fast <2 x float> %mul36, %mul
  %10 = call fast float @air.dot.v2f32(<2 x float> %add, <2 x float> <float 0x4029FAC720000000, float 0x40538EE980000000>) #1
  %11 = call fast float @air.fast_sin.f32(float %10) #1
  %mul.i41.i = fmul fast float %11, 0x40E55DD180000000
  %12 = call fast float @air.fast_fract.f32(float %mul.i41.i) #1
  %div.i.i = fmul fast <2 x float> %add, splat (float 3.125000e-02)
  %13 = call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %ANGLE__9_jtexture_texture.coerce, ptr addrspace(2) readonly captures(none) %ANGLE__10_jtexture_sampler.coerce, <2 x float> %div.i.i, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2, !alias.scope !63, !noalias !64
  %14 = extractvalue { <4 x float>, i8 } %13, 0
  %15 = extractelement <4 x float> %14, i64 0
  %add.i.i = fadd fast float %15, %12
  %cmp.i.i = fcmp fast olt float %add.i.i, 1.000000e+00
  %sub.i.i = fadd fast float %add.i.i, -1.000000e+00
  %ANGLE_sd51.0.i.i = select i1 %cmp.i.i, float %add.i.i, float %sub.i.i
  %_ucameraParallel.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 2
  %16 = load i32, ptr addrspace(2) %_ucameraParallel.i, align 4, !tbaa !65, !alias.scope !71, !noalias !72
  %cmp.i1 = icmp eq i32 %16, 1
  br i1 %cmp.i1, label %if.end.i, label %if.else.i

if.else.i:                                        ; preds = %entry
  %17 = call fast float @air.dot.v3f32(<3 x float> %ANGLE_fragmentIn.0, <3 x float> %ANGLE_fragmentIn.0) #1
  %18 = call fast float @air.fast_rsqrt.f32(float %17) #1
  %splat.splatinsert.i.i = insertelement <3 x float> undef, float %18, i64 0
  %splat.splat.i.i = shufflevector <3 x float> %splat.splatinsert.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul.i.i = fmul fast <3 x float> %splat.splat.i.i, %ANGLE_fragmentIn.0
  br label %if.end.i

if.end.i:                                         ; preds = %if.else.i, %entry
  %_urayDirVC.0.i = phi <3 x float> [ %mul.i.i, %if.else.i ], [ <float 0.000000e+00, float 0.000000e+00, float -1.000000e+00>, %entry ]
  %_uoriginVC.i.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 0
  %19 = load <3 x float>, ptr addrspace(2) %_uoriginVC.i.i.i.i, align 16, !tbaa !73, !alias.scope !71, !noalias !72
  %sub.i.i.i.i = fsub fast <3 x float> %ANGLE_fragmentIn.0, %19
  %arrayidx.i14.i.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 6, i32 0, i64 0
  %20 = load <3 x float>, ptr addrspace(2) %arrayidx.i14.i.i.i.i, align 16, !tbaa !73, !alias.scope !71, !noalias !72
  %splat.splat.i.i.i.i.i = shufflevector <3 x float> %sub.i.i.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul.i.i.i.i.i = fmul fast <3 x float> %splat.splat.i.i.i.i.i, %20
  %arrayidx.i.i.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 6, i32 0, i64 1
  %21 = load <3 x float>, ptr addrspace(2) %arrayidx.i.i.i.i.i, align 16, !tbaa !73, !alias.scope !71, !noalias !72
  %splat.splat.i10.i.i.i.i = shufflevector <3 x float> %sub.i.i.i.i, <3 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %mul.i11.i.i.i.i = fmul fast <3 x float> %21, %splat.splat.i10.i.i.i.i
  %add.i.i.i.i.i = fadd fast <3 x float> %mul.i.i.i.i.i, %mul.i11.i.i.i.i
  %arrayidx.i.i.i.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 6, i32 0, i64 2
  %22 = load <3 x float>, ptr addrspace(2) %arrayidx.i.i.i.i.i.i, align 16, !tbaa !73, !alias.scope !71, !noalias !72
  %splat.splat.i17.i.i.i.i = shufflevector <3 x float> %sub.i.i.i.i, <3 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %mul.i18.i.i.i.i = fmul fast <3 x float> %22, %splat.splat.i17.i.i.i.i
  %add.i19.i.i.i.i = fadd fast <3 x float> %add.i.i.i.i.i, %mul.i18.i.i.i.i
  %splat.splat.i.i43.i.i.i = shufflevector <3 x float> %_urayDirVC.0.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul.i.i44.i.i.i = fmul fast <3 x float> %20, %splat.splat.i.i43.i.i.i
  %splat.splat.i6.i.i.i.i = shufflevector <3 x float> %_urayDirVC.0.i, <3 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %mul.i7.i.i.i.i = fmul fast <3 x float> %21, %splat.splat.i6.i.i.i.i
  %add.i.i46.i.i.i = fadd fast <3 x float> %mul.i7.i.i.i.i, %mul.i.i44.i.i.i
  %splat.splat.i13.i.i.i.i = shufflevector <3 x float> %_urayDirVC.0.i, <3 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %mul.i14.i.i.i.i = fmul fast <3 x float> %22, %splat.splat.i13.i.i.i.i
  %add.i15.i.i.i.i = fadd fast <3 x float> %add.i.i46.i.i.i, %mul.i14.i.i.i.i
  %div.i.i.i = fdiv fast <3 x float> splat (float 1.000000e+00), %add.i15.i.i.i.i
  %23 = fsub fast <3 x float> splat (float -0.000000e+00), %add.i19.i.i.i.i
  %mul.i.i.i = fmul fast <3 x float> %div.i.i.i, %23
  %sub2.i.i.i = fsub fast <3 x float> splat (float 1.000000e+00), %add.i19.i.i.i.i
  %mul3.i.i.i = fmul fast <3 x float> %div.i.i.i, %sub2.i.i.i
  %24 = call fast <3 x float> @air.fast_fmin.v3f32(<3 x float> %mul.i.i.i, <3 x float> %mul3.i.i.i) #1
  %25 = call fast <3 x float> @air.fast_fmax.v3f32(<3 x float> %mul.i.i.i, <3 x float> %mul3.i.i.i) #1
  %26 = extractelement <3 x float> %24, i64 1
  %27 = extractelement <3 x float> %24, i64 2
  %28 = call fast float @air.fast_fmax.f32(float %26, float %27) #1
  %29 = extractelement <3 x float> %24, i64 0
  %30 = call fast float @air.fast_fmax.f32(float %29, float %28) #1
  %31 = extractelement <3 x float> %25, i64 1
  %32 = extractelement <3 x float> %25, i64 2
  %33 = call fast float @air.fast_fmin.f32(float %31, float %32) #1
  %34 = extractelement <3 x float> %25, i64 0
  %35 = call fast float @air.fast_fmin.f32(float %34, float %33) #1
  %36 = call fast float @air.fast_fmax.f32(float 0.000000e+00, float %30) #1
  %_ucamThick.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 1
  %37 = load float, ptr addrspace(2) %_ucamThick.i.i, align 16, !tbaa !74, !alias.scope !71, !noalias !72
  %38 = fsub fast float -0.000000e+00, %37
  %39 = extractelement <3 x float> %_urayDirVC.0.i, i64 2
  %div.i42.i = fdiv fast float %38, %39
  %40 = call fast float @air.fast_fmin.f32(float %div.i42.i, float %35) #1
  %cmp5.i = fcmp fast ole float %40, %36
  %cmp10.i = fcmp fast ole float %40, 0.000000e+00
  %ANGLE__2.0.in.i = select i1 %cmp5.i, i1 true, i1 %cmp10.i
  br i1 %ANGLE__2.0.in.i, label %if.then15.i, label %if.end17.i

if.then15.i:                                      ; preds = %if.end.i
  call void @air.discard_fragment() #3
  br label %if.end17.i

if.end17.i:                                       ; preds = %if.then15.i, %if.end.i
  %_usampleDistance.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 3
  %41 = load float, ptr addrspace(2) %_usampleDistance.i.i, align 8, !tbaa !75, !alias.scope !71, !noalias !72
  %splat.splatinsert.i1.i = insertelement <3 x float> undef, float %41, i64 0
  %splat.splat.i2.i = shufflevector <3 x float> %splat.splatinsert.i1.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul.i3.i = fmul fast <3 x float> %splat.splat.i2.i, %_urayDirVC.0.i
  %sub.i4.i = fsub fast float %40, %36
  %div.i5.i = fdiv fast float %sub.i4.i, %41
  %splat.splatinsert3.i.i = insertelement <3 x float> undef, float %36, i64 0
  %splat.splat4.i.i = shufflevector <3 x float> %splat.splatinsert3.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul5.i.i = fmul fast <3 x float> %splat.splat4.i.i, %_urayDirVC.0.i
  %add6.i.i = fadd fast <3 x float> %mul5.i.i, %ANGLE_fragmentIn.0
  %call.i.i = call fast fastcc <4 x float> @_Z15_ugetColorAtPosRU11MTLconstantK18ANGLE_UserUniformsR17ANGLE_TextureEnvsDv3_f(ptr addrspace(2) align 16 dereferenceable(588) %ANGLE_userUniforms, ptr nonnull dereferenceable(64) %ANGLE_textureEnvs, <3 x float> %add6.i.i) #5
  %cmp.i7.i = fcmp fast ugt float %div.i5.i, 1.000000e+00
  br i1 %cmp.i7.i, label %if.end.i.i, label %if.then.i.i

if.then.i.i:                                      ; preds = %if.end17.i
  %42 = extractelement <4 x float> %call.i.i, i64 3
  %sub7.i.i = fsub fast float 1.000000e+00, %42
  %43 = call fast float @air.fast_powr.f32(float %sub7.i.i, float %div.i5.i) #1
  %sub9.i.i = fsub fast float 1.000000e+00, %43
  %44 = insertelement <4 x float> %call.i.i, float %sub9.i.i, i64 3
  br label %_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsR21ANGLE_NonConstGlobalsR17ANGLE_TextureEnvs.exit

if.end.i.i:                                       ; preds = %if.end17.i
  %mul2.i.i = fmul fast float %ANGLE_sd51.0.i.i, 0x3FEFAE1480000000
  %add.i8.i = fadd fast float %mul2.i.i, 0x3F847AE140000000
  %45 = extractelement <4 x float> %call.i.i, i64 3
  %sub10.i.i = fsub fast float 1.000000e+00, %45
  %46 = call fast float @air.fast_powr.f32(float %sub10.i.i, float %add.i8.i) #1
  %sub12.i.i = fsub fast float 1.000000e+00, %46
  %47 = shufflevector <4 x float> %call.i.i, <4 x float> undef, <3 x i32> <i32 0, i32 1, i32 2>
  %splat.splatinsert13.i.i = insertelement <3 x float> undef, float %sub12.i.i, i64 0
  %splat.splat14.i.i = shufflevector <3 x float> %splat.splatinsert13.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul15.i.i = fmul fast <3 x float> %splat.splat14.i.i, %47
  %48 = extractelement <3 x float> %mul15.i.i, i64 0
  %vecinit.i.i.i = insertelement <4 x float> undef, float %48, i64 0
  %49 = extractelement <3 x float> %mul15.i.i, i64 1
  %vecinit1.i.i.i = insertelement <4 x float> %vecinit.i.i.i, float %49, i64 1
  %50 = extractelement <3 x float> %mul15.i.i, i64 2
  %vecinit2.i.i.i = insertelement <4 x float> %vecinit1.i.i.i, float %50, i64 2
  %vecinit3.i.i.i = insertelement <4 x float> %vecinit2.i.i.i, float %sub12.i.i, i64 3
  %splat.splatinsert17.i.i = insertelement <3 x float> undef, float %add.i8.i, i64 0
  %splat.splat18.i.i = shufflevector <3 x float> %splat.splatinsert17.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul19.i.i = fmul fast <3 x float> %mul.i3.i, %splat.splat18.i.i
  %add20.i.i = fadd fast <3 x float> %mul19.i.i, %add6.i.i
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %ANGLE_p.i.i)
  br label %while.body.i.i

while.body.i.i:                                   ; preds = %cleanup54.i.i, %if.end.i.i
  %_ucolor.0218.i.i = phi <4 x float> [ %vecinit3.i.i.i, %if.end.i.i ], [ %_ucolor.2.i.i, %cleanup54.i.i ]
  %_uposVC.0217.i.i = phi <3 x float> [ %add20.i.i, %if.end.i.i ], [ %_uposVC.1.i.i, %cleanup54.i.i ]
  %_ustepsTraveled.0216.i.i = phi float [ %add.i8.i, %if.end.i.i ], [ %_ustepsTraveled.1.i.i, %cleanup54.i.i ]
  %_ui.0215.i.i = phi i32 [ 0, %if.end.i.i ], [ %inc56.i.i, %cleanup54.i.i ]
  %ANGLE_p.i.i.0.ANGLE_p.i.i.0.ANGLE_p.i.i.0.ANGLE_p.i.0.ANGLE_p.i.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0..i.i = load volatile i8, ptr %ANGLE_p.i.i, align 1, !tbaa !76
  %add25.i.i = fadd fast float %_ustepsTraveled.0216.i.i, 1.000000e+00
  %cmp26.i.i = fcmp fast ult float %add25.i.i, %div.i5.i
  br i1 %cmp26.i.i, label %if.end31.i.i, label %cleanup54.i.i

if.end31.i.i:                                     ; preds = %while.body.i.i
  %call32.i.i = call fast fastcc <4 x float> @_Z15_ugetColorAtPosRU11MTLconstantK18ANGLE_UserUniformsR17ANGLE_TextureEnvsDv3_f(ptr addrspace(2) align 16 dereferenceable(588) %ANGLE_userUniforms, ptr nonnull dereferenceable(64) %ANGLE_textureEnvs, <3 x float> %_uposVC.0217.i.i) #5
  %51 = shufflevector <4 x float> %call32.i.i, <4 x float> undef, <3 x i32> <i32 0, i32 1, i32 2>
  %splat.splat34.i.i = shufflevector <4 x float> %call32.i.i, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %mul35.i.i = fmul fast <3 x float> %51, %splat.splat34.i.i
  %vecinit2.i205.i.i = shufflevector <3 x float> %mul35.i.i, <3 x float> undef, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %vecinit3.i206.i.i = shufflevector <4 x float> %vecinit2.i205.i.i, <4 x float> %call32.i.i, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  %52 = extractelement <4 x float> %_ucolor.0218.i.i, i64 3
  %sub37.i.i = fsub fast float 1.000000e+00, %52
  %splat.splatinsert38.i.i = insertelement <4 x float> undef, float %sub37.i.i, i64 0
  %splat.splat39.i.i = shufflevector <4 x float> %splat.splatinsert38.i.i, <4 x float> undef, <4 x i32> zeroinitializer
  %mul40.i.i = fmul fast <4 x float> %vecinit3.i206.i.i, %splat.splat39.i.i
  %add41.i.i = fadd fast <4 x float> %mul40.i.i, %_ucolor.0218.i.i
  %add42.i.i = fadd fast <3 x float> %_uposVC.0217.i.i, %mul.i3.i
  %53 = extractelement <4 x float> %add41.i.i, i64 3
  %cmp43.i.i = fcmp fast ogt float %53, 0x3FEFAE1480000000
  %54 = insertelement <4 x float> %add41.i.i, float 1.000000e+00, i64 3
  %_ucolor.1.i.i = select i1 %cmp43.i.i, <4 x float> %54, <4 x float> %add41.i.i
  %cleanup.dest.slot.0.i.i = select i1 %cmp43.i.i, i32 3, i32 0
  br label %cleanup54.i.i

cleanup54.i.i:                                    ; preds = %if.end31.i.i, %while.body.i.i
  %_ustepsTraveled.1.i.i = phi float [ %add25.i.i, %if.end31.i.i ], [ %_ustepsTraveled.0216.i.i, %while.body.i.i ]
  %_uposVC.1.i.i = phi <3 x float> [ %add42.i.i, %if.end31.i.i ], [ %_uposVC.0217.i.i, %while.body.i.i ]
  %_ucolor.2.i.i = phi <4 x float> [ %_ucolor.1.i.i, %if.end31.i.i ], [ %_ucolor.0218.i.i, %while.body.i.i ]
  %cleanup.dest.slot.1.i.i = phi i32 [ %cleanup.dest.slot.0.i.i, %if.end31.i.i ], [ 3, %while.body.i.i ]
  %switch.i.i = icmp eq i32 %cleanup.dest.slot.1.i.i, 0
  %inc56.i.i = add nuw nsw i32 %_ui.0215.i.i, 1
  %cmp57.i.i = icmp ult i32 %_ui.0215.i.i, 1453
  %or.cond.i.i = select i1 %switch.i.i, i1 %cmp57.i.i, i1 false
  br i1 %or.cond.i.i, label %while.body.i.i, label %while.end.i.i, !llvm.loop !78

while.end.i.i:                                    ; preds = %cleanup54.i.i
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %ANGLE_p.i.i)
  %55 = extractelement <4 x float> %_ucolor.2.i.i, i64 3
  %cmp59.i.i = fcmp fast olt float %55, 0x3FEFAE1480000000
  %sub63.i.i = fsub fast float %div.i5.i, %_ustepsTraveled.1.i.i
  %cmp64.i.i = fcmp fast ogt float %sub63.i.i, 0.000000e+00
  %ANGLE__1.0.in.i.i = select i1 %cmp59.i.i, i1 %cmp64.i.i, i1 false
  br i1 %ANGLE__1.0.in.i.i, label %if.then69.i.i, label %if.end90.i.i

if.then69.i.i:                                    ; preds = %while.end.i.i
  %splat.splatinsert70.i.i = insertelement <3 x float> undef, float %40, i64 0
  %splat.splat71.i.i = shufflevector <3 x float> %splat.splatinsert70.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul72.i.i = fmul fast <3 x float> %splat.splat71.i.i, %_urayDirVC.0.i
  %add73.i.i = fadd fast <3 x float> %mul72.i.i, %ANGLE_fragmentIn.0
  %call75.i.i = call fast fastcc <4 x float> @_Z15_ugetColorAtPosRU11MTLconstantK18ANGLE_UserUniformsR17ANGLE_TextureEnvsDv3_f(ptr addrspace(2) align 16 dereferenceable(588) %ANGLE_userUniforms, ptr nonnull dereferenceable(64) %ANGLE_textureEnvs, <3 x float> %add73.i.i) #5
  %56 = extractelement <4 x float> %call75.i.i, i64 3
  %sub76.i.i = fsub fast float 1.000000e+00, %56
  %57 = call fast float @air.fast_powr.f32(float %sub76.i.i, float %sub63.i.i) #1
  %sub79.i.i = fsub fast float 1.000000e+00, %57
  %sub80.i.i = fsub fast float 1.000000e+00, %55
  %58 = shufflevector <4 x float> %call75.i.i, <4 x float> undef, <3 x i32> <i32 0, i32 1, i32 2>
  %splat.splatinsert81.i.i = insertelement <3 x float> undef, float %sub79.i.i, i64 0
  %splat.splat82.i.i = shufflevector <3 x float> %splat.splatinsert81.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul83.i.i = fmul fast <3 x float> %splat.splat82.i.i, %58
  %59 = extractelement <3 x float> %mul83.i.i, i64 0
  %vecinit.i207.i.i = insertelement <4 x float> undef, float %59, i64 0
  %60 = extractelement <3 x float> %mul83.i.i, i64 1
  %vecinit1.i208.i.i = insertelement <4 x float> %vecinit.i207.i.i, float %60, i64 1
  %61 = extractelement <3 x float> %mul83.i.i, i64 2
  %vecinit2.i209.i.i = insertelement <4 x float> %vecinit1.i208.i.i, float %61, i64 2
  %vecinit3.i210.i.i = insertelement <4 x float> %vecinit2.i209.i.i, float %sub79.i.i, i64 3
  %splat.splatinsert85.i.i = insertelement <4 x float> undef, float %sub80.i.i, i64 0
  %splat.splat86.i.i = shufflevector <4 x float> %splat.splatinsert85.i.i, <4 x float> undef, <4 x i32> zeroinitializer
  %mul87.i.i = fmul fast <4 x float> %vecinit3.i210.i.i, %splat.splat86.i.i
  %add88.i.i = fadd fast <4 x float> %mul87.i.i, %_ucolor.2.i.i
  br label %if.end90.i.i

if.end90.i.i:                                     ; preds = %if.then69.i.i, %while.end.i.i
  %_ucolor.4.i.i = phi <4 x float> [ %add88.i.i, %if.then69.i.i ], [ %_ucolor.2.i.i, %while.end.i.i ]
  %62 = shufflevector <4 x float> %_ucolor.4.i.i, <4 x float> undef, <3 x i32> <i32 0, i32 1, i32 2>
  %splat.splat92.i.i = shufflevector <4 x float> %_ucolor.4.i.i, <4 x float> undef, <3 x i32> <i32 3, i32 3, i32 3>
  %div93.i.i = fdiv fast <3 x float> %62, %splat.splat92.i.i
  %vecinit2.i213.i.i = shufflevector <3 x float> %div93.i.i, <3 x float> undef, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %vecinit3.i214.i.i = shufflevector <4 x float> %vecinit2.i213.i.i, <4 x float> %_ucolor.4.i.i, <4 x i32> <i32 0, i32 1, i32 2, i32 7>
  br label %_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsR21ANGLE_NonConstGlobalsR17ANGLE_TextureEnvs.exit

_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsR21ANGLE_NonConstGlobalsR17ANGLE_TextureEnvs.exit: ; preds = %if.end90.i.i, %if.then.i.i
  %storemerge.i = phi <4 x float> [ %44, %if.then.i.i ], [ %vecinit3.i214.i.i, %if.end90.i.i ]
  %ANGLE_coverageMask = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 8
  %63 = load i32, ptr addrspace(2) %ANGLE_coverageMask, align 4, !tbaa !80, !alias.scope !45, !noalias !52
  %ANGLE_misc = getelementptr inbounds %struct.ANGLEUniformBlock, ptr addrspace(2) %ANGLE_angleUniforms, i64 0, i32 5
  %64 = load i32, ptr addrspace(2) %ANGLE_misc, align 4, !tbaa !81, !alias.scope !45, !noalias !52
  %65 = and i32 %64, 2097152
  %tobool51.not = icmp eq i32 %65, 0
  br i1 %tobool51.not, label %if.end88, label %if.then53

if.then53:                                        ; preds = %_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsR21ANGLE_NonConstGlobalsR17ANGLE_TextureEnvs.exit
  %66 = extractelement <4 x float> %gl_FragCoord, i64 0
  %67 = call i32 @air.convert.s.i32.f.f32(float %66) #1
  %68 = extractelement <4 x float> %gl_FragCoord, i64 1
  %69 = call i32 @air.convert.s.i32.f.f32(float %68) #1
  %shl.i165 = shl i32 %67, 1
  %and55 = and i32 %69, 1
  %sub.i169 = sub i32 %shl.i165, %and55
  %and57 = and i32 %sub.i169, 3
  %70 = extractelement <4 x float> %storemerge.i, i64 3
  %71 = call fast float @air.fast_saturate.f32(float %70) #1
  %mul59 = fmul fast float %71, 5.100000e+02
  %72 = call fast float @air.fast_clamp.f32(float %mul59, float 0xC1E0000000000000, float 0x41E0000000000000) #1
  %73 = call i32 @air.convert.s.i32.f.f32(float %72) #1
  %74 = call i32 @air.get_num_samples.i32(i32 0) #1
  switch i32 %74, label %sw.epilog [
    i32 2, label %sw.bb
    i32 4, label %sw.bb68
    i32 8, label %sw.bb75
  ]

sw.bb:                                            ; preds = %if.then53
  %shl.i163.neg = mul nsw i32 %and57, -64
  %add.i172 = add i32 %73, 225
  %sub.i168 = add i32 %add.i172, %shl.i163.neg
  %shr.i181 = ashr i32 %sub.i168, 8
  %mul.i = mul nsw i32 %shr.i181, 3
  %shr.i179 = ashr i32 %mul.i, 1
  br label %sw.epilog

sw.bb68:                                          ; preds = %if.then53
  %shl.i161.neg = mul nsw i32 %and57, -32
  %add.i171 = add i32 %73, 113
  %sub.i167 = add i32 %add.i171, %shl.i161.neg
  %75 = lshr i32 %sub.i167, 5
  %and.i = and i32 %75, 28
  %shr.i175 = lshr i32 1030416, %and.i
  %cmp.i = icmp ult i32 %sub.i167, 1024
  %76 = select i1 %cmp.i, i32 %shr.i175, i32 0
  br label %sw.epilog

sw.bb75:                                          ; preds = %if.then53
  %shl.i.neg = mul nsw i32 %and57, -16
  %add.i = add i32 %73, 57
  %sub.i = add i32 %add.i, %shl.i.neg
  %77 = lshr i32 %sub.i, 6
  %and.i183 = and i32 %77, 31
  %shl.i184 = shl nsw i32 -1, %and.i183
  %cmp.i185 = icmp ult i32 %sub.i, 2048
  %shl.i184.op = xor i32 %shl.i184, -1
  %neg = select i1 %cmp.i185, i32 %shl.i184.op, i32 -1
  br label %sw.epilog

sw.epilog:                                        ; preds = %sw.bb75, %sw.bb68, %sw.bb, %if.then53
  %ANGLE_scb4.0 = phi i32 [ %73, %if.then53 ], [ %neg, %sw.bb75 ], [ %76, %sw.bb68 ], [ %shr.i179, %sw.bb ]
  %and82 = and i32 %ANGLE_scb4.0, %63
  br label %if.end88

if.end88:                                         ; preds = %sw.epilog, %_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsR21ANGLE_NonConstGlobalsR17ANGLE_TextureEnvs.exit
  %78 = phi i32 [ %and82, %sw.epilog ], [ %63, %_Z13ANGLE__0_mainR17ANGLE_FragmentOutR16ANGLE_FragmentInRU11MTLconstantK18ANGLE_UserUniformsR21ANGLE_NonConstGlobalsR17ANGLE_TextureEnvs.exit ]
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull %0) #3
  %79 = insertvalue <{ <4 x float>, i32 }> undef, <4 x float> %storemerge.i, 0
  %80 = insertvalue <{ <4 x float>, i32 }> %79, i32 %78, 1
  ret <{ <4 x float>, i32 }> %80
}

; Function Attrs: nounwind memory(none)
declare float @air.convert.f.f32.u.i32(i32) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare <4 x float> @air.unpack.snorm4x8.v4f32(i32) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.dot.v2f32(<2 x float>, <2 x float>) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.fast_sin.f32(float) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.fast_fract.f32(float) local_unnamed_addr #1

; Function Attrs: convergent nounwind memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: nounwind memory(none)
declare float @air.dot.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.fast_rsqrt.f32(float) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare <3 x float> @air.fast_fmin.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare <3 x float> @air.fast_fmax.v3f32(<3 x float>, <3 x float>) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.fast_fmax.f32(float, float) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.fast_fmin.f32(float, float) local_unnamed_addr #1

; Function Attrs: nounwind
declare void @air.discard_fragment() local_unnamed_addr #3

; Function Attrs: convergent nounwind
define internal fastcc <4 x float> @_Z15_ugetColorAtPosRU11MTLconstantK18ANGLE_UserUniformsR17ANGLE_TextureEnvsDv3_f(ptr addrspace(2) readonly align 16 captures(none) dereferenceable(588) %ANGLE_userUniforms, ptr nonnull readonly captures(none) dereferenceable(64) %ANGLE_textureEnvs, <3 x float> %_uposVC) unnamed_addr #0 {
entry:
  %ANGLE_p.i = alloca i8, align 1
  %_uoriginVC.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 0
  %0 = load <3 x float>, ptr addrspace(2) %_uoriginVC.i, align 16, !tbaa !73
  %sub.i = fsub fast <3 x float> %_uposVC, %0
  %arrayidx.i14.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 6, i32 0, i64 0
  %1 = load <3 x float>, ptr addrspace(2) %arrayidx.i14.i, align 16, !tbaa !73
  %splat.splat.i.i = shufflevector <3 x float> %sub.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul.i.i = fmul fast <3 x float> %splat.splat.i.i, %1
  %arrayidx.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 6, i32 0, i64 1
  %2 = load <3 x float>, ptr addrspace(2) %arrayidx.i.i, align 16, !tbaa !73
  %splat.splat.i10.i = shufflevector <3 x float> %sub.i, <3 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %mul.i11.i = fmul fast <3 x float> %2, %splat.splat.i10.i
  %add.i.i = fadd fast <3 x float> %mul.i.i, %mul.i11.i
  %arrayidx.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 6, i32 0, i64 2
  %3 = load <3 x float>, ptr addrspace(2) %arrayidx.i.i.i, align 16, !tbaa !73
  %splat.splat.i17.i = shufflevector <3 x float> %sub.i, <3 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %mul.i18.i = fmul fast <3 x float> %3, %splat.splat.i17.i
  %add.i19.i = fadd fast <3 x float> %add.i.i, %mul.i18.i
  %texture.i.i.i = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 0, i32 0, i64 0, i32 0
  %4 = load ptr, ptr %texture.i.i.i, align 8, !tbaa !27
  %sampler.i.i.i = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 0, i32 0, i64 0, i32 1
  %5 = load ptr, ptr %sampler.i.i.i, align 8, !tbaa !32
  %agg.tmp.sroa.0.0..sroa_idx.i.i.i = getelementptr inbounds %"struct.metal::sampler", ptr %5, i64 0, i32 0
  %agg.tmp.sroa.0.0.copyload.i.i.i = load ptr addrspace(2), ptr %agg.tmp.sroa.0.0..sroa_idx.i.i.i, align 8, !tbaa.struct !82
  %t.i.i.i = getelementptr inbounds %"struct.metal::texture3d", ptr %4, i64 0, i32 0
  %6 = load ptr addrspace(1), ptr %t.i.i.i, align 8, !tbaa !85
  %7 = tail call { <4 x float>, i8 } @air.sample_texture_3d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i.i, <3 x float> %add.i19.i, i1 true, <3 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  call void @llvm.lifetime.start.p0(i64 1, ptr nonnull %ANGLE_p.i)
  %_uinverseDimensions.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 4
  %8 = load <3 x float>, ptr addrspace(2) %_uinverseDimensions.i, align 16, !tbaa !73
  br label %while.body.i

while.body.i:                                     ; preds = %while.body.i, %entry
  %9 = phi <3 x float> [ zeroinitializer, %entry ], [ %vecins26.i, %while.body.i ]
  %10 = phi <3 x float> [ zeroinitializer, %entry ], [ %vecins12.i, %while.body.i ]
  %_uaxis.0140.i = phi i32 [ 0, %entry ], [ %inc.i, %while.body.i ]
  %ANGLE_p.i.0.ANGLE_p.i.0.ANGLE_p.i.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0.ANGLE_p.0..i = load volatile i8, ptr %ANGLE_p.i, align 1, !tbaa !76
  %vecext.i = extractelement <3 x float> %add.i19.i, i32 %_uaxis.0140.i
  %vecext5.i = extractelement <3 x float> %8, i32 %_uaxis.0140.i
  %add.i = fadd fast float %vecext.i, %vecext5.i
  %vecins.i = insertelement <3 x float> %add.i19.i, float %add.i, i32 %_uaxis.0140.i
  %11 = tail call { <4 x float>, i8 } @air.sample_texture_3d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i.i, <3 x float> %vecins.i, i1 true, <3 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %12 = extractvalue { <4 x float>, i8 } %11, 0
  %vecext9.i = extractelement <4 x float> %12, i64 0
  %vecins12.i = insertelement <3 x float> %10, float %vecext9.i, i32 %_uaxis.0140.i
  %sub.i6 = fsub fast float %vecext.i, %vecext5.i
  %vecins20.i = insertelement <3 x float> %add.i19.i, float %sub.i6, i32 %_uaxis.0140.i
  %13 = tail call { <4 x float>, i8 } @air.sample_texture_3d.v4f32(ptr addrspace(1) readonly captures(none) %6, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i.i, <3 x float> %vecins20.i, i1 true, <3 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %14 = extractvalue { <4 x float>, i8 } %13, 0
  %vecext23.i = extractelement <4 x float> %14, i64 0
  %vecins26.i = insertelement <3 x float> %9, float %vecext23.i, i32 %_uaxis.0140.i
  %inc.i = add nuw nsw i32 %_uaxis.0140.i, 1
  %exitcond.not.i = icmp eq i32 %inc.i, 3
  br i1 %exitcond.not.i, label %while.end.i, label %while.body.i, !llvm.loop !88

while.end.i:                                      ; preds = %while.body.i
  call void @llvm.lifetime.end.p0(i64 1, ptr nonnull %ANGLE_p.i)
  %sub31.i = fsub fast <3 x float> %vecins12.i, %vecins26.i
  %_uinverseSpacing.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 2
  %15 = load <3 x float>, ptr addrspace(2) %_uinverseSpacing.i, align 16, !tbaa !73
  %mul.i = fmul fast <3 x float> %15, %sub31.i
  %16 = tail call fast float @air.dot.v3f32(<3 x float> %mul.i, <3 x float> %mul.i) #1
  %17 = tail call fast float @air.fast_sqrt.f32(float %16) #1
  %cmp34.i = fcmp fast oeq float %17, 0.000000e+00
  br i1 %cmp34.i, label %_Z25_ucomputeNormalForDensityRU11MTLconstantK18ANGLE_UserUniformsR17ANGLE_TextureEnvsDv3_fRN5metal5arrayIS4_Lm2EEEi.exit, label %if.end.i

if.end.i:                                         ; preds = %while.end.i
  %arrayidx.i10.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 5, i32 0, i64 0
  %18 = load <3 x float>, ptr addrspace(2) %arrayidx.i10.i.i, align 16, !tbaa !73
  %splat.splat.i.i.i = shufflevector <3 x float> %mul.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul.i.i.i7 = fmul fast <3 x float> %18, %splat.splat.i.i.i
  %arrayidx.i.i.i8 = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 5, i32 0, i64 1
  %19 = load <3 x float>, ptr addrspace(2) %arrayidx.i.i.i8, align 16, !tbaa !73
  %splat.splat.i6.i.i = shufflevector <3 x float> %mul.i, <3 x float> undef, <3 x i32> <i32 1, i32 1, i32 1>
  %mul.i7.i.i = fmul fast <3 x float> %19, %splat.splat.i6.i.i
  %add.i.i.i9 = fadd fast <3 x float> %mul.i7.i.i, %mul.i.i.i7
  %arrayidx.i.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 5, i32 0, i64 2
  %20 = load <3 x float>, ptr addrspace(2) %arrayidx.i.i.i.i, align 16, !tbaa !73
  %splat.splat.i13.i.i = shufflevector <3 x float> %mul.i, <3 x float> undef, <3 x i32> <i32 2, i32 2, i32 2>
  %mul.i14.i.i = fmul fast <3 x float> %20, %splat.splat.i13.i.i
  %add.i15.i.i = fadd fast <3 x float> %add.i.i.i9, %mul.i14.i.i
  %21 = tail call fast float @air.dot.v3f32(<3 x float> %add.i15.i.i, <3 x float> %add.i15.i.i) #1
  %22 = tail call fast float @air.fast_rsqrt.f32(float %21) #1
  %splat.splatinsert.i.i = insertelement <3 x float> undef, float %22, i64 0
  %splat.splat.i.i10 = shufflevector <3 x float> %splat.splatinsert.i.i, <3 x float> undef, <3 x i32> zeroinitializer
  %mul.i.i12 = fmul fast <3 x float> %splat.splat.i.i10, %add.i15.i.i
  %23 = shufflevector <3 x float> %mul.i.i12, <3 x float> undef, <4 x i32> <i32 0, i32 1, i32 2, i32 poison>
  %24 = insertelement <4 x float> %23, float %17, i64 3
  br label %_Z25_ucomputeNormalForDensityRU11MTLconstantK18ANGLE_UserUniformsR17ANGLE_TextureEnvsDv3_fRN5metal5arrayIS4_Lm2EEEi.exit

_Z25_ucomputeNormalForDensityRU11MTLconstantK18ANGLE_UserUniformsR17ANGLE_TextureEnvsDv3_fRN5metal5arrayIS4_Lm2EEEi.exit: ; preds = %if.end.i, %while.end.i
  %retval.0.i = phi <4 x float> [ %24, %if.end.i ], [ zeroinitializer, %while.end.i ]
  %25 = extractvalue { <4 x float>, i8 } %7, 0
  %26 = extractelement <4 x float> %retval.0.i, i64 3
  %_ugradientOpacityScale.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 25
  %27 = load <4 x float>, ptr addrspace(2) %_ugradientOpacityScale.i.i.i, align 16, !tbaa !73
  %_ugradientOpacityShift.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 26
  %28 = load <4 x float>, ptr addrspace(2) %_ugradientOpacityShift.i.i.i, align 16, !tbaa !73
  %_ugradientOpacityMin.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 27
  %29 = load <4 x float>, ptr addrspace(2) %_ugradientOpacityMin.i.i.i, align 16, !tbaa !73
  %_ugradientOpacityMax.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 28
  %30 = load <4 x float>, ptr addrspace(2) %_ugradientOpacityMax.i.i.i, align 16, !tbaa !73
  %vecext6.i.i.i = extractelement <4 x float> %29, i64 0
  %vecext3.i.i.i = extractelement <4 x float> %28, i64 0
  %vecext.i.i.i = extractelement <4 x float> %27, i64 0
  %vecext9.i.i.i = extractelement <4 x float> %30, i64 0
  %mul.i.i.i = fmul fast float %vecext.i.i.i, %26
  %add.i.i.i = fadd fast float %mul.i.i.i, %vecext3.i.i.i
  %31 = tail call fast float @air.fast_clamp.f32(float %add.i.i.i, float %vecext6.i.i.i, float %vecext9.i.i.i) #1
  %32 = extractelement <4 x float> %25, i64 0
  %_ucolorTextureScale.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 11
  %33 = load <4 x float>, ptr addrspace(2) %_ucolorTextureScale.i.i.i, align 16, !tbaa !73
  %_ucolorTextureShift.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 12
  %34 = load <4 x float>, ptr addrspace(2) %_ucolorTextureShift.i.i.i, align 16, !tbaa !73
  %vecext.i24.i.i = extractelement <4 x float> %33, i64 0
  %mul.i25.i.i = fmul fast float %vecext.i24.i.i, %32
  %vecext3.i26.i.i = extractelement <4 x float> %34, i64 0
  %add.i27.i.i = fadd fast float %mul.i25.i.i, %vecext3.i26.i.i
  %vecinit1.i.i.i.i = insertelement <2 x float> <float undef, float 5.000000e-01>, float %add.i27.i.i, i64 0
  %texture.i.i.i.i = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 1, i32 0
  %35 = load ptr, ptr %texture.i.i.i.i, align 8, !tbaa !89
  %sampler.i.i.i.i = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 1, i32 1
  %36 = load ptr, ptr %sampler.i.i.i.i, align 8, !tbaa !90
  %agg.tmp.sroa.0.0..sroa_idx.i.i.i.i = getelementptr inbounds %"struct.metal::sampler", ptr %36, i64 0, i32 0
  %agg.tmp.sroa.0.0.copyload.i.i.i.i = load ptr addrspace(2), ptr %agg.tmp.sroa.0.0..sroa_idx.i.i.i.i, align 8, !tbaa.struct !82
  %t.i.i.i.i = getelementptr inbounds %"struct.metal::texture2d", ptr %35, i64 0, i32 0
  %37 = load ptr addrspace(1), ptr %t.i.i.i.i, align 8, !tbaa !91
  %38 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %37, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i.i.i, <2 x float> %vecinit1.i.i.i.i, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %39 = extractvalue { <4 x float>, i8 } %38, 0
  %_uopacityTextureScale.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 13
  %40 = load <4 x float>, ptr addrspace(2) %_uopacityTextureScale.i.i.i, align 16, !tbaa !73
  %_uopacityTextureShift.i.i.i = getelementptr inbounds %struct.ANGLE_UserUniforms, ptr addrspace(2) %ANGLE_userUniforms, i64 0, i32 0, i32 14
  %41 = load <4 x float>, ptr addrspace(2) %_uopacityTextureShift.i.i.i, align 16, !tbaa !73
  %vecext.i28.i.i = extractelement <4 x float> %40, i64 0
  %mul.i29.i.i = fmul fast float %vecext.i28.i.i, %32
  %vecext3.i30.i.i = extractelement <4 x float> %41, i64 0
  %add.i31.i.i = fadd fast float %mul.i29.i.i, %vecext3.i30.i.i
  %vecinit1.i.i33.i.i = insertelement <2 x float> <float undef, float 5.000000e-01>, float %add.i31.i.i, i64 0
  %texture.i.i34.i.i = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 2, i32 0
  %42 = load ptr, ptr %texture.i.i34.i.i, align 8, !tbaa !89
  %sampler.i.i35.i.i = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %ANGLE_textureEnvs, i64 0, i32 2, i32 1
  %43 = load ptr, ptr %sampler.i.i35.i.i, align 8, !tbaa !90
  %agg.tmp.sroa.0.0..sroa_idx.i.i36.i.i = getelementptr inbounds %"struct.metal::sampler", ptr %43, i64 0, i32 0
  %agg.tmp.sroa.0.0.copyload.i.i37.i.i = load ptr addrspace(2), ptr %agg.tmp.sroa.0.0..sroa_idx.i.i36.i.i, align 8, !tbaa.struct !82
  %t.i.i38.i.i = getelementptr inbounds %"struct.metal::texture2d", ptr %42, i64 0, i32 0
  %44 = load ptr addrspace(1), ptr %t.i.i38.i.i, align 8, !tbaa !91
  %45 = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %44, ptr addrspace(2) readonly captures(none) %agg.tmp.sroa.0.0.copyload.i.i37.i.i, <2 x float> %vecinit1.i.i33.i.i, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0) #2
  %46 = extractvalue { <4 x float>, i8 } %45, 0
  %47 = extractelement <4 x float> %46, i64 0
  %mul.i.i11 = fmul fast float %47, %31
  %cmp.i.i = fcmp fast olt float %mul.i.i11, 0x3F50624DE0000000
  %vecinit3.i.i.i = insertelement <4 x float> %39, float %mul.i.i11, i64 3
  %retval.0.i.i = select i1 %cmp.i.i, <4 x float> zeroinitializer, <4 x float> %vecinit3.i.i.i
  ret <4 x float> %retval.0.i.i
}

; Function Attrs: nounwind memory(none)
declare float @air.fast_powr.f32(float, float) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare i32 @air.convert.s.i32.f.f32(float) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.fast_saturate.f32(float) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare float @air.fast_clamp.f32(float, float, float) local_unnamed_addr #1

; Function Attrs: nounwind memory(none)
declare i32 @air.get_num_samples.i32(i32) local_unnamed_addr #1

; Function Attrs: convergent nounwind memory(argmem: read)
declare { <4 x float>, i8 } @air.sample_texture_3d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <3 x float>, i1, <3 x i32>, i1, float, float, i32) local_unnamed_addr #2

; Function Attrs: nounwind memory(none)
declare float @air.fast_sqrt.f32(float) local_unnamed_addr #1

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.start.p0(i64 immarg, ptr captures(none)) #4

; Function Attrs: nocallback nofree nosync nounwind willreturn memory(argmem: readwrite)
declare void @llvm.lifetime.end.p0(i64 immarg, ptr captures(none)) #4

attributes #0 = { convergent nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { nounwind memory(none) }
attributes #2 = { convergent nounwind memory(argmem: read) }
attributes #3 = { nounwind }
attributes #4 = { nocallback nofree nosync nounwind willreturn memory(argmem: readwrite) }
attributes #5 = { convergent nobuiltin nounwind "no-builtins" }

!air.version = !{!0}
!llvm.ident = !{!1}
!air.language_version = !{!2}
!air.compile_options = !{!3, !4, !5}
!air.fragment = !{!6}
!llvm.module.flags = !{!26}

!0 = !{i32 2, i32 2, i32 0}
!1 = !{!"Apple metal version 32023.622 (metalfe-32023.622)"}
!2 = !{!"Metal", i32 2, i32 2, i32 0}
!3 = !{!"air.compile.denorms_disable"}
!4 = !{!"air.compile.fast_math_enable"}
!5 = !{!"air.compile.framebuffer_fetch_enable"}
!6 = !{ptr @main0, !7, !10}
!7 = !{!8, !9}
!8 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4", !"air.arg_name", !"_ufragOutput0"}
!9 = !{!"air.sample_mask", !"air.arg_type_name", !"uint", !"air.arg_name", !"ANGLE_metal_SampleMask"}
!10 = !{!11, !12, !15, !17, !18, !19, !20, !21, !22, !23, !24, !25}
!11 = !{i32 0, !"air.fragment_input", !"generated(18_uvertexVCVSOutputDv3_f)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float3", !"air.arg_name", !"_uvertexVCVSOutput"}
!12 = !{i32 1, !"air.buffer", !"air.buffer_size", i32 592, !"air.location_index", i32 19, i32 1, !"air.read", !"air.struct_type_info", !13, !"air.arg_type_size", i32 592, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"ANGLE_UserUniforms", !"air.arg_name", !"ANGLE_userUniforms"}
!13 = !{!"air.struct_type_info", !14, i32 0, i32 576, i32 0, !"_uVolume", !"_uvolume", i32 576, i32 4, i32 0, !"float", !"_ucamThick", i32 580, i32 4, i32 0, !"int", !"_ucameraParallel", i32 584, i32 4, i32 0, !"float", !"_usampleDistance"}
!14 = !{i32 0, i32 16, i32 0, !"float3", !"_uoriginVC", i32 16, i32 16, i32 0, !"float3", !"_uspacing", i32 32, i32 16, i32 0, !"float3", !"_uinverseSpacing", i32 48, i32 16, i32 0, !"int3", !"_udimensions", i32 64, i32 16, i32 0, !"float3", !"_uinverseDimensions", i32 80, i32 48, i32 0, !"float3x3", !"_uvecISToVCMatrix", i32 128, i32 48, i32 0, !"float3x3", !"_uvecVCToISMatrix", i32 176, i32 64, i32 0, !"float4x4", !"_uPCWCMatrix", i32 240, i32 64, i32 0, !"float4x4", !"_uworldToIndex", i32 304, i32 4, i32 0, !"float", !"_udiagonalLength", i32 320, i32 16, i32 0, !"float4", !"_ucolorTextureScale", i32 336, i32 16, i32 0, !"float4", !"_ucolorTextureShift", i32 352, i32 16, i32 0, !"float4", !"_uopacityTextureScale", i32 368, i32 16, i32 0, !"float4", !"_uopacityTextureShift", i32 384, i32 16, i32 0, !"float4", !"_utransferFunctionsSampleHeight", i32 400, i32 16, i32 0, !"float4", !"_uindependentComponentMix", i32 416, i32 16, i32 0, !"float4", !"_uipScalarRangeMin", i32 432, i32 16, i32 0, !"float4", !"_uipScalarRangeMax", i32 448, i32 4, i32 0, !"float", !"_uambient", i32 452, i32 4, i32 0, !"float", !"_udiffuse", i32 456, i32 4, i32 0, !"float", !"_uspecular", i32 460, i32 4, i32 0, !"float", !"_uspecularPower", i32 464, i32 4, i32 0, !"int", !"_ucomputeNormalFromOpacity", i32 480, i32 16, i32 0, !"float4", !"_ugradientOpacityScale", i32 496, i32 16, i32 0, !"float4", !"_ugradientOpacityShift", i32 512, i32 16, i32 0, !"float4", !"_ugradientOpacityMin", i32 528, i32 16, i32 0, !"float4", !"_ugradientOpacityMax", i32 544, i32 4, i32 0, !"float", !"_uvolumetricScatteringBlending", i32 548, i32 4, i32 0, !"float", !"_uglobalIlluminationReach", i32 552, i32 4, i32 0, !"float", !"_uanisotropy", i32 556, i32 4, i32 0, !"float", !"_uanisotropySquared", i32 560, i32 4, i32 0, !"int", !"_ukernelSize", i32 564, i32 4, i32 0, !"int", !"_ukernelRadius", i32 568, i32 4, i32 0, !"float", !"_uoutlineOpacity"}
!15 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 64, !"air.location_index", i32 17, i32 1, !"air.read", !"air.struct_type_info", !16, !"air.arg_type_size", i32 64, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"ANGLEUniformBlock", !"air.arg_name", !"ANGLE_angleUniforms"}
!16 = !{i32 0, i32 8, i32 0, !"uint2", !"ANGLE_acbBufferOffsets", i32 8, i32 8, i32 0, !"float2", !"ANGLE_depthRange", i32 16, i32 4, i32 0, !"uint", !"ANGLE_renderArea", i32 20, i32 4, i32 0, !"uint", !"ANGLE_flipXY", i32 24, i32 4, i32 0, !"uint", !"ANGLE_dither", i32 28, i32 4, i32 0, !"uint", !"ANGLE_misc", i32 32, i32 16, i32 0, !"int4", !"ANGLE_xfbBufferOffsets", i32 48, i32 4, i32 0, !"int", !"ANGLE_xfbVerticesPerInstance", i32 52, i32 4, i32 0, !"uint", !"ANGLE_coverageMask", i32 56, i32 8, i32 0, !"uint2", !"ANGLE_unused"}
!17 = !{i32 3, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"array<texture3d<float, sample>, 1>", !"air.arg_name", !"ANGLE__3_volumeTexture_texture"}
!18 = !{i32 4, !"air.sampler", !"air.location_index", i32 0, i32 1, !"air.arg_type_name", !"array<sampler, 1>", !"air.arg_name", !"ANGLE__4_volumeTexture_sampler"}
!19 = !{i32 5, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"ANGLE__5_colorTexture_texture"}
!20 = !{i32 6, !"air.sampler", !"air.location_index", i32 1, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"ANGLE__6_colorTexture_sampler"}
!21 = !{i32 7, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"ANGLE__7_opacityTexture_texture"}
!22 = !{i32 8, !"air.sampler", !"air.location_index", i32 2, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"ANGLE__8_opacityTexture_sampler"}
!23 = !{i32 9, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"ANGLE__9_jtexture_texture"}
!24 = !{i32 10, !"air.sampler", !"air.location_index", i32 3, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"ANGLE__10_jtexture_sampler"}
!25 = !{i32 11, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"gl_FragCoord"}
!26 = !{i32 1, !"wchar_size", i32 4}
!27 = !{!28, !29, i64 0}
!28 = !{!"_ZTS16ANGLE_TextureEnvIN5metal9texture3dIfLNS0_6accessE0ELNS0_16memory_coherenceE0EvEEE", !29, i64 0, !29, i64 8}
!29 = !{!"any pointer", !30, i64 0}
!30 = !{!"omnipotent char", !31, i64 0}
!31 = !{!"Simple C++ TBAA"}
!32 = !{!28, !29, i64 8}
!33 = !{!34, !29, i64 16}
!34 = !{!"_ZTS17ANGLE_TextureEnvs", !35, i64 0, !36, i64 16, !36, i64 32, !36, i64 48}
!35 = !{!"_ZTSN5metal5arrayI16ANGLE_TextureEnvINS_9texture3dIfLNS_6accessE0ELNS_16memory_coherenceE0EvEEELm1EEE", !30, i64 0}
!36 = !{!"_ZTS16ANGLE_TextureEnvIN5metal9texture2dIfLNS0_6accessE0ELNS0_16memory_coherenceE0EvEEE", !29, i64 0, !29, i64 8}
!37 = !{!34, !29, i64 24}
!38 = !{!34, !29, i64 32}
!39 = !{!34, !29, i64 40}
!40 = !{!34, !29, i64 48}
!41 = !{!34, !29, i64 56}
!42 = !{!43, !44, i64 16}
!43 = !{!"_ZTS17ANGLEUniformBlock", !30, i64 0, !30, i64 8, !44, i64 16, !44, i64 20, !44, i64 24, !44, i64 28, !30, i64 32, !44, i64 48, !44, i64 52, !30, i64 56}
!44 = !{!"int", !30, i64 0}
!45 = !{!46, !48, !50}
!46 = distinct !{!46, !47, !"air-alias-scope-arg(2)"}
!47 = distinct !{!47, !"air-alias-scopes(main0)"}
!48 = distinct !{!48, !49, !"air-alias-scope-arg(2)"}
!49 = distinct !{!49, !"air-alias-scopes-loader(main0)"}
!50 = distinct !{!50, !51, !"air-alias-scope-arg(2)"}
!51 = distinct !{!51, !"air-alias-scopes-device-lowering(main0)"}
!52 = !{!53, !54, !55, !56, !57, !58, !59, !60, !61}
!53 = distinct !{!53, !47, !"air-alias-scope-arg(1)"}
!54 = distinct !{!54, !47, !"air-alias-scope-textures"}
!55 = distinct !{!55, !47, !"air-alias-scope-samplers"}
!56 = distinct !{!56, !49, !"air-alias-scope-arg(1)"}
!57 = distinct !{!57, !49, !"air-alias-scope-textures"}
!58 = distinct !{!58, !49, !"air-alias-scope-samplers"}
!59 = distinct !{!59, !51, !"air-alias-scope-arg(1)"}
!60 = distinct !{!60, !51, !"air-alias-scope-textures"}
!61 = distinct !{!61, !51, !"air-alias-scope-samplers"}
!62 = !{!43, !44, i64 20}
!63 = !{!54, !55, !57, !58, !60, !61}
!64 = !{!53, !46, !56, !48, !59, !50}
!65 = !{!66, !44, i64 580}
!66 = !{!"_ZTS18ANGLE_UserUniforms", !67, i64 0, !70, i64 576, !44, i64 580, !70, i64 584}
!67 = !{!"_ZTS8_uVolume", !30, i64 0, !30, i64 16, !30, i64 32, !30, i64 48, !30, i64 64, !68, i64 80, !68, i64 128, !69, i64 176, !69, i64 240, !70, i64 304, !30, i64 320, !30, i64 336, !30, i64 352, !30, i64 368, !30, i64 384, !30, i64 400, !30, i64 416, !30, i64 432, !70, i64 448, !70, i64 452, !70, i64 456, !70, i64 460, !44, i64 464, !30, i64 480, !30, i64 496, !30, i64 512, !30, i64 528, !70, i64 544, !70, i64 548, !70, i64 552, !70, i64 556, !44, i64 560, !44, i64 564, !70, i64 568}
!68 = !{!"_ZTSN5metal6matrixIfLi3ELi3EvEE", !30, i64 0}
!69 = !{!"_ZTSN5metal6matrixIfLi4ELi4EvEE", !30, i64 0}
!70 = !{!"float", !30, i64 0}
!71 = !{!53, !56, !59}
!72 = !{!46, !54, !55, !48, !57, !58, !50, !60, !61}
!73 = !{!30, !30, i64 0}
!74 = !{!66, !70, i64 576}
!75 = !{!66, !70, i64 584}
!76 = !{!77, !77, i64 0}
!77 = !{!"bool", !30, i64 0}
!78 = distinct !{!78, !79}
!79 = !{!"llvm.loop.mustprogress"}
!80 = !{!43, !44, i64 52}
!81 = !{!43, !44, i64 28}
!82 = !{i64 0, i64 8, !83}
!83 = !{!84, !84, i64 0}
!84 = !{!"__metal_sampler_t", !30, i64 0}
!85 = !{!86, !87, i64 0}
!86 = !{!"_ZTSN5metal9texture3dIfLNS_6accessE0ELNS_16memory_coherenceE0EvEE", !87, i64 0}
!87 = !{!"__metal_texture_3d_t", !30, i64 0}
!88 = distinct !{!88, !79}
!89 = !{!36, !29, i64 0}
!90 = !{!36, !29, i64 8}
!91 = !{!92, !93, i64 0}
!92 = !{!"_ZTSN5metal9texture2dIfLNS_6accessE0ELNS_16memory_coherenceE0EvEE", !93, i64 0}
!93 = !{!"__metal_texture_2d_t", !30, i64 0}
