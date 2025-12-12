# 内存管理 (Memory Management)

内存管理是操作系统的核心功能之一，负责管理计算机的物理内存和虚拟内存。

## 核心概念

1. **物理内存**：实际的RAM硬件
2. **虚拟内存**：进程看到的内存地址空间
3. **分页**：将物理内存和虚拟内存分成固定大小的页
4. **分段**：将内存分成逻辑段（代码段、数据段、堆栈段等）
5. **内存分配**：为进程和内核分配内存的算法

## 内存分配算法

- **首次适应算法 (First Fit)**
- **最佳适应算法 (Best Fit)**
- **最坏适应算法 (Worst Fit)**
- **伙伴系统 (Buddy System)**
- **滑动分配器 (Slab Allocator)**

## 示例代码

这个目录包含以下内存管理示例：

1. **physical_memory.c** - 物理内存分配器实现
2. **paging.c** - 简单的分页系统实现

## 编译和测试

```bash
gcc -o memory_test memory_test.c physical_memory.c
./memory_test
```