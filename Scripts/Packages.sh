#!/bin/bash
set -eE
trap 'printf "Packages: failed at %s:%s (exit %s): %s\n" "${BASH_SOURCE[0]}" "$LINENO" "$?" "$BASH_COMMAND" >&2' ERR

#安装和更新软件包
UPDATE_PACKAGE() {
	local PKG_NAME=$1
	local PKG_REPO=$2
	local PKG_BRANCH=$3
	local PKG_SPECIAL=${4:-}
	local REPO_NAME=${PKG_REPO#*/}
	local REPO_PATH="./package/$REPO_NAME"
	local PKG_ALIASES=()
	read -r -a PKG_ALIASES <<< "${5:-}"
	# 包名、仓库名和第5个参数中的别名均按完整目录名匹配。
	local PKG_LIST=("$PKG_NAME" "$REPO_NAME" "${PKG_ALIASES[@]}")
	local NAME FOUND_DIRS DIR

	echo " "

	# 删除本地可能存在的不同名称的软件包
	for NAME in "${PKG_LIST[@]}"; do
		# 查找匹配的目录
		echo "Search directory: $NAME"
		FOUND_DIRS=$(find ./feeds/luci/ ./feeds/packages/ -mindepth 1 -maxdepth 3 \
			-type d -iname "$NAME" -prune -print)

		# 删除找到的目录
		if [ -n "$FOUND_DIRS" ]; then
			while read -r DIR; do
				rm -rf "$DIR"
				echo "Delete directory: $DIR"
			done <<< "$FOUND_DIRS"
		else
			echo "Not found directory: $NAME"
		fi
	done

	# 克隆 GitHub 仓库
	git clone --depth=1 --single-branch --branch "$PKG_BRANCH" "https://github.com/$PKG_REPO.git" "$REPO_PATH"

	# 处理克隆的仓库
	if [[ "$PKG_SPECIAL" == "pkg" ]]; then
		find $REPO_PATH/*/ -maxdepth 3 -type d -iname "*$PKG_NAME*" -prune -exec cp -rf {} ./package \;
		rm -rf $REPO_PATH
	fi
}

# 调用示例
# UPDATE_PACKAGE "OpenAppFilter" "destan19/OpenAppFilter" "master" "" "custom_name1 custom_name2"
# UPDATE_PACKAGE "open-app-filter" "destan19/OpenAppFilter" "master" "" "luci-app-appfilter oaf" 这样会把原有的open-app-filter，luci-app-appfilter，oaf相关组件删除，不会出现coremark错误。

# UPDATE_PACKAGE "包名" "项目地址" "项目分支" "pkg，可选，从大杂烩中单独提取包名插件"
#UPDATE_PACKAGE "argon" "sbwml/luci-theme-argon" "openwrt-25.12"
#UPDATE_PACKAGE "aurora" "eamonxg/luci-theme-aurora" "master"
#UPDATE_PACKAGE "aurora-config" "eamonxg/luci-app-aurora-config" "master"
#UPDATE_PACKAGE "fluent" "LazuliKao/luci-theme-fluent" "main"
#UPDATE_PACKAGE "footstrap" "VizzleTF/luci-theme-footstrap" "main"
#UPDATE_PACKAGE "kucat" "sirpdboy/luci-theme-kucat" "master"
#UPDATE_PACKAGE "kucat-config" "sirpdboy/luci-app-kucat-config" "master"
#UPDATE_PACKAGE "shadcn" "eamonxg/luci-theme-shadcn" "main"
UPDATE_PACKAGE "vantage" "anothaDev/luci-theme-vantage" "main"

#UPDATE_PACKAGE "momo" "nikkinikki-org/OpenWrt-momo" "main"
#UPDATE_PACKAGE "nikki" "nikkinikki-org/OpenWrt-nikki" "main"
#UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg"
#UPDATE_PACKAGE "passwall" "Openwrt-Passwall/openwrt-passwall" "main" "pkg"
#UPDATE_PACKAGE "passwall2" "Openwrt-Passwall/openwrt-passwall2" "main" "pkg"

# 磁盘管理器
# UPDATE_PACKAGE "easytier" "EasyTier/luci-app-easytier" "main"
# UPDATE_PACKAGE "qmodem" "FUjr/QModem" "main"
# UPDATE_PACKAGE "viking" "VIKINGYFY/packages" "main" "" "axonhub diskmanager gecoosac miniupnpd sing-box luci-app-homeproxy luci-app-timewol luci-app-upnp luci-app-wolplus luci-app-wolultra"

#UPDATE_PACKAGE "diskman" "sbwml/luci-app-diskman" "main"
#UPDATE_PACKAGE "mosdns" "sbwml/luci-app-mosdns" "v5" "" "v2dat"
#UPDATE_PACKAGE "openlist2" "sbwml/luci-app-openlist2" "main"
#UPDATE_PACKAGE "qbittorrent" "sbwml/luci-app-qbittorrent" "master" "" "qt6base qt6tools rblibtorrent"
UPDATE_PACKAGE "quickfile" "sbwml/luci-app-quickfile" "main"

#UPDATE_PACKAGE "ddns-go" "sirpdboy/luci-app-ddns-go" "main"
#UPDATE_PACKAGE "netspeedtest" "sirpdboy/netspeedtest" "main" "" "homebox ookla-speedtest"
#UPDATE_PACKAGE "netwizard" "sirpdboy/luci-app-netwizard" "main" # 网络设置向导
#UPDATE_PACKAGE "timecontrol" "sirpdboy/luci-app-timecontrol" "main"

#UPDATE_PACKAGE "natmapt" "muink/openwrt-natmapt" "master"
#UPDATE_PACKAGE "stuntman" "muink/openwrt-stuntman" "master"
#UPDATE_PACKAGE "luci-app-natmapt" "muink/luci-app-natmapt" "master"

#UPDATE_PACKAGE "airpi3000m-fancontrol" "LianXia233/luci-app-airpi3000m-fancontrol" "main"
#UPDATE_PACKAGE "chfs" "LianXia233/luci-app-chfs" "main"
#UPDATE_PACKAGE "fm350" "LianXia233/luci-app-fm350" "main"
#UPDATE_PACKAGE "h5000m-netmode" "LianXia233/luci-app-h5000m-netmode" "main"
#UPDATE_PACKAGE "mt5700" "LianXia233/luci-app-mt5700" "main"
#UPDATE_PACKAGE "mt5700m" "LianXia233/luci-app-mt5700m" "main"
#UPDATE_PACKAGE "netmonitor" "LianXia233/luci-app-netmonitor" "main"
#UPDATE_PACKAGE "qmodem-generic" "LianXia233/luci-app-qmodem-generic" "main"

#################### ----- 自定义 start ---------- ####################

# 同库不同作者
UPDATE_PACKAGE "diskman" "lisaac/luci-app-diskman" "master"

# 更新 26-6-3
#UPDATE_PACKAGE "quickfile-go" "home16668/luci-app-quickfile-go" "main"

# tb 新增两个
#UPDATE_PACKAGE "fancontrol" "rockjake/luci-app-fancontrol" "main"
#UPDATE_PACKAGE "gecoosac" "openwrt-fork/openwrt-gecoosac" "main"

#UPDATE_PACKAGE "qmodem" "FUjr/QModem" "main"
#UPDATE_PACKAGE "vnt2" "lmq8267/luci-app-vnt2" "main"
#UPDATE_PACKAGE "luci-app-pushbot" "zzsj0928/luci-app-pushbot" "master"
#UPDATE_PACKAGE "Lienol" "Lienol/openwrt-package" "main" "" "luci-app-fileassistant"

UPDATE_PACKAGE "luci-app-wechatpush" "tty228/luci-app-wechatpush" "master"
UPDATE_PACKAGE "luci-app-lanspeed" "qimaoww/luci-app-lanspeed" "master"
UPDATE_PACKAGE "destan19" "destan19/OpenAppFilter" "master" "" "luci-app-oaf oaf open-app-filter"

#UPDATE_PACKAGE "lucky" "gdy666/luci-app-lucky" "main"
#UPDATE_PACKAGE "luci-app-lucky" "sirpdboy/luci-app-lucky" "main"
UPDATE_PACKAGE "luci-app-lucky" "whzhni1/luci-app-lucky" "main"

#UPDATE_PACKAGE "luci-app-dae" "QiuSimons/luci-app-dae" "kix"
#UPDATE_PACKAGE "luci-app-daed" "QiuSimons/luci-app-daed" "kix"
# 同时移除 feeds 中的旧核心，避免其 daed/dae Makefile 覆盖此仓库的新版。
UPDATE_PACKAGE "luci-app-daede" "kenzok8/openwrt-daede" "main" "" "dae daed luci-app-daed vmlinux-btf"
#UPDATE_PACKAGE "luci-app-daed" "breeze303/luci-app-daed" "kix"

# honk 后端内嵌 doona，连同官方 LuCI 管理页一起编译。
bash "$GITHUB_WORKSPACE/.github/scripts/prepare-honk.sh"

#################### ----- 自定义 end ---------- ####################

# 迁移导入的包和包/提要后面的真实提要目录
MIGRATE_RUST_PACKAGE_HELPERS() {
	local makefile
	while IFS= read -r -d '' makefile; do
		if grep -Fq 'feeds/packages/lang/rust/rust-package.mk' "$makefile"; then
			# Dynamic Rust binaries also need the target libstd package.
			sed -i "s/\$(RUST_ARCH_DEPENDS)/\$(RUST_PKG_DEPENDS)/g" "$makefile"
			# In-tree sources with a lockfile but no vendor tree need registry access.
			if [[ -f ${makefile%/*}/src/Cargo.lock && ! -d ${makefile%/*}/src/vendor ]] && ! grep -q '^CARGO_PKG_ARGS' "$makefile"; then
				sed -i '/^include .*rust-package\.mk$/a CARGO_PKG_ARGS:=--locked' "$makefile"
			fi
			# quickfile's source tarball ships Cargo.lock without a vendor tree,
			# so let Cargo resolve the locked crates from the registry.
			if grep -Fq 'PKG_SOURCE:=quickfile-src-' "$makefile" && ! grep -q '^CARGO_PKG_ARGS' "$makefile"; then
				sed -i '/^include .*rust-package\.mk$/a CARGO_PKG_ARGS:=--locked' "$makefile"
			fi
		fi
		sed -i \
			-e "s|\$(TOPDIR)/feeds/packages/lang/rust/rust-package.mk|\$(TOPDIR)/include/rust-package.mk|g" \
			-e "s|\$(TOPDIR)/feeds/packages/lang/rust/rust-host-build.mk|\$(TOPDIR)/include/rust-host-build.mk|g" \
			-e "s|\$(TOPDIR)/feeds/packages/lang/rust/rust-values.mk|\$(TOPDIR)/include/rust-values.mk|g" \
			-e '/^PKG_BUILD_DEPENDS:=rust\/host$/d' \
			-e 's|^PKG_BUILD_DEPENDS:=rust/host[[:blank:]]\+|PKG_BUILD_DEPENDS:=|' \
			"$makefile"
	done < <(find ./package ./feeds -type f -name Makefile -exec grep -lZF \
		-e 'feeds/packages/lang/rust/' -e 'PKG_BUILD_DEPENDS:=rust/host' {} +)
}
MIGRATE_RUST_PACKAGE_HELPERS

#更新软件包版本
UPDATE_VERSION() {
	local PKG_NAME=$1
	local PKG_MARK=${2:-false}
	local PKG_FILES=$(find ./package/ ./feeds/packages/ -maxdepth 3 -type f -wholename "*/$PKG_NAME/Makefile")

	if [ -z "$PKG_FILES" ]; then
		echo "$PKG_NAME not found!"
		return
	fi

	echo -e "\n$PKG_NAME version update has started!"

	for PKG_FILE in $PKG_FILES; do
		local PKG_REPO=$(grep -Po "PKG_SOURCE_URL:=https://.*github.com/\K[^/]+/[^/]+(?=.*)" $PKG_FILE)
		local PKG_TAG=$(curl -sL "https://api.github.com/repos/$PKG_REPO/releases" | jq -r "map(select(.prerelease == $PKG_MARK)) | first | .tag_name")

		local OLD_VER=$(grep -Po "PKG_VERSION:=\K.*" "$PKG_FILE")
		local OLD_URL=$(grep -Po "PKG_SOURCE_URL:=\K.*" "$PKG_FILE")
		local OLD_FILE=$(grep -Po "PKG_SOURCE:=\K.*" "$PKG_FILE")
		local OLD_HASH=$(grep -Po "PKG_HASH:=\K.*" "$PKG_FILE")

		local PKG_URL=$([[ "$OLD_URL" == *"releases"* ]] && echo "${OLD_URL%/}/$OLD_FILE" || echo "${OLD_URL%/}")

		local NEW_VER=$(echo $PKG_TAG | sed -E 's/[^0-9]+/\./g; s/^\.|\.$//g')
		local NEW_URL=$(echo $PKG_URL | sed "s/\$(PKG_VERSION)/$NEW_VER/g; s/\$(PKG_NAME)/$PKG_NAME/g")
		local NEW_HASH=$(curl -sL "$NEW_URL" | sha256sum | cut -d ' ' -f 1)

		echo "old version: $OLD_VER $OLD_HASH"
		echo "new version: $NEW_VER $NEW_HASH"

		if [[ "$NEW_VER" =~ ^[0-9].* ]] && dpkg --compare-versions "$OLD_VER" lt "$NEW_VER"; then
			sed -i "s/PKG_VERSION:=.*/PKG_VERSION:=$NEW_VER/g" "$PKG_FILE"
			sed -i "s/PKG_HASH:=.*/PKG_HASH:=$NEW_HASH/g" "$PKG_FILE"
			echo "$PKG_FILE version has been updated!"
		else
			echo "$PKG_FILE version is already the latest!"
		fi
	done
}

#UPDATE_VERSION "软件包名" "测试版，true，可选，默认为否"
#UPDATE_VERSION "sing-box"

#引入私有扩展脚本
if [ -f "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh" ]; then
	source "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh"
fi

#删除官方的默认插件
#rm -rf ../feeds/luci/applications/luci-app-{passwall*,mosdns,dockerman,dae*,bypass*}
#rm -rf ../feeds/packages/net/{v2ray-geodata,dae*}
#cp -r $GITHUB_WORKSPACE/package/* ./
