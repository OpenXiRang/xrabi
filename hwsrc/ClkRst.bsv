package ClkRst;

import Clocks::*;

// DFT scan/reset/MBIST bypass interface for industrial synthesis views.
interface DftIfc;
  (* always_ready, always_enabled *) method Action scan_mode(Bool en);
  (* always_ready, always_enabled *) method Action scan_en(Bool en);
  (* always_ready, always_enabled *) method Action rst_bypass(Bool en);
  (* always_ready, always_enabled *) method Action mbist_en(Bool en);
endinterface

// 2-stage single-bit CDC synchronizer wrapper.
interface BitSyncIfc;
  method Action put(Bool v);
  (* always_ready *) method Bool get;
endinterface

module mkBitSync#(Clock srcClk, Reset srcRst, Clock dstClk)(BitSyncIfc);
  SyncBitIfc#(Bool) s <- mkSyncBitToCC(srcClk, srcRst);
  method Action put(Bool v) = s.send(v);
  method Bool get = s.read;
endmodule

// Glitch-free clock-enable / DFT scan-enable gate control.
interface TechCgIfc;
  (* always_ready, always_enabled *) method Action en(Bool e, Bool scanEn);
  (* always_ready *) method Bool gatedEn;
endinterface

module mkTechCg(TechCgIfc);
  Reg#(Bool) latchedEn <- mkReg(False);
  Wire#(Bool) wEn <- mkDWire(False);
  Wire#(Bool) wScan <- mkDWire(False);
  rule upd;
    latchedEn <= wEn || wScan;
  endrule
  method Action en(Bool e, Bool scanEn);
    wEn <= e;
    wScan <= scanEn;
  endmethod
  method Bool gatedEn = latchedEn;
endmodule

// Reset synchronizer with DFT bypass flag.
module mkRstSync#(Clock dstClk, Reset srcRst, Bool bypass)(Reset);
  MakeResetIfc r <- mkReset(2, False, dstClk);
  rule drive (bypass);
    r.assertReset;
  endrule
  return r.new_rst;
endmodule

// Clock mux placeholder returning primary or scan clock.
module mkClkMux#(Clock c0, Clock c1, Bool sel)(Clock);
  return sel ? c1 : c0;
endmodule

endpackage
