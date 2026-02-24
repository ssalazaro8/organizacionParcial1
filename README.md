# Parcial 1 - ALU323in (Organización de Computadores)

**Materia:** Organización de Computadores  
**Profesor:** Edison Valencia  
**Integrantes:**  
- Pablo Posada  
- Samuel Salazar Ospina  

---

## Descripción
Este proyecto implementa una **ALU combinacional de 32 bits con 3 entradas** (`x`, `y`, `z`) y una señal de control `op[3]`.  
El diseño está construido de forma jerárquica, desde módulos básicos (HalfAdder/FullAdder) hasta módulos de 32 bits (Add32, Inc32, Muxes, etc.) y el chip final `ALU323in`.

La ALU trabaja con números **signed en complemento a 2** y entrega, además del resultado, las banderas:
- `zr` (resultado cero),
- `ng` (resultado negativo),
- `ov` (overflow signed en operaciones aritméticas).

---

## Entradas y salidas

### Entradas
- `x[32]`, `y[32]`, `z[32]`: operandos signed (complemento a 2)
- `op[3]`: selección de operación

### Salidas
- `out[32]`: resultado de la operación seleccionada
- `zr`: 1 si `out == 0`
- `ng`: bit de signo `out[31]`
- `ov`: overflow signed (solo en operaciones aritméticas definidas)

---

## Tabla de control (Unidad de Control)

### Interpretación de `op`
La selección se realiza en 2 niveles (por grupos):

- `op[2]` selecciona el **grupo**:
  - `op[2] = 0` → **grupo g0**
  - `op[2] = 1` → **grupo g1**
- `op[1:0]` selecciona la operación dentro del grupo (vía `Mux4Way32`)

### Tabla de control (op[2:0])

| op (bin) | op (dec) | Operación | Descripción |
|---|---:|---|---|
| 000 | 0 | `out = x + y` | suma signed |
| 001 | 1 | `out = x - y` | resta: `x + (-y)` |
| 010 | 2 | `out = x XOR y` | XOR bit a bit |
| 011 | 3 | `out = x + 1` | incremento |
| 100 | 4 | `out = x - 1` | decremento |
| 101 | 5 | `out = x + y + z` | suma de 3 operandos |
| 110 | 6 | `out = z - x + y` | `(z + (-x)) + y` |
| 111 | 7 | `out = 0` | salida cero |

---

## Flags (banderas)

| Flag | Implementación | Significado |
|---|---|---|
| `zr` | `Zero32(in=out)` | 1 si todos los bits de `out` son 0 |
| `ng` | `ng = out[31]` | 1 si `out` es negativo (MSB=1 en C2) |
| `ov` | lógica de overflow signed + multiplexado por `op` | 1 si hubo overflow en la operación aritmética seleccionada |

### Nota sobre overflow (ov)
Overflow signed ocurre cuando:

- **Suma:** dos operandos con el mismo signo producen resultado con signo distinto.
- **Resta:** operandos con distinto signo producen resultado con signo inesperado.

En este diseño, `ov` se activa únicamente en:

- `x + y` (op=000)
- `x - y` (op=001)
- `x + y + z` (op=101)
- `z - x + y` (op=110)

Para operaciones lógicas (`XOR`, `ZERO`) e incremento/decremento (según implementación), `ov` se fuerza a 0.

---

## Arquitectura (resumen)

### Módulos jerárquicos principales
- **HalfAdder / FullAdder**: sumadores de 1 bit.
- **Add32**: sumador ripple-carry de 32 bits.
- **Inc32**: incrementador (`in + 1`).
- **Not32, Xor32**: operaciones bit a bit.
- **Mux32, Mux4Way32**: multiplexores de bus.
- **Zero32**: detector de cero.
- **ALU323in**: integración final.

### Flujo interno del ALU

1. **Pre-cálculos**
   - `negY = -y = ~y + 1`
   - `negX = -x = ~x + 1`
   - `decX = x - 1`

2. **Cálculo paralelo**
   - `sumXY`
   - `subXY`
   - `xorXY`
   - `incX`
   - `decX`
   - `sumXYZ`
   - `zMinusXPlusY`
   - `zeroBus`

3. **Selección**
   - `Mux4Way32` (grupo g0)
   - `Mux4Way32` (grupo g1)
   - `Mux32` final con `op[2]`

4. **Cálculo de flags**
   - `zr`, `ng`, `ov`

---

# Casos de prueba sugeridos

Estos casos permiten validar correctamente las banderas y el comportamiento signed.

---

## 1️⃣ Caso normal sin overflow
**Operación:** `x + y`  

x = 5
y = 3
op = 000
Resultado esperado: 8
zr = 0
ng = 0
ov = 0

---

---

## 2️⃣ Overflow positivo (suma)
**Operación:** `x + y`


x = 2147483647 (0x7FFFFFFF)
y = 1
op = 000


Resultado esperado:
- out = -2147483648 (overflow signed)
- zr = 0
- ng = 1
- ov = 1

---

## 3️⃣ Overflow negativo (suma)

x = -2147483648 (0x80000000)
y = -1
op = 000


Resultado esperado:
- out = 2147483647
- ng = 0
- ov = 1

---

## 4️⃣ Resultado cero
**Operación:** `x - x`


x = 25
y = 25
op = 001


Resultado esperado:
- out = 0
- zr = 1
- ng = 0
- ov = 0

---

## 5️⃣ Resultado negativo sin overflow

x = 5
y = 10
op = 001 (x - y)


Resultado esperado:
- out = -5
- zr = 0
- ng = 1
- ov = 0

---

## 6️⃣ Operación lógica (sin overflow)

x = 6
y = 3
op = 010 (XOR)


Resultado esperado:
- out = 5
- zr = 0
- ng = 0
- ov = 0

---

## 7️⃣ Operación con tres operandos

x = 1
y = 2
z = 3
op = 101


Resultado esperado:
- out = 6
- zr = 0
- ng = 0
- ov = 0

---

## Pruebas en Hardware Simulator

Los tests se ejecutan en **nand2tetris Hardware Simulator** con archivos `.tst`.

⚠️ Importante:
- Usar `;` al final de cada línea en los scripts `.tst`.
- Verificar coincidencia entre `.out` y `.cmp`.

---

## Conclusión

La ALU323in implementa correctamente:

- Operaciones aritméticas signed con detección de overflow
- Operaciones lógicas
- Manejo de tres operandos
- Generación correcta de flags
- Diseño modular y jerárquico

El sistema cumple con los requisitos del parcial y sigue principios de organización estructural y reutilización de modulos.