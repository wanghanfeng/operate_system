; 带用户交互的内核示例
; 使用NASM汇编器编译：nasm -f bin kernel.asm -o kernel.bin

[BITS 16]              ; 16位实模式
[ORG 0x0000]           ; 内核被加载到0x1000:0x0000地址

; 初始化段寄存器
mov ax, 0x1000
mov ds, ax
mov es, ax

; 打印内核欢迎信息
mov si, kernel_welcome_msg
call print_string

; 打印帮助信息
mov si, help_msg
call print_string

; 主循环：获取用户输入并处理
shell_loop:
    ; 打印命令提示符
    mov si, prompt_msg
    call print_string
    
    ; 读取用户输入
    mov di, input_buffer
    call read_string
    
    ; 处理命令
    call process_command
    
    ; 继续循环
    jmp shell_loop

; 无限循环（备用）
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

; 读取字符串函数
; 输入：DI寄存器指向存储输入的缓冲区
; 输出：DI寄存器指向存储输入的缓冲区，以0结尾
read_string:
    xor cx, cx         ; 清除计数器

.next_char:
    mov ah, 0x00       ; BIOS功能：等待键盘输入
    int 0x16           ; 调用BIOS键盘中断
    
    cmp al, 0x0D       ; 检查是否是回车键
    je .done
    
    cmp al, 0x08       ; 检查是否是退格键
    je .backspace
    
    cmp cx, INPUT_BUFFER_SIZE - 1 ; 检查缓冲区是否已满
    je .next_char      ; 缓冲区已满，忽略输入
    
    mov [di], al       ; 存储字符到缓冲区
    inc di
    inc cx
    
    ; 回显字符
    mov ah, 0x0E
    mov bh, 0x00
    mov bl, 0x07
    int 0x10
    
    jmp .next_char

.backspace:
    cmp cx, 0          ; 检查是否是第一个字符
    je .next_char      ; 是第一个字符，忽略退格
    
    dec di
    dec cx
    
    ; 擦除字符
    mov ah, 0x0E
    mov bh, 0x00
    mov bl, 0x07
    mov al, 0x08       ; 退格
    int 0x10
    mov al, ' '        ; 空格
    int 0x10
    mov al, 0x08       ; 退格
    int 0x10
    
    jmp .next_char

.done:
    ; 打印换行符
    mov ah, 0x0E
    mov bh, 0x00
    mov bl, 0x07
    mov al, 0x0D
    int 0x10
    mov al, 0x0A
    int 0x10
    
    mov byte [di], 0   ; 添加字符串结束符
    ret

; 处理命令函数
process_command:
    ; 检查是否为空命令
    mov si, input_buffer
    cmp byte [si], 0
    je .done
    
    ; 比较命令 - 每次比较前重新设置SI
    mov di, clear_cmd
    call compare_strings
    jc .clear_screen
    
    mov si, input_buffer
    mov di, help_cmd
    call compare_strings
    jc .show_help
    
    mov si, input_buffer
    mov di, hello_cmd
    call compare_strings
    jc .say_hello
    
    mov si, input_buffer
    mov di, reboot_cmd
    call compare_strings
    jc .reboot
    
    ; 未知命令
    mov si, unknown_cmd_msg
    call print_string
    jmp .done

.clear_screen:
    mov ah, 0x00
    mov al, 0x03       ; 80x25文本模式
    int 0x10
    jmp .done

.show_help:
    mov si, help_msg
    call print_string
    jmp .done

.say_hello:
    mov si, hello_msg
    call print_string
    jmp .done

.reboot:
    mov si, reboot_msg
    call print_string
    
    ; 执行重启
    mov ax, 0xFFFF
    push ax
    mov ax, 0x0000
    push ax
    retf               ; 远返回，重启系统

.done:
    ret

; 比较字符串函数
; 输入：SI寄存器指向第一个字符串，DI寄存器指向第二个字符串
; 输出：如果字符串相等，CF=1；否则，CF=0
compare_strings:
    .next_char:
        mov al, [si]   ; 加载第一个字符串的字符
        mov bl, [di]   ; 加载第二个字符串的字符
        
        cmp al, bl     ; 比较字符
        jne .not_equal
        
        cmp al, 0      ; 检查是否到达字符串末尾
        je .equal
        
        inc si
        inc di
        jmp .next_char
    
    .not_equal:
        clc            ; 清除进位标志
        ret
    
    .equal:
        stc            ; 设置进位标志
        ret

; 常量定义
INPUT_BUFFER_SIZE equ 80

; 消息定义
kernel_welcome_msg db '=== Kernel Started ===', 0x0D, 0x0A, 0
help_msg db 'Available commands:', 0x0D, 0x0A
         db '  clear   - Clear the screen', 0x0D, 0x0A
         db '  help    - Show this help message', 0x0D, 0x0A
         db '  hello   - Say hello', 0x0D, 0x0A
         db '  reboot  - Reboot the system', 0x0D, 0x0A, 0
prompt_msg db '> ', 0
unknown_cmd_msg db "Unknown command. Type 'help' for available commands.", 0x0D, 0x0A, 0
hello_msg db 'Hello, User! Welcome to My OS!', 0x0D, 0x0A, 0
reboot_msg db 'Rebooting system...', 0x0D, 0x0A, 0

; 命令定义
clear_cmd db 'clear', 0
help_cmd db 'help', 0
hello_cmd db 'hello', 0
reboot_cmd db 'reboot', 0

; 输入缓冲区
input_buffer times INPUT_BUFFER_SIZE db 0