# ImmortalWrt虚拟机部署教程

> 本教程将手把手教您在Mac上通过QEMU虚拟机运行ImmortalWrt软路由系统，并配置PassWall实现科学上网。

## 教程目标

完成本教程后，你可以实现：
- Mac电脑通过虚拟机科学上网
- 手机连接Mac热点后科学上网
- 访问Google、TikTok等国际网站

**难度**: 中等  
**预计时间**: 30-45分钟  
**适用系统**: macOS (Apple Silicon 或 Intel)

---

## 前置准备

### 1. 系统要求

- macOS系统（推荐 12.0 以上版本）
- Apple Silicon Mac（M1/M2/M3）或 Intel Mac
- 至少 4GB 可用内存
- 至少 2GB 可用磁盘空间

### 2. 安装必要软件

打开终端（应用程序 → 实用工具 → 终端），执行：

```bash
# 安装Homebrew（如已安装可跳过）
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 安装QEMU虚拟机
brew install qemu
```

等待安装完成

### 3. 准备代理节点信息

你需要一个可用的代理节点，支持的协议包括：
- Trojan
- Shadowsocks
- VMess
- Hysteria2
- 等其他常见协议

本教程以Trojan节点为例，请先记录好以下信息：
```
服务器地址: 例如 your-server.example.com 或 IP地址
端口: 例如 443 或其他端口
密码: 您的节点密码
TLS设置: SNI域名（例如 example.com）
```

---

## Step 1: 下载ImmortalWrt镜像

### 1.1 选择正确的镜像版本

根据你的Mac类型选择：

| Mac类型 | 镜像文件名 | 大小 |
|---------|-----------|------|
| **Apple Silicon** (M1/M2/M3) | `immortalwrt-xxx-armsr-armv8-generic-squashfs-combined-efi.qcow` | ~156MB |
| **Intel Mac** | `immortalwrt-xxx-x86-64-generic-squashfs-combined-efi.qcow` | ~156MB |

注意：必须下载完整版（大约156MB），精简版没有Web界面！

### 1.2 下载镜像

访问 ImmortalWrt 官方下载页面：
```
https://downloads.immortalwrt.org/releases/
```

或使用命令行下载（Apple Silicon示例）：
```bash
# 创建工作目录
mkdir -p ~/immortalwrt
cd ~/immortalwrt

# 下载ARM版本镜像（Apple Silicon 精简版）
curl -O https://downloads.immortalwrt.org/releases/24.10/targets/armsr/armv8/immortalwrt-24.10.0-armsr-armv8-generic-squashfs-combined-efi.qcow
```

下载完成后检查：
```bash
ls -lh *.qcow2
# 应显示约156MB的文件
```

---

## Step 2: 使用启动脚本

### 2.1 获取启动脚本

我们已经准备好了启动脚本，根据你的Mac类型选择对应版本：

Apple Silicon Mac (M1/M2/M3) 启动脚本：
```bash
#!/bin/bash

echo "启动 ImmortalWrt 虚拟机..."

# 镜像文件名（根据实际下载的文件名修改）
IMAGE="immortalwrt-24.10.0-armsr-armv8-generic-squashfs-combined-efi.qcow"

# 检查镜像是否存在
if [ ! -f "$IMAGE" ]; then
    echo "错误: 找不到镜像文件 $IMAGE"
    echo "请检查镜像文件名是否正确"
    exit 1
fi

echo "找到镜像文件: $IMAGE"
echo "正在启动虚拟机..."
echo ""
echo "访问方式："
echo "   Web界面: http://localhost:8888"
echo "   SSH: ssh root@localhost -p 2222"
echo "   Socks5代理: localhost:7890"
echo ""

# 启动虚拟机
qemu-system-aarch64 \
    -M virt \
    -cpu cortex-a57 \
    -smp 2 \
    -m 512M \
    -nographic \
    -bios /opt/homebrew/share/qemu/edk2-aarch64-code.fd \
    -drive file="$IMAGE",if=virtio,format=qcow2 \
    -netdev user,id=net0,hostfwd=tcp::8888-:80,hostfwd=tcp::2222-:22,hostfwd=tcp::7890-:7890,hostfwd=tcp::7891-:7891 \
    -device virtio-net-pci,netdev=net0
```

