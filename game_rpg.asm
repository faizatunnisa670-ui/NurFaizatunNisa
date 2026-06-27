; =========================================================================
; PROGRAM: TEXT-BASED RPG GAME WITH RNG SYSTEM (CRITICAL & MISS)
; TARGET: 8086 EMULATOR (EMU8086) / DOSBOX (.EXE FORMAT)
; FITUR: Main Menu, Story, Combat Loop, RNG Critical/Miss System, HP Tracker
; =========================================================================

.MODEL SMALL
.STACK 100H

.DATA
    ; ---------------------------------------------------------------------
    ; DEKLARASI TEKS / STRINGS
    ; ---------------------------------------------------------------------
    GARIS       DB 0DH, 0AH, "=========================================================", 0DH, 0AH, "$"
    JUDUL       DB 0DH, 0AH, "          --- THE CHRONICLES OF ASSEMBLY HERO ---        ", 0DH, 0AH, "$"
    MENU_1      DB 0DH, 0AH, " 1. Mulai Petualangan (Start Game)", 0DH, 0AH, "$"
    MENU_2      DB 0DH, 0AH, " 2. Baca Cerita Kerajaan (Lore Story)", 0DH, 0AH, "$"
    MENU_3      DB 0DH, 0AH, " 3. Keluar Game (Exit)", 0DH, 0AH, "$"
    PILIH_PROMPT DB 0DH, 0AH, " Masukkan pilihan Anda [1-3]: $", "$"
    
    LORE_1      DB 0DH, 0AH, " Kerajaan Widya Utama sedang diambang kehancuran.", 0DH, 0AH, "$"
    LORE_2      DB 0DH, 0AH, " Monster Bug Rakitan telah menginfeksi memori utama.", 0DH, 0AH, "$"
    LORE_3      DB 0DH, 0AH, " Anda adalah Ksatria Register yang terpilih untuk", 0DH, 0AH, "$"
    LORE_4      DB 0DH, 0AH, " mengalahkan Raja Bug demi kedamaian sistem!", 0DH, 0AH, "$"
    TEKAN_ANY   DB 0DH, 0AH, " Tekan tombol apa saja untuk melanjutkan... $", "$"

    BATTLE_START DB 0DH, 0AH, " !!! KAMU MEMASUKI ARENA PERTEMPURAN !!!", 0DH, 0AH, "$"
    VS_TEXT     DB 0DH, 0AH, " Ksatria vs Monster Bug Rakitan", 0DH, 0AH, "$"
    
    ; Status Strings
    P_HP_TXT    DB 0DH, 0AH, " HP Ksatria: $", "$"
    E_HP_TXT    DB "  |  HP Monster: $", "$"
    
    ; Action Strings
    ACT_MENU    DB 0DH, 0AH, " Pilihan Aksi:", 0DH, 0AH
                DB "  [1] Serang (Attack)", 0DH, 0AH
                DB "  [2] Bertahan / Pulihkan (Heal)", 0DH, 0AH
                DB "  [3] Kabur (Run)", 0DH, 0AH, "$"
    ACT_PROMPT  DB " Pilih aksi pertempuran: $", "$"

    ; --- TEKS BARU UNTUK FITUR CRITICAL & MISS ---
    P_ATT_NORM  DB 0DH, 0AH, " -> Kamu menyerang! Serangan normal mengenai musuh! (-15 HP)$", "$"
    P_ATT_CRIT  DB 0DH, 0AH, " -> CRITICAL HIT!!! Serangan pedangmu sangat fatal! (-25 HP)$", "$"
    P_ATT_MISS  DB 0DH, 0AH, " -> MISSED!!! Seranganmu meleset ditiup angin... (0 Damage)$", "$"
    
    E_ATT_NORM  DB 0DH, 0AH, " -> Monster membalas dengan Runtime Error biasa! (-12 HP)$", "$"
    E_ATT_CRIT  DB 0DH, 0AH, " -> CRITICAL BUG!!! Monster menghantam sistem pertahananmu! (-22 HP)$", "$"
    E_ATT_MISS  DB 0DH, 0AH, " -> Beruntung! Serangan balik monster berhasil kamu hindari! (0 Damage)$", "$"
    
    P_HEAL_MSG   DB 0DH, 0AH, " -> Kamu meminum Potion RAM! HP bertambah! (+20 HP)$", "$"
    P_RUN_MSG    DB 0DH, 0AH, " -> Kamu melarikan diri ke safe zone...$", "$"
    
    ; End Game Strings
    WIN_MSG     DB 0DH, 0AH, " === SELAMAT! KAMU BERHASIL MENGALAHKAN MONSTER BUG! ===", 0DH, 0AH
                DB " Sistem kembali stabil. Tugasmu selesai, Hero! ", 0DH, 0AH, "$"
    LOSE_MSG    DB 0DH, 0AH, " === GAME OVER! KAMU DIKALAHKAN OLEH MONSTER... ===", 0DH, 0AH
                DB " Sistem mengalami Blue Screen of Death (BSOD).", 0DH, 0AH, "$"
    EXIT_MSG    DB 0DH, 0AH, " Terima kasih telah memainkan game ini! Goodbye. ", 0DH, 0AH, "$"

    ; ---------------------------------------------------------------------
    ; VARIABEL GAME (STATISTIK)
    ; ---------------------------------------------------------------------
    PLAYER_HP   DW 100
    ENEMY_HP    DW 80

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

