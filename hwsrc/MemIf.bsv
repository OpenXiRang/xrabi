package MemIf;

typedef struct {
  Bit#(aw)           addr;
  Bool               write;
  Bit#(dw)           wdata;
  Bit#(TDiv#(dw, 8)) wstrb;
  Bit#(8)            len;
  Bit#(3)            size;
  Bit#(2)            burst;
  Bit#(iw)           id;
  Bool               last;
  Bool               lock;
  Bit#(5)            amo;
  Bit#(3)            prot;
  Bit#(4)            cache;
} MemReq#(numeric type aw, numeric type dw, numeric type iw) deriving (Bits, FShow);

typedef struct {
  Bit#(dw) rdata;
  Bool     err;
  Bool     last;
  Bit#(iw) id;
  Bool     excl;
} MemRsp#(numeric type dw, numeric type iw) deriving (Bits, FShow);

function MemReq#(aw, dw, iw) defaultMemReq(Bit#(aw) addr, Bool write, Bit#(dw) wdata, Bit#(TDiv#(dw, 8)) wstrb);
  return MemReq {
    addr: addr, write: write, wdata: wdata, wstrb: wstrb,
    len: 0, size: 2, burst: 1, id: 0, last: True,
    lock: False, amo: 0, prot: 0, cache: 0
  };
endfunction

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
