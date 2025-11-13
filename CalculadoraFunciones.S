.syntax unified
.cpu cortex-m3
.thumb

/********************************************
 * CALCULADORA ARM ENSAMBLADOR (.S)
 * Compatible con Arduino DUE (SAM3X8E)
 * Operaciones básicas + funciones por series
 ********************************************/

/*************** Cadenas  ****************/
.section .rodata
msg_p1_l1:       .asciz "MiCalc 1:+ 2:-"
msg_p1_l2:       .asciz "3:* 4:/  >>"
msg_p2_l1:       .asciz "5:x^2 6:sqrt"
msg_p2_l2:       .asciz "<< 7:sin 8:cos A:>>"
msg_p3_l1:       .asciz "9:tan A:fact"
msg_p3_l2:       .asciz "B:exp C:ln <<"
msg_primero:     .asciz "Valor A: "
msg_segundo:     .asciz "Valor B: "
msg_resultado:  .asciz "Resultado ="
msg_error:       .asciz "ERROR!!!"
blanks16:        .asciz "                "

/*************** BSS  ********************/
.section .bss
.balign 4
buffer:          .space 32

/*************** Código  *****************/
.section .text

.global calculadora_main
.type calculadora_main, %function
.thumb_func
calculadora_main:
    push {lr}
    b   menu_p1

/* ===== Menú 1 ===== */
menu_p1:
    bl  lcd_clear
    ldr r0, =msg_p1_l1
    bl  lcd_print_string
    bl  lcd_nueva_linea
    ldr r0, =msg_p1_l2
    bl  lcd_print_string
wait_p1:
    bl  leer_teclado
    cmp r0, #'A'
    beq menu_p2
    cmp r0, #'1'
    beq op_suma
    cmp r0, #'2'
    beq op_resta
    cmp r0, #'3'
    beq op_mul
    cmp r0, #'4'
    beq op_div
    b   wait_p1

/* ===== Menú 2 ===== */
menu_p2:
    bl  lcd_clear
    ldr r0, =msg_p2_l1
    bl  lcd_print_string
    bl  lcd_nueva_linea
    ldr r0, =msg_p2_l2
    bl  lcd_print_string
wait_p2:
    bl  leer_teclado
    cmp r0, #'B'
    beq menu_p1
    cmp r0, #'A'
    beq menu_p3
    cmp r0, #'5'
    beq op_cuad
    cmp r0, #'6'
    beq op_sqrt
    cmp r0, #'7'
    beq op_sin
    cmp r0, #'8'
    beq op_cos
    b   wait_p2

/* ===== Menú 3 ===== */
menu_p3:
    bl  lcd_clear
    ldr r0, =msg_p3_l1
    bl  lcd_print_string
    bl  lcd_nueva_linea
    ldr r0, =msg_p3_l2
    bl  lcd_print_string
wait_p3:
    bl  leer_teclado
    cmp r0, #'C'
    beq menu_p2
    cmp r0, #'9'
    beq op_tan
    cmp r0, #'A'
    beq op_fact
    cmp r0, #'B'
    beq op_exp
    cmp r0, #'D'
    beq op_ln
    b   wait_p3

/* ---------- Operaciones ---------- */
op_suma:
    bl  obtener_dos_numeros
    adds r0, r1, r2
    bl  mostrar_resultado
    b   menu_p1

op_resta:
    bl  obtener_dos_numeros
    subs r0, r1, r2
    bl  mostrar_resultado
    b   menu_p1

op_mul:
    bl  obtener_dos_numeros
    mul r0, r1, r2
    bl  mostrar_resultado
    b   menu_p1

op_div:
    bl  obtener_dos_numeros
    cmp r2, #0
    beq op_div_err
    mov r0, r1
    mov r1, r2
    bl  division_entera
    bl  mostrar_resultado
    b   menu_p1
op_div_err:
    bl  lcd_clear
    ldr r0, =msg_error
    bl  lcd_print_string
    bl  leer_teclado
    b   menu_p1

op_cuad:
    bl  obtener_un_numero
    mul r0, r1, r1
    bl  mostrar_resultado
    b   menu_p2

op_sqrt:
    bl  obtener_un_numero
    mov r0, r1
    bl  sqrt_entera
    bl  mostrar_resultado
    b   menu_p2

