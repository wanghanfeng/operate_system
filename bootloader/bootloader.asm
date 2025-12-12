; 简单的实模式引导加载程序示例
; 使用NASM汇编器编译：nasm -f bin bootloader.asm -o bootloader.bin

[BITS 16]              ; 16位实模式
[ORG 0x7C00]           ; 引导加载程序被加载到0x7C00地址

; 初始化段寄存器
xor ax, ax             ; 将AX寄存器清零
mov ds, ax             ; 设置数据段寄存器
mov es, ax             ; 设置附加段寄存器
mov ss, ax             ; 设置堆栈段寄存器
mov sp, 0x7C00         ; 设置堆栈指针（向下生长）

; 清屏
mov ah, 0x00           ; BIOS功能：设置视频模式
mov al, 0x03           ; 80x25文本模式
int 0x10               ; 调用BIOS中断

; 打印欢迎信息
mov si, welcome_msg    ; 将欢迎信息的地址加载到SI寄存器
call print_string      ; 调用打印字符串函数

; 打印加载内核信息
mov si, load_kernel_msg
call print_string

; 从磁盘加载内核
; 读取内核到0x1000:0x0000地址
mov ah, 0x02                  ; BIOS功能：读取磁盘扇区
mov al, 10                    ; 读取10个扇区
mov ch, 0                     ; 柱面号0
mov cl, 2                     ; 扇区号2（从1开始）
mov dh, 0                     ; 磁头号0
mov dl, 0x80                  ; 驱动器号（0x80表示第一个硬盘）

mov bx, 0x1000                ; ES:BX指向加载地址
mov es, bx
mov bx, 0x0000

int 0x13                      ; 调用BIOS磁盘中断

jc disk_error                 ; 如果CF=1，说明读取失败

mov si, kernel_loaded_msg
call print_string

; 跳转到内核执行
jmp 0x1000:0x0000

; 磁盘错误处理
disk_error:
    mov si, disk_error_msg
    call print_string
    hlt
    jmp $; 无限循环

; 无限循环（防止引导加载程序结束后执行垃圾代码）
halt:
    hlt
    jmp halt

; 打印字符串函数
; 输入：SI寄存器指向要打印的字符串
print_string:
    mov ah, 0x0E       ; BIOS功能：在Teletype模式下打印字符
    mov bh, 0x00       ; 页码
    mov bl, 0x07       ; 文本属性（白色）

.next_char:
    lodsb              ; 从SI指向的内存加载一个字节到AL寄存器，并递增SI
    or al, al          ; 检查是否到达字符串末尾（0字节）
    jz .done           ; 如果是0字节，结束打印
    int 0x10           ; 调用BIOS中断打印字符
    jmp .next_char     ; 继续打印下一个字符

.done:
    ret                ; 返回调用者

; 消息定义
welcome_msg db 'Welcome to My OS!', 0x0D, 0x0A, 0
load_kernel_msg db 'Loading kernel...', 0x0D, 0x0A, 0
kernel_loaded_msg db 'Kernel loaded successfully!', 0x0D, 0x0A, 0
disk_error_msg db 'Error loading kernel from disk!', 0x0D, 0x0A, 0

; 填充剩余的引导扇区并添加引导签名
times 510-($-$$) db 0  ; 填充到510字节
dw 0xAA55              ; 引导签名（必须位于511和512字节）