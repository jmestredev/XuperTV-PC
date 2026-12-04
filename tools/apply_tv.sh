#!/system/bin/sh
# Inyecta el perfil de TV (feature android.hardware.type.television) en el
# sistema de Android mediante un bind-mount. Requiere root (adb root).
set -e
D=/data/local/tmp/tvperms
if mount | grep -q "on /system/etc/permissions "; then
    echo "ya montado"
    exit 0
fi
rm -rf $D
mkdir -p $D
cp -a /system/etc/permissions/. $D/
cat > $D/tv_profile.xml <<'EOF'
<?xml version="1.0" encoding="utf-8"?>
<permissions>
    <feature name="android.hardware.type.television" />
</permissions>
EOF
chmod 644 $D/tv_profile.xml
chcon -R u:object_r:system_file:s0 $D 2>/dev/null || true
mount --bind $D /system/etc/permissions
echo "perfil TV montado"
