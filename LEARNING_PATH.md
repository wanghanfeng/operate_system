# 操作系统实现原理学习路径

## 项目概述

这个项目包含了操作系统核心组件的实现示例，帮助你从实践中学习操作系统原理。每个组件都有详细的注释和测试代码，让你能够逐步理解和扩展。

## 已完成的组件

### 1. 引导加载程序 (Bootloader)

**目录**: `/bootloader/`

**主要内容**:
- 实模式汇编代码
- BIOS中断调用
- 引导签名和扇区结构

**学习重点**:
- 计算机启动过程
- 16位实模式编程
- 内存地址布局

**如何运行**:
```bash
cd bootloader
nasm -f bin bootloader.asm -o bootloader.bin
qemu-system-x86_64 -fda bootloader.bin
```

### 2. 内存管理 (Memory Management)

**目录**: `/memory/`

**主要内容**:
- 物理内存分配器 (pmm)
- 位图内存管理算法
- 内存页面分配和释放

**学习重点**:
- 内存管理基础
- 页面分配策略
- 内存位图技术

**如何运行**:
```bash
cd memory
gcc -o memory_test memory_test.c
./memory_test
```

### 3. 进程管理 (Process Management)

**目录**: `/process/`

**主要内容**:
- 进程控制块 (PCB)
- 进程状态管理
- 时间片轮转调度器

**学习重点**:
- 进程概念和生命周期
- 调度算法原理
- 上下文切换基础

**如何运行**:
```bash
cd process
gcc -o process_test process_test.c
./process_test
```

## 学习建议

1. **从基础开始**: 先学习引导加载程序，理解计算机启动过程
2. **逐步深入**: 依次学习内存管理、进程管理等核心组件
3. **运行测试**: 执行每个组件的测试程序，观察其行为
4. **修改代码**: 尝试修改参数（如时间片大小、内存页大小），观察变化
5. **扩展功能**: 在现有基础上添加新功能（如更多调度算法、虚拟内存）

## 后续学习方向

1. **虚拟内存实现**: 添加分页表和虚拟地址转换
2. **文件系统**: 实现简单的文件系统
3. **系统调用**: 添加用户态和内核态的交互机制
4. **设备驱动**: 实现基本的设备驱动程序

## 参考资源

- 《操作系统概念》(Operating System Concepts) - Abraham Silberschatz
- 《现代操作系统》(Modern Operating Systems) - Andrew S. Tanenbaum
- 《Linux内核设计与实现》(Linux Kernel Development) - Robert Love
- OSDev Wiki: https://wiki.osdev.org/

## 学习进度记录

| 组件 | 开始时间 | 完成时间 | 学习笔记 |
|------|----------|----------|----------|
| 引导加载程序 | | | |
| 内存管理 | | | |
| 进程管理 | | | |
| 文件系统 | | | |
| 系统调用 | | | |