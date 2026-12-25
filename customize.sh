# Sourced by the KernelSU installer after it extracts the module to $MODPATH.
# The bundled files replace whole stock files, so install them only where the
# stock files are the exact versions they were made from.

[ -f "$MODPATH/stock-config.sh" ] || abort "! Broken module zip: stock-config.sh is missing."
. "$MODPATH/stock-config.sh"

check_stock_config() {
  local live="$CONFIG_DIR/$1"
  local bundled="$MODPATH/config/$1"

  [ -f "$bundled" ] || abort "! Broken module zip: $1 is missing."
  [ -f "$live" ] || abort "! $live not found. This firmware is not supported."

  # On a reinstall, the mounted module already hides the stock file.
  cmp -s "$live" "$bundled" && return 0
  is_stock "$1" && return 0

  ui_print "! $1 does not match the supported stock version."
  ui_print "! If another version of this module is active, remove it,"
  ui_print "! reboot, and install again."
  abort "! Otherwise, this firmware is not supported."
}

DEVICE="$(getprop ro.product.device)"
[ "$DEVICE" = "Pacman" ] || abort "! This module supports only Nothing Phone (2a) (Pacman). Found: $DEVICE"

for name in $CONFIG_FILES; do
  check_stock_config "$name"
done

ui_print "- Device and firmware check passed"
