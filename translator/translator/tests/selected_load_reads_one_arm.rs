//! A load through `select(c, p, q)` of two buffer pointers must read only the chosen arm. The iOS Simulator's ASTC
//! decoder (MTLSimDriver `astc`) computes its partition-table pointer as `table + zext(i32 (partitions << 10) - 1024 +
//! seed) * blockArea`, which for a one-partition block is 16 KB before the table, zero-extended to +4 GB, and selects
//! the zero table instead. Reading both arms and selecting the value read that pointer too; compute pipelines have no
//! bounds checks, so the GPU faulted on real ASTC data. The load is now a branch: each arm is read in its own block.
use metal2vulkan::passes::Stage;
use metal2vulkan::{disassemble, translate_sanitized_native};
use std::path::PathBuf;

fn tmp(tag: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("m2v_selected_load_one_arm_{tag}_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&d);
    d
}

const KERNEL: &str = r#"target triple = "air64_v28-apple-macosx26.5.0"
define void @k(ptr addrspace(1) noundef readonly %table, ptr addrspace(1) noundef readonly %zero, ptr addrspace(1) noundef %out, i32 %tid) {
entry:
  %parts = and i32 %tid, 3
  %single = icmp ult i32 %parts, 2
  %shift = shl nuw nsw i32 %parts, 10
  %base = add nsw i32 %shift, -1024
  %area = mul i32 %base, 16
  %off = zext i32 %area to i64
  %far = getelementptr inbounds i8, ptr addrspace(1) %table, i64 %off
  %pick = select i1 %single, ptr addrspace(1) %zero, ptr addrspace(1) %far
  %t64 = zext i32 %tid to i64
  %q = getelementptr inbounds i8, ptr addrspace(1) %pick, i64 %t64
  %b = load i8, ptr addrspace(1) %q, align 1
  %o = getelementptr inbounds i8, ptr addrspace(1) %out, i64 %t64
  store i8 %b, ptr addrspace(1) %o, align 1
  ret void
}
!air.kernel = !{!0}
!0 = !{ptr @k, !1, !2}
!1 = !{}
!2 = !{!3, !4, !5, !6}
!3 = !{i32 0, !"air.buffer", !"air.buffer_size", i32 65536, !"air.location_index", i32 0, i32 1, !"air.read", !"air.arg_type_name", !"uchar", !"air.arg_name", !"table"}
!4 = !{i32 1, !"air.buffer", !"air.buffer_size", i32 4096, !"air.location_index", i32 1, i32 1, !"air.read", !"air.arg_type_name", !"uchar", !"air.arg_name", !"zero"}
!5 = !{i32 2, !"air.buffer", !"air.buffer_size", i32 4096, !"air.location_index", i32 2, i32 1, !"air.read_write", !"air.arg_type_name", !"uchar", !"air.arg_name", !"out"}
!6 = !{i32 3, !"air.thread_position_in_grid", !"air.arg_type_name", !"uint", !"air.arg_name", !"tid"}
"#;

/// The ids of every OpLoad, and for each OpSelect whether both of its value operands are such loads.
fn select_of_two_loads(asm: &str) -> bool {
    let loads: Vec<&str> = asm
        .lines()
        .filter_map(|l| l.trim().split_once(" = OpLoad").map(|(id, _)| id.trim()))
        .collect();
    asm.lines().filter(|l| l.contains("= OpSelect")).any(|l| {
        let ops: Vec<&str> = l.split_whitespace().collect();
        ops.len() >= 7 && loads.contains(&ops[ops.len() - 2]) && loads.contains(&ops[ops.len() - 1])
    })
}

#[test]
fn selected_buffer_load_reads_only_the_chosen_arm() {
    let spv = translate_sanitized_native(KERNEL, Stage::Kernel, &tmp("branch")).expect("translate");
    let asm = disassemble(&spv).expect("disassemble");
    assert!(!select_of_two_loads(&asm), "both arms are still loaded and selected:\n{asm}");
    assert!(asm.contains("OpBranchConditional") && asm.contains("OpPhi"), "no branch around the arm loads:\n{asm}");
}
