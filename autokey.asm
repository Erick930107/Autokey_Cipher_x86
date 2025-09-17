INCLUDE Irvine32.inc
.data
    maxLength = 1000
    originalText BYTE maxLength DUP(?)
    plaintext BYTE maxLength DUP(?)
    plaintextLength DWORD ?

    randStringLength DWORD ?
    randString BYTE maxLength DUP(?)
    key BYTE maxLength DUP(?)

    ciphertext BYTE maxLength DUP(?)
    decryptedText BYTE maxLength DUP(?)

    prompt BYTE "Enter the plaintext: ", 0
    FilteredMsg BYTE "Modified plaintext: ", 0
    promptKeyLength BYTE "Enter the random string length (Less than 1000): ", 0
    KeyMsg BYTE "Generated key: ", 0
    Encrypt BYTE "Ciphertext: ", 0
    Decrypt BYTE "Decrypted: ", 0
.code
main PROC
    call InputPlaintext
    call FilterPlaintext
    call KeyGeneration
    call EncryptPlaintext
    call DecryptCiphertext
    exit  
main ENDP

InputPlaintext PROC
    pushad
    mov edx, OFFSET prompt
    call WriteString
    mov edx, OFFSET originalText
    mov ecx, maxLength
    call ReadString
    mov plaintextLength, eax    
    popad
    ret
InputPlaintext ENDP

FilterPlaintext PROC
    pushad
    
    mov ecx, plaintextLength
    mov esi, 0   
    mov edi, 0   
    
Filter_Loop:
    mov al, [originalText + esi]
    
    ; 檢查字符是否為空格、逗號或句號
    cmp al, ' '
    je Skip_Char
    cmp al, ','
    je Skip_Char
    cmp al, '.'
    je Skip_Char

    mov [plaintext + edi], al
    inc edi
    
Skip_Char:
    inc esi
    loop Filter_Loop

    mov BYTE PTR [plaintext + edi], 0
    
    ; 更新 plaintext 長度
    mov plaintextLength, edi

    mov edx, OFFSET FilteredMsg
    call WriteString
    mov edx, OFFSET plaintext
    call WriteString
    call Crlf
    
    popad
    ret
FilterPlaintext ENDP

KeyGeneration PROC
    pushad
    call Randomize
    
    mov edx, OFFSET promptKeyLength
    call WriteString
    call ReadInt
    mov randStringLength, eax
    
    mov ecx, randStringLength
    mov esi, 0
randomString:
    mov eax, 93           ; 7Dh-21h+1=93
    call RandomRange
    add eax, 33          ; 加上 21h 
    mov [randString+esi], al
    inc esi
    loop randomString
    mov BYTE PTR [randString+esi], 0
    
    mov ecx, randStringLength
    mov esi, 0
L1:
    mov al, [randString+esi]
    mov [key+esi], al
    inc esi
    loop L1
    
    ; 剩餘的key
    mov edi, 0          
    mov esi, randStringLength   
    
    mov ecx, plaintextLength
    sub ecx, randStringLength
    jle Done           
    
L2:
    mov al, [plaintext+edi]
    mov [key+esi], al
    inc esi
    inc edi
    
    cmp edi, plaintextLength
    jb Continue_L2
    mov edi, 0
    
Continue_L2:
    loop L2             
    
Done:
    mov ecx, plaintextLength
    mov byte ptr [key+ecx], 0

    mov edx, OFFSET KeyMsg
    call WriteString
    mov edx, OFFSET key
    call WriteString
    call Crlf
    
    popad
    ret
KeyGeneration ENDP

EncryptPlaintext PROC
    pushad
    mov edx, OFFSET Encrypt
    call WriteString
    
    mov ecx, plaintextLength
    mov esi, 0
L1:
    mov al, [plaintext+esi]
    xor al, [key+esi]
    mov [ciphertext+esi], al
    movzx eax, al  
    inc esi
    loop L1
    mov byte ptr [ciphertext+esi], 0
    
    mov edx, OFFSET ciphertext
    call WriteString
    call Crlf
    
    popad
    ret
EncryptPlaintext ENDP

DecryptCiphertext PROC
    pushad
    mov edx, OFFSET Decrypt
    call WriteString
    
    mov ecx, plaintextLength
    mov esi, 0
L1:
    mov al, [ciphertext+esi]
    xor al, [key+esi]
    mov [decryptedText+esi], al
    inc esi
    loop L1
    mov byte ptr [decryptedText+esi], 0
    
    mov edx, OFFSET decryptedText
    call WriteString
    call Crlf
    
    popad
    ret
DecryptCiphertext ENDP

END main