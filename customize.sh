# Sourced by the KernelSU installer after it extracts the module to $MODPATH.
# The bundled files replace whole stock files, so install them only where the
# stock files are the exact versions they were made from.

CONFIG_DIR=/vendor/etc/advance_thermal_mitigation

check_stock_config() {
  local live="$CONFIG_DIR/$1"
  local bundled="$MODPATH/system$CONFIG_DIR/$1"

  [ -f "$bundled" ] || abort "! Broken module zip: $1 is missing."
  [ -f "$live" ] || abort "! $live not found. This firmware is not supported."

  # On a reinstall, the mounted module already hides the stock file.
  cmp -s "$live" "$bundled" && return 0

  [ "$(md5sum < "$live" | cut -d' ' -f1)" = "$2" ] && return 0

  ui_print "! $1 does not match the supported stock version."
  ui_print "! If another version of this module is active, remove it,"
  ui_print "! reboot, and install again."
  abort "! Otherwise, this firmware is not supported."
}

DEVICE="$(getprop ro.product.device)"
[ "$DEVICE" = "Pacman" ] || abort "! This module supports only Nothing Phone (2a) (Pacman). Found: $DEVICE"

# Checksums of the stock files from PacmanEEA firmware 2602251817.
check_stock_config atmc.json 1d7228e2e2420602c272476f2c154eb9
check_stock_config atmc_ind.json 58021aa93e5f32c5d36dff464dba2af8

ui_print "- Device and firmware check passed"
