; A fragment shader picks one of four bound textures: a select tree on one path, a single texture on the other, merged
; in a phi, then one sample. This is the shape of the iOS Simulator's wallpaper fragment shader (one of four gobo
; textures by light type); written fresh for the test.
; ModuleID = 'nvmtl-air'
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-macosx15.8.0"

@__air_sampler_state = internal addrspace(2) constant [2 x i64] [i64 34901797601050697, i64 0], align 8

define <4 x half> @pick(<2 x float> %uv, ptr addrspace(2) readonly %kind, ptr addrspace(1) readonly %t0, ptr addrspace(1) readonly %t1, ptr addrspace(1) readonly %t2, ptr addrspace(1) readonly %t3) local_unnamed_addr #0 {
entry:
  %k = load i16, ptr addrspace(2) %kind, align 2
  %is1 = icmp eq i16 %k, 1
  br i1 %is1, label %merge, label %other
other:
  %is3 = icmp eq i16 %k, 3
  %is4 = icmp eq i16 %k, 4
  %a = select i1 %is4, ptr addrspace(1) %t3, ptr addrspace(1) %t0
  %b = select i1 %is3, ptr addrspace(1) %t2, ptr addrspace(1) %a
  br label %merge
merge:
  %t = phi ptr addrspace(1) [ %t1, %entry ], [ %b, %other ]
  %r = tail call { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none) %t, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <2 x float> %uv, i1 true, <2 x i32> zeroinitializer, i1 false, float 0.000000e+00, float 0.000000e+00, i32 0)
  %c = extractvalue { <4 x half>, i8 } %r, 0
  ret <4 x half> %c
}

declare { <4 x half>, i8 } @air.sample_texture_2d.v4f16(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <2 x float>, i1, <2 x i32>, i1, float, float, i32) local_unnamed_addr #1

attributes #0 = { "frame-pointer"="all" }
attributes #1 = { nounwind willreturn memory(read) }

!air.version = !{!0}
!air.language_version = !{!2}
!air.fragment = !{!6}

!0 = !{i32 2, i32 2, i32 0}
!2 = !{!"Metal", i32 2, i32 2, i32 0}
!6 = !{ptr @pick, !7, !10}
!7 = !{!8}
!8 = !{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"half4"}
!10 = !{!11, !12, !13, !14, !15, !16}
!11 = !{i32 0, !"air.fragment_input", !"generated(2uv)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}
!12 = !{i32 1, !"air.buffer", !"air.buffer_size", i32 2, !"air.location_index", i32 0, i32 1, !"air.read", !"air.arg_type_size", i32 2, !"air.arg_type_align_size", i32 2, !"air.arg_type_name", !"short", !"air.arg_name", !"kind"}
!13 = !{i32 2, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<half, sample>", !"air.arg_name", !"t0"}
!14 = !{i32 3, !"air.texture", !"air.location_index", i32 1, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<half, sample>", !"air.arg_name", !"t1"}
!15 = !{i32 4, !"air.texture", !"air.location_index", i32 2, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<half, sample>", !"air.arg_name", !"t2"}
!16 = !{i32 5, !"air.texture", !"air.location_index", i32 3, i32 1, !"air.sample", !"air.arg_type_name", !"texture2d<half, sample>", !"air.arg_name", !"t3"}
