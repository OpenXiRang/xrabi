package Pad;

// PDK-neutral pad control contract aligned with PBMUX / PAR attributes.
interface PadCtl#(numeric type n);
  (* always_ready *) method Bit#(n) ie;
  (* always_ready *) method Bit#(n) oe;
  (* always_ready *) method Bit#(n) od;
  (* always_ready *) method Bit#(n) pu;
  (* always_ready *) method Bit#(n) pd;
  (* always_ready *) method Bit#(n) schmitt;
  (* always_ready *) method Bit#(TMul#(2, n)) ds;
  (* always_ready *) method Bit#(n) analog;
endinterface

endpackage
