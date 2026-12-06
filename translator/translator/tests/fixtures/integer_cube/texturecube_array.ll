; An integer cube map sampled with a constexpr sampler that is nearest in every filter (written for this test):
;   constexpr sampler ns(mag_filter::nearest, min_filter::nearest, mip_filter::nearest);
;   kernel void k(texturecube_array<uint> t [[texture(0)]], device uint *out [[buffer(0)]], constant float4 *dirs [[buffer(1)]],
;                 constant uint &n [[buffer(2)]], uint2 gid [[thread_position_in_grid]])
; writes t.sample(ns, direction, layer, level(0)).r and the same at level(1).
; ModuleID = 'nvmtl-air'
source_filename = "cubearr"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-macosx15.8.0"

@__air_sampler_state = internal addrspace(2) constant [2 x i64] [i64 34901797601026121, i64 0], align 8

; Function Attrs: convergent mustprogress nofree nounwind willreturn
define void @cubearr(ptr addrspace(1) %t.coerce, ptr addrspace(1) noundef writeonly captures(none) "air-buffer-no-alias" %out, ptr addrspace(2) noundef readonly captures(none) "air-buffer-no-alias" %dirs, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) "air-buffer-no-alias" %n, <2 x i32> noundef %gid) local_unnamed_addr #0 {
entry:
  %0 = extractelement <2 x i32> %gid, i64 0
  %1 = load i32, ptr addrspace(2) %n, align 4, !tbaa !23, !alias.scope !27, !noalias !30
  %cmp.not = icmp ult i32 %0, %1
  br i1 %cmp.not, label %if.end, label %return

if.end:                                           ; preds = %entry
  %idxprom = zext i32 %0 to i64
  %arrayidx = getelementptr inbounds <4 x float>, ptr addrspace(2) %dirs, i64 %idxprom
  %2 = load <4 x float>, ptr addrspace(2) %arrayidx, align 16, !alias.scope !34, !noalias !35
  %3 = shufflevector <4 x float> %2, <4 x float> poison, <3 x i32> <i32 0, i32 1, i32 2>
  %4 = extractelement <4 x float> %2, i64 3
  %5 = tail call i32 @air.convert.u.i32.f.f32(float %4) #3
  %6 = tail call { <4 x i32>, i8 } @air.sample_texture_cube_array.u.v4i32(ptr addrspace(1) readonly captures(none) %t.coerce, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <3 x float> %3, i32 %5, i1 true, float 0.000000e+00, float 0.000000e+00, i32 0) #4
  %7 = extractvalue { <4 x i32>, i8 } %6, 0
  %8 = extractelement <4 x i32> %7, i64 0
  %mul = shl i32 %0, 1
  %idxprom4 = zext i32 %mul to i64
  %arrayidx5 = getelementptr inbounds i32, ptr addrspace(1) %out, i64 %idxprom4
  store i32 %8, ptr addrspace(1) %arrayidx5, align 4, !tbaa !23, !alias.scope !36, !noalias !37
  %9 = tail call { <4 x i32>, i8 } @air.sample_texture_cube_array.u.v4i32(ptr addrspace(1) readonly captures(none) %t.coerce, ptr addrspace(2) readonly captures(none) @__air_sampler_state, <3 x float> %3, i32 %5, i1 true, float 1.000000e+00, float 0.000000e+00, i32 0) #4
  %10 = extractvalue { <4 x i32>, i8 } %9, 0
  %11 = extractelement <4 x i32> %10, i64 0
  %add = or i32 %mul, 1
  %idxprom12 = zext i32 %add to i64
  %arrayidx13 = getelementptr inbounds i32, ptr addrspace(1) %out, i64 %idxprom12
  store i32 %11, ptr addrspace(1) %arrayidx13, align 4, !tbaa !23, !alias.scope !36, !noalias !37
  br label %return

return:                                           ; preds = %if.end, %entry
  ret void
}

; Function Attrs: convergent mustprogress nofree nounwind willreturn memory(argmem: read)
declare { <4 x i32>, i8 } @air.sample_texture_cube_array.u.v4i32(ptr addrspace(1) readonly captures(none), ptr addrspace(2) readonly captures(none), <3 x float>, i32, i1, float, float, i32) local_unnamed_addr #1

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare i32 @air.convert.u.i32.f.f32(float) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nofree nounwind willreturn "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="128" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent mustprogress nofree nounwind willreturn memory(argmem: read) }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #3 = { nounwind willreturn memory(none) }
attributes #4 = { convergent nounwind willreturn memory(argmem: read) }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}
!air.version = !{!9}
!air.language_version = !{!10}
!air.compile_options = !{!11, !12, !13}
!air.kernel = !{!14}
!air.sampler_states = !{!22}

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
!14 = !{ptr @cubearr, !15, !16}
!15 = !{}
!16 = !{!17, !18, !19, !20, !21}
!17 = !{i32 0, !"air.texture", !"air.location_index", i32 0, i32 1, !"air.sample", !"air.arg_type_name", !"texturecube_array<uint, sample>", !"air.arg_name", !"t"}
!18 = !{i32 1, !"air.buffer", !"air.location_index", i32 0, i32 1, !"air.read_write", !"air.address_space", i32 1, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"uint", !"air.arg_name", !"out"}
!19 = !{i32 2, !"air.buffer", !"air.location_index", i32 1, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 16, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"float4", !"air.arg_name", !"dirs"}
!20 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 4, !"air.location_index", i32 2, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"uint", !"air.arg_name", !"n"}
!21 = !{i32 4, !"air.thread_position_in_grid", !"air.arg_type_name", !"uint2", !"air.arg_name", !"gid"}
!22 = !{!"air.sampler_state", ptr addrspace(2) @__air_sampler_state}
!23 = !{!24, !24, i64 0}
!24 = !{!"int", !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C++ TBAA"}
!27 = !{!28}
!28 = distinct !{!28, !29, !"air-alias-scope-arg(3)"}
!29 = distinct !{!29, !"air-alias-scopes(cubearr)"}
!30 = !{!31, !32, !33}
!31 = distinct !{!31, !29, !"air-alias-scope-textures"}
!32 = distinct !{!32, !29, !"air-alias-scope-arg(1)"}
!33 = distinct !{!33, !29, !"air-alias-scope-arg(2)"}
!34 = !{!33}
!35 = !{!31, !32, !28}
!36 = !{!32}
!37 = !{!31, !33, !28}
