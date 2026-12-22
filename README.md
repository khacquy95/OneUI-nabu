# One UI 9.0 on Xiaomi Pad 5 (`nabu`)

Samsung **One UI 9.0** / **Android 17** (ported from **Galaxy Tab S12 Ultra / `SM-X946N` / `gts12u` / `gts12ukx`**) running on the **Xiaomi Pad 5 (`nabu`, Snapdragon 860 / SM8150)** on top of the **LineageOS `nabu` platform base** (`vendor`, `odm`, `boot`, `dtbo`) and the prebuilt **`nabu-ack` 6.18.39** kernel (`6.18.39-4k-g6031b6406af6`).

**Latest version:** `v1.0.0` *(First Build — Initial Bring-Up)*

*Unofficial experimental port. Not affiliated with Samsung, Xiaomi, or LineageOS. Use at your own risk. One UI is proprietary Samsung software: this repository contains build scripts, configuration, patches, and documentation only — no prebuilt system images.*

---

## Platform & Build Base

- **Target device:** Xiaomi Pad 5 (`nabu`, SM8150)
- **Platform base:** **LineageOS `nabu`** (`vendor`, `odm`, `vendor_dlkm`, `boot`, `dtbo`)
- **Vendor boot:** Prebuilt empty `prebuilt/vendor_boot.img` (128 KB, overrides LineageOS `vendor_boot.img`)
- **Kernel:** Prebuilt **`nabu-ack` `6.18.39-4k-g6031b6406af6`** with `sm8150-xiaomi-nabu.dtb`
- **System base:** Samsung **One UI 9.0** (`ro.build.version.oneui=90000`, **Android 17**) extracted from **`SM-X946N`** (`gts12ukx` / `gts12u`)
- **Build ID / Fingerprint:** `CP2A.260605.016.X946NKOU1AZH3.XGSI` (`samsung/gts12ukx/gts12u:17/CP2A.260605.016/X946NKOU1AZH3:user/release-keys`)
- **Image format:** EROFS dynamic partitions repacked into `super.img` via `lpmake`

---

## Build Rules & Compatibility

Instead of one monolithic CI pipeline, the build is split into standalone scripts under `scripts/`. Every change must respect these rules:

1. **Pinned `kernelrelease`:** `6.18.39-4k-g6031b6406af6` — must match `vendor_boot` / `vendor_dlkm` modules so they load cleanly.
2. **Signatures & BTF:** `MODULE_SIG_PROTECT` off and `MODULE_ALLOW_BTF_MISMATCH` on, because vendor modules are signed with a different key and carry split BTF from another `vmlinux`.
3. **Clean `boot.img` repacking:** repacked `boot.img` is truncated to the exact original partition size to avoid stale AVB footers.
4. **No binaries in Git:** `out/`, `packages/`, `*.img`, `*.zip`, and `*.tar.*` stay ignored by `.gitignore` (except `prebuilt/vendor_boot.img`).
5. **Checksums & CI:** run `scripts/debug/check_artifacts.sh` to generate `SHA256SUMS`; `.github/workflows/verify.yml` validates shell syntax, config presence, and `docs/known-issues.json`.

See `docs/PIPELINE.md` for full pipeline notes.

---

## Requirements

- **Xiaomi Pad 5 (`nabu`)** only, bootloader unlocked
- `vbmeta` verification disabled
- Custom recovery (**OrangeFox** or **TWRP** for `nabu`)
- Battery above 50% and a USB cable

---

## Install (Clean)

1. Back up your data: **Format Data** wipes internal storage.
2. Boot into recovery (**Volume Up + Power**).
3. Flash `OneUI-nabu-<date>.zip` (writes `system`, `vendor`, `odm`, `boot`, `dtbo`, `vbmeta_system`, `vendor_boot`; bootloader, `EFS`, `modem`, and `persist` are never touched).
4. **Wipe -> Format Data -> yes**.
5. **Reboot -> System**. First boot takes a few minutes.

---

## What Works / Known Issues

- **Target display:** Xiaomi Pad 5 (`2560x1600 @ 120 Hz`)
- **Kernel & boot:** `nabu-ack` `6.18.39-4k-g6031b6406af6` with `sm8150-xiaomi-nabu.dtb`
- **SELinux:** permissive during initial bring-up
- **Play Integrity:** device integrity fails on unlocked bootloader (standard for custom ROMs)

Full list: `docs/known-issues.json` | Changes: `docs/CHANGELOG-en.md` | Plans: `docs/ROADMAP.md`

---

## Repository Layout

- `config/` — `deviceinfo`, `kernel_meta.env` (pinned release string & DTB paths), and `sources.env`
- `scripts/` — modular builders (`make-bootimage.sh`, `make-dtboimage.sh`, `make-superimage.sh`, `make-flashable-zip.sh`, `build-ufdt-apply-overlay.sh`), `common_functions.sh`, and `scripts/debug/check_artifacts.sh`
- `patches/` — active boot/runtime patch scripts (`00_adb_boot_fixes.sh`, `01_props.sh`, `90_netd_no_zygote_onrestart.sh`, `91_fix_audioserver_onrestart.sh`, `94_fix_zygote64_only.sh`, `97_app_widgets_permission.sh`, `98_netbpfload_delayed.sh`)
- `prebuilt/` — `vendor_boot.img` (128 KB empty vendor boot override)
- `fc/` — SELinux file contexts (`system.fc`, `vendor.fc`, `product.fc`, `system_ext.fc`, `odm.fc`)
- `apps/` — system helper apps and overlays
- `docs/` — `CHANGELOG-en.md`, `known-issues.json`, `ROADMAP.md`, `PIPELINE.md`

---

## Reporting Bugs

Open an issue on GitHub and include:

1. **What you did** (exact steps to reproduce) and your current build version (`v1.0.0`, etc.).
2. **Logs:** attach `adb logcat -b all` (and `adb shell dmesg` for kernel/boot/driver issues).
3. **Screenshots** or screen recordings if the bug is visual.
4. **System language** if the crash occurs in a specific locale.

---

## Contributing

Pull requests and issue reports are welcome. Keep changes small and focused:

- Put shell scripts in the matching folder under `scripts/` and make sure `bash -n <script>` passes.
- Put isolated diffs and overlay configs in `patches/`.
- Never commit prebuilt system images, ROM dumps, or credentials.

See `CONTRIBUTING.md` for details.

---

## Credits

- **Samsung** (One UI 9.0 / Android 17 / `gts12u` `SM-X946N` base)
- **Xiaomi / LineageOS `nabu` maintainers** (platform, vendor, base device trees)
- **`nabu-ack` 6.18** kernel
- **OrangeFox / TWRP Recovery Project**
