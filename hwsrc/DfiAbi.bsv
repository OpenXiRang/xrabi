package DfiAbi;

import Vector::*;

// DFI 4.0/5.0 parallel memory PHY command phase decoupled from target DDR PHY macros.
typedef struct {
  Bit#(2)  cs_n;
  Bit#(2)  cke;
  Bit#(2)  odt;
  Bit#(4)  bg_ba;
  Bit#(18) address;
  Bool     act_n;
  Bool     ras_n;
  Bool     cas_n;
  Bool     we_n;
} DfiCmdPhase deriving (Bits, Eq, FShow);

interface DfiIfc#(numeric type ratio, numeric type slices);
  (* always_ready, always_enabled *)
  method Action cmdPhase(Vector#(ratio, DfiCmdPhase) cmds);
  (* always_ready, always_enabled *)
  method Action wrPhase(Vector#(ratio, Bool) wrEn,
                        Vector#(ratio, Bit#(TMul#(slices, 16))) wrData,
                        Vector#(ratio, Bit#(TMul#(slices, 2))) wrMask);
  (* always_ready, always_enabled *)
  method Action rdEnPhase(Vector#(ratio, Bool) rdEn);
  (* always_ready *) method Vector#(ratio, Bool)                    rdValid;
  (* always_ready *) method Vector#(ratio, Bit#(TMul#(slices, 16))) rdData;
  (* always_ready, always_enabled *)
  method Action trainReq(Bit#(3) mode);
  (* always_ready *) method Bool trainDone;
  (* always_ready *) method Bool initComplete;
endinterface

endpackage
