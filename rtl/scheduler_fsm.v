module scheduler_fsm (
    input wire clk,
    input wire rst,

    input wire selected_valid,
    input wire [2:0] selected_index,

    input wire [63:0] task_ids,
    input wire [255:0] deadlines,
    input wire [127:0] durations,

    input wire [31:0] current_time,
    input wire exec_done,

    output wire exec_start,
    output wire remove,
    output wire [2:0] remove_index,

    output reg [7:0] active_task_id,
    output reg [31:0] active_deadline,
    output reg [15:0] active_duration,

    output wire scheduler_busy,
    output wire task_completed,
    output reg active_deadline_miss,

    output reg [2:0] state
);

    localparam IDLE     = 3'd0;
    localparam SELECT   = 3'd1;
    localparam DISPATCH = 3'd2;
    localparam RUNNING  = 3'd3;
    localparam COMPLETE = 3'd4;

    reg [2:0] active_index;

    assign exec_start = (state == DISPATCH);
    assign remove = (state == DISPATCH);
    assign remove_index = active_index;

    assign scheduler_busy = (state != IDLE);
    assign task_completed = (state == COMPLETE);

    always @(posedge clk) begin

        if (rst) begin

            state <= IDLE;
            active_index <= 0;
            active_task_id <= 0;
            active_deadline <= 0;
            active_duration <= 0;
            active_deadline_miss <= 0;

        end else begin

            case (state)

                IDLE: begin

                    active_deadline_miss <= 0;

                    if (selected_valid)
                        state <= SELECT;

                end

                SELECT: begin

                    if (selected_valid) begin

                        active_index <= selected_index;

                        active_task_id <=
                            task_ids[selected_index*8 +: 8];

                        active_deadline <=
                            deadlines[selected_index*32 +: 32];

                        active_duration <=
                            durations[selected_index*16 +: 16];

                        active_deadline_miss <=
                            (current_time >
                            deadlines[selected_index*32 +: 32]);

                        state <= DISPATCH;

                    end else begin
                        state <= IDLE;
                    end

                end

                DISPATCH: begin

                    if (current_time > active_deadline)
                        active_deadline_miss <= 1;

                    state <= RUNNING;

                end

                RUNNING: begin

                    if (current_time > active_deadline)
                        active_deadline_miss <= 1;

                    if (exec_done)
                        state <= COMPLETE;

                end

                COMPLETE: begin

                    state <= IDLE;

                end

                default: begin
                    state <= IDLE;
                end

            endcase

        end
    end

endmodule
