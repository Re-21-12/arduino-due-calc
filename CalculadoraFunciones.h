#include <Key.h>
#include <Keypad.h>
#include <LiquidCrystal_I2C.h>

#ifndef CALCULADORA_FUNCIONES_H
#define CALCULADORA_FUNCIONES_H

#ifdef __cplusplus
extern "C" {
#endif

void calculadora_main(void);

/* === LCD / E/S === */
void lcd_init(void);
void lcd_clear(void);
void lcd_print_string(const char *s);
void lcd_print_char(char c);
void lcd_nueva_linea(void);

/* === Teclado / Lectura === */
int  leer_teclado(void);
int  leer_numero(void);

/* === Matemática básica === */
int  division_entera(int a, int b);
int  sqrt_entera(int n);

/* === Trigonometría / Avanzadas === */
int  sin_approx(int ang);
int  cos_approx(int ang);
int  tan_approx(int ang);
int  factorial(int n);
int  exp_approx(int n);
int  ln_approx(int n);

/* === Utilidad === */
void int_to_ascii(int value, char *buffer);

#ifdef __cplusplus
}
#endif

#endif
