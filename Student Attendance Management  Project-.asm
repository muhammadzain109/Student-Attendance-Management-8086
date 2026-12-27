.MODEL SMALL
.STACK 100H

.DATA
    nameMsg DB 13,10,'Enter Student Name: $'
    rollMsg DB 13,10,'Enter Roll Number: $'
    totalMsg DB 13,10,'Enter Total Classes: $'
    presentMsg DB 13,10,'Enter Present Classes: $'

    titleMsg DB 13,10,10,'----- STUDENT ATTENDANCE REPORT -----$'
    nameOut DB 13,10,'Student Name: $'
    rollOut DB 13,10,'Roll Number: $'
    totalOut DB 13,10,'Total Classes: $'
    presentOut DB 13,10,'Present Classes: $'
    absentOut DB 13,10,'Absent Classes: $'
    percentOut DB 13,10,'Attendance Percentage: $'
    eligibleMsg DB 13,10,'Exam Status: ELIGIBLE$'
    notEligibleMsg DB 13,10,'Exam Status: NOT ELIGIBLE$'
    errorMsg DB 13,10,'Invalid Input! Try Again.$'

    nameBuf DB 30,0,30 DUP('$')

    rollNum DW ?
    total DW ?
    present DW ?
    absent DW ?
    percentage DW ?

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    ; Student Name
    LEA DX, nameMsg
    MOV AH, 09H
    INT 21H

    LEA DX, nameBuf
    MOV AH, 0AH
    INT 21H

    ; Add $ at end of name
    XOR BX, BX
    MOV BL, nameBuf[1]
    MOV BYTE PTR nameBuf[BX+2], '$'

    ; Roll Number
    LEA DX, rollMsg
    MOV AH, 09H
    INT 21H

    CALL INPUT_NUM
    MOV rollNum, AX

    ; Total Classes
    LEA DX, totalMsg
    MOV AH, 09H
    INT 21H

    CALL INPUT_NUM
    CMP AX, 0
    JE INVALID
    MOV total, AX

    ; Present Classes
    LEA DX, presentMsg
    MOV AH, 09H
    INT 21H

    CALL INPUT_NUM
    CMP AX, total
    JA INVALID
    MOV present, AX

    ; Calculate Absent Classes
    MOV AX, total
    SUB AX, present
    MOV absent, AX

    ; Calculate Percentage
    MOV AX, present
    MOV BX, 100
    MUL BX

    MOV BX, total
    DIV BX
    MOV percentage, AX

    ; Display Report
    LEA DX, titleMsg
    MOV AH, 09H
    INT 21H

    LEA DX, nameOut
    MOV AH, 09H
    INT 21H

    LEA DX, nameBuf+2
    MOV AH, 09H
    INT 21H

    LEA DX, rollOut
    MOV AH, 09H
    INT 21H
    MOV AX, rollNum
    CALL PRINT_NUM

    LEA DX, totalOut
    MOV AH, 09H
    INT 21H
    MOV AX, total
    CALL PRINT_NUM

    LEA DX, presentOut
    MOV AH, 09H
    INT 21H
    MOV AX, present
    CALL PRINT_NUM

    LEA DX, absentOut
    MOV AH, 09H
    INT 21H
    MOV AX, absent
    CALL PRINT_NUM

    LEA DX, percentOut
    MOV AH, 09H
    INT 21H
    MOV AX, percentage
    CALL PRINT_NUM

    MOV DL, '%'
    MOV AH, 02H
    INT 21H

    ; Check 75% Eligibility
    CMP percentage, 75
    JAE ELIGIBLE

    LEA DX, notEligibleMsg
    MOV AH, 09H
    INT 21H
    JMP EXIT

ELIGIBLE:
    LEA DX, eligibleMsg
    MOV AH, 09H
    INT 21H
    JMP EXIT

INVALID:
    LEA DX, errorMsg
    MOV AH, 09H
    INT 21H

EXIT:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

; Input Number Procedure
INPUT_NUM PROC
    XOR BX, BX

READ_DIGIT:
    MOV AH, 01H
    INT 21H

    CMP AL, 13
    JE INPUT_DONE

    CMP AL, '0'
    JB READ_DIGIT
    CMP AL, '9'
    JA READ_DIGIT

    SUB AL, '0'
    MOV AH, 0
    PUSH AX

    MOV AX, BX
    MOV CX, 10
    MUL CX
    MOV BX, AX

    POP AX
    ADD BX, AX
    JMP READ_DIGIT

INPUT_DONE:
    MOV AX, BX
    RET
INPUT_NUM ENDP

; Display Number Procedure
PRINT_NUM PROC
    MOV BX, 10
    XOR CX, CX

    CMP AX, 0
    JNE CONVERT

    MOV DL, '0'
    MOV AH, 02H
    INT 21H
    RET

CONVERT:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    CMP AX, 0
    JNE CONVERT

DISPLAY:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    LOOP DISPLAY

    RET
PRINT_NUM ENDP

END MAIN