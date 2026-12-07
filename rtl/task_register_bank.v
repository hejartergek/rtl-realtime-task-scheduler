module task_register_bank (
    input wire clk,
    input wire rst,

    // Task insertion
    input wire push,
    input wire [7:0] task_id,
    input wire [2:0] task_priority,
    input wire [31:0] deadline,
    input wire [15:0] duration,

    // Task removal
    input wire remove,
    input wire [2:0] remove_index,

    // Status
    output wire full,
    output wire empty,
    output reg [7:0] valid_mask,

    // Task data buses
    output wire [63:0] task_ids,
    output wire [23:0] priorities,
    output wire [255:0] deadlines,
    output wire [127:0] durations
);

    reg [7:0] id_mem [0:7];
    reg [2:0] priority_mem [0:7];
    reg [31:0] deadline_mem [0:7];
    reg [15:0] duration_mem [0:7];

    reg [2:0] free_index;
    reg free_found;

    integer i;
    integer j;

    // Find the first available slot
    always @(*) begin

        free_index = 0;
        free_found = 0;

        for (i = 0; i < 8; i = i + 1) begin

            if (!valid_mask[i] && !free_found) begin
                free_index = i[2:0];
                free_found = 1;
            end

        end
    end

    // Bank status
    assign full = &valid_mask;
    assign empty = ~|valid_mask;

    // Sequential storage logic
    always @(posedge clk) begin

        if (rst) begin

            valid_mask <= 8'b0;

            for (j = 0; j < 8; j = j + 1) begin
                id_mem[j] <= 0;
                priority_mem[j] <= 0;
                deadline_mem[j] <= 0;
                duration_mem[j] <= 0;
            end

        end else begin

            if (remove)
                valid_mask[remove_index] <= 1'b0;

            if (push && free_found) begin

                id_mem[free_index] <= task_id;
                priority_mem[free_index] <= task_priority;
                deadline_mem[free_index] <= deadline;
                duration_mem[free_index] <= duration;

                valid_mask[free_index] <= 1'b1;

            end
        end
    end

    // Expose all task registers
    genvar g;

    generate
        for (g = 0; g < 8; g = g + 1) begin : output_bus

            assign task_ids[g*8 +: 8] =
                id_mem[g];

            assign priorities[g*3 +: 3] =
                priority_mem[g];

            assign deadlines[g*32 +: 32] =
                deadline_mem[g];

            assign durations[g*16 +: 16] =
                duration_mem[g];

        end
    endgenerate

endmodule
