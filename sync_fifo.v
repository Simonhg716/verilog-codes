`timescale 1ns/1ps

//engineer:Simon
//date:2026.7.4
//The depth can only be 2,4,8,16,32,64...
//
module sync_fifo #(
    parameter DATA_WIDTH = 8   ,
    parameter DATA_DEPTH = 128 
)
(
    input  wire                  i_sys_clk   ,
    input  wire                  i_sys_rst_n ,
    input  wire                  i_wren      ,
    input  wire                  i_rden      ,
    input  wire [DATA_WIDTH-1:0] i_wdata     ,
    output wire [DATA_WIDTH-1:0] o_rdata     ,
    output wire                  o_full      ,
    output wire                  o_empty     
);
//
//function declaration
//input:data
//output:the width of the data
//eg:input=1001-->output=4
//
function integer clogb2(input integer data);
begin
  for(clogb2=0;data>0;clogb2=clogb2+1)
  data=data>>1;
end
endfunction

//data_width declaration
reg [DATA_WIDTH-1:0]   mem_ram   [0:DATA_DEPTH-1];

//rd and wr ptr
reg [clogb2(DATA_DEPTH-1)-1:0]   r_wr_ptr      ;//6-->max=127
reg [clogb2(DATA_DEPTH-1)-1:0]   r_rd_ptr      ;
reg [clogb2(DATA_DEPTH-1)  :0]   r_fifo_number ;

//
always@(posedge i_sys_clk or negedge i_sys_rst_n)
begin
  if(!i_sys_rst_n)
  begin
    r_wr_ptr<= 'd0;
  end
  else if(i_wren && !o_full)
  begin
    r_wr_ptr<=r_wr_ptr+1'b1;
  end
  else
  begin
    r_wr_ptr <= r_wr_ptr;
  end
end


always@(posedge i_sys_clk or negedge i_sys_rst_n)
begin
  if(!i_sys_rst_n)
  begin
    r_rd_ptr<= 'd0;
  end
  else if(i_rden && !o_empty)
  begin
    r_rd_ptr<=r_rd_ptr+1'b1;
  end
  else
  begin
    r_rd_ptr<=r_rd_ptr;
  end
end

reg [DATA_WIDTH-1:0] r_rdata;
always@(posedge i_sys_clk or negedge i_sys_rst_n)
begin
  if(!i_sys_rst_n)
  begin
    r_rdata<='d0;
  end
  else if(i_rden && !o_empty)
  begin
    r_rdata<=mem_ram[r_rd_ptr];
  end
end

integer i;
always@(posedge i_sys_clk or negedge i_sys_rst_n)
begin
  if(!i_sys_rst_n)
  begin
    for(i=0;i<DATA_DEPTH;i=i+1)
    begin
      mem_ram[i]<='d0;
    end
  end
  else if(i_wren && !o_full)
  begin
    mem_ram[r_wr_ptr]<=i_wdata;
  end
end

//fifo number calculate
//

//fifo number cnt
wire w_wr_real = i_wren && !o_full;   // 真正发生的写
wire w_rd_real = i_rden && !o_empty;  // 真正发生的读

always@(posedge i_sys_clk or negedge i_sys_rst_n)
begin
  if(!i_sys_rst_n)
      r_fifo_number <= 'd0;
  else if(w_wr_real && !w_rd_real)
      r_fifo_number <= r_fifo_number + 1'b1;
  else if(!w_wr_real && w_rd_real)
      r_fifo_number <= r_fifo_number - 1'b1;
  else
      r_fifo_number <= r_fifo_number;   // 两个都发生或都没发生,数量不变
end

assign o_rdata = r_rdata                     ;
assign o_full  = (r_fifo_number==DATA_DEPTH) ;
assign o_empty = (r_fifo_number==4'd0)       ;


endmodule
