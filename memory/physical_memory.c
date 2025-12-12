// 物理内存分配器实现
// 使用位图方法跟踪可用的内存页

#include <stddef.h>
#include <stdint.h>

// 内存页大小（4KB）
#define PAGE_SIZE 4096

// 位图数据结构
typedef struct {
    uint8_t* bitmap;
    size_t bitmap_size;
    size_t total_pages;
    size_t allocated_pages;
} physical_memory_manager_t;

// 全局物理内存管理器
physical_memory_manager_t pmm;

// 初始化物理内存管理器
// base: 可用内存的起始地址
// size: 可用内存的大小（字节）
void pmm_init(void* base, size_t size) {
    // 计算总页数
    pmm.total_pages = size / PAGE_SIZE;
    
    // 计算位图所需的字节数
    pmm.bitmap_size = (pmm.total_pages + 7) / 8;
    
    // 分配位图内存（使用可用内存的起始部分）
    pmm.bitmap = (uint8_t*)base;
    
    // 初始化位图为全1（表示所有页面都可用）
    for (size_t i = 0; i < pmm.bitmap_size; i++) {
        pmm.bitmap[i] = 0xFF;
    }
    
    // 标记位图本身占用的页面为已分配
    size_t bitmap_pages = (pmm.bitmap_size + PAGE_SIZE - 1) / PAGE_SIZE;
    for (size_t i = 0; i < bitmap_pages; i++) {
        pmm.bitmap[i / 8] &= ~(1 << (i % 8));
    }
    
    pmm.allocated_pages = bitmap_pages;
}

// 分配一个物理页面
// 返回：页面的物理地址，如果没有可用页面则返回NULL
void* pmm_alloc_page() {
    // 查找第一个可用的页面
    for (size_t i = 0; i < pmm.total_pages; i++) {
        size_t byte = i / 8;
        size_t bit = i % 8;
        
        if (pmm.bitmap[byte] & (1 << bit)) {
            // 找到可用页面，标记为已分配
            pmm.bitmap[byte] &= ~(1 << bit);
            pmm.allocated_pages++;
            
            // 返回页面的物理地址
            return (void*)(i * PAGE_SIZE);
        }
    }
    
    // 没有可用页面
    return NULL;
}

// 释放一个物理页面
// addr: 要释放的页面的物理地址
void pmm_free_page(void* addr) {
    // 计算页面索引
    size_t page = (size_t)addr / PAGE_SIZE;
    
    // 检查页面索引是否有效
    if (page >= pmm.total_pages) {
        return;
    }
    
    // 标记页面为可用
    size_t byte = page / 8;
    size_t bit = page % 8;
    
    pmm.bitmap[byte] |= (1 << bit);
    pmm.allocated_pages--;
}

// 获取内存使用统计信息
// free_pages: 输出可用页数
// used_pages: 输出已用页数
void pmm_get_stats(size_t* free_pages, size_t* used_pages) {
    if (free_pages) {
        *free_pages = pmm.total_pages - pmm.allocated_pages;
    }
    if (used_pages) {
        *used_pages = pmm.allocated_pages;
    }
}