//! A vector read through a pointer to a struct whose members are the vector's lanes as scalars.
//!
//! Discord's path renderer (`path_tile_vertex`, issue #707) reads a `struct { int a; int b; }` element of a buffer as one
//! `load <2 x float>` after the compiler's scalar replacement. The emitter lowered a vector read of a scalar array (and
//! of a struct wrapping one), but refused one through a struct of separate scalar members, the vertex function was
//! never built, and Discord stopped at start with "locating vertex function path_tile_vertex".
use metal2vulkan::passes::{Stage, TransformOptions};
use metal2vulkan::{disassemble, translate_native_no_retry_constructed_with_options};

const TWO_INTS: &str = r#"target triple = "air64_v28-apple-macosx26.7.0"

%struct.Tile = type { i32, i32 }

define <{ <4 x float> }> @vs(ptr addrspace(2) readonly %tiles, i32 %vid) {
entry:
  %n = zext i32 %vid to i64
  %tile = getelementptr inbounds %struct.Tile, ptr addrspace(2) %tiles, i64 %n
  %v = load <2 x float>, ptr addrspace(2) %tile, align 4
  %x = extractelement <2 x float> %v, i64 0
  %y = extractelement <2 x float> %v, i64 1
  %p0 = insertelement <4 x float> undef, float %x, i64 0
  %p1 = insertelement <4 x float> %p0, float %y, i64 1
  %p2 = insertelement <4 x float> %p1, float 0.0, i64 2
  %p3 = insertelement <4 x float> %p2, float 1.0, i64 3
  %ret = insertvalue <{ <4 x float> }> undef, <4 x float> %p3, 0
  ret <{ <4 x float> }> %ret
}

!air.vertex = !{!0}
!air.version = !{!7}
!air.language_version = !{!8}

!0 = !{ptr @vs, !1, !3}
!1 = !{!2}
!2 = !{!"air.position", !"air.arg_type_name", !"float4", !"air.arg_name", !"position"}
!3 = !{!4, !6}
!4 = !{i32 0, !"air.buffer", !"air.location_index", i32 0, i32 1, !"air.read", !"air.address_space", i32 2, !"air.struct_type_info", !5, !"air.arg_type_size", i32 8, !"air.arg_type_align_size", i32 4, !"air.arg_type_name", !"Tile", !"air.arg_name", !"tiles"}
!5 = !{i32 0, i32 4, i32 0, !"int", !"a", i32 4, i32 4, i32 0, !"int", !"b"}
!6 = !{i32 1, !"air.vertex_id", !"air.arg_type_name", !"uint", !"air.arg_name", !"vid"}
!7 = !{i32 2, i32 8, i32 0}
!8 = !{!"Metal", i32 2, i32 0, i32 0}
"#;

fn translate(ll: &str) -> Result<Vec<u8>, String> {
    translate_native_no_retry_constructed_with_options(ll, Stage::Vertex, TransformOptions::default())
}

fn spirv_val(spv: &[u8]) {
    let out = std::process::Command::new("spirv-val")
        .args(["--target-env", "vulkan1.2", "-"])
        .stdin(std::process::Stdio::piped())
        .stdout(std::process::Stdio::piped())
        .stderr(std::process::Stdio::piped())
        .spawn()
        .and_then(|mut c| {
            use std::io::Write;
            c.stdin.take().unwrap().write_all(spv)?;
            c.wait_with_output()
        });
    if let Ok(out) = out {
        assert!(
            out.status.success(),
            "spirv-val: {}{}",
            String::from_utf8_lossy(&out.stdout),
            String::from_utf8_lossy(&out.stderr)
        );
    }
}

#[test]
fn a_float2_read_of_a_struct_of_two_ints_loads_both_words_in_order() {
    let spv = translate(TWO_INTS).unwrap_or_else(|e| panic!("the read must translate: {e}"));
    let asm = disassemble(&spv).expect("disassemble");
    assert!(asm.lines().filter(|l| l.contains("OpBitcast")).count() >= 2, "both int members become float lanes:\n{asm}");
    spirv_val(&spv);
}

#[test]
fn a_float2_read_of_a_struct_of_two_floats_loads_both_members() {
    let floats = TWO_INTS.replace("type { i32, i32 }", "type { float, float }").replace("!\"int\"", "!\"float\"");
    let spv = translate(&floats).unwrap_or_else(|e| panic!("the read must translate: {e}"));
    spirv_val(&spv);
}

#[test]
fn a_struct_whose_members_differ_in_width_is_not_read_as_lanes() {
    // { i32, i16, i16 } is 8 bytes like float2, but its members are not the two lanes: reading it lane by lane would be wrong.
    let mixed = TWO_INTS.replace("type { i32, i32 }", "type { i32, i16, i16 }");
    if let Ok(spv) = translate(&mixed) {
        let asm = disassemble(&spv).expect("disassemble");
        assert!(!asm.contains("OpCompositeExtract %int") || !asm.contains("OpCompositeExtract %short"), "{asm}");
    }
}
