package Stream;

import FIFOF::*;
import Clocks::*;

// 数据流契约（S2）：单向背压传递字节流与包边界。
// 源端在收到 ready 前保持 valid 与 data 不变；双向方法均 always_ready，避免额外队列开销。

typedef struct {
  Bit#(dw) data;
  Bit#(kw) keep;
  Bool     last;
} Beat#(numeric type dw, numeric type kw) deriving (Bits, Eq, FShow);

interface StreamSrc#(numeric type dw, numeric type kw);
  (* always_ready *) method Bool          valid;
  (* always_ready *) method Beat#(dw, kw)  data;
  (* always_ready, always_enabled *) method Action ready(Bool r);
endinterface

interface StreamSnk#(numeric type dw, numeric type kw);
  (* always_ready, always_enabled *)
  method Action beat(Bool v, Beat#(dw, kw) b);
  (* always_ready *) method Bool ready;
endinterface

// 源端直连宿端：分两条规则，允许宿端 ready 为组合或寄存器输出而不触发 G0004。
module mkStreamConnect#(StreamSrc#(dw, kw) s, StreamSnk#(dw, kw) d)(Empty);
  rule send;
    d.beat(s.valid, s.data);
  endrule
  rule take;
    s.ready(d.ready);
  endrule
endmodule

interface StreamSkid#(numeric type dw, numeric type kw);
  interface StreamSnk#(dw, kw) snk;
  interface StreamSrc#(dw, kw) src;
endinterface

// 1-entry skid buffer：打断下游 ready 的组合路径，同时维持每拍 1 beat 全吞吐。
module mkStreamSkid(StreamSkid#(dw, kw));
  Reg#(Bool)          mainV <- mkReg(False);
  Reg#(Beat#(dw, kw)) mainB <- mkReg(unpack(0));
  Reg#(Bool)          skidV <- mkReg(False);
  Reg#(Beat#(dw, kw)) skidB <- mkReg(unpack(0));

  Wire#(Bool)          inV  <- mkDWire(False);
  Wire#(Beat#(dw, kw)) inB  <- mkDWire(unpack(0));
  Wire#(Bool)          outR <- mkDWire(False);

  rule step;
    Bool pop = mainV && outR;
    Bool push = inV && !skidV;
    if (skidV) begin
      if (pop) begin
        mainV <= True;
        mainB <= skidB;
        skidV <= False;
      end
    end else if (mainV) begin
      if (pop) begin
        mainV <= push;
        if (push) mainB <= inB;
      end else if (push) begin
        skidV <= True;
        skidB <= inB;
      end
    end else if (push) begin
      mainV <= True;
      mainB <= inB;
    end
  endrule

  interface StreamSnk snk;
    method Action beat(Bool v, Beat#(dw, kw) b);
      inV <= v;
      inB <= b;
    endmethod
    method Bool ready = !skidV;
  endinterface

  interface StreamSrc src;
    method Bool         valid = mainV;
    method Beat#(dw, kw) data  = mainB;
    method Action ready(Bool r);
      outR <= r;
    endmethod
  endinterface
endmodule



// Sideband-capable stream beat (uw=0 consumes 0 hardware bits).
typedef struct {
  Bit#(dw) data;
  Bit#(kw) keep;
  Bool     last;
  Bit#(uw) user;
} BeatU#(numeric type dw, numeric type kw, numeric type uw) deriving (Bits, Eq, FShow);

interface StreamSrcU#(numeric type dw, numeric type kw, numeric type uw);
  (* always_ready *) method Bool              valid;
  (* always_ready *) method BeatU#(dw, kw, uw) data;
  (* always_ready, always_enabled *) method Action ready(Bool r);
endinterface

interface StreamSnkU#(numeric type dw, numeric type kw, numeric type uw);
  (* always_ready, always_enabled *)
  method Action beat(Bool v, BeatU#(dw, kw, uw) b);
  (* always_ready *) method Bool ready;
endinterface

module mkStreamFifo#(Integer depth)(StreamSkid#(dw, kw));
  FIFOF#(Beat#(dw, kw)) q <- mkGSizedFIFOF(True, False, depth);
  Wire#(Bool)          inV  <- mkDWire(False);
  Wire#(Beat#(dw, kw)) inB  <- mkDWire(unpack(0));
  Wire#(Bool)          outR <- mkDWire(False);

  rule enq (inV && q.notFull);
    q.enq(inB);
  endrule
  rule deq (outR && q.notEmpty);
    q.deq;
  endrule

  interface StreamSnk snk;
    method Action beat(Bool v, Beat#(dw, kw) b);
      inV <= v;
      inB <= b;
    endmethod
    method Bool ready = q.notFull;
  endinterface

  interface StreamSrc src;
    method Bool         valid = q.notEmpty;
    method Beat#(dw, kw) data  = q.first;
    method Action ready(Bool r);
      outR <= r;
    endmethod
  endinterface
endmodule

module mkStreamCdc#(Clock sClk, Reset sRst, Clock dClk, Reset dRst)(StreamSkid#(dw, kw));
  SyncFIFOIfc#(Beat#(dw, kw)) q <- mkSyncFIFO(4, sClk, sRst, dClk);
  Wire#(Bool)          inV  <- mkDWire(False);
  Wire#(Beat#(dw, kw)) inB  <- mkDWire(unpack(0));
  Wire#(Bool)          outR <- mkDWire(False);

  rule enq (inV && q.notFull);
    q.enq(inB);
  endrule
  rule deq (outR && q.notEmpty);
    q.deq;
  endrule

  interface StreamSnk snk;
    method Action beat(Bool v, Beat#(dw, kw) b);
      inV <= v;
      inB <= b;
    endmethod
    method Bool ready = q.notFull;
  endinterface

  interface StreamSrc src;
    method Bool         valid = q.notEmpty;
    method Beat#(dw, kw) data  = q.first;
    method Action ready(Bool r);
      outR <= r;
    endmethod
  endinterface
endmodule

interface StreamGearbox2to1#(numeric type dw, numeric type kw);
  interface StreamSnk#(TMul#(2, dw), TMul#(2, kw)) snk;
  interface StreamSrc#(dw, kw) src;
endinterface

module mkStreamGearbox2to1(StreamGearbox2to1#(dw, kw))
  provisos (Add#(dw, a__, TMul#(2, dw)), Add#(kw, b__, TMul#(2, kw)));
  Reg#(Bool)                       full <- mkReg(False);
  Reg#(Bool)                       hi   <- mkReg(False);
  Reg#(Beat#(TMul#(2, dw), TMul#(2, kw))) bufB <- mkReg(unpack(0));
  Wire#(Bool)                      inV  <- mkDWire(False);
  Wire#(Beat#(TMul#(2, dw), TMul#(2, kw))) inB <- mkDWire(unpack(0));
  Wire#(Bool)                      outR <- mkDWire(False);

  rule step;
    if (full && outR) begin
      if (!hi) hi <= True;
      else begin
        full <= False;
        hi <= False;
      end
    end else if (!full && inV) begin
      bufB <= inB;
      full <= True;
      hi <= False;
    end
  endrule

  interface StreamSnk snk;
    method Action beat(Bool v, Beat#(TMul#(2, dw), TMul#(2, kw)) b);
      inV <= v;
      inB <= b;
    endmethod
    method Bool ready = !full;
  endinterface

  interface StreamSrc src;
    method Bool valid = full;
    method Beat#(dw, kw) data;
      Bit#(dw) d = hi ? truncateLSB(bufB.data) : truncate(bufB.data);
      Bit#(kw) k = hi ? truncateLSB(bufB.keep) : truncate(bufB.keep);
      Bool l = hi ? bufB.last : False;
      return Beat { data: d, keep: k, last: l };
    endmethod
    method Action ready(Bool r);
      outR <= r;
    endmethod
  endinterface
endmodule

endpackage
