package RegIf;

import Vector::*;

typedef struct {
  Bit#(aw)           addr;
  Bool               write;
  Bit#(dw)           wdata;
  Bit#(TDiv#(dw, 8)) wstrb;
} RegReq#(numeric type aw, numeric type dw) deriving (Bits, FShow);

typedef struct {
  Bit#(dw) rdata;
  Bool     err;
} RegRsp#(numeric type dw) deriving (Bits, FShow);

interface RegIf#(numeric type aw, numeric type dw);
  method ActionValue#(RegRsp#(dw)) access(RegReq#(aw, dw) r);
endinterface

function Bit#(dw) applyStrb(Bit#(dw) old, Bit#(dw) new_, Bit#(TDiv#(dw, 8)) strb)
    provisos (Mul#(TDiv#(dw, 8), 8, dw));
  Vector#(TDiv#(dw, 8), Bit#(8)) o = unpack(old);
  Vector#(TDiv#(dw, 8), Bit#(8)) n = unpack(new_);
  Vector#(TDiv#(dw, 8), Bit#(8)) m = newVector;
  for (Integer i = 0; i < valueOf(TDiv#(dw, 8)); i = i + 1)
    m[i] = (strb[i] == 1) ? n[i] : o[i];
  return pack(m);
endfunction

RegRsp#(dw) regErr = RegRsp { rdata: 0, err: True };

function RegRsp#(dw) regOk(Bit#(dw) d) = RegRsp { rdata: d, err: False };

interface RegManager#(numeric type aw, numeric type dw);
  (* always_ready *) method Bool                valid;
  (* always_ready *) method RegReq#(aw, dw)     req;
  (* always_ready, always_enabled *) method Action ready(Bool r);
  (* always_ready, always_enabled *) method Action resp(Bool v, RegRsp#(dw) x);
endinterface

interface RegTarget#(numeric type aw, numeric type dw);
  (* always_ready, always_enabled *)
  method Action req(Bool valid, RegReq#(aw, dw) r);
  (* always_ready *) method Bool           ready;
  (* always_ready *) method Bool           rspValid;
  (* always_ready *) method RegRsp#(dw)    rsp;
endinterface

module mkPipe#(RegManager#(aw, dw) m, RegTarget#(aw, dw) t)(Empty);
  rule send;
    t.req(m.valid, m.req);
    m.ready(t.ready);
  endrule
  rule take;
    m.resp(t.rspValid, t.rsp);
  endrule
endmodule

endpackage