Intel Mac 启动脚本：
```bash
#!/bin/bash

echo "启动 ImmortalWrt 虚拟机..."

# 镜像文件名（根据实际下载的文件名修改）
IMAGE="immortalwrt-24.10.0-x86-64-generic-squashfs-combined-efi.qcow"

# 检查镜像是否存在
if [ ! -f "$IMAGE" ]; then
    echo "错误: 找不到镜像文件 $IMAGE"
    echo "请检查镜像文件名是否正确"
    exit 1
fi

echo "找到镜像文件: $IMAGE"
echo "正在启动虚拟机..."

# 启动虚拟机（Intel版本）
qemu-system-x86_64 \
    -M q35 \
    -cpu host \
    -smp 2 \
    -m 512M \
    -nographic \
    -bios /opt/homebrew/share/qemu/edk2-x86_64-code.fd \
    -drive file="$IMAGE",if=virtio,format=qcow2 \
    -netdev user,id=net0,hostfwd=tcp::8888-:80,hostfwd=tcp::2222-:22,hostfwd=tcp::7890-:7890 \
    -device virtio-net-pci,netdev=net0
```

### 2.2 使用方法

将上述脚本内容保存为 `start-with-proxy.sh`，然后执行：

```bash
cd ~/immortalwrt

# 添加执行权限
chmod +x start-with-proxy.sh

# 启动虚拟机
./start-with-proxy.sh
```

启动成功后的输出：

你会看到类似以下内容：
```
启动 ImmortalWrt 虚拟机...
找到镜像文件: immortalwrt-24.10.0-armsr-armv8-generic-squashfs-combined-efi.qcow
正在启动虚拟机...

访问方式：
   Web界面: http://localhost:8888
   SSH: ssh root@localhost -p 2222
   Socks5代理: localhost:7890
```

等待约1-2分钟，看到下面这行提示就说明启动完成了：
```
Please press Enter to activate this console.
```

注意：先不要按Enter，保持终端运行，继续下一步操作。

---

## Step 3: 访问Web管理界面

### 3.1 打开浏览器

保持虚拟机运行，打开新的终端窗口（Command + T），访问：

```
http://localhost:8888
```

或在浏览器地址栏输入 `localhost:8888`

### 3.2 首次登录

- 用户名: `root`
- 密码: 空（直接点登录）

首次登录后，建议立即设置密码：
- 点击 系统 → 管理权 → 修改密码

成功登录后就能看到ImmortalWrt的管理界面了。

---

## Step 4: 配置PassWall（核心步骤）

### 4.1 进入PassWall界面

在Web界面中：
```
服务 → PassWall → 节点列表
```

### 4.2 添加代理节点

点击"添加"按钮，填写节点信息：

基础配置：
```
类型: Sing-Box
备注: 德国节点（可自定义）
协议: Trojan
地址: your-server.example.com    # 改成你的节点地址
端口: 443                         # 改成你的节点端口
密码: 你的节点密码
```

关键配置（Trojan必须要设置）：

向下滚动，找到TLS设置区域：

```
TLS: 勾选启用（必须！）
allow_insecure (跳过证书验证): 勾选启用（必须！）
TLS Server Name (SNI): example.com  # 改成你的SNI域名
```

点击"保存并应用"。

### 4.3 基本设置

点击"基本设置"标签：

```
主开关: 启用
TCP节点: 选择刚才添加的"德国节点"
运行模式: GFWlist模式（智能分流）
```

重要：找到 Socks 服务器设置：
```
Socks 服务器: 启用
端口: 7890 (默认)
TCP节点Socks本机监听: 取消勾选（重要！）
```

点击"保存并应用"。

### 4.4 验证配置

点击"日志"标签，查看是否有错误信息。

正常情况下应该看到类似：
```
[Sing-Box] Started successfully
```

---

## Step 5: Mac电脑使用代理

### 5.1 配置系统代理

打开系统设置：
```
系统设置（System Settings）
→ 网络（Network）
→ 点击当前使用的网络（Wi-Fi 或以太网）
→ 详细信息（Details）
→ 代理（Proxies）
```

配置SOCKS代理：
```
勾选 SOCKS Proxy

SOCKS proxy server: localhost
Port: 7890
```

点击"好"保存。

### 5.2 测试访问

打开浏览器访问：
```
https://www.google.com
https://ipinfo.io
```

如果成功，`ipinfo.io` 应该显示你代理节点的IP地址（比如德国IP）。

---

## Step 6: 手机科学上网（可选）

### 6.1 为什么需要额外配置？

- PassWall提供的是 Socks5代理
- iPhone/Android手机的手动代理只支持 HTTP代理
- 需要用 `privoxy` 转换协议

### 6.2 安装并配置privoxy

新建终端窗口，执行：

```bash
# 安装privoxy
brew install privoxy

# 配置privoxy
echo "listen-address  0.0.0.0:18118" >> /opt/homebrew/etc/privoxy/config
echo "forward-socks5 / localhost:7890 ." >> /opt/homebrew/etc/privoxy/config

# 启动privoxy
/opt/homebrew/opt/privoxy/sbin/privoxy /opt/homebrew/etc/privoxy/config
```

