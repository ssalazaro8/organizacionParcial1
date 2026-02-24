// B_commas.tst
// Este test muestra un formato incorrecto: usa comas en lugar de ';'.
// Muchos simuladores de Nand2Tetris fallan con esto.

load ALU323in.hdl,                 // <- debería ser ';'
output-file ALU323in.out,          // <- debería ser ';'
compare-to ALU323in.cmp,           // <- debería ser ';'
output-list x%D y%D z%D op%D out%D zr%D ng%D ov%D;  // este sí termina en ;

set x 1,                           // <- debería ser ';'
set y 2,                           // <- debería ser ';'
set z 3,                           // <- debería ser ';'
set op 5,                          // <- debería ser ';'
eval,                              // <- debería ser ';'
output;                            // este sí termina en ;