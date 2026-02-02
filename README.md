# gtaxlwifi Wi‑Fi firmware dump tools (SM‑T580 / gtaxlwifi)

This repo **does not** contain proprietary firmware blobs.

It contains scripts + hashes to **extract the required Wi‑Fi firmware/config files from your own device** (Samsung Galaxy Tab A 10.1 2016 Wi‑Fi, SM‑T580 / gtaxlwifi) and stage them for postmarketOS packaging.

## Device notes

From a working Android system on SM‑T580 (gtaxlwifi), the Wi‑Fi chipset is:
- Qualcomm Atheros **QCA9377** (SDIO)

The files of interest typically live under:
- `/vendor/firmware/` (fw blobs)
- `/vendor/firmware/wlan/` (WLAN config)
- `/vendor/etc/wifi/` (wpa_supplicant config; optional)

## Quickstart

1. Enable USB debugging on Android and connect via USB or ADB over Wi‑Fi.
2. Ensure `adb` can see the device:

```sh
adb devices -l
```

3. Dump to a local folder:

```sh
./dump_wifi_firmware.sh out/
```

The output folder will contain:
- `vendor_firmware/` (fw files)
- `vendor_firmware_wlan/` (WCNSS_cfg.dat, qcom_cfg.ini, etc.)
- `vendor_etc_wifi/` (optional)

## Packaging hints (postmarketOS)

A common approach is to install the dumped files into:
- `/lib/firmware/postmarketos/`
- and WLAN config into a subdir such as `/lib/firmware/postmarketos/wlan/` (driver dependent)

Then check PMOS `dmesg` for `request_firmware` paths to confirm the exact directory structure.

## License

Scripts in this repo are MIT licensed.

Firmware blobs are proprietary and must be obtained from your own device.
