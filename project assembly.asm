
;     ANTI-ARTILLERY DEFENSE SYSTEM - FINAL SIMPLE EDITION
;     - Intro
;     - Radar Snapshot
;     - Threat Bar
;     - Interception Point Symbol
;     - Clean Output (No Colors)
;     - No Double Enter

.model small


.data
      
;INTRO      
msg_intro1 db 0dh,0ah,"[ SYSTEM INITIALIZING... ]",0dh,0ah,"$"
msg_intro2 db "Loading ballistic calculator.... OK",0dh,0ah,"$"
msg_intro3 db "Loading tracking module....... OK",0dh,0ah,"$"
msg_intro4 db "Preparing defense system...... OK",0dh,0ah,"$"
msg_intro_done db 0dh,0ah,"System Ready. Press any key to continue.",0dh,0ah,"$"

;HEADERS
msg_sep1 db 0dh,0ah,"----------------------------------------",0dh,0ah,"$"
msg_title db "        ANTI-ARTILLERY DEFENSE REPORT",0dh,0ah,"$"
msg_sep2 db "----------------------------------------",0dh,0ah,"$"

msg_input_title db 0dh,0ah,"[ INPUT DATA ]",0dh,0ah,"$"
msg_calc_title  db 0dh,0ah,"[ CALCULATED DATA ]",0dh,0ah,"$"

;INPUT LABELS
msg_v    db 0dh,0ah,"Projectile velocity (km/h): $"
msg_d    db 0dh,0ah,"Distance to target (km): $"
msg_dir  db 0dh,0ah,"Attack direction (deg): $"
msg_imp  db 0dh,0ah,"Impact time (sec): $"

;OUTPUT LABELS
msg_intdir  db 0dh,0ah,"Interceptor direction (deg): $"
msg_inttime db 0dh,0ah,"Interception time (sec): $"
msg_rem     db 0dh,0ah,"Remaining time before impact (sec): $"

;THREAT
msg_threat db 0dh,0ah,"Threat level: $"
msg_safe db "SAFE   (*)$"
msg_warn db "WARNING (***)$"
msg_crit db "CRITICAL (*****)$"

;RADAR SNAPSHOT
msg_radar_title db 0dh,0ah,"[ RADAR SNAPSHOT ]",0dh,0ah,"$"
msg_radar1 db "A ------------------- X ------------------- D",0dh,0ah,"$"

;INTERCEPTION POINT (Symbolic)
msg_ipoint_title db 0dh,0ah,"Interception point:",0dh,0ah,"$"
msg_ipoint_show db "        [===== X =====]",0dh,0ah,"$"

;END
msg_end db 0dh,0ah,"Simulation finished. Press any key to exit.",0dh,0ah,"$"

;VARIABLES
velocity dw ?
distance dw ?
direction_in dw ?
direction_out dw ?
impact_time dw ?
travel_time dw ?
remaining_time dw ?
intercept_time dw ?
interceptor_velocity dw 100

.code

main proc
    mov ax,@data
    mov ds,ax

;INTRO
    lea dx,msg_intro1
    call print
    lea dx,msg_intro2
    call print
    lea dx,msg_intro3
    call print
    lea dx,msg_intro4
    call print

    lea dx,msg_intro_done
    call print

    mov ah,1
    int 21h   ; wait key


;INPUT PAGE
    lea dx,msg_sep1
    call print
    lea dx,msg_title
    call print
    lea dx,msg_sep2
    call print

    lea dx,msg_input_title
    call print

    ;velocity
    lea dx,msg_v
    call print
    call readnum
    mov velocity,ax

    ;distance
    lea dx,msg_d
    call print
    call readnum
    mov distance,ax

    ;direction
    lea dx,msg_dir
    call print
    call readnum
    mov direction_in,ax

    ;impact time
    lea dx,msg_imp
    call print
    call readnum
    mov impact_time,ax


    ;COMPUTE
    
    call compute_all


    ;OUTPUT PAGE
    
    lea dx,msg_sep1
    call print
    lea dx,msg_title
    call print
    lea dx,msg_sep2
    call print

    lea dx,msg_calc_title
    call print

    ;OUTPUT RESULTS
    
    lea dx,msg_intdir
    call print
    mov ax,direction_out
    call printnum

    lea dx,msg_inttime
    call print
    mov ax,intercept_time
    call printnum

    lea dx,msg_rem
    call print
    mov ax,remaining_time
    call printnum

    ;THREAT LEVEL
    
    lea dx,msg_threat
    call print

    mov ax,remaining_time
    cmp ax,5
    jle critical
    cmp ax,15
    jle warning
    jmp safe

critical:
    lea dx,msg_crit
    call print
    jmp threat_done

warning:
    lea dx,msg_warn
    call print
    jmp threat_done

safe:
    lea dx,msg_safe
    call print

threat_done:


;RADAR SNAPSHOT
    lea dx,msg_radar_title
    call print

    lea dx,msg_radar1
    call print


;INTERCEPTION POINT (SYMBOLIC)
    lea dx,msg_ipoint_title
    call print

    lea dx,msg_ipoint_show
    call print

;END
    lea dx,msg_end
    call print

    mov ah,1
    int 21h

    mov ah,4Ch
    int 21h
main endp


;COMPUTATION ROUTINE

compute_all proc

    ; reverse direction
    mov ax,direction_in
    add ax,180
    cmp ax,360
    jl ok1
    sub ax,360
ok1:
    mov direction_out,ax

    ; travel time = (distance*10)/velocity
    mov ax,distance
    mov bx,10
    mul bx
    mov bx,velocity
    div bx
    mov travel_time,ax

    ; remaining time
    mov ax,impact_time
    sub ax,travel_time
    mov remaining_time,ax

    ; intercept time
    mov ax,distance
    mov bx,10
    mul bx
    mov bx,velocity
    add bx,interceptor_velocity
    div bx
    mov intercept_time,ax

    ret
compute_all endp

;PRINT STRING
print proc
    mov ah,9
    int 21h
    ret
print endp


;READ NUMBER (1 ENTER ONLY)
readnum proc
    push bx
    push cx
    push dx

    mov bx,0
read_loop:
    mov ah,1
    int 21h
    cmp al,0dh
    je done_read

    cmp al,'0'
    jb read_loop
    cmp al,'9'
    ja read_loop

    sub al,'0'
    mov ah,0
    mov cx,ax

    mov ax,bx
    mov dx,0
    mov si,10
    mul si
    mov bx,ax

    add bx,cx
    jmp read_loop

done_read:
    mov ax,bx
    pop dx
    pop cx
    pop bx
    ret
readnum endp

;PRINT NUMBER
printnum proc
    push ax
    push bx
    push cx
    push dx

    mov bx,10
    mov cx,0

    cmp ax,0
    jne pn_loop
    mov dl,'0'
    mov ah,2
    int 21h
    jmp pn_done

pn_loop:
    mov dx,0
    div bx
    push dx
    inc cx
    cmp ax,0
    jne pn_loop

pn_print:
    pop dx
    add dl,'0'
    mov ah,2
    int 21h
    loop pn_print

pn_done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
printnum endp

end main