看到 `Privoxy started` 表示成功。

### 6.3 开启Mac热点

```
系统设置（System Settings）
→ 共享（Sharing）  
→ 互联网共享（Internet Sharing）
→ 勾选启用
```

Mac会创建一个Wi-Fi热点（通常名为"您的Mac名称"）。

### 6.4 手机配置

iPhone用户：
```
设置 → Wi-Fi → 连接Mac热点 → 点击 (i) 图标
→ 配置代理 → 手动

服务器: 192.168.2.1
端口: 18118

保存
```

Android用户：
```
设置 → 网络和互联网 → Wi-Fi → 长按Mac热点 → 修改
→ 高级选项 → 代理 → 手动

代理服务器主机名: 192.168.2.1
代理服务器端口: 18118

保存
```

### 6.5 手机测试

打开手机浏览器访问：
```
https://www.google.com
https://www.tiktok.com
```

能访问就说明成功了。

---

## 常用操作命令

### 启动虚拟机
```bash
cd ~/immortalwrt
./start-with-proxy.sh
```

### 停止虚拟机
```bash
# 新开终端窗口执行
pkill -9 qemu-system-aarch64

# Intel Mac用户：
# pkill -9 qemu-system-x86_64
```

### 重启虚拟机
```bash
pkill -9 qemu-system-aarch64 && sleep 2 && ./start-with-proxy.sh
```

### 测试代理是否工作
```bash
# 测试Socks5代理
curl -x socks5h://localhost:7890 http://ipinfo.io/ip

# 测试HTTP代理（需先启动privoxy）
curl -x http://localhost:18118 http://ipinfo.io/ip
```

### 启动privoxy（手机使用）
```bash
/opt/homebrew/opt/privoxy/sbin/privoxy /opt/homebrew/etc/privoxy/config
```

### 停止privoxy
```bash
pkill privoxy
```

---

## 常见问题排查

### Q1: 无法访问 localhost:8888

可能原因：
- 虚拟机还未启动完成（等待2分钟）
- 端口被占用

解决方法：
```bash
# 检查8888端口是否被占用
lsof -i:8888

# 如果被占用，修改start-with-proxy.sh中的端口
# 将 hostfwd=tcp::8888-:80 改为 hostfwd=tcp::9999-:80
# 然后访问 localhost:9999
```

---

### Q2: PassWall配置后无法上网

检查清单：

1. TLS配置是否正确？
   - Trojan节点必须启用TLS
   - 必须填写SNI域名
   - 必须勾选"跳过证书验证"

2. Socks监听地址是否正确？
   - 必须取消勾选"TCP节点Socks本机监听"
   - 否则只能虚拟机内部访问

3. 节点是否正常？
   - 点击PassWall → 日志，查看是否有连接错误
   - 在节点列表中点击"测试"按钮

4. Mac系统代理是否配置？
   - 检查系统设置 → 网络 → 代理
   - 确保SOCKS代理已勾选并填写正确

测试命令：
```bash
# 测试代理是否工作
curl -x socks5h://localhost:7890 http://ipinfo.io/ip

# 如果返回节点IP，说明代理正常
# 如果报错，检查PassWall日志
```

---

### Q3: 手机连接热点后无法上网

检查清单：

1. privoxy是否运行？
```bash
ps aux | grep privoxy
# 应该看到privoxy进程
```

2. Mac热点是否开启？
   - 系统设置 → 共享 → 互联网共享

3. 手机代理配置是否正确？
   - 服务器: 192.168.2.1（Mac热点IP）
   - 端口: 18118
   - 代理类型: HTTP（不是Socks5）

4. 防火墙是否阻止？
```bash
# 临时关闭Mac防火墙测试
# 系统设置 → 网络 → 防火墙
```

---

### Q4: 虚拟机启动后卡住不动

现象：长时间停留在启动日志

解决方法：
```bash
# 停止虚拟机
pkill -9 qemu-system-aarch64

# 检查镜像文件是否完整
ls -lh *.qcow2

# 重新下载镜像（如果大小不对）
```

---

### Q5: Intel Mac特殊问题

如果你使用Intel Mac，启动脚本需要调整：

```bash
# 编辑start-with-proxy.sh
nano start-with-proxy.sh

# 修改以下内容：
qemu-system-x86_64 \       # 改为x86_64
    -M q35 \                # 改为q35
    -cpu host \             # 改为host
    -smp 2 \
    -m 512M \
    -nographic \
    -bios /opt/homebrew/share/qemu/edk2-x86_64-code.fd \  # 改为x86_64
    -drive file="immortalwrt-xxx-x86-64-xxx.qcow2",if=virtio,format=qcow2 \  # 用x86镜像
    -netdev user,id=net0,hostfwd=tcp::8888-:80,hostfwd=tcp::2222-:22,hostfwd=tcp::7890-:7890 \
    -device virtio-net-pci,netdev=net0
```

