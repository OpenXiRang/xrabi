package TechAbi;

import Pad::*;

typedef enum { TechAsic = 0, TechFpga = 1, TechSim = 2 } TechFlowTag deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(aw)           addr;
  Bool               write;
  Bit#(dw)           wdata;
  Bit#(TDiv#(dw, 8)) wstrb;
} TechSramReq#(numeric type aw, numeric type dw) deriving (Bits, Eq, FShow);

interface TechSramIfc#(numeric type aw, numeric type dw);
  (* always_ready, always_enabled *)
  method Action req(Bool valid, TechSramReq#(aw, dw) r);
  (* always_ready *) method Bool     ready;
  (* always_ready *) method Bool     rvalid;
  (* always_ready *) method Bit#(dw) rdata;
endinterface

interface TechPadIfc#(numeric type n);
  (* always_ready, always_enabled *)
  method Action drive(PadCtl#(n) ctl, Bit#(n) outData);
  (* always_ready *) method Bit#(n) padIn;
endinterface

interface TechClkIfc;
  (* always_ready, always_enabled *)
  method Action setDiv(Bit#(8) div, Bool bypass);
  (* always_ready *) method Bool    locked;
  (* always_ready *) method Bit#(8) curDiv;
endinterface

interface TechPwrIfc;
  (* always_ready, always_enabled *)
  method Action ctrl(Bool pwrReq, Bool isoEn, Bool retEn);
  (* always_ready *) method Bool pwrAck;
endinterface

interface TechPhyIfc;
  (* always_ready, always_enabled *)
  method Action laneCtrl(Bool txEn, Bool rxEn, Bit#(4) mode);
  (* always_ready *) method Bool laneReady;
  (* always_ready *) method Bool linkUp;
endinterface

endpackage
