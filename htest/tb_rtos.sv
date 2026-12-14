`timescale 1ns/1ps
module tb_rtos;
  reg clk = 1'b0;
  reg resetn = 1'b0;
  always #5 clk = ~clk;

  wire        mem_valid;
  reg         mem_ready = 1'b0;
  wire [3:0]  mem_wstrb;
  wire [33:0] mem_addr;
  wire [31:0] mem_wdata;
  reg  [31:0] mem_rdata = 32'd0;
  wire [31:0] pc;

  reg [31:0] mem [0:65535];
  reg [63:0] mtime = 64'd0;
  reg [63:0] mtimecmp = 64'hFFFF_FFFF_FFFF_FFFF;
  wire       irq_mtip = (mtime >= mtimecmp);

  reg [1023:0] hex_path;
  integer cyc = 0;
  localparam integer MAX_CYC = 2500000;

  kianv_harris_mc_edition #(
    .NUM_ENTRIES_ITLB(64),
    .NUM_ENTRIES_DTLB(64),
    .RESET_ADDR(32'h8000_0000),
    .SYSTEM_CLK(50000000)
  ) dut (
    .clk(clk),
    .resetn(resetn),
    .mem_valid(mem_valid),
    .mem_ready(mem_ready),
    .mem_wstrb(mem_wstrb),
    .mem_addr(mem_addr),
    .mem_wdata(mem_wdata),
    .mem_rdata(mem_rdata),
    .access_fault(1'b0),
    .IRQ3(1'b0),
    .IRQ7(irq_mtip),
    .IRQ9(1'b0),
    .IRQ11(1'b0),
    .PC(pc),
    .timer_counter(),
    .is_instruction(),
    .icache_flush()
  );

  wire        inram = (mem_addr[33:18] == 16'h2000);
  wire [15:0] ix    = mem_addr[17:2];
  wire [31:0] addr32 = {mem_addr[31:2], 2'b00};

  always @(posedge clk) begin
    cyc <= cyc + 1;
    if (resetn) mtime <= mtime + 64'd1;
    mem_ready <= 1'b0;

    if (resetn && mem_valid && !mem_ready) begin
      mem_ready <= 1'b1;
      if (inram) begin
        mem_rdata <= mem[ix];
        if (mem_wstrb != 4'd0) begin
          if (mem_wstrb[0]) mem[ix][7:0]   <= mem_wdata[7:0];
          if (mem_wstrb[1]) mem[ix][15:8]  <= mem_wdata[15:8];
          if (mem_wstrb[2]) mem[ix][23:16] <= mem_wdata[23:16];
          if (mem_wstrb[3]) mem[ix][31:24] <= mem_wdata[31:24];
        end
      end else begin
        case (addr32)
          32'h02004000: begin
            mem_rdata <= mtimecmp[31:0];
            if (mem_wstrb != 4'd0) mtimecmp[31:0] <= mem_wdata;
          end
          32'h02004004: begin
            mem_rdata <= mtimecmp[63:32];
            if (mem_wstrb != 4'd0) mtimecmp[63:32] <= mem_wdata;
          end
          32'h0200BFF8: mem_rdata <= mtime[31:0];
          32'h0200BFFC: mem_rdata <= mtime[63:32];
          32'h10000000: begin
            mem_rdata <= 32'd0;
            if (mem_wstrb != 4'd0) begin
              $write("%c", mem_wdata[7:0]);
              $fflush();
            end
          end
          32'h10000004: begin
            mem_rdata <= 32'd0;
            if (mem_wstrb != 4'd0) begin
              $display("SIM_EXIT");
              $finish;
            end
          end
          default: mem_rdata <= 32'd0;
        endcase
      end
    end

    if (cyc >= MAX_CYC) begin
      $display("TIMEOUT cyc=%0d pc=%h", cyc, pc);
      $fatal(1);
    end
  end

  initial begin
    if (!$value$plusargs("hex=%s", hex_path)) begin
      $display("Missing +hex=");
      $fatal(1);
    end
    $readmemh(hex_path, mem);
    repeat (8) @(posedge clk);
    resetn <= 1'b1;
  end
endmodule
