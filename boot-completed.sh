#!/system/bin/sh
# Checks the files that Nothing's thermal app sees. A correct mount is not enough:
# KernelSU and ReZygisk remove module mounts from each app that has "Umount
# modules" on, and that is the default for system apps too.

MODDIR="${0%/*}"
THERMAL_APP=com.nothing.proxy
WAIT_SECONDS=60

. "$MODDIR/common.sh"

# Keep the cause that post-fs-data.sh reported.
grep -q '^inactive' "$MODDIR/status.txt" && exit 0

waited=0
until pid="$(/system/bin/pidof -s "$THERMAL_APP")"; do
  if [ "$waited" -ge "$WAIT_SECONDS" ]; then
    report "unknown: files mounted, but $THERMAL_APP did not start"
    exit 1
  fi
  sleep 1
  waited=$((waited + 1))
done

for name in $CONFIG_FILES; do
  if ! cmp -s "/proc/$pid/root$CONFIG_DIR/$name" "$MODDIR/config/$name"; then
    report "blocked: $THERMAL_APP does not see the module files. In KernelSU, turn off \"Umount modules\" for $THERMAL_APP, then reboot"
    exit 1
  fi
done

report "active: $THERMAL_APP sees the module files"
