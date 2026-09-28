`timescale 1ns/1ps
// riscv-tests 用的测试台：0x8000_0000 起 256 KiB 平坦存储，picorv32 式握手，盯 tohost。
// tohost 写 1 为过，写 (测试号 << 1) | 1 为那一项不过。
module tb;
  reg clk = 1'b0, resetn = 1'b0;
  always #5 clk = ~clk;

  wire        mem_valid;
  reg         mem_ready = 1'b0;
  wire [3:0]  mem_wstrb;
  wire [33:0] mem_addr;
  wire [31:0] mem_wdata;
  reg  [31:0] mem_rdata = 32'd0;
  wire [31:0] pc;

  reg [31:0]   mem [0:65535];
  reg [31:0]   tohost;
  reg [1023:0] hex;
  integer      cyc = 0, limit = 400000;
  reg          trace = 1'b0;

  kianv_harris_mc_edition #(.RESET_ADDR(32'h8000_0000)) dut (
    .clk(clk), .resetn(resetn),
    .mem_valid(mem_valid), .mem_ready(mem_ready), .mem_wstrb(mem_wstrb),
    .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_rdata(mem_rdata),
    .access_fault(1'b0), .IRQ3(1'b0), .IRQ7(1'b0), .IRQ9(1'b0), .IRQ11(1'b0),
    .PC(pc), .timer_counter(), .is_instruction(), .icache_flush()
  );

  wire        inram = mem_addr[33:18] == 16'h2000;
  wire [15:0] ix    = mem_addr[17:2];

  always @(posedge clk) begin
    cyc <= cyc + 1;
    mem_ready <= 1'b0;
    if (resetn && mem_valid && !mem_ready) begin
      if (trace) $display("%0d %s %h %h", cyc, mem_wstrb != 4'd0 ? "W" : "R", mem_addr, mem_wdata);
      mem_ready <= 1'b1;
      mem_rdata <= inram ? mem[ix] : 32'd0;
      if (mem_wstrb != 4'd0) begin
        if (mem_addr[33:0] == {2'b00, tohost}) begin
          if (mem_wdata == 32'd1) $display("PASS %0d 拍", cyc);
          else $display("FAIL 第 %0d 项，%0d 拍", mem_wdata >> 1, cyc);
          $finish;
        end
        if (inram) begin
          if (mem_wstrb[0]) mem[ix][7:0]   <= mem_wdata[7:0];
          if (mem_wstrb[1]) mem[ix][15:8]  <= mem_wdata[15:8];
          if (mem_wstrb[2]) mem[ix][23:16] <= mem_wdata[23:16];
          if (mem_wstrb[3]) mem[ix][31:24] <= mem_wdata[31:24];
        end
      end
    end
    if (cyc == limit) begin
      $display("FAIL 超时，%0d 拍没写 tohost；pc %h", limit, pc);
      $finish;
    end
  end

  initial begin
    if (!$value$plusargs("hex=%s", hex) || !$value$plusargs("tohost=%h", tohost)) begin
      $display("FAIL 要 +hex=<文件> 与 +tohost=<地址>");
      $finish;
    end
    $readmemh(hex, mem);
    if (!$value$plusargs("limit=%d", limit)) limit = 400000;
    trace = $test$plusargs("trace");
    repeat (8) @(posedge clk);
    resetn <= 1'b1;
  end
endmodule
