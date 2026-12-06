; A threadgroup kernel argument whose member goes to a helper the compiler did not inline (written for this test):
;   struct Arr { T e[32]; }; struct WG { Arr a; };
;   __attribute__((noinline)) static void work(uint3 gid, uint idx, device float4 *out, threadgroup Arr *a, constant uint &step) {
;     if (idx < 32) a->e[idx] = T(S(idx), S(idx) / S(2), S(gid.x), S(1));
;     threadgroup_barrier(mem_flags::mem_threadgroup);
;     T sum = T(0); for (uint i = 0; i < 32; i += step) sum += a->e[i];
;     out[gid.x * 32 + idx] = float4(sum) + float4(a->e[(idx + 1) % 32]); }
;   kernel void k(uint3 gid [[threadgroup_position_in_grid]], uint idx [[thread_index_in_threadgroup]], device float4 *out [[buffer(0)]],
;                 constant uint &step [[buffer(1)]], threadgroup WG *wg [[threadgroup(0)]]) { work(gid, idx, out, &wg->a, step); }
; with T = .
