package D2DIf;

typedef struct {
  Bit#(4)  vc;
  Bit#(2)  linkId;
  Bit#(fw) payload;
  Bool     last;
} D2DFlit#(numeric type fw) deriving (Bits, Eq, FShow);

typedef struct {
  Bool    linkUp;
  Bool    rxCredit;
  Bool    laneErr;
  Bit#(4) linkState;
} D2DSideband deriving (Bits, Eq, FShow);

interface D2DTx#(numeric type fw);
  (* always_ready *) method Bool        valid;
  (* always_ready *) method D2DFlit#(fw) flit;
  (* always_ready, always_enabled *) method Action credit(Bool ret);
  (* always_ready *) method D2DSideband  sideband;
endinterface

interface D2DRx#(numeric type fw);
  (* always_ready, always_enabled *) method Action rx(Bool v, D2DFlit#(fw) f);
  (* always_ready *) method Bool        creditRet;
  (* always_ready *) method D2DSideband sideband;
endinterface

endpackage
