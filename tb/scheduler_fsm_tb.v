`timescale 1ns/1ps

module scheduler_fsm_tb;

    reg clk = 0;
    reg rst = 1;

    reg selected_valid = 0;
    reg [2:0] selected_index = 0;

    reg [63:0] task_ids = 0;
    reg [255:0] deadlines = 0;
    reg [127:0] durations = 0;

    wire [31:0] current_time;

    wire exec_start;
    wire exec_done;
    wire exec_busy;

    wire remove;
    wire [2:0] remove_index;

    wire [7:0] active_task_id;
    wire [31:0] active_deadline;
    wire [15:0] active_duration;

    wire scheduler_busy;
    wire task_completed;
    wire active_deadline_miss;

    wire [2:0] state;
    wire [15:0] remaining_cycles;

    system_timer timer_unit (
        .clk(clk),
        .rst(rst),
        .enable(1'b1),
        .current_time(current_time)
    );

    scheduler_fsm dut (
        .clk(clk),
        .rst(rst),

        .selected_valid(selected_valid),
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

    task_execution_model executor (
        .clk(clk),
        .rst(rst),
        .start(exec_start),
        .duration(active_duration),
        .busy(exec_busy),
        .done(exec_done),
        .remaining_cycles(remaining_cycles)
    );

    always #5 clk = ~clk;

    task submit_task;

        input [7:0] id;
        input [31:0] d;
        input [15:0] t;

        begin

            selected_index = 2;

            task_ids[2*8 +: 8] = id;
            deadlines[2*32 +: 32] = d;
            durations[2*16 +: 16] = t;

            selected_valid = 1;

            wait (remove === 1'b1);

            if (remove_index !== 3'd2)
                $fatal(1, "FAIL: Remove index");

            @(negedge clk);
            @(posedge clk);
            @(negedge clk);

            selected_valid = 0;

        end

    endtask

    initial begin

        $dumpfile("results/scheduler_fsm.vcd");
        $dumpvars(0, scheduler_fsm_tb);

        @(negedge clk);
        rst = 0;

        // Test 1: On-time task
        submit_task(42, 100, 5);

        wait (task_completed === 1'b1);
        @(negedge clk);

        if (active_task_id !== 8'd42 ||
            active_deadline_miss !== 1'b0)
            $fatal(1, "FAIL: On-time task");

        $display("PASS: On-time task");

        wait (state == 0);
        @(negedge clk);

        // Test 2: Late task
        submit_task(99, current_time + 2, 10);

        wait (task_completed === 1'b1);
        @(negedge clk);

        if (active_task_id !== 8'd99 ||
            active_deadline_miss !== 1'b1)
            $fatal(1, "FAIL: Deadline detection");

        $display("PASS: Active deadline detection");

        wait (state == 0);
        @(negedge clk);

        // Test 3: Zero-duration task
        submit_task(7, current_time + 100, 0);

        wait (task_completed === 1'b1);
        @(negedge clk);

        if (active_task_id !== 8'd7 ||
            active_deadline_miss !== 1'b0)
            $fatal(1, "FAIL: Zero-duration task");

        $display("PASS: Zero-duration task");

        $display("ALL TESTS PASSED");

        $finish;

    end

    initial begin
        #10000;
        $fatal(1, "FAIL: Timeout");
    end

endmodule