---

## 高级技巧

### 技巧1: 开机自动启动虚拟机

创建自动启动脚本：

```bash
# 创建plist文件
cat > ~/Library/LaunchAgents/immortalwrt.plist << 'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>immortalwrt</string>
    <key>ProgramArguments</key>
    <array>
        <string>/Users/你的用户名/immortalwrt/start-with-proxy.sh</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
    <key>KeepAlive</key>
    <true/>
</dict>
</plist>
EOF

# 加载服务
launchctl load ~/Library/LaunchAgents/immortalwrt.plist
```

---

### 技巧2: 使用多个节点

在PassWall中添加多个节点后：

```
节点列表：
- 德国节点 (速度快)
- 美国节点 (流媒体)
- 日本节点 (游戏)

基本设置：
- TCP节点: 德国节点
- UDP节点: 日本节点
- 模式: 自定义规则
```

---

### 技巧3: 分流规则定制

PassWall → 规则管理：

```
# YouTube、Netflix走美国节点
域名: youtube.com → 指定节点: 美国节点
域名: netflix.com → 指定节点: 美国节点

# 游戏走日本节点
域名: *jp.playstation.com → 指定节点: 日本节点
```

---

## 系统架构图

```
┌─────────────────────────────────────────┐
│              您的设备                    │
│  ┌─────────┐         ┌──────────┐       │
│  │  Mac    │         │  iPhone/ │       │
│  │ 浏览器  │         │  Android │       │
│  └────┬────┘         └────┬─────┘       │
│       │ Socks5:7890       │ HTTP:18118  │
│       ↓                   ↓             │
│  ┌─────────────┐    ┌──────────┐       │
│  │ PassWall    │←───│ privoxy  │       │
│  │ (虚拟机内)   │    │(Mac本机) │       │
│  └──────┬──────┘    └──────────┘       │
└─────────┼────────────────────────────────┘
          │
          │ 加密流量
          ↓
    ┌──────────────┐
    │  Trojan节点   │
    │  (某国服务器) │
    └──────┬───────┘
          │
          ↓
    ┌──────────────┐
    │   Internet   │
    │ Google/TikTok│
    └──────────────┘
```

---

## 扩展阅读

### 下一步学习方向：

1. **购买真实路由器刷机**
   - 推荐型号：小米AX3000、红米AX6、软路由（N5105）
   - 刷机教程：参考 `真实路由器多节点配置指南.md`
   - 优势：多设备自动科学上网，无需手动配置

2. **深入学习PassWall**
   - 了解更多协议：Hysteria2、VLESS、Reality
   - 分流规则：自定义域名分流、IP分流
   - 负载均衡：多节点自动切换

3. **其他插件探索**
   - OpenClash：功能更强大的代理工具
   - AdGuard Home：全局广告拦截
   - SmartDNS：DNS加速

---

## 总结

完成本教程后，你已经：

- 在Mac上成功运行了ImmortalWrt虚拟机
- 掌握了PassWall的配置方法（包括关键的TLS配置）
- 理解了Socks5和HTTP代理的区别和转换
- 实现了Mac和手机的科学上网

核心要点回顾：

1. 镜像选择: Apple Silicon用ARM，Intel用x86
2. TLS配置: Trojan必须启用TLS+SNI+跳过验证
3. 监听地址: 取消勾选"本机监听"，否则外部无法访问
4. 协议转换: 手机需要privoxy转换Socks5为HTTP

这套配置完全可以迁移到真实路由器！

购买路由器后，配置流程几乎一样：
- 刷入ImmortalWrt固件
- 配置PassWall节点（完全相同）
- 设备连接路由器Wi-Fi即可自动科学上网

---

## 帮助与支持

遇到问题？

1. 先查看本教程的"常见问题排查"章节
2. 检查PassWall日志：Web界面 → PassWall → 日志
3. 使用测试命令确认问题位置：
   ```bash
   # 测试虚拟机是否运行
   curl http://localhost:8888
   
   # 测试PassWall代理
   curl -x socks5h://localhost:7890 http://ipinfo.io/ip
   
   # 测试privoxy
   curl -x http://localhost:18118 http://ipinfo.io/ip
   ```

社区资源：
- ImmortalWrt官方文档: https://doc.openwrt.cc/
- PassWall项目: https://github.com/xiaorouji/openwrt-passwall
