// ALU323in.tst
// Test mínimo: imprime x y z op out zr ng ov.
// IMPORTANTE: usar ';' al final de cada línea.

load ALU323in.hdl;
output-file ALU323in.out;
output-list x y z op out zr ng ov;

set x 1;
set y 2;
set z 3;
set op 5;
eval;
output;