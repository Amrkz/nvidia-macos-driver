; A threadgroup kernel argument whose member goes to a helper the compiler did not inline (written for this test):
;   struct Arr { T e[32]; }; struct WG { Arr a; };
;   __attribute__((noinline)) static void work(uint3 gid, uint idx, device float4 *out, threadgroup Arr *a, constant uint &step) {
;     if (idx < 32) a->e[idx] = T(S(idx), S(idx) / S(2), S(gid.x), S(1));
;     threadgroup_barrier(mem_flags::mem_threadgroup);
;     T sum = T(0); for (uint i = 0; i < 32; i += step) sum += a->e[i];
;     out[gid.x * 32 + idx] = float4(sum) + float4(a->e[(idx + 1) % 32]); }
;   kernel void k(uint3 gid [[threadgroup_position_in_grid]], uint idx [[thread_index_in_threadgroup]], device float4 *out [[buffer(0)]],
;                 constant uint &step [[buffer(1)]], threadgroup WG *wg [[threadgroup(0)]]) { work(gid, idx, out, &wg->a, step); }
; with T = half4.
; ModuleID = 'nvmtl-air'
source_filename = "k_h"
target datalayout = "e-p:64:64:64-i1:8:8-i8:8:8-i16:16:16-i32:32:32-i64:64:64-f32:32:32-f64:64:64-v16:16:16-v24:32:32-v32:32:32-v48:64:64-v64:64:64-v96:128:128-v128:128:128-v192:256:256-v256:256:256-v512:512:512-v1024:1024:1024-n8:16:32"
target triple = "air64-apple-macosx15.8.0"

%struct.WG_h = type { %struct.Arr_h }
%struct.Arr_h = type { [32 x <4 x half>] }

; Function Attrs: convergent mustprogress nounwind
define void @k_h(<3 x i32> noundef %gid, i32 noundef %idx, ptr addrspace(1) noundef writeonly captures(none) "air-buffer-no-alias" %out, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) "air-buffer-no-alias" %step, ptr addrspace(3) noundef captures(none) "air-buffer-no-alias" %wg) local_unnamed_addr #0 {
entry:
  %a = getelementptr inbounds %struct.WG_h, ptr addrspace(3) %wg, i64 0, i32 0
  tail call fastcc void @_ZL6work_hDv3_jjPU9MTLdeviceDv4_fPU14MTLthreadgroup5Arr_hRU11MTLconstantKj(<3 x i32> noundef %gid, i32 noundef %idx, ptr addrspace(1) noundef %out, ptr addrspace(3) noundef %a, ptr addrspace(2) noundef align 4 dereferenceable(4) %step) #4
  ret void
}

; Function Attrs: convergent mustprogress noinline nounwind
define internal fastcc void @_ZL6work_hDv3_jjPU9MTLdeviceDv4_fPU14MTLthreadgroup5Arr_hRU11MTLconstantKj(<3 x i32> noundef %gid, i32 noundef %idx, ptr addrspace(1) noundef writeonly captures(none) %out, ptr addrspace(3) noundef captures(none) %a, ptr addrspace(2) noundef readonly align 4 captures(none) dereferenceable(4) %step) unnamed_addr #1 {
entry:
  %cmp = icmp ult i32 %idx, 32
  br i1 %cmp, label %if.then, label %if.end

if.then:                                          ; preds = %entry
  %0 = tail call fast half @air.convert.f.f16.u.i32(i32 %idx) #5
  %div = fmul fast half %0, 0xH3800
  %1 = extractelement <3 x i32> %gid, i64 0
  %2 = tail call fast half @air.convert.f.f16.u.i32(i32 %1) #5
  %3 = insertelement <4 x half> <half poison, half poison, half poison, half 0xH3C00>, half %0, i64 0
  %4 = insertelement <4 x half> %3, half %div, i64 1
  %vecinit3 = insertelement <4 x half> %4, half %2, i64 2
  %idxprom = zext i32 %idx to i64
  %arrayidx = getelementptr inbounds %struct.Arr_h, ptr addrspace(3) %a, i64 0, i32 0, i64 %idxprom
  store <4 x half> %vecinit3, ptr addrspace(3) %arrayidx, align 8, !tbaa !24
  br label %if.end

if.end:                                           ; preds = %if.then, %entry
  tail call void @air.wg.barrier(i32 2, i32 1) #6
  %5 = load i32, ptr addrspace(2) %step, align 4, !tbaa !27
  br label %for.body