MAIN_MENU_LOOP:
    CALL CLEAR_SCREEN
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, JUDUL

    CALL PRINT_STRING
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, MENU_1

    CALL PRINT_STRING
    LEA DX, MENU_2

    CALL PRINT_STRING
    LEA DX, MENU_3

    CALL PRINT_STRING
    LEA DX, PILIH_PROMPT
    CALL PRINT_STRING

    MOV AH, 01H
    INT 21H
    
    CMP AL, '1'
    JE  START_GAME_INIT

    CMP AL, '2'
    JE  SHOW_LORE

    CMP AL, '3'
    JE  EXIT_GAME
    JMP MAIN_MENU_LOOP

START_GAME_INIT:
    MOV PLAYER_HP, 100
    MOV ENEMY_HP, 80
    JMP COMBAT_LOOP

SHOW_LORE:
    CALL CLEAR_SCREEN
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, LORE_1

    CALL PRINT_STRING
    LEA DX, LORE_2

    CALL PRINT_STRING
    LEA DX, LORE_3

    CALL PRINT_STRING
    LEA DX, LORE_4

    CALL PRINT_STRING
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, TEKAN_ANY
    CALL PRINT_STRING
    
    MOV AH, 07H
    INT 21H
    JMP MAIN_MENU_LOOP

; ---------------------------------------------------------------------
; TURN-BASED COMBAT LOOP WITH RNG SYSTEM
; ---------------------------------------------------------------------

COMBAT_LOOP:
    CALL CLEAR_SCREEN
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, BATTLE_START

    CALL PRINT_STRING
    LEA DX, VS_TEXT

    CALL PRINT_STRING
    LEA DX, GARIS
    CALL PRINT_STRING

    ; Tampilkan HP Player
    LEA DX, P_HP_TXT
    CALL PRINT_STRING

    MOV AX, PLAYER_HP
    CALL PRINT_NUMBER

    ; Tampilkan HP Enemy
    LEA DX, E_HP_TXT
    CALL PRINT_STRING

    MOV AX, ENEMY_HP
    CALL PRINT_NUMBER

    LEA DX, GARIS
    CALL PRINT_STRING

    ; Cek Kondisi Menang/Kalah sebelum aksi baru
    CMP PLAYER_HP, 0
    JLE LOSE_CONDITION

    CMP ENEMY_HP, 0
    JLE WIN_CONDITION

    ; Menu Aksi Pertempuran
    LEA DX, ACT_MENU
    CALL PRINT_STRING

    LEA DX, ACT_PROMPT
    CALL PRINT_STRING

    MOV AH, 01H
    INT 21H
    MOV BL, AL

    CMP BL, '1'
    JE  PLAYER_ATTACK_RNG

    CMP BL, '2'
    JE  PLAYER_HEAL

    CMP BL, '3'
    JE  PLAYER_RUN
    JMP COMBAT_LOOP

; --- TURN PLAYER (LOGIKA HIT / CRITICAL / MISS DENGAN RNG) ---
PLAYER_ATTACK_RNG:

    CALL GET_RANDOM_NUM     ; Mengocok angka acak 0-9 dari jam laptop
    
    CMP AX, 2               ; Jika dapet angka 0, 1, 2 (Peluang 30%) -> SERANGAN MISS
    JLE P_MISS
    CMP AX, 7               ; Jika dapet angka 7, 8, 9 (Peluang 30%) -> SERANGAN CRITICAL
    JGE P_CRIT
    
    ; Jika dapet angka 3, 4, 5, 6 -> SERANGAN NORMAL
    LEA DX, P_ATT_NORM
    CALL PRINT_STRING
    MOV CX, 15              ; Damage biasa = 15
    JMP CALC_ENEMY_HP

P_MISS:
    LEA DX, P_ATT_MISS
    CALL PRINT_STRING
    MOV CX, 0               ; Meleset = tidak ada damage
    JMP CALC_ENEMY_HP

P_CRIT:
    LEA DX, P_ATT_CRIT
    CALL PRINT_STRING
    MOV CX, 25              ; Damage kritis besar = 25

CALC_ENEMY_HP:
    MOV AX, ENEMY_HP
    SUB AX, CX              ; Kurangi HP monster sesuai hasil dadu (CX)
    CMP AX, 0
    JGE SAVE_E_HP
    MOV AX, 0
