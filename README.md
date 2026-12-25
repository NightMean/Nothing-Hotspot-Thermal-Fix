<div align="center">
  <h1>Nothing-Hotspot-Thermal-Fix</h1>
  <p>KernelSU module for Nothing Phone (2a) that prevents Wi-Fi Hotspot shutdown on skin thermal limits while keeping CPU and battery protection intact.</p>
</div>

<p align="center">
  <img src="https://img.shields.io/badge/Device-Nothing%20Phone%20(2a)-black?style=flat-square" alt="Nothing Phone (2a)">
  <img src="https://img.shields.io/badge/Root-KernelSU-orange?style=flat-square" alt="KernelSU">
</p>

## What It Does

Nothing OS's advance thermal mitigation (`/vendor/etc/advance_thermal_mitigation/atmc.json` and `atmc_ind.json`) triggers `"wifi_ap_temperature": 1` at thermal level 11/13, forcing the Wi-Fi Hotspot off when the skin temperature rises.

This module overlays those two files with `"wifi_ap_temperature"` removed while leaving all other thermal rules (`cpu`, `brightness`, `nr_nsa_disable`, `bg_killer`, and battery thresholds) untouched.

> [!WARNING]
> The bundled `atmc.json` and `atmc_ind.json` come from **Nothing Phone (2a)** firmware `2602251817` (`PacmanEEA` / `A142`, Android 16). The installer stops if the phone is a different model or its stock files are different.
>
> This check runs only during installation. Remove the module before a Nothing OS update, then install it again. Otherwise it hides the thermal files from the new firmware.

## Requirements

- Nothing Phone (2a) (`A142` / `PacmanEEA`) on Android 16 / Nothing OS
- [KernelSU](https://kernelsu.org/) or KernelSU-Next
- A [metamodule](https://kernelsu.org/guide/metamodule.html) that mounts module files, such as `meta-overlayfs`. KernelSU does not mount them itself. Without a metamodule, this module installs but has no effect.

## Package & Install

1. Build the module zip with Python 3.9 or later:
   ```sh
   python build.py
   ```
   Do not use `Compress-Archive` from Windows PowerShell 5.1. It writes backslashes in zip paths, and the module then installs without its files.
2. Install via **KernelSU Manager** (Modules → Install from storage) or ADB:
   ```bash
   adb push nothing-hotspot-thermal-fix-v1.0.0.zip /data/local/tmp/
   adb shell su -c "/data/adb/ksu/bin/ksud module install /data/local/tmp/nothing-hotspot-thermal-fix-v1.0.0.zip"
   ```
3. Reboot to mount the `/vendor` overlay.
4. Check that the module is active. Both files must show `0`:
   ```sh
   adb shell "grep -c wifi_ap_temperature /vendor/etc/advance_thermal_mitigation/atmc*.json"
   ```

To restore stock behavior, disable or remove the module in **KernelSU Manager**, then reboot.

## Donations

- [GitHub Sponsors](https://github.com/sponsors/NightMean)
- [Buy Me a Coffee](https://buymeacoffee.com/nightmean)
- [Ko-fi](https://ko-fi.com/nightmean)

## License

This project is licensed under the [MIT License](LICENSE). The bundled `atmc.json` and `atmc_ind.json` are modified Nothing OS firmware files, and the MIT License does not cover the original Nothing content.
