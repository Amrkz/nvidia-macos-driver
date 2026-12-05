//! A kernel keeps a 16-byte `union { uint4 }` in a local and hands it to a helper that reads it through `const uchar *`
//! with a byte offset computed at run time. This is how the iOS Simulator's ASTC decoder (MTLSimDriver `astc`) reads a
//! block; translating it failed with "struct member index must be an OpConstant", the Simulator's decode pipeline came
//! back empty and every ASTC upload in the Simulator died with SIGFPE. The local, and the helper parameters it reaches,
//! now get byte storage, as a byte GEP in the same function already gave them.
use metal2vulkan::passes::Stage;
use metal2vulkan::{disassemble, translate_sanitized_native};
use std::path::PathBuf;

fn tmp(tag: &str) -> PathBuf {
    let d = std::env::temp_dir().join(format!("m2v_byte_view_through_helper_{tag}_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&d);
    d
}

fn translates(tag: &str, source: &str) -> String {
    let spv = translate_sanitized_native(source, Stage::Kernel, &tmp(tag)).expect("translate");
    disassemble(&spv).expect("disassemble")
}

#[test]
fn one_helper_reads_two_bytes() {
    let asm = translates("one_helper_reads_two_bytes", r#"target triple = "air64_v28-apple-macosx26.5.0"
%union.Everything = type { <4 x i32> }
define internal fastcc i32 @readbytes(ptr noundef readonly captures(none) %p, i32 %bit) {
entry:
  %s = lshr i32 %bit, 3
  %z = zext i32 %s to i64
  %q = getelementptr inbounds i8, ptr %p, i64 %z
  %b0 = load i8, ptr %q, align 1
  %q1 = getelementptr inbounds i8, ptr %q, i64 1
  %b1 = load i8, ptr %q1, align 1
  %x0 = zext i8 %b0 to i32
  %x1 = zext i8 %b1 to i32
  %x1s = shl i32 %x1, 8
  %r = or i32 %x0, %x1s
  ret i32 %r
}
define void @k(ptr addrspace(1) noundef %out, i32 %tid) {
entry:
  %u = alloca %union.Everything, align 16
  %in = getelementptr inbounds i32, ptr addrspace(1) %out, i64 0
  %v = load <4 x i32>, ptr addrspace(1) %out, align 16
  %f = getelementptr inbounds %union.Everything, ptr %u, i64 0, i32 0
  store <4 x i32> %v, ptr %f, align 16
  %c = bitcast ptr %u to ptr
  %bit = shl i32 %tid, 3
  %r = call fastcc i32 @readbytes(ptr %c, i32 %bit)
  %t64 = zext i32 %tid to i64
  %o = getelementptr inbounds i32, ptr addrspace(1) %out, i64 %t64
  store i32 %r, ptr addrspace(1) %o, align 4
  ret void
}
!air.kernel = !{!0}
!0 = !{ptr @k, !1, !2}
!1 = !{}
!2 = !{!3, !5}
!3 = !{i32 0, !"air.buffer", !"air.buffer_size", i32 4096, !"air.location_index", i32 0, i32 1, !"air.read_write", !"air.arg_type_name", !"uint", !"air.arg_name", !"out"}
!5 = !{i32 1, !"air.thread_position_in_grid", !"air.arg_type_name", !"uint", !"air.arg_name", !"tid"}
"#);
    assert!(asm.contains("OpFunction"), "{asm}");
}

#[test]
fn helper_reads_bytes_and_a_typed_lane() {
    let asm = translates("helper_reads_bytes_and_a_typed_lane", r#"target triple = "air64_v28-apple-macosx26.5.0"
%union.Everything = type { <4 x i32> }
define internal fastcc i32 @mid(ptr noundef readonly captures(none) %p, i32 %bit) {
entry:
  %wp = getelementptr inbounds %union.Everything, ptr %p, i64 0, i32 0, i64 2
  %w = load i32, ptr %wp, align 8
  %c = bitcast ptr %p to ptr
  %s = lshr i32 %bit, 3
  %z = zext i32 %s to i64
  %q = getelementptr inbounds i8, ptr %c, i64 %z
  %b = load i8, ptr %q, align 1
  %x = zext i8 %b to i32
  %r = add i32 %x, %w
  ret i32 %r
}
define void @k(ptr addrspace(1) noundef %out, i32 %tid) {
entry:
  %u = alloca %union.Everything, align 16
  %v = load <4 x i32>, ptr addrspace(1) %out, align 16
  %f = getelementptr inbounds %union.Everything, ptr %u, i64 0, i32 0
  store <4 x i32> %v, ptr %f, align 16
  %bit = shl i32 %tid, 3
  %r = call fastcc i32 @mid(ptr nonnull %u, i32 %bit)
  %t64 = zext i32 %tid to i64
  %o = getelementptr inbounds i32, ptr addrspace(1) %out, i64 %t64
  store i32 %r, ptr addrspace(1) %o, align 4
  ret void
}
!air.kernel = !{!0}
!0 = !{ptr @k, !1, !2}
!1 = !{}
!2 = !{!3, !5}
!3 = !{i32 0, !"air.buffer", !"air.buffer_size", i32 4096, !"air.location_index", i32 0, i32 1, !"air.read_write", !"air.arg_type_name", !"uint", !"air.arg_name", !"out"}
!5 = !{i32 1, !"air.thread_position_in_grid", !"air.arg_type_name", !"uint", !"air.arg_name", !"tid"}
"#);
    assert!(asm.contains("OpFunction"), "{asm}");
}

#[test]
fn helper_reads_eight_bytes_as_halves() {
    let asm = translates("helper_reads_eight_bytes_as_halves", r#"target triple = "air64_v28-apple-macosx26.5.0"
%union.Everything = type { <4 x i32> }
define internal fastcc i32 @mid(ptr noundef readonly captures(none) %p, i32 %bit) {
entry:
  %wp = getelementptr inbounds %union.Everything, ptr %p, i64 0, i32 0, i64 2
  %wb = bitcast ptr %wp to ptr
  %w4 = load <4 x i16>, ptr %wb, align 8
  %w4e = extractelement <4 x i16> %w4, i32 3
  %w = zext i16 %w4e to i32
  %c = bitcast ptr %p to ptr
  %s = lshr i32 %bit, 3
  %z = zext i32 %s to i64
  %q = getelementptr inbounds i8, ptr %c, i64 %z
  %b = load i8, ptr %q, align 1
  %x = zext i8 %b to i32
  %r = add i32 %x, %w
  ret i32 %r
}
define void @k(ptr addrspace(1) noundef %out, i32 %tid) {
entry:
  %u = alloca %union.Everything, align 16
  %v = load <4 x i32>, ptr addrspace(1) %out, align 16
  %f = getelementptr inbounds %union.Everything, ptr %u, i64 0, i32 0
  store <4 x i32> %v, ptr %f, align 16
  %bit = shl i32 %tid, 3
  %r = call fastcc i32 @mid(ptr nonnull %u, i32 %bit)
  %t64 = zext i32 %tid to i64
  %o = getelementptr inbounds i32, ptr addrspace(1) %out, i64 %t64
  store i32 %r, ptr addrspace(1) %o, align 4
  ret void
}
!air.kernel = !{!0}
!0 = !{ptr @k, !1, !2}
!1 = !{}
!2 = !{!3, !5}
!3 = !{i32 0, !"air.buffer", !"air.buffer_size", i32 4096, !"air.location_index", i32 0, i32 1, !"air.read_write", !"air.arg_type_name", !"uint", !"air.arg_name", !"out"}
!5 = !{i32 1, !"air.thread_position_in_grid", !"air.arg_type_name", !"uint", !"air.arg_name", !"tid"}
"#);
    assert!(asm.contains("OpFunction"), "{asm}");
}

#[test]
fn two_helpers_deep() {
    let asm = translates("two_helpers_deep", r#"target triple = "air64_v28-apple-macosx26.5.0"
%union.Everything = type { <4 x i32> }
define internal fastcc i32 @readbytes(ptr noundef readonly captures(none) %p, i32 %bit) {
entry:
  %s = lshr i32 %bit, 3
  %z = zext i32 %s to i64
  %q = getelementptr inbounds i8, ptr %p, i64 %z
  %b0 = load i8, ptr %q, align 1
  %q1 = getelementptr inbounds i8, ptr %q, i64 1
  %b1 = load i8, ptr %q1, align 1
  %x0 = zext i8 %b0 to i32
  %x1 = zext i8 %b1 to i32
  %x1s = shl i32 %x1, 8
  %r0 = or i32 %x0, %x1s
  %wp = getelementptr inbounds %union.Everything, ptr %p, i64 0, i32 0, i64 2
  %w = load i32, ptr %wp, align 8
  %r = add i32 %r0, %w
  ret i32 %r
}
define internal fastcc i32 @mid(ptr noundef readonly captures(none) %p, i32 %bit) {
entry:
  %wp = getelementptr inbounds %union.Everything, ptr %p, i64 0, i32 0, i64 1
  %w = load i32, ptr %wp, align 4
  %c2 = bitcast ptr %p to ptr
  %r0 = call fastcc i32 @readbytes(ptr %c2, i32 %bit)
  %r = add i32 %r0, %w
  ret i32 %r
}
define void @k(ptr addrspace(1) noundef %out, i32 %tid) {
entry:
  %u = alloca %union.Everything, align 16
  %in = getelementptr inbounds i32, ptr addrspace(1) %out, i64 0
  %v = load <4 x i32>, ptr addrspace(1) %out, align 16
  %f = getelementptr inbounds %union.Everything, ptr %u, i64 0, i32 0
  store <4 x i32> %v, ptr %f, align 16
  %c = bitcast ptr %u to ptr
  %bit = shl i32 %tid, 3
  %r = call fastcc i32 @mid(ptr %c, i32 %bit)
  %t64 = zext i32 %tid to i64
  %o = getelementptr inbounds i32, ptr addrspace(1) %out, i64 %t64
  store i32 %r, ptr addrspace(1) %o, align 4
  ret void
}
!air.kernel = !{!0}
!0 = !{ptr @k, !1, !2}
!1 = !{}
!2 = !{!3, !5}
!3 = !{i32 0, !"air.buffer", !"air.buffer_size", i32 4096, !"air.location_index", i32 0, i32 1, !"air.read_write", !"air.arg_type_name", !"uint", !"air.arg_name", !"out"}
!5 = !{i32 1, !"air.thread_position_in_grid", !"air.arg_type_name", !"uint", !"air.arg_name", !"tid"}
"#);
    assert!(asm.contains("OpFunction"), "{asm}");
}
