package EventIf;

interface IrqWire;
  (* always_ready *) method Bool irq;
endinterface

typedef struct {
  Bit#(aw) addr;
  Bit#(dw) data;
  Bool     pending;
} MsiMsg#(numeric type aw, numeric type dw) deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(1) alertP;
  Bit#(1) alertN;
  Bit#(1) ackP;
  Bit#(1) ackN;
} AlertPair deriving (Bits, Eq, FShow);

interface AlertSenderIfc;
  method Action trigger(Bool fatal);
  (* always_ready *) method Bit#(1) alertP;
  (* always_ready *) method Bit#(1) alertN;
  (* always_ready, always_enabled *) method Action ack(Bit#(1) ackP, Bit#(1) ackN);
  (* always_ready *) method Bool faulted;
endinterface

interface AlertReceiverIfc;
  (* always_ready, always_enabled *) method Action rxAlert(Bit#(1) alertP, Bit#(1) alertN);
  (* always_ready *) method Bit#(1) ackP;
  (* always_ready *) method Bit#(1) ackN;
  (* always_ready *) method Bool    latchedAlert;
  (* always_ready *) method Bool    integFault;
  method Action clear;
endinterface

endpackage
