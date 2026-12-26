#!/system/bin/sh
# Bind-mounts the bundled configs over the stock files before Zygote starts.
# The module mounts them itself because KernelSU needs a metamodule for a
# system/ folder, and gives vendor files the label vendor_file. Nothing's thermal
# app cannot read that label, and then runs with no thermal rules at all.

MODDIR="${0%/*}"
KSUD=/data/adb/ksud
STOCK_LABEL=u:object_r:vendor_configs_file:s0
MOUNTED=""

. "$MODDIR/common.sh"

stop_inactive() {
  for name in $MOUNTED; do
    umount "$CONFIG_DIR/$name"
  done
  report "inactive: $1"
  exit 1
}

# Check and prepare every file before the first mount.
for name in $CONFIG_FILES; do
  live="$CONFIG_DIR/$name"
  bundled="$MODDIR/config/$name"

  [ -s "$bundled" ] || stop_inactive "$bundled is missing or empty"
  # A soft reboot runs this script again while the files are still mounted.
  cmp -s "$live" "$bundled" && continue
  # A system update can change the stock files. Do not hide the new ones.
  is_stock "$name" || stop_inactive "$live is not the supported stock version"
  chown 0:0 "$bundled" && chmod 0644 "$bundled" && chcon "$STOCK_LABEL" "$bundled" ||
    stop_inactive "cannot set the owner, mode or SELinux label of $bundled"
done

for name in $CONFIG_FILES; do
  cmp -s "$CONFIG_DIR/$name" "$MODDIR/config/$name" && continue
  mount -o bind "$MODDIR/config/$name" "$CONFIG_DIR/$name" ||
    stop_inactive "cannot mount $CONFIG_DIR/$name"
  MOUNTED="$MOUNTED $name"
done

# Let KernelSU hide the mounts from apps that it unmounts modules for. Older ksud
# versions lack this. The mounts work without it, so a failure is only logged.
for name in $CONFIG_FILES; do
  "$KSUD" kernel umount add "$CONFIG_DIR/$name" --flags 2 > /dev/null 2>&1 ||
    log -t NothingHotspotFix "cannot add $CONFIG_DIR/$name to the KernelSU umount list"
done
"$KSUD" kernel notify-module-mounted > /dev/null 2>&1

# boot-completed.sh replaces this when it has checked the thermal app.
report "pending: files mounted, thermal app not checked yet"
