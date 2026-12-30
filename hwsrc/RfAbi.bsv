package RfAbi;

// Impedance-parameterized RF port markers to prevent mismatched port wiring at compile time.
typedef struct {
  Bit#(1) _rf;
} RfPort#(numeric type z_ohm) deriving (Bits, Eq);

typedef struct {
  RfPort#(z_ohm) p;
  RfPort#(z_ohm) n;
} DiffRfPort#(numeric type z_ohm) deriving (Bits, Eq);

typedef struct {
  Int#(w) i;
  Int#(w) q;
} IqSample#(numeric type w) deriving (Bits, Eq, FShow);

interface IqStreamIfc#(numeric type w);
  (* always_ready, always_enabled *)
  method Action send(Bool valid, IqSample#(w) s);
  (* always_ready *) method Bool ready;
endinterface

interface TechLnaIfc;
  (* always_ready, always_enabled *)
  method Action ctrl(Bool en, Bit#(3) gainStep, Bool bypass);
  (* always_ready *) method Bool locked;
endinterface

interface TechMixerIfc;
  (* always_ready, always_enabled *)
  method Action ctrl(Bool en, Bool loEn, Bit#(4) iqTrim);
  (* always_ready *) method Bool ready;
endinterface

interface TechVcoPllIfc;
  (* always_ready, always_enabled *)
  method Action tune(Bool en, Bit#(8) freqCode, Bit#(4) capBank);
  (* always_ready *) method Bool pllLocked;
endinterface

interface TechPaIfc;
  (* always_ready, always_enabled *)
  method Action ctrl(Bool txEn, Bit#(4) pwrLevel, Bool rampEn);
  (* always_ready *) method Bool paReady;
  (* always_ready *) method Bool vswrFault;
endinterface

endpackage
