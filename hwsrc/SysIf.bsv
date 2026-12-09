package SysIf;

interface DftIfc;
  (* always_ready, always_enabled *) method Action scan_mode(Bool en);
  (* always_ready, always_enabled *) method Action scan_en(Bool en);
  (* always_ready, always_enabled *) method Action rst_bypass(Bool en);
  (* always_ready, always_enabled *) method Action mbist_en(Bool en);
endinterface

interface BitSyncIfc;
  method Action put(Bool v);
  (* always_ready *) method Bool get;
endinterface

interface TechCgIfc;
  (* always_ready, always_enabled *) method Action en(Bool e, Bool scanEn);
  (* always_ready *) method Bool gatedEn;
endinterface

interface PwrCtlIfc;
  (* always_ready, always_enabled *) method Action ctrl(Bool isoEn, Bool pwrDown, Bool retEn);
  (* always_ready *) method Bool pwrAck;
endinterface

interface ClkRstCtlIfc;
  (* always_ready, always_enabled *) method Action ctrl(Bool clkEn, Bool swRst);
  (* always_ready *) method Bool pllLocked;
endinterface

endpackage
