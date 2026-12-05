package MemIf;

// 突发与 ID 访存契约（S6）：给带缓存或突发搬运的主控（核、DMA、DDR 控制器）使用。
// 保留通道级 valid/ready 语义，携带 burst/len/size/id 信息。

typedef struct {
  Bit#(aw)           addr;
  Bool               write;
  Bit#(dw)           wdata;
  Bit#(TDiv#(dw, 8)) wstrb;
  Bit#(8)            len;     // 突发拍数 - 1（0 表示单拍）
  Bit#(3)            size;    // log2(字节数)
  Bit#(2)            burst;   // 0=FIXED, 1=INCR, 2=WRAP
  Bit#(iw)           id;
  Bool               last;
} MemReq#(numeric type aw, numeric type dw, numeric type iw) deriving (Bits, FShow);

typedef struct {
  Bit#(dw) rdata;
  Bool     err;
  Bool     last;
  Bit#(iw) id;
} MemRsp#(numeric type dw, numeric type iw) deriving (Bits, FShow);

interface MemManager#(numeric type aw, numeric type dw, numeric type iw);
  (* always_ready *) method Bool                  valid;
  (* always_ready *) method MemReq#(aw, dw, iw)   req;
  (* always_ready, always_enabled *) method Action ready(Bool r);
  (* always_ready, always_enabled *) method Action resp(Bool v, MemRsp#(dw, iw) x);
endinterface

interface MemTarget#(numeric type aw, numeric type dw, numeric type iw);
  (* always_ready, always_enabled *)
  method Action req(Bool valid, MemReq#(aw, dw, iw) r);
  (* always_ready *) method Bool              ready;
  (* always_ready *) method Bool              rspValid;
  (* always_ready *) method MemRsp#(dw, iw)   rsp;
endinterface

module mkMemPipe#(MemManager#(aw, dw, iw) m, MemTarget#(aw, dw, iw) t)(Empty);
  rule send;
    t.req(m.valid, m.req);
    m.ready(t.ready);
  endrule
  rule take;
    m.resp(t.rspValid, t.rsp);
  endrule
endmodule

endpackage
