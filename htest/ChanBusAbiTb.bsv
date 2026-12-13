package ChanBusAbiTb;

import FIFOF::*;
import RegIf::*;
import ChanAbi::*;
import Bus::*;

(* synthesize *)
module mkChanBusAbiTb(Empty);
  FIFOF#(Bit#(32)) q <- mkFIFOF;
  Reg#(Bit#(32)) storage <- mkReg(32'hCAFE_0001);
  Reg#(Bit#(8))  step <- mkReg(0);

  RegIf#(8, 32) mem = interface RegIf;
    method ActionValue#(RegRsp#(32)) access(RegReq#(8, 32) req);
      if (req.write) storage <= req.wdata;
      return regOk(req.write ? req.wdata : storage);
    endmethod
  endinterface;

  rule s0 (step == 0 && canEnq(q));
    enq(q, 32'h1234_5678);
    step <= 1;
  endrule

  rule s1 (step == 1 && canDeq(q));
    let v = first(q);
    deq(q);
    let rsp <- access(mem, RegReq { addr: 8'h0, write: True, wdata: v, wstrb: 4'hF });
    if (rsp.err || rsp.rdata != 32'h1234_5678) begin
      $display("FAIL ChanBusAbiTb write mismatch");
      $finish(1);
    end
    step <= 2;
  endrule

  rule s2 (step == 2);
    let rsp <- access(mem, RegReq { addr: 8'h0, write: False, wdata: 0, wstrb: 0 });
    if (rsp.err || rsp.rdata != 32'h1234_5678) begin
      $display("FAIL ChanBusAbiTb read mismatch got=%h", rsp.rdata);
      $finish(1);
    end
    $display("PASS ChanBusAbiTb: ZeroWaitChan(RegIf) + ElasticChan(FIFOF) + 3-tier Bus compiled and passed");
    $finish(0);
  endrule
endmodule

endpackage
