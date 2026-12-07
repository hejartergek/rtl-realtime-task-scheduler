module task_execution_model (
    input wire clk,
    input wire rst,

    input wire start,
    input wire [15:0] duration,

    output reg busy,
    output reg done,
    output reg [15:0] remaining_cycles
);

    always @(posedge clk) begin

        if (rst) begin

            busy <= 0;
            done <= 0;
            remaining_cycles <= 0;

        end else begin

            done <= 0;

            if (start && !busy) begin

                remaining_cycles <= duration;

                if (duration == 0) begin
                    busy <= 0;
                    done <= 1;
                end else begin
                    busy <= 1;
                end

            end else if (busy) begin

                if (remaining_cycles == 16'd1) begin

                    remaining_cycles <= 0;
                    busy <= 0;
                    done <= 1;

                end else begin

                    remaining_cycles <=
                        remaining_cycles - 1'b1;

                end

            end

        end

    end

endmodule
