module system_timer #(
    parameter WIDTH = 32
)(
    input wire clk,
    input wire rst,
    input wire enable,

    output reg [WIDTH-1:0] current_time
);

    always @(posedge clk) begin
        if (rst)
            current_time <= 0;
        else if (enable)
            current_time <= current_time + 1'b1;
    end

endmodule
