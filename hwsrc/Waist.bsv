package Waist;

import Vector::*;
import Clocks::*;
import RegIf::*;

// 腰内原语：用于分段总线与跨时钟域桥接的四类基本构件。
// 全部基于 RegTarget / RegManager 中立契约，零总线耦合。

// 1. 寄存器切片：隔离前后级组合路径，每笔请求经由寄存器锁存并回收答复。
module mkRegCut#(RegTarget#(aw, dw) t)(RegTarget#(aw, dw));
  Reg#(Bool)              busy <- mkReg(False);
  Reg#(Bool)              sent <- mkReg(False);
  Reg#(RegReq#(aw, dw))   held <- mkReg(unpack(0));
  Reg#(Bool)              ansV <- mkReg(False);
  Reg#(RegRsp#(dw))       ansX <- mkReg(unpack(0));

  Wire#(Bool)             inV  <- mkDWire(False);
  Wire#(RegReq#(aw, dw))  inR  <- mkDWire(unpack(0));
  Wire#(Bool)             gotW <- mkDWire(False);
  Wire#(Bool)             rspW <- mkDWire(False);
  Wire#(RegRsp#(dw))      datW <- mkDWire(unpack(0));

  rule drive;
    Bool go = busy && !sent;
    t.req(go, held);
    if (go && t.ready) gotW <= True;
    if (busy && t.rspValid) begin
      rspW <= True;
      datW <= t.rsp;
    end
  endrule

  rule upd;
    if (rspW) begin
      busy <= False;
      sent <= False;
      ansV <= True;
      ansX <= datW;
    end else if (!busy && !ansV && inV) begin
      busy <= True;
      sent <= False;
      held <= inR;
    end else begin
      ansV <= False;
      if (gotW) sent <= True;
    end
  endrule

  method Action req(Bool valid, RegReq#(aw, dw) r);
    inV <= valid;
    inR <= r;
  endmethod
  method Bool        ready    = !busy && !ansV;
  method Bool        rspValid = ansV;
  method RegRsp#(dw) rsp      = ansX;
endmodule

// 2. N:1 轮转复用器：将 m 个发起方汇成下游单个 RegManager。
module mkRegMux#(Vector#(m, RegManager#(aw, dw)) ms)(RegManager#(aw, dw))
    provisos (Add#(1, _x, m));
  Reg#(Bit#(TLog#(TAdd#(m, 1))))         turn <- mkReg(0);
  Reg#(Maybe#(Bit#(TLog#(TAdd#(m, 1))))) cur  <- mkReg(tagged Invalid);
  Reg#(RegReq#(aw, dw))                  held <- mkReg(unpack(0));

  Wire#(Bool)        dnRdy <- mkDWire(False);
  Wire#(Bool)        dnV   <- mkDWire(False);
  Wire#(RegRsp#(dw)) dnX   <- mkDWire(unpack(0));

  Vector#(m, Wire#(Bool))        gnt  <- replicateM(mkDWire(False));
  Vector#(m, Wire#(RegRsp#(dw))) mrsp <- replicateM(mkDWire(unpack(0)));

  rule arbitrate;
    Bit#(TLog#(TAdd#(m, 1))) s = 0;
    Bool any = False;
    for (Integer i = 0; i < valueOf(m); i = i + 1) begin
      Bit#(TAdd#(TLog#(TAdd#(m, 1)), 1)) w8 = zeroExtend(turn) + fromInteger(i);
      if (w8 >= fromInteger(valueOf(m))) w8 = w8 - fromInteger(valueOf(m));
      Bit#(TLog#(TAdd#(m, 1))) w = truncate(w8);
      if (!any && ms[w].valid) begin s = w; any = True; end
    end
    if (!isValid(cur) && any) begin
      held <= ms[s].req;
      cur  <= tagged Valid s;
    end else if (cur matches tagged Valid .c &&& dnV) begin
      cur <= tagged Invalid;
      Bit#(TAdd#(TLog#(TAdd#(m, 1)), 1)) nx = zeroExtend(c) + 1;
      if (nx >= fromInteger(valueOf(m))) nx = 0;
      turn <= truncate(nx);
      gnt[c]  <= True;
      mrsp[c] <= dnX;
    end
  endrule

  rule drive_up;
    for (Integer i = 0; i < valueOf(m); i = i + 1) begin
      ms[i].ready(gnt[i]);
      ms[i].resp(gnt[i], mrsp[i]);
    end
  endrule

  method Bool            valid = isValid(cur);
  method RegReq#(aw, dw) req   = held;
  method Action ready(Bool r); dnRdy <= r; endmethod
  method Action resp(Bool v, RegRsp#(dw) x);
    dnV <= v;
    dnX <= x;
  endmethod
endmodule

// 3. 1:M 地址分发器：按基址/跨度将请求路由到下游对应 RegTarget，未命中回 regErr。
module mkRegDemux#(Vector#(k, Bit#(aw)) bases,
                   Vector#(k, Bit#(aw)) spans,
                   Vector#(k, RegTarget#(aw, dw)) ts)(RegTarget#(aw, dw))
    provisos (Add#(1, _x, k));
  Reg#(Maybe#(Bit#(TLog#(k)))) busy <- mkReg(tagged Invalid);
  Reg#(Bool)                   sent <- mkReg(False);
  Reg#(RegReq#(aw, dw))        held <- mkReg(unpack(0));
  Reg#(Bool)                   missV <- mkReg(False);

  Wire#(Bool)            inV  <- mkDWire(False);
  Wire#(RegReq#(aw, dw)) inR  <- mkDWire(unpack(0));
  Wire#(Bool)            gotW <- mkDWire(False);
  Wire#(Bool)            rspW <- mkDWire(False);
  Wire#(RegRsp#(dw))     datW <- mkDWire(unpack(0));

  rule drive;
    for (Integer i = 0; i < valueOf(k); i = i + 1) begin
      Bool mine = busy matches tagged Valid .b ? b == fromInteger(i) : False;
      Bool go = mine && !sent;
      ts[i].req(go, RegReq { addr: held.addr - bases[i], write: held.write,
                             wdata: held.wdata, wstrb: held.wstrb });
      if (go && ts[i].ready) gotW <= True;
      if (mine && ts[i].rspValid) begin
        rspW <= True;
        datW <= ts[i].rsp;
      end
    end
  endrule

  rule upd;
    if (rspW) begin
      busy <= tagged Invalid;
      sent <= False;
      missV <= False;
    end else if (missV) begin
      missV <= False;
    end else if (!isValid(busy) && inV) begin
      Bool hit = False;
      Bit#(TLog#(k)) which = 0;
      for (Integer i = 0; i < valueOf(k); i = i + 1) begin
        if (inR.addr >= bases[i] && inR.addr < bases[i] + spans[i]) begin
          hit = True;
          which = fromInteger(i);
        end
      end
      if (hit) begin
        busy <= tagged Valid which;
        sent <= False;
        held <= inR;
      end else begin
        missV <= True;
      end
    end else if (gotW) begin
      sent <= True;
    end
  endrule

  method Action req(Bool valid, RegReq#(aw, dw) r);
    inV <= valid;
    inR <= r;
  endmethod
  method Bool        ready    = !isValid(busy) && !missV;
  method Bool        rspValid = rspW || missV;
  method RegRsp#(dw) rsp      = missV ? regErr : datW;
endmodule

// 4. 双时钟域同步器：当前时钟域 -> (sClk, sRst) 目标时钟域。
module mkRegCdc#(Clock sClk, Reset sRst, RegTarget#(aw, dw) dst)(RegTarget#(aw, dw));
  Clock curClk <- exposeCurrentClock;
  Reset curRst <- exposeCurrentReset;

  SyncFIFOIfc#(RegReq#(aw, dw)) reqQ <- mkSyncFIFO(2, curClk, curRst, sClk);
  SyncFIFOIfc#(RegRsp#(dw))     rspQ <- mkSyncFIFO(2, sClk, sRst, curClk);

  Reg#(Bool)            inflight[2] <- mkCReg(2, False);
  Reg#(Bool)            dstBusy[2]  <- mkCReg(2, False);
  Reg#(Bool)            dstSent[2]  <- mkCReg(2, False);
  Reg#(RegReq#(aw, dw)) dstHeld     <- mkReg(unpack(0), clocked_by sClk, reset_by sRst);

  Wire#(Bool)            inV     <- mkDWire(False);
  Wire#(RegReq#(aw, dw)) inR     <- mkDWire(unpack(0));
  Reg#(Bool)             outV[2] <- mkCReg(2, False);
  Reg#(RegRsp#(dw))      outX    <- mkReg(unpack(0));

  rule src_enq (!inflight[0] && inV);
    reqQ.enq(inR);
    inflight[0] <= True;
  endrule

  rule src_deq (inflight[0] && !outV[1]);
    outV[1] <= True;
    outX <= rspQ.first;
    rspQ.deq;
  endrule

  rule src_clr (outV[0]);
    outV[0] <= False;
    inflight[1] <= False;
  endrule

  rule dst_drive (dstBusy[0]);
    Bool go = !dstSent[0];
    dst.req(go, dstHeld);
    if (dst.rspValid && rspQ.notFull) begin
      rspQ.enq(dst.rsp);
      dstBusy[0] <= False;
      dstSent[0] <= False;
    end else if (go && dst.ready) begin
      dstSent[0] <= True;
    end
  endrule

  rule dst_idle (!dstBusy[0]);
    dst.req(False, unpack(0));
  endrule

  rule dst_take (!dstBusy[1]);
    dstHeld <= reqQ.first;
    reqQ.deq;
    dstBusy[1] <= True;
    dstSent[1] <= False;
  endrule

  method Action req(Bool valid, RegReq#(aw, dw) r);
    inV <= valid;
    inR <= r;
  endmethod
  method Bool        ready    = !inflight[0] && reqQ.notFull;
  method Bool        rspValid = outV[0];
  method RegRsp#(dw) rsp      = outX;
endmodule

endpackage
