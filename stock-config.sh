# Shared by customize.sh and post-fs-data.sh.

CONFIG_DIR=/vendor/etc/advance_thermal_mitigation
CONFIG_FILES="atmc.json atmc_ind.json"

# Checksums of the stock files from PacmanEEA firmware 2602251817.
stock_md5() {
  case "$1" in
    atmc.json) echo 1d7228e2e2420602c272476f2c154eb9 ;;
    atmc_ind.json) echo 58021aa93e5f32c5d36dff464dba2af8 ;;
  esac
}

is_stock() {
  [ "$(md5sum < "$CONFIG_DIR/$1" | cut -d' ' -f1)" = "$(stock_md5 "$1")" ]
}
