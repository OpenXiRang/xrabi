package AnalogAbi;

// Phantom-typed nominal voltage rail to block accidental cross-voltage connections at compile time.
typedef struct {
  Bit#(1) _net;
} PowerRail#(numeric type mv) deriving (Bits, Eq);

typedef struct {
  Bit#(1) _ana;
} AnalogNet deriving (Bits, Eq);

typedef struct {
  AnalogNet p;
  AnalogNet n;
} DiffAnalog deriving (Bits, Eq);

interface PowerDomainPins#(numeric type vdd_mv);
  (* always_ready *) method PowerRail#(vdd_mv) vdd;
  (* always_ready *) method PowerRail#(0)      vss;
endinterface

endpackage
