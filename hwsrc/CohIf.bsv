package CohIf;

typedef enum { PermNone = 0, PermBranch = 1, PermTrunk = 2, PermTip = 3 } CohPerm
  deriving (Bits, Eq, FShow);

typedef enum {
  CmoNone        = 0,
  CmoClean       = 1,
  CmoInval       = 2,
  CmoFlush       = 3,
  CmoIcacheInval = 4
} CohCmoOp deriving (Bits, Eq, FShow);

typedef enum {
  AmoNone = 0,
  AmoSwap = 1,
  AmoAdd  = 2,
  AmoXor  = 3,
  AmoAnd  = 4,
  AmoOr   = 5,
  AmoMin  = 6,
  AmoMax  = 7,
  AmoCas  = 8,
  AmoLr   = 9,
  AmoSc   = 10
} CohAmoOp deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(aw) addr;
  CohPerm  fromPerm;
  CohPerm  toPerm;
  Bit#(iw) srcId;
  Bool     dirty;
} CohAcquire#(numeric type aw, numeric type iw) deriving (Bits, Eq, FShow);

typedef struct {
  CohAcquire#(aw, iw) base;
  CohCmoOp            cmo;
  CohAmoOp            amo;
  Bit#(4)             qosId;
  Bool                acqRel;
} CohQosReq#(numeric type aw, numeric type iw) deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(aw) addr;
  CohPerm  capPerm;
  Bit#(iw) dstId;
} CohProbe#(numeric type aw, numeric type iw) deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(aw) addr;
  CohPerm  fromPerm;
  CohPerm  toPerm;
  Bit#(dw) data;
  Bool     hasData;
  Bit#(iw) srcId;
} CohRelease#(numeric type aw, numeric type dw, numeric type iw) deriving (Bits, Eq, FShow);

typedef struct {
  CohPerm  toPerm;
  Bit#(dw) data;
  Bool     hasData;
  Bit#(iw) sinkId;
  Bool     err;
} CohGrant#(numeric type dw, numeric type iw) deriving (Bits, Eq, FShow);

typedef struct {
  Bit#(iw) sinkId;
} CohGrantAck#(numeric type iw) deriving (Bits, Eq, FShow);

interface CohManager#(numeric type aw, numeric type dw, numeric type iw);
  (* always_ready *) method Bool                   acqValid;
  (* always_ready *) method CohAcquire#(aw, iw)    acq;
  (* always_ready, always_enabled *) method Action acqReady(Bool r);
  (* always_ready, always_enabled *) method Action probe(Bool v, CohProbe#(aw, iw) p);
  (* always_ready *) method Bool                   probeReady;
  (* always_ready *) method Bool                       relValid;
  (* always_ready *) method CohRelease#(aw, dw, iw)    rel;
  (* always_ready, always_enabled *) method Action     relReady(Bool r);
  (* always_ready, always_enabled *) method Action     grant(Bool v, CohGrant#(dw, iw) g);
  (* always_ready *) method Bool                       grantAckValid;
  (* always_ready *) method CohGrantAck#(iw)           grantAck;
endinterface

interface CohTarget#(numeric type aw, numeric type dw, numeric type iw);
  (* always_ready, always_enabled *) method Action acq(Bool v, CohAcquire#(aw, iw) a);
  (* always_ready *) method Bool                   acqReady;
  (* always_ready *) method Bool                   probeValid;
  (* always_ready *) method CohProbe#(aw, iw)      probe;
  (* always_ready, always_enabled *) method Action probeReady(Bool r);
  (* always_ready, always_enabled *) method Action rel(Bool v, CohRelease#(aw, dw, iw) r);
  (* always_ready *) method Bool                   relReady;
  (* always_ready *) method Bool                   grantValid;
  (* always_ready *) method CohGrant#(dw, iw)      grant;
  (* always_ready, always_enabled *) method Action grantAck(Bool v, CohGrantAck#(iw) a);
endinterface

endpackage