SAVE_E_HP:
    MOV ENEMY_HP, AX
    JMP ENEMY_TURN_RNG

PLAYER_HEAL:
    LEA DX, P_HEAL_MSG
    CALL PRINT_STRING

    MOV AX, PLAYER_HP
    ADD AX, 20

    CMP AX, 100
    JLE SAVE_P_HP
    MOV AX, 100

SAVE_P_HP:
    MOV PLAYER_HP, AX
    JMP ENEMY_TURN_RNG

PLAYER_RUN:
    LEA DX, P_RUN_MSG
    CALL PRINT_STRING
    MOV AH, 07H
    INT 21H
    JMP MAIN_MENU_LOOP

; --- TURN MONSTER (LOGIKA ACAK SERANGAN BALIK) ---
ENEMY_TURN_RNG:

    CMP ENEMY_HP, 0
    JE  WIN_CONDITION

    CALL GET_RANDOM_NUM     ; Mengocok angka acak baru untuk monster
    
    CMP AX, 2               ; Peluang 30% Monster MISS
    JLE E_MISS
    CMP AX, 8               ; Peluang 20% Monster CRITICAL
    JGE E_CRIT
    
    ; Serangan Balasan Normal
    LEA DX, E_ATT_NORM
    CALL PRINT_STRING
    MOV CX, 12              ; Damage normal monster = 12
    JMP CALC_PLAYER_HP

E_MISS:
    LEA DX, E_ATT_MISS
    CALL PRINT_STRING
    MOV CX, 0               ; Serangan monster meleset
    JMP CALC_PLAYER_HP

E_CRIT:
    LEA DX, E_ATT_CRIT
    CALL PRINT_STRING
    MOV CX, 22              ; Damage kritis monster = 22

CALC_PLAYER_HP:
    MOV AX, PLAYER_HP
    SUB AX, CX              ; HP pemain dikurangi pukulan monster
    CMP AX, 0
    JGE SAVE_P_HP_2
    MOV AX, 0
SAVE_P_HP_2:
    MOV PLAYER_HP, AX

    LEA DX, TEKAN_ANY
    CALL PRINT_STRING

    MOV AH, 07H
    INT 21H
    JMP COMBAT_LOOP

; ---------------------------------------------------------------------
; LAYAR AKHIR GAME
; ---------------------------------------------------------------------
WIN_CONDITION:
    CALL CLEAR_SCREEN
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, WIN_MSG

    CALL PRINT_STRING
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, TEKAN_ANY

    CALL PRINT_STRING
    MOV AH, 07H

    INT 21H
    JMP MAIN_MENU_LOOP

LOSE_CONDITION:
    CALL CLEAR_SCREEN
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, LOSE_MSG

    CALL PRINT_STRING
    LEA DX, GARIS

    CALL PRINT_STRING
    LEA DX, TEKAN_ANY

    CALL PRINT_STRING
    MOV AH, 07H

    INT 21H
    JMP MAIN_MENU_LOOP

EXIT_GAME:
    CALL CLEAR_SCREEN
    LEA DX, EXIT_MSG

    CALL PRINT_STRING
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; =========================================================================
; SUBROUTINES / PROSEDUR PEMBANTU
; =========================================================================

; Fungsi Mengambil Angka Acak 0-9 Memanfaatkan Jam Internal Mikrodetik Laptop
GET_RANDOM_NUM PROC
    PUSH BX
    PUSH CX
    PUSH DX
    
    MOV AH, 2CH             ; Interupsi DOS mengambil waktu sistem
    INT 21H                 ; Angka seperseratus detik masuk ke register DL
    
    MOV AH, 0
    MOV AL, DL
    MOV CX, 10
    MOV DX, 0
    DIV CX                  ; Nilai waktu dibagi 10 untuk diambil sisanya
    
    MOV AX, DX              ; Sisa pembagian (pasti angka 0-9) dipindahkan ke AX
    
    POP DX
    POP CX
    POP BX
    RET
GET_RANDOM_NUM ENDP

PRINT_STRING PROC
    MOV AH, 09H
    INT 21H
    RET
PRINT_STRING ENDP

CLEAR_SCREEN PROC
    MOV AH, 00H
    MOV AL, 03H
    INT 10H
    RET
CLEAR_SCREEN ENDP

PRINT_NUMBER PROC
    PUSH AX
    PUSH BX

    PUSH CX
    PUSH DX

    MOV CX, 0
    MOV BX, 10

LOOP_DIV:
    MOV DX, 0
    DIV BX

    PUSH DX
    INC CX

    CMP AX, 0
    JNE LOOP_DIV            ; SUDAH MENGGUNAKAN JNE (Bukan BNE)

LOOP_PRINT:
    POP DX
    ADD DL, '0'

    MOV AH, 02H
    INT 21H

    LOOP LOOP_PRINT
    POP DX

    POP CX
    POP BX

    POP AX
    RET
PRINT_NUMBER ENDP

END MAIN
