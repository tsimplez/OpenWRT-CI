#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

FEEDS_PATH="./feeds"
PACKAGE_PATH="./package"

#################### ----- 自定义 start ---------- ####################

## daed 处理
echo "openwrt-daede package versions:"
for PKG_FILE in $PACKAGE_PATH/openwrt-daede/{dae,daed,luci-app-daede}/Makefile; do
	if [ ! -f "$PKG_FILE" ]; then
		echo "Missing package Makefile: $PKG_FILE"
		exit 1
	fi
	grep -H -E '^PKG_(VERSION|RELEASE):=' "$PKG_FILE"
done

# daed 通过 UCI 默认关闭；honk 由上游 honk.uci-defaults 关闭首次启动的自启动。
SERVICE_CONFIG="$PACKAGE_PATH/openwrt-daede/daed/files/daed.config"
if [ ! -f "$SERVICE_CONFIG" ]; then
	echo "Missing service config: $SERVICE_CONFIG"
	exit 1
fi
sed -i "s/^[[:space:]]*option enabled .*/\toption enabled '0'/" "$SERVICE_CONFIG"
grep -q "^[[:space:]]*option enabled '0'$" "$SERVICE_CONFIG" \
	|| { echo "Failed to disable service by default: $SERVICE_CONFIG"; exit 1; }


# 新安装默认从 Lucky 官网下载最新 Beta 核心，并继续由插件自动匹配目标架构。
LUCKY_CONFIG="$PACKAGE_PATH/luci-app-lucky/luci-app-lucky/root/etc/config/lucky"
if [ ! -f "$LUCKY_CONFIG" ]; then
	echo "Missing Lucky config: $LUCKY_CONFIG"
	exit 1
fi

# Lucky core是单独下载到/usr/bin/Lucky的，不属于APK
# 将其保存在sysupgrade备份中，这样保留设置的升级就不会重新下载它
mkdir -p ./files/etc/uci-defaults
cat > ./files/etc/uci-defaults/99-sysupgrade-lucky <<'EOF'
#!/bin/sh
CONF=/etc/sysupgrade.conf
grep -qxF '/usr/bin/lucky' "$CONF" 2>/dev/null ||
	printf '%s\n' '/usr/bin/lucky' >> "$CONF"
exit 0
EOF
chmod 0755 ./files/etc/uci-defaults/99-sysupgrade-lucky

sed -i \
	-e "s/option mirror        'github'/option mirror        'r66666'/" \
	-e "s/option release_type  'stable'/option release_type  'beta'/" \
	"$LUCKY_CONFIG"

grep -q "option mirror        'r66666'" "$LUCKY_CONFIG" \
	&& grep -q "option release_type  'beta'" "$LUCKY_CONFIG" \
	|| { echo "Failed to configure Lucky Beta defaults"; exit 1; }

#################### ----- 自定义 end ---------- ####################

#修补命令统一入口：FIX <名称> <守卫目录> <命令...>
#守卫目录不存在时直接跳过，保证在 bash -e 下不中断
FIX() {
	local NAME=$1
	local GUARD=$2
	shift 2

	[ -d "$GUARD" ] || [ -f "$GUARD" ] || return 0

	echo " "
	if "$@"; then
		echo "$NAME has been fixed!"
	else
		echo "$NAME fix failed; continuing!"
	fi
}

#关闭GnuTLS的TPM2自动探测，避免引入未声明的TSS2依赖
GNUTLS_FILE="$FEEDS_PATH/packages/libs/gnutls/Makefile"
FIX "gnutls" "$GNUTLS_FILE" sed -i '/package.mk/a CONFIGURE_ARGS += --without-tpm2' "$GNUTLS_FILE"

#修改argon主题字体和颜色
ARGON_FILE="$PACKAGE_PATH/luci-theme-argon/luci-app-argon-config/root/etc/config/argon"
FIX "theme-argon" "$ARGON_FILE" sed -i "s/primary '.*'/primary '#31a1a1'/g; s/'0.2'/'0.5'/g; s/'none'/'bing'/g; s/'600'/'normal'/g" "$ARGON_FILE"

#修改aurora菜单式样
AURORA_PATH="$PACKAGE_PATH/luci-app-aurora-config/root/usr/share/aurora"
FIX "theme-aurora" "$AURORA_PATH" find "$AURORA_PATH" -type f -name '*.template' -exec sed -i \
	"s/nav_type '.*'/nav_type 'dropdown'/g; s/struct_radius_base '.*'/struct_radius_base '0.125rem'/g" {} +

#修改natmapt菜单位置
NATMAPT_FILE="$PACKAGE_PATH/luci-app-natmapt/root/usr/share/luci/menu.d/luci-app-natmap.json"
FIX "natmapt" "$NATMAPT_FILE" sed -i "s/network/services/g" "$NATMAPT_FILE"
