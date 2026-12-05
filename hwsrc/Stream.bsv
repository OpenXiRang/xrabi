package Stream;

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

endpackage
