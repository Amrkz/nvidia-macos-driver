//! `texturecube<uint>.sample(s, direction, level(l))` with a constexpr sampler. An integer texture is read by texel,
//! and a cube map has no texel coordinate to read by, so the call was refused ("air.sample_texture normalized integer
//! fetch unsupported dimension"). ANGLE's stencil blit shaders contain this call on one branch of a switch over the
//! source texture type, so all three of them were refused whole. A sampler that is nearest in every filter picks one
//! texel of one level, which the hardware sample returns as well.
use metal2vulkan::passes::Stage;
use metal2vulkan::{disassemble, translate_sanitized_native};

#[test]
fn a_nearest_sample_of_an_integer_cube_map_is_a_hardware_sample() {
    let tmp = std::env::temp_dir().join(format!("m2v_integer_cube_nearest_sample_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&tmp);
    for (name, source) in [
        ("texturecube", include_str!("fixtures/integer_cube/texturecube.ll")),
        ("texturecube_array", include_str!("fixtures/integer_cube/texturecube_array.ll")),
    ] {
        let spv = translate_sanitized_native(source, Stage::Kernel, &tmp).unwrap_or_else(|e| panic!("{name}: {e}"));
        let asm = disassemble(&spv).expect("disassemble");
        let samples = asm.lines().filter(|line| line.contains("OpImageSampleExplicitLod")).count();
        assert_eq!(samples, 2, "{name}: one sample for each of the two levels:\n{asm}");
        assert!(!asm.contains("OpImageFetch"), "{name}: no texel read of the cube:\n{asm}");
    }
}
