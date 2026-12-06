#!/bin/bash
# DIY脚本
# https://github.com/P3TERX/Actions-OpenWrt
# 文件名: diy-part1.sh
# 功能说明: OpenWrt DIY脚本第1部分（更新feeds之前）
# 版权: (c) 2019-2024 P3TERX <https://p3terx.com>
# 基于 MIT 开源协议，详见 /LICENSE

# 取消注释一个源
# sed -i 's/^#\(.*helloworld\)/\1/' feeds.conf.default

# 添加第三方 feed 源（small-package 包含 openclash/passwall/ssr-plus 等常用插件）
echo 'src-git smpackage https://github.com/kenzok8/small-package' >> feeds.conf.default
# 添加第三方源，iStore 应用商店，编译时包名输入 luci-app-store
echo 'src-git store https://github.com/linkease/istore.git;main' >> feeds.conf.default


# OpenClash代理
# git clone --depth 1 https://github.com/vernesong/OpenClash.git OpenClash

# turboacc网络加速（需要用户在页面选择 luci-app-turboacc 后，由编译脚本自动执行，此处不再无条件运行）
# curl -sSL https://raw.githubusercontent.com/mufeng05/turboacc/main/add_turboacc.sh -o add_turboacc.sh && bash add_turboacc.sh

# 调试
# sed -i 's|src-git-full openstick https://github.com/lkiuyu/openstick-feeds.git|src-git-full openstick https://github.com/xuxin1955/openstick-feeds|g' feeds.conf.default


# ===== Lock feeds to verified-good versions (2026-07-25 build) =====
# Latest feeds upgraded glib2 to 2.88.1 and removed libffi -> build fails.
# Lock packages/luci to the commits that produced a successful ufi001c build.
sed -i 's|src-git packages https://github.com/immortalwrt/packages.git|src-git packages https://github.com/immortalwrt/packages.git^1adc48b0dbbfc374ecd584c9a9226f9e3fc00f6a|' feeds.conf.default 2>/dev/null || true
sed -i 's|src-git packages https://github.com/openwrt/packages.git|src-git packages https://github.com/immortalwrt/packages.git^1adc48b0dbbfc374ecd584c9a9226f9e3fc00f6a|' feeds.conf.default 2>/dev/null || true
sed -i 's|src-git luci https://github.com/immortalwrt/luci.git|src-git luci https://github.com/immortalwrt/luci.git^cc320be2afbc7118332fa1d746863fe243c1aa64|' feeds.conf.default 2>/dev/null || true
echo "=== locked feeds ==="
grep -E 'src-git.*(packages|luci)' feeds.conf.default || true
