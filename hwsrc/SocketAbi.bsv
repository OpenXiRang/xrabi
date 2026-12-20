package SocketAbi;

import RegIf::*;
import MemIf::*;
import Stream::*;
import Vector::*;
import CohIf::*;
import D2DIf::*;
import EventIf::*;
import SysIf::*;
import Pad::*;

interface CoreSocketM#(numeric type aw, numeric type dw);
  interface RegManager#(aw, dw) imem;
  interface RegManager#(aw, dw) dmem;
  (* always_ready, always_enabled *) method Action extIrq(Bool irq);
endinterface

interface CoreSocketA#(numeric type aw, numeric type dw, numeric type iw);
  interface MemManager#(aw, dw, iw) imem;
  interface MemManager#(aw, dw, iw) dmem;
  interface RegTarget#(12, dw)      dbg;
  (* always_ready, always_enabled *) method Action extIrq(Bool irq);
endinterface

interface CoreSocketS#(numeric type aw, numeric type dw, numeric type iw);
  interface MemManager#(aw, dw, iw) mmio;
  interface CohManager#(aw, dw, iw) coh;
  interface RegTarget#(12, dw)      dbg;
  (* always_ready, always_enabled *) method Action extIrq(Bool irq);
endinterface

interface AccelSocket#(numeric type aw, numeric type dw);
  interface RegTarget#(aw, dw)                   ctrl;
  interface MemManager#(aw, dw, 4)               dma;
  interface StreamSnk#(dw, TDiv#(dw, 8))         rx;
  interface StreamSrc#(dw, TDiv#(dw, 8))         tx;
  interface IrqWire                              doneIrq;
endinterface

interface DeviceSocket#(numeric type aw, numeric type dw);
  interface RegIf#(aw, dw) ctrl;
  interface IrqWire        irq;
  interface PadCtl#(8)     pads;
endinterface

interface SubsysSocket#(numeric type aw, numeric type dw, numeric type iw);
  interface MemManager#(aw, dw, iw) bus;
  interface RegTarget#(aw, dw)      regs;
  interface IrqWire                 irq;
  interface ClkRstCtlIfc            sys;
endinterface

interface DieSocket#(numeric type fw);
  interface D2DTx#(fw) tx;
  interface D2DRx#(fw) rx;
endinterface

// RISC-V Debug v1.0 DMI bus decoupling JTAG DTM from multi-hart Debug Module.
typedef enum { DmiOpNop = 0, DmiOpRead = 1, DmiOpWrite = 2 } DmiOp deriving (Bits, Eq, FShow);
typedef enum { DmiRespOk = 0, DmiRespFail = 2, DmiRespBusy = 3 } DmiResp deriving (Bits, Eq, FShow);

interface DmiIfc#(numeric type aw);
  (* always_ready, always_enabled *)
  method Action req(Bool valid, Bit#(aw) addr, Bit#(32) data, DmiOp op);
  (* always_ready *) method Bool     ready;
  (* always_ready *) method Bool     rspValid;
  (* always_ready *) method Bit#(32) rdata;
  (* always_ready *) method DmiResp  resp;
endinterface


// B3 open 3-slot Custom / RoCC coprocessor socket ABI.
typedef struct {
  Bit#(32)   inst;
  Bit#(xlen) rs1;
  Bit#(xlen) rs2;
  Bit#(5)    rd;
  Bool       xd;
  Bool       xs1;
  Bool       xs2;
} RoccCmd#(numeric type xlen) deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(5)    rd;
  Bit#(xlen) data;
  Bool       err;
} RoccResp#(numeric type xlen) deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(aw)   addr;
  Bool       write;
  Bit#(xlen) wdata;
  Bit#(TDiv#(xlen, 8)) wstrb;
} RoccMemReq#(numeric type aw, numeric type xlen) deriving (Bits, Eq, FShow);

interface RoccSlotIfc#(numeric type aw, numeric type xlen);
  (* always_ready *) method Bool                 cmdValid;
  (* always_ready *) method RoccCmd#(xlen)       cmd;
  (* always_ready, always_enabled *) method Action cmdReady(Bool r);
  (* always_ready, always_enabled *) method Action resp(Bool v, RoccResp#(xlen) r);
  (* always_ready, always_enabled *) method Action busy(Bool b);
  (* always_ready, always_enabled *) method Action interrupt(Bool irq);
endinterface

interface CoreSocketC#(numeric type aw, numeric type dw, numeric type iw, numeric type xlen);
  interface MemManager#(aw, dw, iw)            mmio;
  interface CohManager#(aw, dw, iw)            coh;
  interface RegTarget#(12, dw)                 dbg;
  interface Vector#(3, RoccSlotIfc#(aw, xlen)) custom;
  (* always_ready, always_enabled *) method Action extIrq(Bool irq);
endinterface

endpackage
