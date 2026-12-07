module deadline_monitor (
    input wire [31:0] current_time,

    input wire [7:0] valid_mask,
    input wire [255:0] deadlines,

    output wire [7:0] deadline_miss_mask,
    output wire any_deadline_miss,
    output reg [3:0] miss_count
);

    genvar g;

    generate
        for (g = 0; g < 8; g = g + 1) begin : deadline_check

            assign deadline_miss_mask[g] =
                valid_mask[g] &&
                (current_time > deadlines[g*32 +: 32]);

        end
    endgenerate

    assign any_deadline_miss = |deadline_miss_mask;

    integer i;

    always @(*) begin

        miss_count = 0;

        for (i = 0; i < 8; i = i + 1) begin
            miss_count = miss_count +
                         deadline_miss_mask[i];
        end

    end

endmodule
