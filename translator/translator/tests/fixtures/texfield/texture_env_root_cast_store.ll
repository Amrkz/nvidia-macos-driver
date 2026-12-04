; ANGLE's texture environment: the entry stores the first environment's texture through a bare cast of the object
; (`%1 = bitcast ptr %envs to ptr`, its leading member sits at the object's own address) and the helper reads it back
; through `getelementptr %Envs, %envs, 0, 0, 0`. The store must be forwarded to that load, or the texture stays a
; placeholder and the module is refused ("store was not forwarded to the load"). The first texture and its sampler
; are ANGLE's one-element arrays (`array<texture2d<float>, 1>`, `array<sampler, 1>`), passed byval, as in the shader
; that killed Chrome's GPU process (exit 8704) on 2026-12-05.
; ModuleID = 'nvmtl-air'
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-macosx15.8.0"

%"struct.metal::texture2d" = type { ptr addrspace(1) }
%"struct.metal::sampler" = type { ptr addrspace(2) }
%struct.ANGLE_TextureEnv = type { ptr, ptr }
%struct.ANGLE_TextureEnvs = type { %struct.ANGLE_TextureEnv, %struct.ANGLE_TextureEnv }

define <4 x float> @main0(<2 x float> %uv, ptr byval([1 x ptr addrspace(1)]) %ANGLE__1_a_texture, ptr byval([1 x ptr addrspace(2)]) %ANGLE__2_a_sampler, ptr addrspace(1) %ANGLE__3_b_texture.coerce, ptr addrspace(2) %ANGLE__4_b_sampler.coerce) local_unnamed_addr #0 {
entry:
  %b_tex = alloca %"struct.metal::texture2d", align 8
  %b_smp = alloca %"struct.metal::sampler", align 8
  %envs = alloca %struct.ANGLE_TextureEnvs, align 8
  %d2 = getelementptr inbounds %"struct.metal::texture2d", ptr %b_tex, i64 0, i32 0
  store ptr addrspace(1) %ANGLE__3_b_texture.coerce, ptr %d2, align 8
  %d3 = getelementptr inbounds %"struct.metal::sampler", ptr %b_smp, i64 0, i32 0
  store ptr addrspace(2) %ANGLE__4_b_sampler.coerce, ptr %d3, align 8
  %0 = bitcast ptr %envs to ptr
  call void @llvm.lifetime.start.p0(i64 32, ptr nonnull %0)
  %1 = bitcast ptr %envs to ptr
  store ptr %ANGLE__1_a_texture, ptr %1, align 8
  %s0 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %envs, i64 0, i32 0, i32 1
  store ptr %ANGLE__2_a_sampler, ptr %s0, align 8
  %t1 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %envs, i64 0, i32 1, i32 0
  store ptr %b_tex, ptr %t1, align 8
  %s1 = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %envs, i64 0, i32 1, i32 1
  store ptr %b_smp, ptr %s1, align 8
  %c0 = call fastcc <4 x float> @_Z6sampleA(ptr nonnull %envs, <2 x float> %uv)
  %c1 = call fastcc <4 x float> @_Z6sampleB(ptr nonnull %envs, <2 x float> %uv)
  %sum = fadd fast <4 x float> %c0, %c1
  call void @llvm.lifetime.end.p0(i64 32, ptr nonnull %0)
  ret <4 x float> %sum
}

define internal fastcc <4 x float> @_Z6sampleA(ptr nonnull readonly %envs, <2 x float> %uv) unnamed_addr #0 {
entry:
  %tf = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %envs, i64 0, i32 0, i32 0
  %tw = load ptr, ptr %tf, align 8
  %sf = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %envs, i64 0, i32 0, i32 1
  %sw = load ptr, ptr %sf, align 8
  %sp = getelementptr inbounds %"struct.metal::sampler", ptr %sw, i64 0, i32 0
  %s = load ptr addrspace(2), ptr %sp, align 8
  %tp = getelementptr inbounds %"struct.metal::texture2d", ptr %tw, i64 0, i32 0
  %t = load ptr addrspace(1), ptr %tp, align 8
  %r = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %t, ptr addrspace(2) readonly captures(none) %s, <2 x float> %uv, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0)
  %c = extractvalue { <4 x float>, i8 } %r, 0
  ret <4 x float> %c
}

define internal fastcc <4 x float> @_Z6sampleB(ptr nonnull readonly %envs, <2 x float> %uv) unnamed_addr #0 {
entry:
  %tf = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %envs, i64 0, i32 1, i32 0
  %tw = load ptr, ptr %tf, align 8
  %sf = getelementptr inbounds %struct.ANGLE_TextureEnvs, ptr %envs, i64 0, i32 1, i32 1
  %sw = load ptr, ptr %sf, align 8
  %sp = getelementptr inbounds %"struct.metal::sampler", ptr %sw, i64 0, i32 0
  %s = load ptr addrspace(2), ptr %sp, align 8
  %tp = getelementptr inbounds %"struct.metal::texture2d", ptr %tw, i64 0, i32 0
  %t = load ptr addrspace(1), ptr %tp, align 8
  %r = tail call { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none) %t, ptr addrspace(2) readonly captures(none) %s, <2 x float> %uv, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0)
  %c = extractvalue { <4 x float>, i8 } %r, 0
  ret <4 x float> %c
}

declare void @llvm.lifetime.start.p0(i64 immarg, ptr captures(none))
declare void @llvm.lifetime.end.p0(i64 immarg, ptr captures(none))
declare { <4 x float>, i8 } @air.sample_texture_2d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

attributes #0 = { "frame-pointer"="all" }
attributes #1 = { nounwind willreturn memory(read) }

!air.version = !{!0}
!air.language_version = !{!2}
!air.fragment = !{!6}

!0 = !{i32 2, i32 2, i32 0}
!2 = !{!"Metal", i32 2, i32 2, i32 0}
!6 = !{ptr @main0, !7, !10}
!7 = !{!8}
!8 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4", !"air.arg_name", !"out"}
!10 = !{!11, !12, !13, !14, !15}
!11 = !{i32 0, !"air.fragment_input", !"generated(2uv)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!12 = !{i32 1, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"array<texture2d<float, sample>, 1>", !"air.arg_name", !"ANGLE__1_a_texture"}
!13 = !{i32 2, !"air.sampler", !"air.location_index", i32 0, i32 1, !"air.arg_type_name", !"array<sampler, 1>", !"air.arg_name", !"ANGLE__2_a_sampler"}
!14 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<float, sample>", !"air.arg_name", !"ANGLE__3_b_texture"}
!15 = !{i32 4, !"air.sampler", !"air.location_index", i32 1, i32 1, !"air.arg_type_name", !"sampler", !"air.arg_name", !"ANGLE__4_b_sampler"}
