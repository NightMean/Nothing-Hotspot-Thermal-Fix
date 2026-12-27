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

At boot, this module mounts copies of those two files with `"wifi_ap_temperature"` removed over the stock files, while leaving all other thermal rules (`cpu`, `brightness`, `nr_nsa_disable`, `bg_killer`, and battery thresholds) untouched.

> [!WARNING]
> The bundled `atmc.json` and `atmc_ind.json` come from **Nothing Phone (2a)** firmware `2602251817` (`PacmanEEA` / `A142`, Android 16). The installer stops if the phone is a different model or its stock files are different.
>
> The module checks the stock files again at each boot. If a Nothing OS update changes them, the module stays inactive and the new stock files are used.

## Requirements

- Nothing Phone (2a) (`A142` / `PacmanEEA`) on Android 16 / Nothing OS
- [KernelSU](https://kernelsu.org/) or KernelSU-Next. A metamodule is not necessary.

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
3. In **KernelSU Manager**, show system apps, open `com.nothing.proxy`, select the **Custom** profile and turn off **Umount modules**. Do not grant it superuser access. This is Nothing's thermal app. With the setting on, which is the default, ReZygisk removes the module files from the app, and the module has no effect.
4. Reboot the phone.
5. Unlock the phone, wait one minute, then read the status:
   ```sh
   adb shell su -c "cat /data/adb/modules/nothing_hotspot_thermal_fix/status.txt"
   ```

   | Status | Meaning |
   |---|---|
   | `active` | The thermal app sees the module files. |
   | `blocked` | The files are mounted, but the thermal app still sees the stock files. Do step 3 again. |
   | `inactive` | The files are not mounted. The text gives the cause. |
   | `unknown` | The thermal app did not start, so the module could not check it. |
   | `pending` | The check is not complete. Read the status again later. |

Nothing OS can also download a newer thermal policy, which replaces these files while it is in use. This module does not change downloaded policies.

To restore stock behavior, disable or remove the module in **KernelSU Manager**, then reboot.

## Support this project

<p align="center"><sub><sub>
  <a href="https://github.com/sponsors/NightMean"><img src="https://raw.githubusercontent.com/NightMean/NightMean/main/assets/sponsors/sponsor-github.png" width="184" height="37" alt="Sponsor NightMean on GitHub"></a>
  <a href="https://www.buymeacoffee.com/nightmean"><img src="https://raw.githubusercontent.com/NightMean/NightMean/main/assets/sponsors/sponsor-buy-me-a-coffee.png" width="132" height="37" alt="Buy me a coffee"></a>
  <a href="https://ko-fi.com/nightmean"><img src="https://raw.githubusercontent.com/NightMean/NightMean/main/assets/sponsors/sponsor-ko-fi.png" width="184" height="37" alt="Support me on Ko-fi"></a>
</sub></sub></p>

## License

This project is licensed under the [MIT License](LICENSE). The bundled `atmc.json` and `atmc_ind.json` are modified Nothing OS firmware files, and the MIT License does not cover the original Nothing content.