op_sin:
    bl  obtener_un_numero
    mov r0, r1
    bl  sin_approx
    bl  mostrar_resultado
    b   menu_p2

op_cos:
    bl  obtener_un_numero
    mov r0, r1
    bl  cos_approx
    bl  mostrar_resultado
    b   menu_p2

op_tan:
    bl  obtener_un_numero
    mov r0, r1
    bl  tan_approx
    bl  mostrar_resultado
    b   menu_p3

op_fact:
    bl  obtener_un_numero
    mov r0, r1
    bl  factorial
    bl  mostrar_resultado
    b   menu_p3

op_exp:
    bl  obtener_un_numero
    mov r0, r1
    bl  exp_approx
    bl  mostrar_resultado
    b   menu_p3

op_ln:
    bl  obtener_un_numero
    mov r0, r1
    bl  ln_approx
    bl  mostrar_resultado
    b   menu_p3


/********************************************
 * Subrutinas auxiliares
 ********************************************/

.type obtener_dos_numeros, %function
.thumb_func
obtener_dos_numeros:
    push {r4, lr}
    bl  lcd_clear
    ldr r0, =msg_primero
    bl  lcd_print_string
    bl  leer_numero
    mov r4, r0
    bl  lcd_clear
    ldr r0, =msg_segundo
    bl  lcd_print_string
    bl  leer_numero
    mov r2, r0
    mov r1, r4
    pop {r4, pc}

.type obtener_un_numero, %function
.thumb_func
obtener_un_numero:
    push {lr}
    bl  lcd_clear
    ldr r0, =msg_primero
    bl  lcd_print_string
    bl  leer_numero
    mov r1, r0
    pop {pc}

.type mostrar_resultado, %function
.thumb_func
mostrar_resultado:
    push {r4, lr}
    mov  r4, r0
    bl   lcd_clear
    ldr  r0, =msg_resultado
    bl   lcd_print_string
    bl   lcd_nueva_linea
    ldr  r0, =blanks16
    bl   lcd_print_string
    bl   lcd_nueva_linea
    mov  r0, r4
    ldr  r1, =buffer
    bl   int_to_ascii
    ldr  r0, =buffer
    bl   lcd_print_string
    bl   leer_teclado
    pop  {r4, pc}

/********************************************
 * Operaciones matemáticas
 ********************************************/

.global division_entera
.type division_entera, %function
.thumb_func
division_entera:
    push {r2, lr}
    movs r2, #0
    cmp  r1, #0
    beq  div_fin
div_loop:
    cmp  r0, r1
    blt  div_fin
    subs r0, r0, r1
    adds r2, r2, #1
    b    div_loop
div_fin:
    mov  r0, r2
    pop  {r2, pc}

/* sqrt_entera */
.global sqrt_entera
.type sqrt_entera, %function
.thumb_func
sqrt_entera:
    push {r2-r5, lr}
    mov  r5, r0
    cmp  r5, #0
    beq  sqrt0
    cmp  r5, #1
    beq  sqrt1
    lsrs r2, r5, #1
sqrt_loop:
    mov  r0, r5
    mov  r1, r2
    bl   division_entera
    adds r0, r0, r2
    lsrs r0, r0, #1
    cmp  r0, r2
    beq  sqrt_end
    mov  r2, r0
    b    sqrt_loop
sqrt_end:
    mov  r0, r2
    pop  {r2-r5, pc}
sqrt0:
    movs r0, #0
    pop  {r2-r5, pc}
sqrt1:
    movs r0, #1
    pop  {r2-r5, pc}

/********************************************
 * Series trigonométricas y exponenciales
 ********************************************/

/* --- sin(x) ≈ x - x³/6 (x en radianes ×1000) --- */
.global sin_approx
.type sin_approx, %function
.thumb_func
sin_approx:
    push {r1-r6, lr}
    mov   r4, r0
    ldr   r1, =3142        @ CORRECCIÓN: Usar LDR para 3142
    mul   r2, r4, r1
    movs  r1, #180
    mov   r0, r2
    bl    division_entera
    mov   r4, r0
    mov   r0, r4
    mul   r2, r0, r4
    movs  r0, r2
    movs  r1, #1000
    bl    division_entera
    mov   r5, r0
    mov   r0, r5
    mul   r2, r0, r4
    movs  r0, r2
    movs  r1, #1000
    bl    division_entera
    mov   r6, r0
    movs  r0, r6
    movs  r1, #6
    bl    division_entera
    mov   r6, r0
    mov   r0, r4
    subs  r0, r0, r6
    pop {r1-r6, pc}

