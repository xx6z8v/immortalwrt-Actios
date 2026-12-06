#!/bin/bash
# DIY脚本
# https://github.com/P3TERX/Actions-OpenWrt
# 文件名: diy-part2.sh
# 功能说明: OpenWrt DIY脚本第2部分（更新feeds之后）
# 版权: (c) 2019-2024 P3TERX <https://p3terx.com>
# 基于 MIT 开源协议，详见 /LICENSE

# 修改默认IP地址
#sed -i 's/192.168.1.1/192.168.100.1/g' package/base-files/files/bin/config_generate


# 修改默认主题为 argon（路径不存在时跳过，不中断编译）
sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile 2>/dev/null || true

# 启用 IPv4 策略路由（直接写入内核 platform config，绕过 make defconfig 的依赖检查）
# CONFIG_KERNEL_IP_ADVANCED_ROUTER 在 OpenWrt Config.in 中无对应 wrapper，必须用此方式
#for cfg in target/linux/msm89xx/config-*; do
#  grep -q 'CONFIG_IP_ADVANCED_ROUTER' "$cfg" || echo 'CONFIG_IP_ADVANCED_ROUTER=y' >> "$cfg"
#  grep -q 'CONFIG_IP_MULTIPLE_TABLES' "$cfg" || echo 'CONFIG_IP_MULTIPLE_TABLES=y' >> "$cfg"
#done


# 临时添加的插件
# git clone https://github.com/lkiuyu/luci-app-cpu-perf package/luci-app-cpu-perf
# git clone https://github.com/lkiuyu/luci-app-cpu-status package/luci-app-cpu-status
# git clone https://github.com/gSpotx2f/luci-app-cpu-status-mini package/luci-app-cpu-status-mini
# git clone https://github.com/lkiuyu/luci-app-temp-status package/luci-app-temp-status
# git clone https://github.com/lkiuyu/DbusSmsForwardCPlus package/DbusSmsForwardCPlus


# ===== Remove broken glib2 (missing libffi.so.8) to fix build =====
# glib2 2.88.1 from feeds requires libffi which is absent in this repo's feeds.
# Remove glib2 Makefile so defconfig cannot select/build it.
rm -f feeds/packages/libs/glib2/Makefile 2>/dev/null || true
# Remove only smpackage Makefiles that depend on glib2
for f in feeds/smpackage/*/Makefile; do
  [ -e "$f" ] || continue
  grep -q 'glib2' "$f" 2>/dev/null && rm -f "$f"
done

# ===== Enable MSM8916 WCNSS Bluetooth (for 410 dongles) =====
# msm8916.dtsi already has wcnss-bt node; only kernel config is needed.
# NOTE: Do NOT enable BT_HCIUART - it pulls in NEW dependencies (H4/NOKIA/etc)
# that break non-interactive syncconfig. WCNSS BT uses BT_QCOMSMD instead.
for cfg in target/linux/msm89xx/config-*; do
  for opt in \
    'CONFIG_BT=y' \
    'CONFIG_BT_BREDR=y' \
    'CONFIG_BT_LE=y' \
    'CONFIG_BT_QCOMSMD=y' \
    'CONFIG_BT_RFCOMM=y' \
    'CONFIG_BT_RFCOMM_TTY=y' \
    'CONFIG_BT_BNEP=y' \
    'CONFIG_BT_BNEP_MC_FILTER=y' \
    'CONFIG_BT_BNEP_PROTO_FILTER=y' \
    'CONFIG_BT_HIDP=y' \
    'CONFIG_BT_QCA=y'; do
    key=$(echo "$opt" | cut -d= -f1)
    sed -i "/^# ${key} is not set/d; /^${key}=/d" "$cfg"
    echo "$opt" >> "$cfg"
  done
done
echo "=== Bluetooth kernel config added ==="
grep -h 'CONFIG_BT' target/linux/msm89xx/config-* | sort -u
