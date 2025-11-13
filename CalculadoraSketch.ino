/*******************************************************************************
 * CalculadoraSketch.ino
 * ---------------------
 * Sketch principal para Arduino Due que proporciona la implementación en C/C++
 * de las rutinas de E/S (LCD, teclado) utilizadas por el núcleo de la
 * calculadora implementado en ensamblador (CalculadoraFunciones.s).
 ******************************************************************************/

#include <Wire.h>
#include <LiquidCrystal_I2C.h>
#include <Keypad.h>
#include "CalculadoraFunciones.h"

// ================== OBJETOS GLOBALES ==================
LiquidCrystal_I2C lcd(0x27, 16, 2);   // Cambia 0x27 a 0x3F si tu módulo I2C lo usa

const byte FILAS = 4, COLUMNAS = 4;
char teclas[FILAS][COLUMNAS] = {
  {'1','2','3','A'},
  {'4','5','6','B'},
  {'7','8','9','C'},
  {'*','0','#','D'}
};
byte pinesFilas[FILAS]       = {2,3,4,5};
byte pinesColumnas[COLUMNAS] = {6,7,8,9};
Keypad teclado = Keypad(makeKeymap(teclas), pinesFilas, pinesColumnas, FILAS, COLUMNAS);

// ========== PROTOTIPOS CON C LINKAGE (los llama el ASM) ==========
#ifdef __cplusplus
extern "C" {
#endif
  void lcd_init(void);
  void lcd_clear(void);
  void lcd_print_string(const char *s);
  void lcd_print_char(char c);
  void lcd_nueva_linea(void);

  int  leer_teclado(void);
  int  leer_numero(void);
  void int_to_ascii(int value, char *buffer);

  void calculadora_main(void);
#ifdef __cplusplus
}
#endif

// ========= PROTOTIPOS C++ (internos) =========
void lcd_set_cursor(uint8_t col, uint8_t row);
void lcd_clear_line(uint8_t line);
void esperar_tecla(void);

// ================== IMPLEMENTACIONES ==================
extern "C" void lcd_init(void) {
  lcd.init();
  lcd.backlight();
  lcd.clear();
}

extern "C" void lcd_clear(void) { lcd.clear(); }
extern "C" void lcd_print_string(const char *s) { lcd.print(s); }
extern "C" void lcd_print_char(char c) { lcd.print(c); }
extern "C" void lcd_nueva_linea(void) { lcd.setCursor(0, 1); }

extern "C" int leer_teclado(void) {
  char k = NO_KEY;
  while ((k = teclado.getKey()) == NO_KEY) { /* espera activa */ }
  return (int)k;
}

extern "C" int leer_numero(void) {
  long valor = 0;
  bool negativo = false;
  int  digitos = 0;

  lcd_clear_line(1);
  lcd_set_cursor(0, 1);
  lcd.print("Valor: ");

  for (;;) {
    char k = NO_KEY;
    while ((k = teclado.getKey()) == NO_KEY) {}

    if (k >= '0' && k <= '9') {
      if (digitos < 10) {
        valor = valor * 10 + (k - '0');
        digitos++;
        lcd_print_char(k);
      }
    } else if (k == '#' || k == '*') {
      return (int)(negativo ? -valor : valor);
    } else if (k == 'C') {
      valor = 0; digitos = 0; negativo = false;
      lcd_clear_line(1);
      lcd_set_cursor(0, 1);
      lcd.print("Valor: ");
    } else if (k == '-' && digitos == 0) {
      negativo = !negativo;
      lcd_print_char('-');
    }
  }
}

extern "C" void int_to_ascii(int value, char *buffer) {
  sprintf(buffer, "%d", value);
}

// ---- Utilidades internas ----
void lcd_set_cursor(uint8_t col, uint8_t row) { lcd.setCursor(col, row); }

void lcd_clear_line(uint8_t line) {
  if (line > 1) line = 1;
  lcd.setCursor(0, line);
  for (uint8_t i = 0; i < 16; ++i) lcd.print(' ');
  lcd.setCursor(0, line);
}

void esperar_tecla(void) {
  char k = NO_KEY;
  while ((k = teclado.getKey()) == NO_KEY) {}
  delay(100);
  while (teclado.getKey() != NO_KEY) {}
}

// ================== ARDUINO ==================
void setup() {
  lcd_init();
  lcd_print_string("Calculadora ARM");
  delay(1200);
  lcd_clear();
  calculadora_main();   // flujo en ASM
}

void loop() {
  // Vacío: el control lo lleva el ASM
}