/* --- cos(x) ≈ 1 - x²/2 --- */
.global cos_approx
.type cos_approx, %function
.thumb_func
cos_approx:
    push {r1-r6, lr}
    mov   r4, r0
    ldr   r1, =3142        @ CORRECCIÓN: Usar LDR para 3142
    mul   r2, r4, r1
    movs  r1, #180
    mov   r0, r2
    bl    division_entera
    mov   r4, r0
    mov   r0, r4
    mul   r2, r0, r4
    movs  r0, r2
    movs  r1, #1000
    bl    division_entera
    mov   r5, r0
    movs  r0, r5
    movs  r1, #2
    bl    division_entera
    mov   r6, r0
    movs  r0, #1000
    subs  r0, r0, r6
    pop {r1-r6, pc}

/* --- tan(x) = sin/cos --- */
.global tan_approx
.type tan_approx, %function
.thumb_func
tan_approx:
    push {r1-r6, lr}
    mov   r4, r0
    mov   r0, r4
    bl    sin_approx
    mov   r1, r0
    mov   r0, r4
    bl    cos_approx
    mov   r2, r0
    cmp   r2, #0
    beq   tan_err
    mov   r0, r1
    movs  r1, #1000
    mul   r0, r0, r1
    mov   r1, r2
    bl    division_entera
    pop {r1-r6, pc}
tan_err:
    ldr   r0, =9999        @ CORRECCIÓN: Usar LDR para 9999
    pop {r1-r6, pc}

/* --- factorial --- */
.global factorial
.type factorial, %function
.thumb_func
factorial:
    push {r1-r3, lr}
    movs r1, #1
1:
    cmp r0, #1
    blt 2f
    mul r1, r1, r0
    subs r0, r0, #1
    b   1b
2:
    mov r0, r1
    pop {r1-r3, pc}

/* --- e^x (serie hasta x^5/5!) --- */
.global exp_approx
.type exp_approx, %function
.thumb_func
exp_approx:
    push {r1-r7, lr}
    mov   r1, r0
    movs  r2, #1000
    mul   r4, r1, r2
    movs  r5, #1000
    adds  r5, r5, r4
    mov   r6, r4
    movs  r7, #2
exp_loop:
    cmp   r7, #6
    bge   exp_end
    mov   r0, r6
    mul   r2, r0, r4
    movs  r0, r2
    movs  r1, #1000
    bl    division_entera
    mov   r6, r0
    mov   r0, r6
    mov   r1, r7
    bl    division_entera
    adds  r5, r5, r0
    adds  r7, r7, #1
    b     exp_loop
exp_end:
    mov   r0, r5
    pop {r1-r7, pc}

/* --- ln(x) ≈ x - x²/2 + x³/3 - x⁴/4 + x⁵/5 --- */
.global ln_approx
.type ln_approx, %function
.thumb_func
ln_approx:
    push {r1-r7, lr}
    mov   r1, r0
    movs  r2, #1000
    mul   r4, r1, r2
    cmp   r4, #0
    beq   ln_err
    subs  r5, r4, #1000
    cmp   r5, #0
    beq   ln_zero
    mov   r6, r5
    mov   r3, r5
    movs  r7, #2
ln_loop:
    cmp   r7, #6
    bge   ln_end
    mov   r0, r3
    mul   r2, r0, r5
    movs  r0, r2
    movs  r1, #1000
    bl    division_entera
    mov   r3, r0
    mov   r0, r3
    mov   r1, r7
    bl    division_entera
    mov   r2, r0
    tst   r7, #1
    beq  ln_sub
    adds  r6, r6, r2
    b    ln_next
ln_sub:
    subs  r6, r6, r2
ln_next:
    adds  r7, r7, #1
    b    ln_loop
ln_end:
    mov   r0, r6
    pop {r1-r7, pc}
ln_zero:
    movs  r0, #0
    pop {r1-r7, pc}
ln_err:
    movs  r0, #0
    pop {r1-r7, pc}