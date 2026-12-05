# Tips for NullMoth on an MSI B365M PRO-VDH

Personal notes for this fork, not official NullMoth documentation. Items marked *from notes, unverified* were written down but not re-checked on this board.

## This machine

- Board: MSI B365M PRO-VDH
- CPU / iGPU: Intel Core i7-9700K, UHD 630
- GPU: NVIDIA GeForce RTX 5060 (8 GB) in a PCIe x8 slot
- Firmware / SMBIOS: OpenCore 1.0.8, iMac19,1
- OS: macOS Sequoia 15.8.3
- Daily display: 1080p at 144 Hz on the RTX (NullMoth 3.2)

## Two OpenCore EFIs (press F11)

This board has two OpenCore volumes. At power-on, press F11 and choose one:

- **Intel EFI** — Apple's Intel graphics. The fallback if the NVIDIA boot is black or you need the Intel path.
- **NullMoth EFI** — RTX acceleration. Daily desktop and development use.

Do not copy NullMoth-only boot-args onto the Intel EFI. In particular, do not put `-wegnoigpu` on the Intel EFI.

## PCIe link: stay on Gen 2

Verified on this board:

- At PCIe Gen 3 the card was lost with `Xid 79` (“fallen off the bus”) about five minutes into the boot.
- Forcing the slot to **Gen 2** in the BIOS (5.0 GT/s, still x8) produced three clean cold boots.
- Optional experiment: try Gen 3 with **PEG ASPM** (or PEG0 / Native ASPM) set to **Disabled**. If it freezes again, return to Gen 2 and leave it there. The ASPM-off test is *from notes, unverified* as a fix on this board.

The ASPM controls are usually under Advanced → PCI Subsystem or Power Management (*from notes, unverified* menu path).

## iGPU, HDMI, and the 2 Dec 2026 panic

- On the **NullMoth EFI**, keep the iGPU off in macOS with `-wegnoigpu`. The 2 Dec 2026 panic was a NULL fault in Apple's `AppleIntelCFLGraphicsFramebuffer` while the iGPU was still enabled on the NVIDIA boot. With `-wegnoigpu`, that kext does not load.
- On the **Intel EFI**, do not use `-wegnoigpu`. That boot uses `-wegnoegpu` and `-nvoff` so the RTX stays out of the way.
- Daily BIOS recorded for this board: **Initiate Graphic Adapter = PEG**, **IGD Multi-Monitor = Enabled**. That is the working RTX-as-primary setup (Settings → Advanced → Integrated Graphics Configuration).
- The optional motherboard-HDMI switch (branch `improve/igpu-proxy-auto`, untested) would instead use **Initiate Graphic Adapter = IGD**, keep **IGD Multi-Monitor** enabled, remove `-wegnoigpu`, and add `nvfbigpu=2`. Do not combine that with Apple's Intel framebuffer. Until it is tested, stay on PEG + `-wegnoigpu`.

## Boot-args (non-sensitive)

**NullMoth EFI** (current on this machine):

`alcid=1 -btlfxallowanyaddr nvfb=1 nvaccel=1 nvfbheads=4 -nvkmsnosmooth amfi_get_out_of_my_way=0x1 amfi=0x80 ipc_control_port_options=0 gfxrst=4 -nvrmnoflip -wegnoigpu keepsyms=1 debug=0x100`

Also install AMFIPass 1.4.1 (a kext, not a boot-arg).

**Intel EFI** (from notes):

`alcid=1 -wegnoegpu -btlfxallowanyaddr -nvoff`

SIP is left on for the Intel path (from notes).

## Bluetooth on Sequoia

*From notes:* IntelBluetoothFirmware / IntelBTPatcher 2.4.0 only officially support up to macOS 14. This machine uses Lilu 1.7.2, BlueToolFixup 2.7.2, IntelBluetoothFirmware 2.4.0, and IntelBTPatcher 2.5.0 (built from OpenIntelWireless source). Bluetooth works; pairing has been flaky.

## BIOS checklist

Recorded for this board:

| Setting | Value | Notes |
|---|---|---|
| PEG / slot generation | **Gen 2** | Verified. Gen 3 caused Xid 79. |
| Initiate Graphic Adapter | **PEG** | Daily NullMoth use. Use IGD only for the untested HDMI-switch recipe. |
| IGD Multi-Monitor | **Enabled** | Recorded for this board. |
| Above 4G Decoding | **Enabled** | Recorded for this board. |
| Windows 10 WHQL Support / UEFI | **Enabled** | BIOS option name, from notes. |
| CSM | **Off** | From notes; keep it off. |

General 300-series / OpenCore tips (*from notes, unverified* on this board unless listed above):

- **Resizable BAR** — only if the BIOS exposes it; do not assume it is required while the link is Gen 2.
- **XHCI handoff** — Enabled.
- **CFG Lock / MSR 0xE2** — if the BIOS can disable CFG Lock, do so; otherwise OpenCore's CFG-lock quirks (such as `AppleXcpmCfgLock`) are the usual workaround.
- **VT-d** — if VT-d stays on, OpenCore typically needs `DisableIoMapper` (and sometimes `DisableIoMapperMapping`). If you turn VT-d off, those quirks are unnecessary.
- **Secure Boot** — Off.
- **Fast Boot** — Off.
- If the display stays black after a warm restart, use a full power-off (from notes).
