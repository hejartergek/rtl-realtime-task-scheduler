module scheduler_top (
    input wire clk,
    input wire rst,

    // Scheduling policy
    input wire mode,

    // Dispatch control
    input wire scheduler_enable,

    // External task interface
    input wire push,
    input wire [7:0] task_id,
    input wire [2:0] task_priority,
    input wire [31:0] deadline,
    input wire [15:0] duration,

    // Queue status
    output wire full,
    output wire empty,
    output wire task_ready,
    output wire [7:0] valid_mask,

    // System time
    output wire [31:0] current_time,

    // Active task information
    output wire [7:0] active_task_id,
    output wire [31:0] active_deadline,
    output wire [15:0] active_duration,

    // Execution status
    output wire scheduler_busy,
    output wire task_completed,
    output wire exec_busy,
    output wire exec_start,
    output wire [15:0] remaining_cycles,

    // Deadline status
    output wire [7:0] deadline_miss_mask,
    output wire any_deadline_miss,
    output wire [3:0] miss_count,
    output wire active_deadline_miss,

    // Debug
    output wire [2:0] state
);

    wire [63:0] task_ids;
    wire [23:0] priorities;
    wire [255:0] deadlines;
    wire [127:0] durations;

    wire selected_valid;
    wire [2:0] selected_index;

    wire remove;
    wire [2:0] remove_index;

    wire exec_done;

    assign task_ready = !full && !rst;

    // 1. System timer
    system_timer timer_unit (
        .clk(clk),
        .rst(rst),
        .enable(1'b1),
        .current_time(current_time)
    );

    // 2. Task storage
    task_register_bank task_bank (
        .clk(clk),
        .rst(rst),

        .push(push && task_ready),
        .task_id(task_id),
        .task_priority(task_priority),
        .deadline(deadline),
        .duration(duration),

        .remove(remove),
        .remove_index(remove_index),

        .full(full),
        .empty(empty),
        .valid_mask(valid_mask),

        .task_ids(task_ids),
        .priorities(priorities),
        .deadlines(deadlines),
        .durations(durations)
    );

    // 3. Scheduling policy
    scheduling_policy_selector policy_unit (
        .mode(mode),

        .valid_mask(valid_mask),
        .priorities(priorities),
        .deadlines(deadlines),

        .selected_valid(selected_valid),
        .selected_index(selected_index)
    );

    // 4. Waiting task deadline monitoring
    deadline_monitor monitor_unit (
        .current_time(current_time),

        .valid_mask(valid_mask),
        .deadlines(deadlines),

        .deadline_miss_mask(deadline_miss_mask),
        .any_deadline_miss(any_deadline_miss),
        .miss_count(miss_count)
    );

    // 5. Scheduler control unit
    scheduler_fsm control_unit (
        .clk(clk),
        .rst(rst),

        .selected_valid(selected_valid &&
                        scheduler_enable),

        .selected_index(selected_index),

        .task_ids(task_ids),
        .deadlines(deadlines),
        .durations(durations),

        .current_time(current_time),
        .exec_done(exec_done),

        .exec_start(exec_start),
        .remove(remove),
        .remove_index(remove_index),

        .active_task_id(active_task_id),
        .active_deadline(active_deadline),
        .active_duration(active_duration),

        .scheduler_busy(scheduler_busy),
        .task_completed(task_completed),
        .active_deadline_miss(active_deadline_miss),

        .state(state)
    );

    // 6. Task execution model
    task_execution_model execution_unit (
        .clk(clk),
        .rst(rst),

        .start(exec_start),
        .duration(active_duration),

        .busy(exec_busy),
        .done(exec_done),
        .remaining_cycles(remaining_cycles)
    );

endmodule
