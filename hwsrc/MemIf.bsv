package MemIf;

// 突发、ID 与原子排他访存契约（S6）：给带缓存或突发搬运的主控（核、DMA、DDR 控制器）使用。
// 保留通道级 valid/ready 语义，携带 burst/len/size/id/lock/amo/prot/cache 信息。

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
  Bool               lock;    // 排他访问（LR/SC / AXI4 AxLOCK）
  Bit#(5)            amo;     // 原子操作码（不用时归零）
  Bit#(3)            prot;    // 特权/安全/指令保护属性
  Bit#(4)            cache;   // 缓存属性
} MemReq#(numeric type aw, numeric type dw, numeric type iw) deriving (Bits, FShow);

typedef struct {
  Bit#(dw) rdata;
  Bool     err;
  Bool     last;
  Bit#(iw) id;
  Bool     excl;              // 排他成功标志（EXOKAY）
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

// 排他监视器：跟踪 LR/SC 保留地址并在冲突写时撤销保留。
module mkExclMonitor#(MemTarget#(aw, dw, iw) dst)(MemTarget#(aw, dw, iw));
  Reg#(Bool)     resValid <- mkReg(False);
  Reg#(Bit#(aw)) resAddr  <- mkReg(0);
  Reg#(Bit#(iw)) resId    <- mkReg(0);
  Reg#(Bool)     scFail   <- mkReg(False);
  Reg#(Bit#(iw)) scId     <- mkReg(0);
  Reg#(Bool)     pendingExcl <- mkReg(False);

  Wire#(Bool)              inV <- mkDWire(False);
  Wire#(MemReq#(aw, dw, iw)) inR <- mkDWire(unpack(0));

  Bool isFailSc = inV && inR.write && inR.lock && (!resValid || resAddr != inR.addr || resId != inR.id);
  Bool passThru = inV && !isFailSc && !scFail;

  rule drive;
    dst.req(passThru, inR);
  endrule

  rule upd;
    if (scFail) begin
      scFail <= False;
    end else if (isFailSc) begin
      scFail <= True;
      scId <= inR.id;
      resValid <= False;
    end else if (passThru && dst.ready) begin
      if (!inR.write && inR.lock) begin
        resValid <= True;
        resAddr <= inR.addr;
        resId <= inR.id;
        pendingExcl <= True;
      end else if (inR.write && inR.lock) begin
        resValid <= False;
        pendingExcl <= True;
      end else begin
        pendingExcl <= False;
        if (inR.write && resValid && inR.addr == resAddr)
          resValid <= False;
      end
    end
  endrule

  method Action req(Bool valid, MemReq#(aw, dw, iw) r);
    inV <= valid;
    inR <= r;
  endmethod
  method Bool ready = !scFail && dst.ready;
  method Bool rspValid = scFail || dst.rspValid;
  method MemRsp#(dw, iw) rsp;
    if (scFail)
      return MemRsp { rdata: 0, err: False, last: True, id: scId, excl: False };
    else begin
      let x = dst.rsp;
      x.excl = pendingExcl;
      return x;
    end
  endmethod
endmodule

endpackage
