case "$API" in
  33|34|35|36|37) ;;
  *) abort "Requires Android 13 through 17" ;;
esac
case "$(getprop ro.product.device)" in
  merlin|merlinx|merlinnfc)
    family=merlinx
    night=313341d314ff508895fce5bb20b73a209cc7412b89aa390bbd63079a8f828318 ;;
  lancelot|galahad)
    family=lancelot
    night=3959acab9fcdf22b8c6561771ad07d536dd52bcc89f3dc46d6aec6d8d2bcf44e ;;
  *) abort "Requires Merlin or Lancelot" ;;
esac
ui_print "- Leicam 6.7 Mt6768 2.0.0 ($family, API $API)"
[ -f "$MODPATH/system/priv-app/Leica67/Leica67.apk" ] || abort "Incomplete extraction"
# Hide only the legacy MT6768 app while this module is mounted.
if [ -f /system/priv-app/LeicaCameraMT6768/LeicaCamera.apk ]; then
  REPLACE="/system/priv-app/LeicaCameraMT6768"
fi
# Overlay only known stock binaries. Already patched and unknown versions stay intact.
overlay_engine() {
  stock=$(sha256sum "/vendor/lib64/$1" 2>/dev/null)
  if [ "${stock%% *}" = "$2" ]; then
    mkdir -p "$MODPATH/system/vendor/lib64" || abort "Cannot create vendor overlay"
    cp "$MODPATH/engines/$3/$1" "$MODPATH/system/vendor/lib64/$1" || abort "Missing $1"
    ui_print "- Applied $1"
  else
    ui_print "- Keeping installed $1"
  fi
}
overlay_engine libmibokeh_mt6768.so 70c6abe8ee6df43570a620be9436ef796893f56c4eebacc7b737446bc53458b3 common
overlay_engine libarcsoft_supernight.so "$night" "$family"
rm -f "$MODPATH"/engines/*/*.so
set_perm_recursive "$MODPATH/system" 0 0 0755 0644
if [ -d "$MODPATH/system/vendor/lib64" ]; then
  set_perm_recursive "$MODPATH/system/vendor/lib64" 0 0 0755 0644 u:object_r:vendor_file:s0
fi
