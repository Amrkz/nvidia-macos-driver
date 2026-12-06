//! A threadgroup kernel argument (`threadgroup WG *wg [[threadgroup(0)]]`, which is how Chrome's WebGPU compiler
//! declares a `var<workgroup>`) whose member is handed to a helper the Metal compiler did not inline. The emitter
//! passes such a pointer as the untyped word array plus a cursor, so every access in the kernel is a word of that
//! array; the variable was nevertheless typed by the layout the argument declares, and each word access then pointed
//! at a whole structure: "owned Load violates its pointer-pointee and value-type contract". It failed whatever the
//! element type was; the three fixtures are the same kernel over half4 (two elements to a word), float4 and int4.
use metal2vulkan::passes::Stage;
use metal2vulkan::{disassemble, translate_sanitized_native};

#[test]
fn a_threadgroup_argument_handed_to_a_helper_stays_the_word_array_it_was_emitted_as() {
    let tmp = std::env::temp_dir().join(format!("m2v_threadgroup_argument_in_helper_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&tmp);
    for (name, source) in [
        ("half4", include_str!("fixtures/threadgroup_helper/half4.ll")),
        ("float4", include_str!("fixtures/threadgroup_helper/float4.ll")),
        ("int4", include_str!("fixtures/threadgroup_helper/int4.ll")),
    ] {
        let spv = translate_sanitized_native(source, Stage::Kernel, &tmp).unwrap_or_else(|e| panic!("{name}: {e}"));
        let asm = disassemble(&spv).expect("disassemble");
        let variables: Vec<&str> =
            asm.lines().filter(|line| line.contains("OpVariable") && line.contains("Workgroup")).collect();
        assert_eq!(variables.len(), 1, "{name}: one threadgroup variable:\n{asm}");
        // the 32 elements are stored and read back across the barrier, so the memory is really used
        assert!(asm.contains("OpControlBarrier"), "{name}: the barrier between the stores and the loads:\n{asm}");
    }
}
