//! A fragment shader that picks one of several bound textures with a select tree on one path and a single texture on
//! the other, merged in a phi, must translate. The iOS Simulator's wallpaper shader (`space::rasterizeBackgroundFragment`,
//! one of four gobo textures by light type) has this shape; it was refused with "owned SampledImage image, sampler, and
//! result types are inconsistent", so the Simulator's home-screen wallpaper stayed black on NullMoth.
//!
//! Two gaps: the merges kept the `ptr addrspace(1)` type they were emitted with after their arms became textures loaded
//! from the descriptor array, and an image-typed OpPhi of such loads had no rewrite (only OpSelect had one).
use metal2vulkan::passes::Stage;
use metal2vulkan::{disassemble, translate_sanitized_native};

const FOUR_TEXTURES: &str = include_str!("fixtures/texselect/four_textures_select_then_phi.ll");

#[test]
fn a_texture_picked_by_select_then_phi_is_read_once() {
    let tmp = std::env::temp_dir().join(format!("m2v_texture_select_then_phi_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&tmp);
    let spv = translate_sanitized_native(FOUR_TEXTURES, Stage::Fragment, &tmp).expect("the shader must translate");
    metal2vulkan::tools::spirv_val_bytes(&spv, &tmp).expect("valid Vulkan 1.2 SPIR-V");
    let _ = std::fs::remove_dir_all(&tmp);
    let asm = disassemble(&spv).expect("disassemble");
    let image_types: Vec<&str> = asm
        .lines()
        .filter(|line| line.contains("= OpTypeImage"))
        .filter_map(|line| line.split_whitespace().next())
        .collect();
    let merges_an_image = asm.lines().any(|line| {
        (line.contains("= OpSelect") || line.contains("= OpPhi"))
            && line.split_whitespace().nth(3).is_some_and(|ty| image_types.contains(&ty))
    });
    assert!(!merges_an_image, "an image-typed OpSelect/OpPhi is left:\n{asm}");
    // The fixture's sampler is nearest-filtered, so the read may be lowered to a fetch; either way, one read.
    let reads = asm.matches("OpImageSample").count() + asm.matches("OpImageFetch").count();
    assert_eq!(reads, 1, "one read of the picked texture:\n{asm}");
}
