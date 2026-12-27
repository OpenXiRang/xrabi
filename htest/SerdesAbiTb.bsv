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

module mkLeafAbiCheck#(TechPiIfc#(4, 6) pi, TechFrontEndIfc#(4, 8, 16) fe, TechDiffIoIfc#(4) dio)(Empty);
  rule driveLeaf;
    pi.setPhaseCode(0, True);
    fe.driveTxSst(0, False);
    fe.setVrefOffset(0);
    dio.ioCtrl(True, True, True);
  endrule
endmodule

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

      ModulationMode modm = ModPam4;
      CdrMode cdrm = CdrMuellerMuller;
      FecMode fecm = FecRs544;
      LinkTrainCmd ltc = LinkTrainCmd { tapSel: 2'd1, op: LtInc, preset: 4'd3, rxReady: True };
      LinkTrainSts lts = LinkTrainSts { ack: LtUpdated, tapSel: 2'd1, trained: True, rxReady: True };
      if (modm != ModPam4 || cdrm != CdrMuellerMuller || fecm != FecRs544) $finish(1);
      if (ltc.op != LtInc || !lts.trained || lts.ack != LtUpdated) $finish(1);
      if (pack(ltc) != pack(LinkTrainCmd { tapSel: 2'd1, op: LtInc, preset: 4'd3, rxReady: True })) $finish(1);

      step <= 1;
    end else begin
      $display("PASS SerdesAbiTb");
      $finish(0);
    end
  endrule
endmodule
endpackage
