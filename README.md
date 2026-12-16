# Nothing-Hotspot-Thermal-Fix

Personal KernelSU module for **Nothing Phone (2a)** (Android 16 / Nothing OS) that prevents the system from shutting off Wi-Fi Hotspot when skin temperature reaches thermal mitigation level 11/13, while keeping CPU, GPU, brightness, and battery thermal limits intact.

## What It Changes

Overlays `/vendor/etc/advance_thermal_mitigation/atmc.json` and `/vendor/etc/advance_thermal_mitigation/atmc_ind.json` with `"wifi_ap_temperature": 1` removed. All other thermal mitigation rules (`cpu`, `brightness`, `nr_nsa_disable`, `bg_killer`, battery thresholds) remain unchanged.

> **Device-specific:** This repo contains the static `atmc.json` / `atmc_ind.json` pulled from a Nothing Phone (2a) (`PacmanEEA` / `A142`). Do not flash these files directly onto a different phone model or firmware.

## Package & Install

1. Zip the module contents (`module.prop` and `system/`):
   ```powershell
   Compress-Archive -Path module.prop, system -DestinationPath nothing-hotspot-thermal-fix-v1.0.0.zip -Force
   ```
2. Install via **KernelSU Manager** (Modules → Install from storage) or via ADB:
   ```shell
   adb push nothing-hotspot-thermal-fix-v1.0.0.zip /data/local/tmp/
   adb shell su -c "/data/adb/ksu/bin/ksud module install /data/local/tmp/nothing-hotspot-thermal-fix-v1.0.0.zip"
   ```
3. Reboot to mount the `/vendor` overlay. Disable or remove the module in **KernelSU Manager** anytime to restore stock behavior.
