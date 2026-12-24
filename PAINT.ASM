; MINI PAINT - 8086 Graphics Mode 13h, TASM, DOSBox
.MODEL SMALL
.STACK 100h
JUMPS

.DATA
COLORS DB 4, 2, 1, 14, 5, 3, 15
PENCOL DB 15
ERASER DB 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX
    MOV AX, 0013h          ; graphics mode 13h (320x200, 256 colours)
    INT 10h
    MOV AX, 0A000h         ; VGA video memory segment
    MOV ES, AX

    MOV SI, 0
    MOV BX, 5
NEXT_BOX:
    MOV DL, COLORS[SI]
    CALL DRAW_BOX
    ADD BX, 25
    INC SI
    CMP SI, 7
    JL NEXT_BOX

    MOV AX, 0              ; initialize mouse driver
    INT 33h
    MOV AX, 1              ; show mouse pointer
    INT 33h

MAIN_LOOP:
    MOV AH, 01h            ; check if a key is waiting
    INT 16h
    JZ CHECK_MOUSE
    MOV AH, 00h            ; read key
    INT 16h
    CMP AL, 27             ; Esc key
    JE QUIT
    OR AL, 20h             ; convert to lowercase
    CMP AL, 'e'
    JNE NOT_E
    XOR ERASER, 1          ; toggle eraser
    JMP CHECK_MOUSE
NOT_E:
    CMP AL, 'c'
    JNE CHECK_MOUSE
    CALL CLEAR_SCREEN

CHECK_MOUSE:
    MOV AX, 3              ; read mouse buttons and coordinates
    INT 33h
    TEST BX, 1             ; left button held?
    JZ MAIN_LOOP
    SHR CX, 1              ; scale X from 0..639 to 0..319
    CMP DX, 14
    JGE DRAW_DOT

    CMP DX, 2
    JL MAIN_LOOP
    CMP DX, 11
    JG MAIN_LOOP
    SUB CX, 5
    JL MAIN_LOOP
    MOV AX, CX
    MOV BL, 25
    DIV BL
    CMP AL, 7
    JAE MAIN_LOOP
    CMP AH, 20
    JAE MAIN_LOOP
    MOV BL, AL
    MOV BH, 0
    MOV AL, COLORS[BX]
    MOV PENCOL, AL
    MOV ERASER, 0          ; picking a colour ends erasing
    JMP MAIN_LOOP

DRAW_DOT:
    MOV AX, 2              ; hide pointer while drawing
    INT 33h
    CMP ERASER, 1
    JE RUB
    MOV AX, DX
    MOV BX, 320
    IMUL BX
    ADD AX, CX
    MOV DI, AX
    MOV AL, PENCOL
    MOV ES:[DI], AL
    JMP SHOW_PTR
RUB:
    CALL ERASE_BLOCK
SHOW_PTR:
    MOV AX, 1              ; show pointer
    INT 33h
    JMP MAIN_LOOP

QUIT:
    MOV AX, 0003h          ; restore 80x25 text mode
    INT 10h
    MOV AX, 4C00h
    INT 21h
MAIN ENDP

; BX = x position, DL = colour
DRAW_BOX PROC
    MOV DI, 640
    ADD DI, BX
    MOV CX, 10
ROW_LOOP:
    PUSH CX
    PUSH DI
    MOV CX, 20
COL_LOOP:
    MOV ES:[DI], DL
    INC DI
    LOOP COL_LOOP
    POP DI
    ADD DI, 320
    POP CX
    LOOP ROW_LOOP
    RET
DRAW_BOX ENDP

; paint a 5x5 black square at (CX, DX) with boundary clamping
ERASE_BLOCK PROC
    CMP CX, 315
    JLE E_X_OK
    MOV CX, 315
E_X_OK:
    CMP DX, 195
    JLE E_Y_OK
    MOV DX, 195
E_Y_OK:
    MOV AX, DX
    MOV BX, 320
    IMUL BX
    ADD AX, CX
    MOV DI, AX
    MOV CX, 5
E_ROW:
    PUSH CX
    PUSH DI
    MOV CX, 5
E_COL:
    MOV BYTE PTR ES:[DI], 0
    INC DI
    LOOP E_COL
    POP DI
    ADD DI, 320
    POP CX
    LOOP E_ROW
    RET
ERASE_BLOCK ENDP

; blacken everything below the colour boxes
CLEAR_SCREEN PROC
    MOV AX, 2
    INT 33h
    MOV DI, 4480           ; row 14 (14 * 320)
    MOV CX, 59520          ; remaining pixels
CLR_LOOP:
    MOV BYTE PTR ES:[DI], 0
    INC DI
    LOOP CLR_LOOP
    MOV AX, 1
    INT 33h
    RET
CLEAR_SCREEN ENDP
END MAIN
