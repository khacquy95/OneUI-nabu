# Changelog

## 1.1.0 (2026-12-28)
- Updated base to LineageOS 24 mainline (`2026-12-22`) and One UI 9.0 EROFS (`os-oneui-erofs-20261227.zip`)
- Fixed `audioserver` SIGSEGV in vendor audio policy XMLs, integrated `Nabu_Dolby_AllInOne_v3`, and synced audio HAL/server restarts
- Replaced `libsf_metadata.so` to silence `hasGrallocDataSpace` spam and added 10-symbol `libged_kpi` stub for display/GPU errors
- Disabled Samsung DRM/`bsd`/`dsms` services (stubbed `bsd.rc`) and enabled global `sys.use_memfd=true`
- Moved 116 restored One UI 8.0 APKs into `system_a.img` (`docs/oneui8_restored_apps.md`), enforced Samsung identity props (`ro.config.knox=false`), forced `en-US` locale, and disabled FBE/metadata encryption on `/data`
- Cleaned release branch history (removed tracked APKs, boot logger, and `FactoryCameraFB.apk`)

## 1.0 (First Build)
- Clean repository layout modeled for `gts9wifi` (One UI 9.0) -> `nabu` port
- Prebuilt `nabu-ack` 6.18.39 kernel integration in `config/deviceinfo`
- Core image build scripts and Google Drive (`rclone`) sync helper
