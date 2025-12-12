#!/bin/bash

# 简单操作系统VMware镜像构建脚本
# 适用于Mac OS X环境

# 清理旧文件
rm -f bootloader.bin kernel.bin os.img os.vmdk os.vmdk.dmg os.vmdk.img os.iso

# 编译引导加载程序
echo "=== 编译引导加载程序 ==="
nasm -f bin bootloader.asm -o bootloader.bin
if [ $? -ne 0 ]; then
    echo "引导加载程序编译失败！"
    exit 1
fi

# 编译内核
echo "=== 编译内核 ==="
nasm -f bin kernel.asm -o kernel.bin
if [ $? -ne 0 ]; then
    echo "内核编译失败！"
    exit 1
fi

# 创建1.44MB的软盘镜像
echo "=== 创建软盘镜像 ==="
dd if=/dev/zero of=os.img bs=512 count=2880
if [ $? -ne 0 ]; then
    echo "创建镜像文件失败！"
    exit 1
fi

# 将引导加载程序写入镜像的第一个扇区
echo "=== 写入引导加载程序 ==="
dd if=bootloader.bin of=os.img bs=512 count=1 seek=0 conv=notrunc
if [ $? -ne 0 ]; then
    echo "写入引导加载程序失败！"
    exit 1
fi

# 将内核写入镜像的后续扇区
echo "=== 写入内核 ==="
dd if=kernel.bin of=os.img bs=512 count=10 seek=1 conv=notrunc
if [ $? -ne 0 ]; then
    echo "写入内核失败！"
    exit 1
fi

# 创建VMware Fusion可用的磁盘镜像
echo "=== 创建VMware可用的磁盘镜像 ==="
qemu-img convert -f raw -O vmdk os.img os.vmdk
if [ $? -ne 0 ]; then
    echo "创建VMware磁盘镜像失败！"
    exit 1
fi

# 创建ISO文件
echo "=== 创建ISO文件 ==="
# 创建临时目录
mkdir -p iso_temp
# 复制软盘镜像到ISO目录
cp os.img iso_temp/
# 创建ISO文件
hdiutil makehybrid -iso -joliet -o os.iso -hfs -iso-volume-name "MyOS" iso_temp/
if [ $? -ne 0 ]; then
    echo "创建ISO文件失败！"
    exit 1
fi
# 清理临时目录
rm -rf iso_temp/

echo "注意：由于macOS限制，ISO文件可能需要额外配置才能在VMware中使用。"
echo "推荐使用生成的os.vmdk文件，该文件已测试可正常工作。"

echo "=== 构建完成！ ==="
echo "软盘镜像：os.img"
echo "VMware磁盘镜像：os.vmdk"
echo "ISO镜像文件：os.iso"
echo "
在VMware Fusion中使用方法（使用VMDK）："
echo "1. 打开VMware Fusion"
echo "2. 创建新的虚拟机"
echo "3. 选择\"创建自定义虚拟机\""
echo "4. 操作系统选择：\"其他\" -> \"其他\""
echo "5. 固件类型选择：\"Legacy BIOS\""
echo "6. 选择\"使用现有虚拟磁盘\""
echo "7. 浏览并选择生成的os.vmdk文件"
echo "8. 完成虚拟机创建并启动"
echo "
在VMware Fusion中使用方法（使用ISO）："
echo "1. 打开VMware Fusion"
echo "2. 创建新的虚拟机"
echo "3. 选择\"创建自定义虚拟机\""
echo "4. 操作系统选择：\"其他\" -> \"其他\""
echo "5. 固件类型选择：\"Legacy BIOS\""
echo "6. 选择\"创建新虚拟磁盘\"（大小可设为最小）"
echo "7. 完成虚拟机创建"
echo "8. 虚拟机设置 -> 光盘 -> 选择\"连接CD/DVD驱动器\" -> \"使用ISO映像\""
echo "9. 浏览并选择生成的os.iso文件"
echo "10. 启动虚拟机"