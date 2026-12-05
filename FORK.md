# Amr's NullMoth fork

This is Amr's personal, noncommercial fork of [NullMoth](https://github.com/nullmoth/nvidia-macos-driver) (the NVIDIA Metal driver for macOS). It is published under the same [PolyForm Noncommercial License 1.0.0](LICENSE). Keep `LICENSE`, `NOTICE`, `licenses/`, and any `Required Notice:` lines intact. The shader translator remains [LGPL-3.0 or later](translator/LICENSE).

It is **not affiliated with or endorsed by NullMoth**. The changes here are for personal use and are **not submitted upstream**. NullMoth's contribution rules require that pull requests and issues be written by a person who understands every line; AI-written submissions are closed without review.

## Branches

| Branch | Status |
|---|---|
| [`amr/stable`](https://github.com/Amrkz/nvidia-macos-driver/tree/amr/stable) (default) | NullMoth 3.2 plus only the proven fix below. |
| [`fix/translator-texfield`](https://github.com/Amrkz/nvidia-macos-driver/tree/fix/translator-texfield) | **#5 Translator texture-in-struct.** Proven, installed, and tested. Fixes a WebGL / Three.js shadow-shader crash (texture-env fields stored through a cast, and a one-element sampler array). |
| [`improve/hang-recovery`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/hang-recovery) | **#2 Hang recovery.** Experimental / untested. Opt-in GPU hang watch (`nvrmhang=1..3`). Changes the kernel driver. |
| [`improve/igpu-proxy-auto`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/igpu-proxy-auto) | **#4 iGPU auto-switch.** Experimental / untested. `nvfbigpu=2` can hand the desktop to the motherboard output when the cable is on that port. |
| [`improve/gen3-hang`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/gen3-hang) | **#1 PCIe link watch.** Experimental / untested. Diagnostic logging and optional `-nvrmaspmoff`. Does not make Gen 3 reliable by itself. |
| [`improve/native-hz-boot`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/native-hz-boot) | **#3 Native Hz at boot.** Experimental / untested. `nvfbnative=1` starts the display at its highest validated refresh rate. |
| [`improve/catalyst-families`](https://github.com/Amrkz/nvidia-macos-driver/tree/improve/catalyst-families) | **#6 Catalyst GPU families.** Experimental / untested. Reports Mac Catalyst GPU families and fills `productName` / `familyName`. |
| [`fix/boot-recovery-lastgood`](https://github.com/Amrkz/nvidia-macos-driver/tree/fix/boot-recovery-lastgood) | **Boot-recovery `install.sh` fix.** Experimental / untested. Makes last-good / rollback wait for the kernel's guard answer. |

`main` tracks upstream NullMoth 3.2 and has no local changes.

Board-specific notes for an MSI B365M PRO-VDH (i7-9700K, UHD 630, RTX 5060) are in [docs/MSI-B365M-PRO-VDH.md](docs/MSI-B365M-PRO-VDH.md).

## Installing #5 (high level)

Fix #5 changes the shader translator only. After you rebuild it, replace `libnvmtl_translate.dylib` inside `/Library/GPUBundles/NVMTLDriver.bundle` (back up the original first). It does not replace kexts or touch the EFI. A reboot is usually unnecessary; quit and reopen apps that were using the GPU.

**Use at your own risk.** After a NullMoth update, check whether this fix still applies, or whether upstream already shipped an equivalent change.