for.cond.cleanup:                                 ; preds = %for.body
  %6 = tail call fast <4 x float> @air.convert.f.v4f32.f.v4f16(<4 x half> %add) #5
  %add11 = add i32 %idx, 1
  %rem = and i32 %add11, 31
  %idxprom12 = zext i32 %rem to i64
  %arrayidx13 = getelementptr inbounds %struct.Arr_h, ptr addrspace(3) %a, i64 0, i32 0, i64 %idxprom12
  %7 = load <4 x half>, ptr addrspace(3) %arrayidx13, align 8, !tbaa !24
  %8 = tail call fast <4 x float> @air.convert.f.v4f32.f.v4f16(<4 x half> %7) #5
  %add14 = fadd fast <4 x float> %8, %6
  %9 = extractelement <3 x i32> %gid, i64 0
  %mul = shl i32 %9, 5
  %add15 = add i32 %mul, %idx
  %idxprom16 = zext i32 %add15 to i64
  %arrayidx17 = getelementptr inbounds <4 x float>, ptr addrspace(1) %out, i64 %idxprom16
  store <4 x float> %add14, ptr addrspace(1) %arrayidx17, align 16, !tbaa !24
  ret void

for.body:                                         ; preds = %for.body, %if.end
  %i.032 = phi i32 [ 0, %if.end ], [ %add9, %for.body ]
  %sum.031 = phi <4 x half> [ zeroinitializer, %if.end ], [ %add, %for.body ]
  %idxprom7 = zext i32 %i.032 to i64
  %arrayidx8 = getelementptr inbounds %struct.Arr_h, ptr addrspace(3) %a, i64 0, i32 0, i64 %idxprom7
  %10 = load <4 x half>, ptr addrspace(3) %arrayidx8, align 8, !tbaa !24
  %add = fadd fast <4 x half> %10, %sum.031
  %add9 = add i32 %i.032, %5
  %cmp5 = icmp ult i32 %add9, 32
  br i1 %cmp5, label %for.body, label %for.cond.cleanup, !llvm.loop !29
}

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare <4 x float> @air.convert.f.v4f32.f.v4f16(<4 x half>) local_unnamed_addr #2

; Function Attrs: convergent mustprogress nounwind willreturn
declare void @air.wg.barrier(i32, i32) local_unnamed_addr #3

; Function Attrs: mustprogress nofree nosync nounwind willreturn memory(none)
declare half @air.convert.f.f16.u.i32(i32) local_unnamed_addr #2

attributes #0 = { convergent mustprogress nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #1 = { convergent mustprogress noinline nounwind "approx-func-fp-math"="true" "frame-pointer"="all" "min-legal-vector-width"="96" "no-builtins" "no-infs-fp-math"="true" "no-nans-fp-math"="true" "no-signed-zeros-fp-math"="true" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "unsafe-fp-math"="true" }
attributes #2 = { mustprogress nofree nosync nounwind willreturn memory(none) }
attributes #3 = { convergent mustprogress nounwind willreturn }
attributes #4 = { convergent nobuiltin "no-builtins" }
attributes #5 = { nounwind willreturn memory(none) }
attributes #6 = { convergent nounwind willreturn }

!llvm.module.flags = !{!0, !1, !2, !3, !4, !5, !6, !7}
!llvm.ident = !{!8}
!air.version = !{!9}
!air.language_version = !{!10}
!air.compile_options = !{!11, !12, !13}
!air.kernel = !{!14}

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
!14 = !{ptr @k_h, !15, !16}
!15 = !{}
!16 = !{!17, !18, !19, !20, !21}
!17 = !{i32 0, !"air.threadgroup_position_in_grid", !"air.arg_type_name", !"uint3", !"air.arg_name", !"gid"}
!18 = !{i32 1, !"air.thread_index_in_threadgroup", !"air.arg_type_name", !"uint", !"air.arg_name", !"idx"}
!19 = !{i32 2, !"air.buffer", !"air.location_index", i32 0, i32 1, !"air.read_write", !"air.address_space", i32 1, !"air.arg_type_size", i32 16, !"air.arg_type_align_size", i32 16, !"air.arg_type_name", !"float4", !"air.arg_name", !"out"}
!20 = !{i32 3, !"air.buffer", !"air.buffer_size", i32 4, !"air.location_index", i32 1, i32 1, !"air.read", !"air.address_space", i32 2, !"air.arg_type_size", i32 4, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"uint", !"air.arg_name", !"step"}
!21 = !{i32 4, !"air.buffer", !"air.location_index", i32 0, i32 1, !"air.read_write", !"air.address_space", i32 3, !"air.struct_type_info", !22, !"air.arg_type_size", i32 256, !"air.arg_type_align_size", i32 8, !"air.arg_type_name", !"WG_h", !"air.arg_name", !"wg"}
!22 = !{!"air.struct_type_info", !23, i32 0, i32 256, i32 0, !"Arr_h", !"a"}
!23 = !{i32 0, i32 8, i32 32, !"half4", !"e"}
!24 = !{!25, !25, i64 0}
!25 = !{!"omnipotent char", !26, i64 0}
!26 = !{!"Simple C++ TBAA"}
!27 = !{!28, !28, i64 0}
!28 = !{!"int", !25, i64 0}
!29 = distinct !{!29, !30}
!30 = !{!"llvm.loop.mustprogress"}
