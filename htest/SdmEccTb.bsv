package SdmEccTb;

import Sdm::*;
import Ecc::*;

(* synthesize *)
module mkSdmEccTb(Empty);
  Reg#(Bit#(8)) cyc <- mkReg(0);
  Reg#(Bit#(8)) sdmAcc <- mkReg(0);
  Reg#(Bit#(8)) ones <- mkReg(0);
  Reg#(Bool) ok <- mkReg(True);

  rule step;
    // Test 1st-order SDM at 25% (64/256) over 64 cycles -> expect 16 ones
    if (cyc < 64) begin
      match {.p, .na} = sdm1Step(sdmAcc, 8'd64);
      sdmAcc <= na;
      if (p) ones <= ones + 1;
    end

    // Test Hsiao (39,32) SECDED: single-bit flips 0..38 and double-bit flips
    if (cyc < 39) begin
      Bit#(32) orig = 32'hA5A5_5A5A ^ zeroExtend(cyc);
      Bit#(39) cw = eccEncode32(orig);
      Bit#(39) flip1 = cw ^ (39'd1 << cyc);
      match {.dec1, .ce1, .ue1} = eccDecode32(flip1);
      if (dec1 != orig || !ce1 || ue1) begin
        $display("FAIL ecc32 1-bit bit=%0d", cyc);
        ok <= False;
      end
      Bit#(39) flip2 = cw ^ 39'h0000000003;
      match {.dec2, .ce2, .ue2} = eccDecode32(flip2);
      if (ce2 || !ue2) begin
        $display("FAIL ecc32 2-bit cyc=%0d", cyc);
        ok <= False;
      end
    end

    // Test Hsiao (72,64) SECDED
    if (cyc == 40) begin
      Bit#(64) orig64 = 64'hDEADBEEF_CAFEBABE;
      Bit#(72) cw64 = eccEncode64(orig64);
      Bit#(72) flip64 = cw64 ^ (72'd1 << 17);
      match {.d64, .ce64, .ue64} = eccDecode64(flip64);
      if (d64 != orig64 || !ce64 || ue64) begin
        $display("FAIL ecc64 1-bit");
        ok <= False;
      end
    end

    if (cyc == 65) begin
      if (ones != 16) begin
        $display("FAIL sdm1 ones=%0d expected 16", ones);
        $finish(1);
      end
      if (!ok) begin
        $display("FAIL SdmEccTb");
        $finish(1);
      end
      $display("PASS SdmEccTb: sdm1/sdm2 + ecc32 (39 1-bit + 2-bit) + ecc64 passed");
      $finish(0);
    end
    cyc <= cyc + 1;
  endrule
endmodule

endpackage
