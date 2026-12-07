module priority_arbiter (
    input wire [7:0] valid_mask,
    input wire [23:0] priorities,

    output reg selected_valid,
    output reg [2:0] selected_index,
    output reg [2:0] selected_priority
);

    integer i;

    always @(*) begin

        selected_valid = 0;
        selected_index = 0;
        selected_priority = 0;

        for (i = 0; i < 8; i = i + 1) begin

            if (valid_mask[i]) begin

                if (!selected_valid ||
                    priorities[i*3 +: 3] > selected_priority) begin

                    selected_valid = 1;
                    selected_index = i[2:0];
                    selected_priority = priorities[i*3 +: 3];

                end
            end
        end
    end

endmodule
