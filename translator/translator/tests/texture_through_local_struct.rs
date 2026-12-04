//! A texture or sampler handed to a helper through a local struct (ANGLE's `ANGLE_TextureEnvs`) must reach its sample
//! call. Chrome's chrome://gpu log of 2026-12-05 (RTX 5060, NullMoth 3.2) ended with
//! "air.sample_texture_2d.v4f32: the texture operand is a pointer placeholder for a field of a local object whose store
//! was not forwarded to the load" on all three attempts, and the GPU process exited with code 8704.
//!
//! Two gaps made that happen:
//! 1. the entry stores the first environment's texture through a bare cast of the object (`%1 = bitcast ptr %envs to
//!    ptr`), which address canonicalization skipped, so the store never met the helper's `getelementptr %Envs, %envs,
//!    0, 0, 0, 0, 0` load;
//! 2. ANGLE's `array<sampler, 1>` (a GLSL sampler3D, or any sampler it keeps as a one-element array) was taken for a
//!    plain sampler, so its constant element load was a pointer no pass resolved.
//!
//! And when a texture or sampler still cannot be resolved, the plugin's last resort translates the module with that
//! operand folded (zero / default sampler) instead of failing the library.
use metal2vulkan::passes::{Stage, TransformOptions};
use metal2vulkan::{
    disassemble, inline_and_forward_object_fields, translate_native_no_retry_constructed_with_options,
    with_argument_buffer_samplers, with_unresolved_resource_fallback,
};

const ROOT_CAST: &str = include_str!("fixtures/texfield/texture_env_root_cast_store.ll");
const SAMPLER_ARRAY_OF_ONE: &str = include_str!("fixtures/texfield/sampler_array_of_one.ll");
const SAMPLER_FROM_BUFFER: &str = include_str!("fixtures/texfield/sampler_read_from_buffer.ll");
const TARAHEEB_STAGE: &str = include_str!("fixtures/texfield/taraheeb_stage_shadow_fc.ll");
const ANGLE_VOLUME: &str = include_str!("fixtures/texfield/angle_volume_texture_env.ll");

fn options() -> TransformOptions {
    let mut o = TransformOptions::default();
    o.raster_sample_count = Some(1); // the plugin's default for a pipeline without MSAA
    o
}

fn translate(ll: &str) -> Result<Vec<u8>, String> {
    translate_native_no_retry_constructed_with_options(ll, Stage::Fragment, options())
}

fn validate(spv: &[u8]) {
    let scratch = std::env::temp_dir().join(format!("m2v_texfield_{}", std::process::id()));
    let verdict = metal2vulkan::tools::spirv_val_bytes(spv, &scratch);
    let _ = std::fs::remove_dir_all(scratch);
    verdict.expect("the module must validate as Vulkan 1.2 SPIR-V");
}

/// The images every `OpSampledImage` combines, in order.
fn sampled_images(asm: &str) -> Vec<String> {
    asm.lines()
        .filter_map(|line| line.split_once("OpSampledImage ").map(|(_, rest)| rest))
        .filter_map(|rest| rest.split_whitespace().nth(1).map(str::to_string))
        .collect()
}

#[test]
fn a_texture_stored_through_a_cast_of_the_object_reaches_the_helpers_load() {
    let forwarded = inline_and_forward_object_fields(ROOT_CAST).expect("the helpers are inlined");
    assert!(
        !forwarded.contains("= load ptr, ptr "),
        "every texture/sampler field of the environment must be forwarded, the one stored through the cast included:\n{forwarded}"
    );
}

#[test]
fn the_texture_environment_samples_both_bound_textures() {
    let spv = translate(ROOT_CAST)
        .or_else(|_| {
            let retry = inline_and_forward_object_fields(ROOT_CAST).expect("inlined");
            with_argument_buffer_samplers(|| translate(&retry)).or_else(|_| translate(&retry))
        })
        .expect("the texture environment must translate");
    validate(&spv);
    let asm = disassemble(&spv).expect("disassemble");
    assert_eq!(asm.matches("OpImageSampleImplicitLod").count(), 2, "one sample per environment, none folded:\n{asm}");
}

#[test]
fn a_one_element_sampler_array_samples_with_its_element() {
    let spv = translate(SAMPLER_ARRAY_OF_ONE).expect("array<sampler, 1> must translate as written");
    validate(&spv);
    let asm = disassemble(&spv).expect("disassemble");
    assert_eq!(asm.matches("OpImageSampleImplicitLod").count(), 1, "{asm}");
    assert_eq!(sampled_images(&asm).len(), 1, "{asm}");
    // one sampler variable, at the binding a plain sampler at index 0 gets
    let first = metal2vulkan::reflect::sampler_resource_binding(0).expect("sampler band");
    assert!(asm.contains(&format!("Binding {first}")), "the element sits at sampler binding {first}:\n{asm}");
}

#[test]
fn chromes_volume_rendering_shader_translates_on_the_inline_retry() {
    let first = translate(ANGLE_VOLUME);
    if let Err(e) = &first {
        assert!(e.contains("pointer placeholder") || e.contains("sampler operand"), "an unexpected refusal: {e}");
    }
    let spv = first.or_else(|_| {
        let retry = inline_and_forward_object_fields(ANGLE_VOLUME).expect("the helpers are inlined");
        with_argument_buffer_samplers(|| translate(&retry)).or_else(|_| translate(&retry))
    })
    .expect("the WebGL volume shader must translate");
    validate(&spv);
    let asm = disassemble(&spv).expect("disassemble");
    let samples = asm.lines().filter(|l| l.contains("OpImageSample")).count();
    assert!(samples >= 5, "the 3D texture and the three 2D textures are all sampled, {samples} found:\n{asm}");
}

#[test]
fn an_unrecoverable_sampler_is_refused_but_the_last_resort_translates_it() {
    let refused = translate(SAMPLER_FROM_BUFFER).expect_err("a sampler read from a buffer has no recoverable state");
    assert!(metal2vulkan::is_unresolved_resource_refusal(&refused), "{refused}");
    let spv = with_unresolved_resource_fallback(|| translate(SAMPLER_FROM_BUFFER))
        .expect("the last resort reads the default sampler instead of refusing");
    validate(&spv);
    assert!(!metal2vulkan::unresolved_resource_fallback_on(), "the last resort is scoped to its call");
    // and the refusal comes back once the scope ends
    assert!(translate(SAMPLER_FROM_BUFFER).is_err());
}

/// Taraheeb's 3D village (stage.html): Three.js's PCF shadow lookup keeps `directionalShadowMap[1]` in ANGLE's texture
/// environment, stored through a cast of the object, as `array<texture2d<float>, 1>` + `array<sampler, 1>`. NullMoth 3.2
/// refused it with exactly the message in Amr's chrome://gpu log; every one of its 17 shadow taps must now be sampled.
#[test]
fn taraheebs_shadow_shader_samples_every_shadow_tap() {
    let retry = inline_and_forward_object_fields(TARAHEEB_STAGE).expect("the helpers are inlined");
    let spv = with_argument_buffer_samplers(|| translate(&retry))
        .or_else(|_| translate(&retry))
        .expect("the stage.html shadow shader must translate on the inline retry");
    validate(&spv);
    let asm = disassemble(&spv).expect("disassemble");
    let samples = asm.lines().filter(|l| l.contains("OpImageSample")).count();
    assert!(samples >= 17, "17 PCF taps, {samples} sampled:\n{asm}");
}
