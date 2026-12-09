module xrabi_props (
  input logic        clk,
  input logic [31:0] old_val,
  input logic [31:0] new_val,
  input logic [3:0]  strb,
  input logic [4:0]  reg_addr,
  input logic [31:0] reg_val
);
  logic [31:0] strb_out;
  logic [31:0] rd_out;
  logic [31:0] rs1_out;

  mkXrabiFormalTop dut (
    .CLK(clk),
    .RST_N(1'b1),
    .applyStrb32_oldVal(old_val),
    .applyStrb32_newVal(new_val),
    .applyStrb32_strb(strb),
    .applyStrb32(strb_out),
    .rvfiRdX0Data_rdAddr(reg_addr),
    .rvfiRdX0Data_rdVal(reg_val),
    .rvfiRdX0Data(rd_out),
    .rvfiRs1X0Data_rs1Addr(reg_addr),
    .rvfiRs1X0Data_rs1Val(reg_val),
    .rvfiRs1X0Data(rs1_out)
  );

  always @(*) begin
    p_strb_b0: assert (strb_out[7:0]   == (strb[0] ? new_val[7:0]   : old_val[7:0]));
    p_strb_b1: assert (strb_out[15:8]  == (strb[1] ? new_val[15:8]  : old_val[15:8]));
    p_strb_b2: assert (strb_out[23:16] == (strb[2] ? new_val[23:16] : old_val[23:16]));
    p_strb_b3: assert (strb_out[31:24] == (strb[3] ? new_val[31:24] : old_val[31:24]));

    if (reg_addr == 5'd0) begin
      p_rvfi_rd_x0_zero:  assert (rd_out  == 32'd0);
      p_rvfi_rs1_x0_zero: assert (rs1_out == 32'd0);
    end else begin
      p_rvfi_rd_nonzero:  assert (rd_out  == reg_val);
      p_rvfi_rs1_nonzero: assert (rs1_out == reg_val);
    end
  end
endmodule
