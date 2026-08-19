
data_segment segment
    ; --- State Variables ---
    input_format_choice DB 0    ; Stores user's input format choice ('1'=Binary, '2'=Hex)
    alu_function_choice DB 0    ; Stores user's ALU function choice ('1'-'9')     
     A db 0 ,'$'
     B db 0 ,'$'
     F db 0 ,'$' 
     inputAdone db 0, '$'     
    ; --- Main Menu Messages ---
    msg db "To Select the data format for input and output Press 1", 0dh,0ah,
        db "To Perform an ALU function Press 2", 0dh,0ah,
        db "To Exit the simulator Press 3", 0dh,0ah ,0dh,0ah, '$'
    msg_is_one db "To select Binary Data Press 1",0dh,0ah,
        db "To select Hexadecimal Data Press 2", 0dh, 0ah, '$'

    error_msg db "Wrong input, try again",0dh, 0ah, '$'
    isDefaultBinary db "BINARY BY DEFAULT", 0dh, 0ah, '$'
    isHexadecimal db "INPUT BY HEXADECIMAL", 0dh, 0ah, '$'
    defaultInput db 0,'$' 
    
    
    ; --- ALU Functions Menu ---
    functions_msg db "" ,0dh,0ah,
        db "1. F=A AND B", 0dh,0ah,
        db "2. F=A OR B", 0dh,0ah,
        db "3. F=NOT A OR NOT B", 0dh,0ah,
        db "4. F= A minus 1", 0dh,0ah,
        db "5. F=A plus (A AND NOT B)", 0dh,0ah,
        db "6. F= (A AND B) OR (A AND NOT B)", 0dh,0ah,
        db "7. F=A minus B", 0dh,0ah,
        db "8. F=A plus B", 0dh,0ah,
        db "9. F=A plus A", 0dh,0ah,'$'

    ; --- Input Prompts ---
    ask_a db " Please Enter a Number for A (4-bit): " , 0dh, 0ah,'$'
    ask_b db " Please Enter a Number for B (4-bit): " , 0dh, 0ah,'$'
    
    Result db " Result F : " , 0dh, 0ah, '$'  

data_segment Ends

stack_segment segment
    dw 256 dup(?) ; Stack space
stack_segment Ends

code_segment segment
Main proc far
    ; Initialize Data Segment
    mov ax,data_segment
    mov ds,ax

;---------------------------------------------------------------------------
; MAIN MENU
;---------------------------------------------------------------------------
OpenMenu:
MOV AH, 06h
               
    mov ah, 9
    lea dx, msg
    int 21h                 ; Display main menu

    mov ah,1
    int 21h                 ; Read user selection into AL

    cmp AL,31h              ; Option 1: Data Format Selection
    je isOne
    cmp AL,32h              ; Option 2: Execute ALU Function
    je isTwo
    cmp AL,33h              ; Option 3: Exit
    je isThree

    ; Handle invalid input
    mov ah, 9
    lea dx, error_msg
    int 21h
    jmp OpenMenu

;---------------------------------------------------------------------------
; OPTION 1: DATA FORMAT SELECTION
;---------------------------------------------------------------------------

isOne:
    ; Print CR/LF
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h

for_error_start:
    mov ah,9
    lea dx, msg_is_one
    int 21h                 ; Display input format menu

    MOV AH,1
    INT 21h  
                   
    mov input_format_choice, al ; Save choice

    ; Print CR/LF
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h

    cmp input_format_choice ,31h              ; Binary selected
    JE OpenMenu
    cmp input_format_choice ,32h              ; Hex selected
    JE OpenMenu

    ; Invalid input
    mov ah,9
    lea dx,error_msg
    int 21h
    jmp for_error_start

;---------------------------------------------------------------------------
; OPTION 2: EXECUTE ALU FUNCTION
;---------------------------------------------------------------------------
isTwo:
    mov bl, input_format_choice
    cmp bl,31h 
   
    je compareAlufunc        ; Binary mode
    cmp bl,32h
    je Hexadecimal   
          ; Hex mode
    jmp defaultBinary       ; Default Binary

