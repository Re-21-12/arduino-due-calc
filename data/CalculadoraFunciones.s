/*
 * CalculadoraFunciones.s
 * ----------------------
 * Implementación en ensamblador ARM (Thumb) de la lógica principal de la
 * calculadora para Arduino Due (Cortex-M3). Este archivo contiene:
 *   - Menús y flujo de control (calculadora_main)
 *   - Rutinas de lectura/obtención de números
 *   - Operaciones aritméticas elementales (suma, resta, mul, div)
 *   - Funciones matemáticas auxiliares (division_entera, sqrt_entera)
 *
 * Convenciones y notas:
 *   - Plataforma: ARM Cortex-M3, Thumb (las llamadas usan r0..r3 para
 *     parámetros y r0 para el valor de retorno).
 *   - Las funciones externas a C/C++ deben declararse `global` y son
 *     invocadas desde/por el sketch Arduino a través de enlace C.
 *   - `int_to_ascii` es una función C (declared en el .h) que toma
 *     r0 = valor (int) y r1 = puntero al buffer donde escribir la cadena.
 *   - Las funciones que devuelven enteros colocan el resultado en r0.
 *   - El código respeta las convenciones de preservación de registros
 *     (callee-saved) donde corresponde (ver push/pop en cada función).
 *
 * Estructura general:
 *   - .rodata: cadenas para el LCD
 *   - .bss: buffer temporal para conversión a ASCII
 *   - .text: código (puntos de entrada globales y subrutinas)
 */
.syntax unified
.cpu cortex-m3
.thumb

/***************  Cadenas  ****************/
.section .rodata
/* Menú paginado (caben en 16 caracteres por línea) */
msg_p1_l1:      .asciz "MiCalc 1:+ 2:-"
msg_p1_l2:      .asciz "3:* 4:/  >>"     /* >> = ver más */
msg_p2_l1:      .asciz "5:x^2 6:sqrt"
msg_p2_l2:      .asciz "<< 7:sin 8:cos"  /* << = volver */

msg_primero:    .asciz "Valor A: "
msg_segundo:    .asciz "Valor B: "
msg_resultado:  .asciz "Resultado ="
msg_error:      .asciz "ERROR!!!"
blanks16:       .asciz "                " /* 16 espacios */

/***************  BSS  ********************/
.section .bss
.balign 4
buffer:         .space 32

/***************  Código  *****************/
.section .text

/* ======= Punto de entrada llamado desde C ======= */
.global calculadora_main
.type   calculadora_main, %function
.thumb_func
calculadora_main:
    push {lr}
    b    menu_p1                   /* arrancar en página 1 */

/* ===== Menú paginado ===== */
menu_p1:                            /* Página 1 (1..4) */
    bl  lcd_clear
    ldr r0, =msg_p1_l1
    bl  lcd_print_string
    bl  lcd_nueva_linea
    ldr r0, =msg_p1_l2
    bl  lcd_print_string
wait_p1:
    bl  leer_teclado
    cmp r0, #'A'        /* A => ir a página 2 */
    beq menu_p2

    cmp r0, #'1'        /* 1..4 => operaciones */
    beq op_suma
    cmp r0, #'2'
    beq op_resta
    cmp r0, #'3'
    beq op_mul
    cmp r0, #'4'
    beq op_div
    b   wait_p1

menu_p2:                            /* Página 2 (5..8) */
    bl  lcd_clear
    ldr r0, =msg_p2_l1
    bl  lcd_print_string
    bl  lcd_nueva_linea
    ldr r0, =msg_p2_l2
    bl  lcd_print_string
wait_p2:
    bl  leer_teclado
    cmp r0, #'B'        /* B => volver a página 1 */
    beq menu_p1

    cmp r0, #'5'        /* 5..8 => operaciones */
    beq op_cuad
    cmp r0, #'6'
    beq op_sqrt
    cmp r0, #'7'
    beq op_sin
    cmp r0, #'8'
    beq op_cos
    b   wait_p2

/* ---------- Operaciones ---------- */
op_suma:
    bl  obtener_dos_numeros       /* r1 = a, r2 = b */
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
    mov r0, r1                     /* a */
    mov r1, r2                     /* b */
    bl  division_entera
    bl  mostrar_resultado
    b   menu_p1
op_div_err:
    bl  lcd_clear
    ldr r0, =msg_error
    bl  lcd_print_string
    bl  leer_teclado               /* pausa para ver el error */
    b   menu_p1

op_cuad:
    bl  obtener_un_numero
    mul r0, r1, r1
    bl  mostrar_resultado
    b   menu_p1

