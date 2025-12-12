// 内存管理测试程序

#include <stdio.h>
#include <stddef.h>
#include <stdint.h>
#include "physical_memory.c"

// 模拟可用内存（1MB）
#define SIMULATED_MEMORY_SIZE (1024 * 1024)
static uint8_t simulated_memory[SIMULATED_MEMORY_SIZE];

int main() {
    printf("=== 物理内存分配器测试 ===\n\n");
    
    // 初始化物理内存管理器
    pmm_init(simulated_memory, SIMULATED_MEMORY_SIZE);
    
    // 获取初始内存状态
    size_t free_pages, used_pages;
    pmm_get_stats(&free_pages, &used_pages);
    printf("初始状态：\n");
    printf("  总页数: %zu\n", free_pages + used_pages);
    printf("  已用页数: %zu\n", used_pages);
    printf("  可用页数: %zu\n\n", free_pages);
    
    // 测试内存分配
    printf("=== 测试内存分配 ===\n");
    void* pages[5];
    
    for (int i = 0; i < 5; i++) {
        pages[i] = pmm_alloc_page();
        if (pages[i]) {
            printf("  分配页面 %d: 物理地址 = 0x%p\n", i+1, pages[i]);
        } else {
            printf("  分配页面 %d 失败\n", i+1);
        }
    }
    
    // 获取分配后的内存状态
    pmm_get_stats(&free_pages, &used_pages);
    printf("\n分配后状态：\n");
    printf("  已用页数: %zu\n", used_pages);
    printf("  可用页数: %zu\n\n", free_pages);
    
    // 测试内存释放
    printf("=== 测试内存释放 ===\n");
    for (int i = 0; i < 5; i++) {
        if (pages[i]) {
            printf("  释放页面 %d: 物理地址 = 0x%p\n", i+1, pages[i]);
            pmm_free_page(pages[i]);
        }
    }
    
    // 获取释放后的内存状态
    pmm_get_stats(&free_pages, &used_pages);
    printf("\n释放后状态：\n");
    printf("  已用页数: %zu\n", used_pages);
    printf("  可用页数: %zu\n\n", free_pages);
    
    printf("=== 测试完成 ===\n");
    
    return 0;
}