;---------------------------------------------------------------------------
; BINARY INPUT MODE
;---------------------------------------------------------------------------

    
defaultBinary:
    
    mov input_format_choice, 31h
    
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h
    mov ah,9
    lea dx,isDefaultBinary
    int 21h

compareAlufunc:
    ; Display ALU functions
    mov ah, 9
    lea dx, functions_msg
    int 21h

    ; Newline
    MOV DL,0Dh
    MOV AH,2
    INT 21h                                                                                 
    MOV DL,0Ah
    INT 21h

    MOV AH,1
    INT 21h

    ; Jump to input block for A/B
    cmp AL,31h
    mov alu_function_choice,al 
    je startOfInput
    cmp AL,32h 
    mov alu_function_choice,al 
    je startOfInput
    cmp AL,33h               
    mov alu_function_choice,al 
    je startOfInput
    cmp AL,34h                 
    mov alu_function_choice,al 
     je startOfInput
    cmp AL,35h                 
    mov alu_function_choice,al 
     je startOfInput
    cmp AL,36h                 
    mov alu_function_choice,al 
     je startOfInput
    cmp AL,37h                 
    mov alu_function_choice,al 
     je startOfInput
    cmp AL,38h                 
    mov alu_function_choice,al 
     je startOfInput
    cmp AL,39h                 
    mov alu_function_choice,al 
     je startOfInput
    ; Invalid function input
    mov ah, 9
    lea dx, error_msg
    int 21h
    jmp isTwo

;---------------------------------------------------------------------------
; INPUT BLOCK FOR A AND B (4-BIT BINARY)
;---------------------------------------------------------------------------
startOfInput:
    ; Newline
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h

    ; Prompt for A
    mov ah, 9
    lea dx, ask_a
    int 21h

    cmp input_format_choice ,32h              ; Hex selected
    JE hexaInput
    ; Read 4-bit binary A
    MOV BL,0
    MOV CX,4

ReadNum1:
    MOV AH,1
    INT 21h
    CMP AL,31h
    JE One_b
    CMP AL,30h
    JE Zero_b

    ; Invalid bit
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h
    mov ah,9
    lea dx,error_msg
    int 21h
    jmp startOfInput

One_b:
    SHL BL,1
    OR BL,1
    JMP Continue

Zero_b:
    SHL BL,1

Continue:
    LOOP ReadNum1
    MOV A,BL        ; Save A in BH

       
inputB:
cmp alu_function_choice, 34h
je functionlabel
cmp alu_function_choice, 39h
je functionlabel
; --- Input B ---
for_error_b:
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h

    mov ah,9
    lea dx, ask_b
    int 21h
    cmp input_format_choice ,32h              ; Hex selected
    JE hexaInput    
    ; Read 4-bit binary B
    MOV BL,0
    MOV CX,4

ReadNum2:
    MOV AH,1
    INT 21h
    CMP AL,31h
    JE One_b2
    CMP AL,30h
    JE Zero_b2

    ; Invalid bit
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h
    mov ah,9
    lea dx,error_msg
    int 21h
    jmp for_error_b

One_b2:
    SHL BL,1
    OR  BL,1
    JMP Continue2

Zero_b2:
    SHL BL,1

Continue2:
    LOOP ReadNum2
    
    mov B,bl
   
    MOV B,BL   
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h
    
functionlabel:
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h
    mov dh,alu_function_choice
    cmp dh,31h
    je  doOp1
    cmp dh,32h
    je  doOp2
    cmp dh,33h
    je  doOp3  
    cmp dh,34h
    je  doOp4
    cmp dh,35h
    je  doOp5
    cmp dh,36h
    je  doOp6
    cmp dh,37h
    je  doOp7
    cmp dh,38h
    je  doOp8
    cmp dh,39h
    je  doOp9

    jmp isTwo

;---------------------------------------------------------------------------
; ALU OPERATIONS LOGIC
;---------------------------------------------------------------------------
doOp1:  ; F = AB
    MOV AL, A
    AND AL, B
    MOV F, Al 
    shl F,4 
    
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop
   
