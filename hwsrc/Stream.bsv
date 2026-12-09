package Stream;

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

module mkStreamConnect#(StreamSrc#(dw, kw) s, StreamSnk#(dw, kw) d)(Empty);
  rule send;
    d.beat(s.valid, s.data);
  endrule
  rule take;
    s.ready(d.ready);
  endrule
endmodule

typedef struct {
  Bit#(dw) data;
  Bit#(kw) keep;
  Bool     last;
  Bit#(uw) user;
} BeatU#(numeric type dw, numeric type kw, numeric type uw) deriving (Bits, Eq, FShow);

interface StreamSrcU#(numeric type dw, numeric type kw, numeric type uw);
  (* always_ready *) method Bool               valid;
  (* always_ready *) method BeatU#(dw, kw, uw) data;
  (* always_ready, always_enabled *) method Action ready(Bool r);
endinterface

interface StreamSnkU#(numeric type dw, numeric type kw, numeric type uw);
  (* always_ready, always_enabled *)
  method Action beat(Bool v, BeatU#(dw, kw, uw) b);
  (* always_ready *) method Bool ready;
endinterface

endpackage
