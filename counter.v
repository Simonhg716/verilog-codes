module counter(
    input clk,
    input rst_n,
    output [4:0]cnt
);
always @(posedge clk or negedge rst_n)begin
  if(!rst_n)begin
    cnt<=5'b00000;
  end
  else begin
    cnt<=cnt+1;
  end
end
endmodule