doOp2:  ; F = A OR B
    MOV AL,A
    OR  AL,B
    mov F,AL
    shl F,4
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop

doOp3:  ; F = A' OR B'
    MOV AL, A
    NOT AL
    MOV DL, AL
    MOV AL, B
    NOT AL
    OR  AL, DL 
    mov F,AL
    shl F,4
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop

doOp4:  ; F = A Minus 1
    MOV AL, A
    DEC AL 
    mov F,AL
    shl F,4
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop

doOp5:  ; F = A Plus AB'
    MOV AL,A
    MOV DL,B
    NOT DL
    AND DL,A
    Add AL,DL
    MOV F ,AL
    shl F ,4
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop

doOp6:  ; F = (AB) Plus AB'
    MOV AL, A
    AND AL, B
    MOV DL, A
    MOV DH, B
    NOT DH
    AND DL, DH
    ADD AL, DL
    MOV F , AL
    
    shl F ,4
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop

doOp7:  ; F = A Minus B
    MOV AL, A
    SUB AL, B
    MOV F , AL
    shl F, 4
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop

doOp8:  ; F = A Plus B
    MOV AL, A
    ADD AL, B
    MOV F , AL
    shl F ,4
    MOV CX,4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop

doOp9:  ; F = A Plus A
    MOV AL, A
    ADD AL, A
    MOV F , AL
    shl F , 4
    MOV CX, 4
    mov ah,9
    lea dx, Result
    int 21h
    JMP PrintLoop


;---------------------------------------------------------------------------
; PRINT RESULT IN BINARY AND HEX
;---------------------------------------------------------------------------
PrintLoop:
    
   
    cmp input_format_choice ,31h 
                 ; Hex selected
     JE binaryPrint
     shr F,4 
     cmp F,0Ah
     jb bighex 
     
     
     
     add F,37h 
     jmp  printhex
     bighex:
      
     add F,30h
     printhex:      
     mov ah,9
     lea dx,F
     int 21h
     jmp finalLabel
binaryPrint:      
    SHL F,1
    JC  PrintOne
    MOV DL,'0'
    JMP DoPrint

PrintOne:
    MOV DL,'1'

DoPrint:
    MOV AH,02h
    INT 21h
    LOOP PrintLoop

    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h
 
finalLabel:    
    mov ah,1   
    int 21h
    cmp al,20h  
    mov A,0h
    mov B,0h  
    
    
    mov ah, 06h
    MOV AL, 00h
    MOV BH, 07h
    MOV CX, 0000h
    MOV DX, 184Fh
    INT 10h           
    MOV AH, 02h     
    MOV BH, 0    
    MOV DH, 0    
    MOV DL, 0    
    INT 10h              
    je  OpenMenu                
    jmp isThree
;---------------------------------------------------------------------------
; HEXADECIMAL INPUT MODE
;---------------------------------------------------------------------------
hexadecimal:
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h
    MOV AH,9
    LEA DX,isHexadecimal
    INT 21h 
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h    
    jmp compareAlufunc: 
    
    hexaInput:
       
    MOV AH,1
    INT 21h 
      
    cmp al, '0' 
    jb  error_label
    cmp al,'9'
    jbe below9
 
    cmp al,'F'
    jbe belowF  
    
    error_label:     
    mov ah,9
    lea dx,error_msg
    int 21h   
    jmp hexaInput
        
below9:
    sub al,30h 
    
    
    cmp inputAdone,0h
    jne inputdone 
    mov inputAdone,1
    mov A,al 
    jmp inputB
inputdone:
    mov B,al 
    MOV DL,0Dh
    MOV AH,2
    INT 21h
    MOV DL,0Ah
    INT 21h  
    
jmp functionlabel 

belowF:        

    sub al,37h 
    cmp A,0
    jne inputdone  
    mov A,al   
    jmp inputB
 
 
 
 

  

    jmp compareAlufunc

;---------------------------------------------------------------------------
; OPTION 3: EXIT PROGRAM
;---------------------------------------------------------------------------


isThree:
    MOV AH, 4CH
    INT 21H

Main endp
code_segment Ends
end Main