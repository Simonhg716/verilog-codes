module multipiler
  #(parameter M=4,
    parameter N=4);
  (input clk,
   input rst_n,
   input ena,
   input[M-1:0] mult_a,
   input[N-1:0] mult_b,
   output mult_out_valid,
   output [M+N-1:0] mult_out);

  //calculate counter
  
  reg[31:0] cnt;
  always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
      cnt<='b0;
    end
    else if(ena||cnt!=0) begin
      cnt<=(cnt==N)?'b0:cnt+1'b1;
    end
    else begin
      cnt<='b0;
    end
  end

    //multiply

    reg [N-1:0] multb_shift;
    reg [M+N-1:0] multa_shift;
    reg [M+N-1:0] mult_acc;
    always@(posedge clk or negedge rst_n) begin
      if(!rst_n) begin
        multb_shift='b0;
        multa_shift='b0;
        mult_acc='b0;
      end
      else if(ena||cnt=='b0) begin//initiation
        multa_shift<={{(N){1'b0}},mult_a}<<1;
        multb_shift<=mult_b>>1;
        mult_acc<=mult_b[0]?{{(N){1'b0}},mult_a}:'b0;
      end
      else if(cnt!=N) begin
        multa_shift<=multa_shift<<1;
        multb_shift<=multb_shift>>1;
        mult_acc<=multb_shift[0]?mult_acc+multa_shift:mult_acc;
      end
      else begin
        multa_shift='b0;
        multb_shift='b0;
        mult_acc='b0;
      end
    end

    //results

  reg [M+N-1:0] r_mult_out;
    reg r_mult_out_valid;
    always@(posedge clk or negedge rst_n) begin
      if(!rst_n) begin
        r_mult_out<='b0;
        r_mult_out_valid<='b0;
      end
      else if(cnt==N) begin
        r_mult_out<=mult_acc;
        r_mult_out_valid<=1'b1;
      end
      else begin
        r_mult_out<='b0;
        r_mult_out_valid<='b0;
      end
    end

    assign mult_out=r_mult_out;
    assign mult_out_valid=r_mult_out_valid;
    endmodule
        
    
    
