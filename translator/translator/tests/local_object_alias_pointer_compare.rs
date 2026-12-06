//! A local struct whose padding clang clears with its byte loop, in a function that also names the struct a second
//! time (`%0 = bitcast ptr %in to ptr`, the operand of the lifetime markers). wgpu's composite shader has this shape
//! (issue #694). The loop's exit test compares its byte cursor with the end of the padding; both point into the same
//! struct, but one was recorded under the name `%in` and the other under `%0`, whichever the value map yielded
//! first, and the compare was refused with "pointer icmp is only supported against null".
//!
//! Which name came first depended on the names and on how many values the function had, so the shader is tried with
//! 0 to 23 unused inputs, three pairs of names (the second name sorting before and after the first) and every choice
//! of name for the two ends of the padding and for the fields: 432 shaders, of which the translator before the fix
//! refused 18.
use metal2vulkan::passes::Stage;
use metal2vulkan::{disassemble, translate_sanitized_native};
use std::path::PathBuf;

fn tmp() -> PathBuf {
    let d = std::env::temp_dir().join(format!("m2v_local_object_alias_pointer_compare_{}", std::process::id()));
    let _ = std::fs::create_dir_all(&d);
    d
}

/// `begin`, `end` and `field` choose the name the start of the padding, its end and the typed fields are reached by.
fn shader(spare_inputs: usize, object: &str, alias: &str, begin: &str, end: &str, field: &str) -> String {
    let params: String = (0..spare_inputs).map(|i| format!(", <2 x float> %spare{i}")).collect();
    let ids: String = (0..spare_inputs).map(|i| format!(", !{}", 20 + i)).collect();
    let nodes: String = (0..spare_inputs)
        .map(|i| {
            format!(
                "!{} = !{{i32 {}, !\"air.fragment_input\", !\"user(locn{})\", !\"air.center\", !\"air.perspective\", \
                 !\"air.arg_type_name\", !\"float2\", !\"air.arg_name\", !\"spare{i}\", !\"air.arg_unused\"}}\n",
                20 + i,
                3 + i,
                2 + i
            )
        })
        .collect();
    format!(
        r#"target triple = "air64_v28-apple-macosx15.0.0"
%struct.Out = type {{ <4 x float>, <2 x float>, i32, [4 x i8], <2 x float>, [8 x i8], <3 x float> }}
declare void @llvm.lifetime.start.p0(i64, ptr)
declare void @llvm.lifetime.end.p0(i64, ptr)
define <4 x float> @fs_pad(<4 x float> %pos, <2 x float> %uv, i32 %idx{params}) {{
entry:
  {object} = alloca %struct.Out, align 16
  {alias} = bitcast ptr {object} to ptr
  call void @llvm.lifetime.start.p0(i64 64, ptr nonnull {alias})
  %f0 = getelementptr inbounds %struct.Out, ptr {field}, i64 0, i32 0
  store <4 x float> %pos, ptr %f0, align 16
  %f1 = getelementptr inbounds %struct.Out, ptr {field}, i64 0, i32 1
  store <2 x float> %uv, ptr %f1, align 16
  %f2 = getelementptr inbounds %struct.Out, ptr {field}, i64 0, i32 2
  store i32 %idx, ptr %f2, align 8
  %begin = getelementptr inbounds %struct.Out, ptr {begin}, i64 0, i32 3, i64 0
  %end = getelementptr inbounds %struct.Out, ptr {end}, i64 0, i32 3, i64 4
  br label %body

body:
  %cur = phi ptr [ %begin, %entry ], [ %next, %body ]
  store i8 0, ptr %cur, align 1
  %next = getelementptr inbounds i8, ptr %cur, i64 1
  %done = icmp eq ptr %next, %end
  br i1 %done, label %exit, label %body

exit:
  %u = load <2 x float>, ptr %f1, align 16
  %x = extractelement <2 x float> %u, i32 0
  %y = extractelement <2 x float> %u, i32 1
  %c0 = insertelement <4 x float> undef, float %x, i32 0
  %c1 = insertelement <4 x float> %c0, float %y, i32 1
  %c2 = insertelement <4 x float> %c1, float 0.0, i32 2
  %c3 = insertelement <4 x float> %c2, float 1.0, i32 3
  call void @llvm.lifetime.end.p0(i64 64, ptr nonnull {alias})
  ret <4 x float> %c3
}}
!air.fragment = !{{!0}}
!0 = !{{ptr @fs_pad, !1, !4}}
!1 = !{{!2}}
!2 = !{{!"air.render_target", i32 0, i32 0, !"air.arg_type_name", !"float4", !"air.arg_name", !"color"}}
!4 = !{{!5, !6, !7{ids}}}
!5 = !{{i32 0, !"air.position", !"air.center", !"air.no_perspective", !"air.arg_type_name", !"float4", !"air.arg_name", !"pos"}}
!6 = !{{i32 1, !"air.fragment_input", !"user(locn0)", !"air.center", !"air.perspective", !"air.arg_type_name", !"float2", !"air.arg_name", !"uv"}}
!7 = !{{i32 2, !"air.fragment_input", !"user(locn1)", !"air.flat", !"air.arg_type_name", !"uint", !"air.arg_name", !"idx"}}
{nodes}"#
    )
}

#[test]
fn pointers_into_one_local_struct_compare_whichever_of_its_names_they_were_reached_by() {
    for (object, alias) in [("%in", "%alias"), ("%zz", "%aa"), ("%obj", "%obj.cast")] {
        for (begin, end, field) in [
            (object, object, object),
            (alias, object, object),
            (object, alias, object),
            (alias, alias, object),
            (alias, object, alias),
            (alias, alias, alias),
        ] {
            for spare_inputs in 0..24 {
                let source = shader(spare_inputs, object, alias, begin, end, field);
                let spv = translate_sanitized_native(&source, Stage::Fragment, &tmp()).unwrap_or_else(|e| {
                    panic!("{object} / {alias}, padding {begin}..{end}, fields {field}, {spare_inputs} unused inputs: {e}")
                });
                let asm = disassemble(&spv).expect("disassemble");
                assert!(asm.contains("OpLoopMerge"), "the padding loop is still a loop:\n{asm}");
            }
        }
    }
}
