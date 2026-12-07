module edf_scheduler (
    input wire [7:0] valid_mask,
    input wire [255:0] deadlines,

    output reg selected_valid,
    output reg [2:0] selected_index,
    output reg [31:0] selected_deadline
);

    integer i;

    always @(*) begin

        selected_valid = 0;
        selected_index = 0;
        selected_deadline = 32'hFFFFFFFF;

        for (i = 0; i < 8; i = i + 1) begin

            if (valid_mask[i]) begin

                if (!selected_valid ||
                    deadlines[i*32 +: 32] < selected_deadline) begin

                    selected_valid = 1;
                    selected_index = i[2:0];
                    selected_deadline = deadlines[i*32 +: 32];

                end
            end
        end
    end

endmodule
