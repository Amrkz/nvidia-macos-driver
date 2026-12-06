# Amr's NullMoth fork

This is Amr's personal, noncommercial fork of [NullMoth](https://github.com/nullmoth/nvidia-macos-driver) (the NVIDIA Metal driver for macOS). It is published under the same [PolyForm Noncommercial License 1.0.0](LICENSE). Keep `LICENSE`, `NOTICE`, `licenses/`, and any `Required Notice:` lines intact. The shader translator remains [LGPL-3.0 or later](translator/LICENSE).

It is **not affiliated with or endorsed by NullMoth**. The changes here are for personal use and are **not submitted upstream**. NullMoth's contribution rules require that pull requests and issues be written by a person who understands every line; AI-written submissions are closed without review.

## Branches

| Branch | Status |
|---|---|
| [`amr/stable`](https://github.com/Amrkz/nvidia-macos-driver/tree/amr/stable) (default) | NullMoth 3.2 plus the proven fixes: #5 below, and the Simulator / Xcode fixes of [`fix/simulator-xcode`](https://github.com/Amrkz/nvidia-macos-driver/tree/fix/simulator-xcode). |
| [`fix/simulator-xcode`](https://github.com/Amrkz/nvidia-macos-driver/tree/fix/simulator-xcode) | **Proven, installed, and tested** on an RTX 5060 against the same Mac booted on Intel UHD 630. iOS Simulator ASTC textures (crash, then GPU fault), the Simulator's black home-screen wallpaper, and Xcode's Metal debug layers. Translator tests: the new ones fail without the fix and pass with it; of 160 real shaders, all that translated before translate byte-identically. |
| [`fix/translator-texfield`](https://github.com/Amrkz/nvidia-macos-driver/tree/fix/translator-texfield) | **#5 Translator texture-in-struct.** Proven, installed, and tested. Fixes a WebGL / Three.js shadow-shader crash (texture-env fields stored through a cast, and a one-element sampler array). |
| [`improve/hang-recovery`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/hang-recovery) | **#2 Hang recovery.** Experimental / untested. Opt-in GPU hang watch (`nvrmhang=1..3`). Changes the kernel driver. |
| [`improve/igpu-proxy-auto`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/igpu-proxy-auto) | **#4 iGPU auto-switch.** Experimental / untested. `nvfbigpu=2` can hand the desktop to the motherboard output when the cable is on that port. |
| [`improve/gen3-hang`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/gen3-hang) | **#1 PCIe link watch.** Experimental / untested. Diagnostic logging and optional `-nvrmaspmoff`. Does not make Gen 3 reliable by itself. |
| [`improve/native-hz-boot`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/native-hz-boot) | **#3 Native Hz at boot.** Experimental / untested. `nvfbnative=1` starts the display at its highest validated refresh rate. |
| [`improve/catalyst-families`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/catalyst-families) | **#6 Catalyst GPU families.** Not needed: Apple's own Intel UHD 630 driver on the same Mac also answers NO for the Mac Catalyst families, so NullMoth's answer already matches. Kept for reference only. |
| [`fix/boot-recovery-lastgood`](https://github.com/Amrkz/nvidia-macos-driver/tree/fix/boot-recovery-lastgood) | **Boot-recovery `install.sh` fix.** Experimental / untested. Makes last-good / rollback wait for the kernel's guard answer. |

`main` tracks upstream NullMoth 3.2 and has no local changes.

Board-specific notes for an MSI B365M PRO-VDH (i7-9700K, UHD 630, RTX 5060) are in [docs/MSI-B365M-PRO-VDH.md](docs/MSI-B365M-PRO-VDH.md).

## Installing the translator and plugin fixes (high level)

These change the shader translator (`libnvmtl_translate.dylib`) and the Metal plugin (`NVMTLDriver`) only. They do not replace kexts or touch the EFI.

1. Build: `translator/wrapper` (`cargo build --release`) for the translator; the plugin with the normal NullMoth build.
2. Back up the whole bundle first: `sudo ditto /Library/GPUBundles/NVMTLDriver.bundle ~/NVMTLDriver.bundle.backup`.
3. Work on a copy, replace the file(s) in `Contents/MacOS/`, then **re-sign the bundle**, or macOS refuses to load it:
   `sudo codesign --force -s - --deep NVMTLDriver.bundle` and check with `codesign --verify --deep --strict NVMTLDriver.bundle`.
4. Swap the copy in with one `mv` (root-owned, `root:wheel`). Quit and reopen the apps (and the Simulator) that use the GPU; no reboot is needed.

Undo: put the backed-up bundle back the same way.

## Start-up cost of the NVK library (upstream issue #682)

`libvulkan_nouveau.dylib` in Driver 3.2 carries 2,964 weak imports (`nvk_*`, `vk_common_*`, `wsi_*` entry points the
build does not define) that are bound by flat-namespace lookup. At every `dlopen`, dyld searches every loaded image for
each name and finds nothing. Measured on an RTX 5060 / i7-9700K, macOS 15.8.3: the `dlopen` takes about 215 ms in an
app-shaped process, in every process that creates a Metal device.

[`tools/flat_weak_to_self.py`](tools/flat_weak_to_self.py) rewrites those binds to look only in the library itself
(one bind opcode; the lookup result is the same null). `dlopen` drops to about 5 ms and `MTLCreateSystemDefaultDevice`
from about 285 ms to about 95 ms.

1. `tools/flat_weak_to_self.py check /Library/GPUBundles/nvmtl/libvulkan_nouveau.dylib <the other driver libraries>`
   must report that no image defines any of the names.
2. `tools/flat_weak_to_self.py patch <installed.dylib> <new.dylib>`, then `codesign -f -s - -i <the old identifier> <new.dylib>`.
3. Test before installing: `DYLD_LIBRARY_PATH=<folder holding new.dylib> <your Metal test>` loads the new file in that one process.
4. Back up the installed file, then replace it with one `mv` (root-owned, `root:wheel`, mode 755). No reboot.

This belongs in the NVK link step; the tool is the fix for a library that is already built.

**Use at your own risk.** After a NullMoth update, check whether this fix still applies, or whether upstream already shipped an equivalent change.
