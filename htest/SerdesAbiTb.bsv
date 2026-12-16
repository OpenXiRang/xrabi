package SerdesAbiTb;

import SerdesAbi::*;

typedef struct { Bit#(1) tag; } RawIdCodec deriving (Bits, Eq);

instance LineCodec#(RawIdCodec, 8, 8);
  function Tuple2#(Bit#(8), Bit#(1)) lineEncode(RawIdCodec c, Bool k, Bit#(8) d, Bit#(1) rd);
    return tuple2(d, rd);
  endfunction
  function Tuple4#(Bit#(8), Bool, Bool, Bit#(1)) lineDecode(RawIdCodec c, Bit#(8) s, Bit#(1) rd);
    return tuple4(s, False, False, rd);
  endfunction
endinstance

(* synthesize *)
module mkSerdesAbiTb(Empty);
  Reg#(Bit#(4)) step <- mkReg(0);
  rule tick;
    if (step == 0) begin
      RawIdCodec c = RawIdCodec { tag: 0 };
      Tuple2#(Bit#(8), Bit#(1)) enc = lineEncode(c, False, 8'hA5, 1'b0);
      Tuple4#(Bit#(8), Bool, Bool, Bit#(1)) dec = lineDecode(c, tpl_1(enc), tpl_2(enc));
      if (tpl_1(dec) != 8'hA5 || tpl_3(dec)) $finish(1);
      step <= 1;
    end else begin
      $display("PASS SerdesAbiTb");
      $finish(0);
    end
  endrule
endmodule
endpackage