op_sqrt:
    bl  obtener_un_numero
    mov r0, r1
    bl  sqrt_entera
    bl  mostrar_resultado
    b   menu_p1

op_sin:
    bl  obtener_un_numero
    mov r0, r1
    bl  sin_approx
    bl  mostrar_resultado
    b   menu_p1

op_cos:
    bl  obtener_un_numero
    mov r0, r1
    bl  cos_approx
    bl  mostrar_resultado
    b   menu_p1

/* ---------- Subrutinas de entrada ---------- */
.type obtener_dos_numeros, %function
.thumb_func
obtener_dos_numeros:
    push {r4, lr}                  /* r4 = callee-saved */
    bl  lcd_clear
    ldr r0, =msg_primero
    bl  lcd_print_string           /* L1: prompt */
    bl  leer_numero                /* L2: "Num: " y captura */
    mov r4, r0                     /* guardar primero en r4 (seguro) */

    bl  lcd_clear
    ldr r0, =msg_segundo
    bl  lcd_print_string
    bl  leer_numero
    mov r2, r0                     /* r2 = segundo */
    mov r1, r4                     /* restaurar primero en r1 */
    pop {r4, pc}

.type obtener_un_numero, %function
.thumb_func
obtener_un_numero:
    push {lr}
    bl  lcd_clear
    ldr r0, =msg_primero
    bl  lcd_print_string
    bl  leer_numero
    mov r1, r0                     /* r1 = valor */
    pop {pc}

/* ---------- Mostrar resultado (con pausa) ---------- */
.type mostrar_resultado, %function
.thumb_func
mostrar_resultado:
    push {r4, lr}
    mov  r4, r0                    /* guardar el resultado */

    bl   lcd_clear
    ldr  r0, =msg_resultado        /* L1: "Resultado:" */
    bl   lcd_print_string

    bl   lcd_nueva_linea           /* L2 */
    ldr  r0, =blanks16             /* limpiar visual por si acaso */
    bl   lcd_print_string
    bl   lcd_nueva_linea

    mov  r0, r4                    /* r0 = valor */
    ldr  r1, =buffer               /* r1 = &buffer */
    bl   int_to_ascii              /* buffer <- itoa(valor) */

    ldr  r0, =buffer               /* recargar puntero (no confíes en r1) */
    bl   lcd_print_string

    bl   leer_teclado              /* pausa visible */
    pop  {r4, pc}

/* ======= Matemática (sin UDIV) ======= */
/* r0=a, r1=b -> r0=a/b (entero). Si b==0 -> 0 */
.global division_entera
.type   division_entera, %function
.thumb_func
division_entera:
    push {r2, lr}
    movs r2, #0
    cmp  r1, #0
    beq  2f
1:
    cmp  r0, r1
    blt  2f
    subs r0, r0, r1
    adds r2, r2, #1
    b    1b
2:
    mov  r0, r2
    pop  {r2, pc}

/* sqrt entera (⌊√n⌋) correcta: conserva n en r5 */
.global sqrt_entera
.type   sqrt_entera, %function
.thumb_func
sqrt_entera:
    push {r2-r5, lr}        /* r2=guess, r3=iter, r5=n (guardado) */
    mov  r5, r0             /* r5 = n original */

    cmp  r5, #0             /* casos pequeños */
    beq  sqrt0
    cmp  r5, #1
    beq  sqrt1

    lsrs r2, r5, #1         /* guess = n/2 */
    movs r3, #60            /* tope de iteraciones */

1:  mov  r0, r5             /* r0 = n (siempre el original) */
    mov  r1, r2             /* r1 = guess actual */
    bl   division_entera    /* r0 = n/guess (entero) */
    adds r0, r0, r2         /* r0 = n/guess + guess */
    lsrs r0, r0, #1         /* r0 = nuevo guess (promedio) */

    cmp  r0, r2
    beq  2f                 /* convergió */
    mov  r2, r0             /* guess = nuevo guess */
    subs r3, r3, #1
    bne  1b

2:  mov  r0, r2             /* devolver ⌊√n⌋ */
    pop  {r2-r5, pc}

sqrt0:
    movs r0, #0
    pop  {r2-r5, pc}
sqrt1:
    movs r0, #1
    pop  {r2-r5, pc}

/* Stubs trigonométricos */
.global sin_approx, cos_approx
.type   sin_approx, %function
.thumb_func
sin_approx:
    movs r0, #0
    bx   lr

.type   cos_approx, %function
.thumb_func
cos_approx:
    movs r0, #0
    bx   lr

