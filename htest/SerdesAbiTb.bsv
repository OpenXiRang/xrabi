package SerdesAbiTb;

import SerdesAbi::*;
import DfiAbi::*;
import AnalogAbi::*;
import CipherAbi::*;
import TechAbi::*;
import SocketAbi::*;

typedef struct { Bit#(1) tag; } RawIdCodec deriving (Bits, Eq);

instance LineCodec#(RawIdCodec, Bit#(0), 8, 8);
  function Bit#(0) codecInit(RawIdCodec c);
    return 0;
  endfunction
  function CodecStepOut#(Bit#(0), 8) lineEncode(RawIdCodec c, Bool k, Bit#(8) d, Bit#(0) st);
    return CodecStepOut { sym: d, next: 0 };
  endfunction
  function CodecDecOut#(Bit#(0), 8) lineDecode(RawIdCodec c, Bit#(8) s, Bit#(0) st);
    return CodecDecOut { dat: s, isK: False, err: False, next: 0 };
  endfunction
endinstance

(* synthesize *)
module mkSerdesAbiTb(Empty);
  Reg#(Bit#(4)) step <- mkReg(0);
  rule tick;
    if (step == 0) begin
      RawIdCodec c = RawIdCodec { tag: 0 };
      let enc = lineEncode(c, False, 8'hA5, codecInit(c));
      let dec = lineDecode(c, enc.sym, enc.next);
      if (dec.dat != 8'hA5 || dec.err || dec.isK) $finish(1);

      DfiCmdPhase cp = DfiCmdPhase {
        cs_n: 2'b11, cke: 2'b11, odt: 2'b00, bg_ba: 0, address: 0,
        act_n: True, ras_n: True, cas_n: True, we_n: True
      };
      PowerRail#(1200) rail = PowerRail { _net: 1'b1 };
      AnalogNet an = AnalogNet { _ana: 1'b0 };
      DiffAnalog da = DiffAnalog { p: an, n: an };
      DmiOp op = DmiOpRead;
      DmiResp rsp = DmiRespOk;
      if (!cp.act_n || rail._net != 1'b1 || da.p._ana != 1'b0 || op != DmiOpRead || rsp != DmiRespOk) $finish(1);
      step <= 1;
    end else begin
      $display("PASS SerdesAbiTb");
      $finish(0);
    end
  endrule
endmodule
endpackage
