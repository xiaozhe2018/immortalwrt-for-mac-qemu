#!/bin/bash

# ImmortalWrt启动脚本（带代理端口转发）
# 用于学习和测试科学上网配置

IMAGE_FILE="immortalwrt-24.10.0-armsr-armv8-generic-squashfs-combined-efi.qcow2"

echo "正在启动ImmortalWrt虚拟机（带科学上网端口）..."
echo "=========================================="
echo "端口映射："
echo "  Web界面:    http://localhost:8888"
echo "  SSH:        ssh root@localhost -p 2222"
echo "  HTTP代理:   localhost:7890"
echo "  SOCKS5代理: localhost:7891"
echo "=========================================="
echo ""

# 启动虚拟机，添加常用代理端口转发
qemu-system-aarch64 \
  -machine virt \
  -cpu cortex-a72 \
  -accel hvf \
  -m 2048M \
  -smp 4 \
  -bios /opt/homebrew/share/qemu/edk2-aarch64-code.fd \
  -drive file="$IMAGE_FILE",format=qcow2,if=virtio \
  -device virtio-net-pci,netdev=net0 \
  -netdev user,id=net0,\
hostfwd=tcp::8888-:80,\
hostfwd=tcp::8443-:443,\
hostfwd=tcp::2222-:22,\
hostfwd=tcp::1041-:1041,\
hostfwd=tcp::1070-:1070,\
hostfwd=tcp::7890-:7890,\
hostfwd=tcp::7891-:7891,\
hostfwd=tcp::9090-:9090 \
  -nographic &

QEMU_PID=$!
echo ""
echo "✅ 虚拟机已启动 (PID: $QEMU_PID)"
echo ""
echo "等待系统启动（约2分钟）..."

for i in {1..120}; do
    sleep 1
    if [ $((i % 20)) -eq 0 ]; then
        echo "  已等待 $i 秒..."
    fi
done

echo ""
echo "=========================================="
echo "✅ 系统启动完成！"
echo ""
echo "🌐 访问Web界面: http://localhost:8888"
echo "   用户名: root"
echo "   密码: 123456 (您设置的密码)"
echo ""
echo "📚 学习步骤："
echo "   1. 登录Web界面"
echo "   2. System → Software → Update lists"
echo "   3. 搜索: passwall"
echo "   4. 安装 luci-app-passwall"
echo "   5. Services → PassWall 开始配置"
echo ""
echo "🛑 停止虚拟机: pkill -9 qemu-system-aarch64"
echo "=========================================="

