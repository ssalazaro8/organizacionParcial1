// A_semicolons.tst
// Este archivo de prueba carga el chip, define cómo imprimir resultados,
// y ejecuta un caso específico (x=1, y=2, z=3, op=5).

load ALU323in.hdl;               // Carga el chip principal a probar

output-file ALU323in.out;        // Archivo donde se guardará la salida producida
compare-to ALU323in.cmp;         // Archivo "golden" para comparar resultados esperados
output-list x%D y%D z%D op%D out%D zr%D ng%D ov%D; 
// Define qué señales imprimir y en qué formato.
// %D imprime en decimal (útil para verificar operaciones aritméticas rápido).

set x 1;                         // Asigna x = 1
set y 2;                         // Asigna y = 2
set z 3;                         // Asigna z = 3
set op 5;                        // Asigna op = 5 (en decimal). 5 = 101b.
eval;                            // Evalúa el circuito con esas entradas
output;                          // Imprime una línea con los valores definidos en output-list