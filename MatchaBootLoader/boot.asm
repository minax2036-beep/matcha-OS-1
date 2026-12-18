bits 64
default rel

; ==========================================
; 1. PEヘッダ領域（UEFIにアプリとして認識させるためのヘッダ）
; ==========================================
mz_header:
    dw 0x5A4D                   ; "MZ" シグネチャ
    times 58 db 0
    dd pe_header - mz_header    ; PEヘッダの位置

pe_header:
    dd 0x00004550               ; "PE\0\0" シグネチャ
    dw 0x8664                   ; CPU種類: x86-64
    dw 1                        ; セクション数: 1
    dd 0, 0, 0
    dw opt_header_end - opt_header
    dw 0x0206                   ; 実行可能ファイル属性

opt_header:
    dw 0x020B                   ; PE32+ (64bit形式)
    db 0, 0
    dd code_end - code_start    ; コードサイズ
    dd 0, 0
    dd code_start - mz_header   ; 最初に実行する場所 (efi_main)
    dd code_start - mz_header
    dq 0x00400000               ; 基準アドレス
    dd 0x1000                   ; メモリ上の区切り (4KB)
    dd 0x0200                   ; ファイル上の区切り (512B)
    dw 0, 0, 0, 0, 0, 0
    dd 0
    dd file_end - mz_header     ; 全体のサイズ
    dd code_start - mz_header   ; ヘッダのサイズ
    dd 0
    dw 10                       ; サブシステム: 10 = EFIアプリケーション
    dw 0
    dq 0x100000, 0x1000, 0x100000, 0x1000
    dd 0, 16
    times 16 dq 0
opt_header_end:

section_header:
    db ".text", 0, 0, 0         ; セクション名
    dd code_end - code_start
    dd code_start - mz_header
    dd code_end - code_start
    dd code_start - mz_header
    dd 0, 0
    dw 0, 0
    dd 0x60000020               ; 読み取り＆実行可能属性

    times (0x200 - ($ - mz_header)) db 0 ; 512バイトまで0で埋める

; ==========================================
; 2. MatchaBootLoader 本体（安全版）
; ==========================================
code_start:
efi_main:
    sub rsp, 40                 ; 作業机（スタック）確保
    mov rbx, rdx                ; SystemTable(rdx)を壊れないrbxに避難！

    ; ① 画面を真っ黒にクリアする
    mov rax, [rbx + 64]         ; ConOut を取得
    mov rcx, rax                ; 第1引数: ConOut
    call [rax + 48]             ; ClearScreen() 実行

    ; ② 文字を表示する
    mov rax, [rbx + 64]         ; 避難させておいたrbxから再度ConOutを取得
    mov rcx, rax                ; 第1引数: ConOut
    lea rdx, [hello_msg]        ; 第2引数: 文字の住所
    call [rax + 8]              ; OutputString() 実行

loop_forever:
    hlt
    jmp loop_forever

hello_msg:
    dw 'H','e','l','l','o','!',' ','M','a','t','c','h','a','B','o','o','t','L','o','a','d','e','r', 13, 10, 0

    times (0x1000 - ($ - mz_header)) db 0 ; 全体のサイズを4KBに揃える
code_end:
file_end:
