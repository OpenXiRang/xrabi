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

interface TechPhyGroupIfc#(numeric type lanes, numeric type sw);
  (* always_ready, always_enabled *)
  method Action laneCtrl(Bool txEn, Bool rxEn, Bit#(3) rate, Bit#(2) pd);
  (* always_ready, always_enabled *)
  method Action txSym(Bit#(TMul#(lanes, sw)) sym);
  (* always_ready *) method Bit#(TMul#(lanes, sw)) rxSym;
  (* always_ready *) method Bit#(lanes)            cdrLock;
  (* always_ready *) method Bool                   pllLock;
endinterface

interface TechPiIfc#(numeric type lanes, numeric type pi_bits);
  (* always_ready, always_enabled *)
  method Action setPhaseCode(Bit#(TMul#(lanes, pi_bits)) code, Bool en);
  (* always_ready *) method Bool piLocked;
endinterface

interface TechFrontEndIfc#(numeric type lanes, numeric type adc_bits, numeric type sst_segs);
  (* always_ready, always_enabled *)
  method Action driveTxSst(Bit#(TMul#(lanes, sst_segs)) segTherm, Bool elecIdle);
  (* always_ready, always_enabled *)
  method Action setVrefOffset(Bit#(TMul#(lanes, 6)) signedOffset);
  (* always_ready *) method Bit#(TMul#(lanes, adc_bits)) rxSample;
endinterface

interface TechDiffIoIfc#(numeric type lanes);
  (* always_ready, always_enabled *)
  method Action ioCtrl(Bool txDiffEn, Bool term50En, Bool cmEn);
  (* always_ready *) method Bit#(lanes) losDetect;
endinterface

interface TechDelayLineIfc#(numeric type taps);
  (* always_ready, always_enabled *)
  method Action tuneFine(Bit#(TLog#(taps)) code);
  (* always_ready *) method Bit#(taps) sampleThermometer;
endinterface

interface TechRingOscIfc#(numeric type stages);
  (* always_ready, always_enabled *)
  method Action enable(Bool en, Bit#(4) trim);
  (* always_ready *) method Bit#(1)  rawOscBit;
  (* always_ready *) method Bit#(16) edgeCountSnapshot;
endinterface

interface TechPowerStageIfc#(numeric type phases);
  (* always_ready, always_enabled *)
  method Action driveThermometer(Bit#(phases) activeMask);
  (* always_ready *) method Bool voutLowComp;
  (* always_ready *) method Bool overCurrentFault;
endinterface


interface TechBgrIfc;
  (* always_ready, always_enabled *)
  method Action enable(Bool en, Bit#(4) trimCode);
  (* always_ready *) method Bool     bgrReady;
  (* always_ready *) method Bit#(12) vrefMv;
endinterface

interface TechPorIfc;
  (* always_ready, always_enabled *)
  method Action porThreshold(Bit#(2) lvl);
  (* always_ready *) method Bool porResetN;
  (* always_ready *) method Bool brownoutWarn;
endinterface

interface TechCompIfc;
  (* always_ready, always_enabled *)
  method Action configure(Bool en, Bit#(6) refTap, Bool hystEn, Bool polInv);
  (* always_ready *) method Bool compOut;
endinterface

interface TechSarFrontendIfc#(numeric type bits);
  (* always_ready, always_enabled *)
  method Action driveDac(Bool sampleHold, Bit#(bits) dacCode, Bit#(4) chSel);
  (* always_ready *) method Bool compDecision;
endinterface

interface TechDacFrontendIfc#(numeric type bits);
  (* always_ready, always_enabled *)
  method Action driveCode(Bool en, Bit#(bits) code);
  (* always_ready *) method Bool dacReady;
endinterface

endpackage
