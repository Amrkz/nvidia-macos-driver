; A sampler pointer read out of a device buffer: no pass can recover its state, so the module is refused ("sampler
; operand is a pointer whose exact sampler state was not recovered") unless the plugin's last resort
; (with_unresolved_resource_fallback) lets it read the default sampler instead of failing the library.
; ModuleID = 'nvmtl-air'
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-macosx15.8.0"

define <4 x float> @main0(<3 x float> %uvw, ptr byval([1 x ptr addrspace(1)]) %tex, ptr byval([1 x ptr addrspace(2)]) %smp, ptr addrspace(1) %sbuf) local_unnamed_addr #0 {
entry:
  %s = load ptr addrspace(2), ptr addrspace(1) %sbuf, align 8
  %ti = getelementptr inbounds [1 x ptr addrspace(1)], ptr %tex, i64 0, i64 0
  %t = load ptr addrspace(1), ptr %ti, align 8
  %r = tail call { <4 x float>, i8 } @air.sample_texture_3d.v4f32(ptr addrspace(1) readonly captures(none) %t, ptr addrspace(2) readonly captures(none) %s, <3 x float> %uvw, i1 true, <3 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0)
  %c = extractvalue { <4 x float>, i8 } %r, 0
  ret <4 x float> %c
}

declare { <4 x float>, i8 } @air.sample_texture_3d.v4f32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <3 x float>, i1, <3 x i32>, i1, float, float, i32) local_unnamed_addr #1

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
!10 = !{!11, !17, !18, !19}
!11 = !{i32 0, !"air.fragment_input", !"generated(3uvw)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float3", !"air.arg_name", !"uvw"}
!17 = !{i32 1, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"array<texture3d<float, sample>, 1>", !"air.arg_name", !"tex"}
!18 = !{i32 2, !"air.sampler", !"air.location_index", i32 0, i32 1, !"air.arg_type_name", !"array<sampler, 1>", !"air.arg_name", !"smp"}
!19 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 8, !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 1, !"air.arg_type_size", i32 8, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"ulong", !"air.arg_name", !"sbuf"}
