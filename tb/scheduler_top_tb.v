`timescale 1ns/1ps

module scheduler_top_tb;

    reg clk = 0;
    reg rst = 1;

    reg mode = 0;
    reg scheduler_enable = 0;

    reg push = 0;
    reg [7:0] task_id = 0;
    reg [2:0] task_priority = 0;
    reg [31:0] deadline = 0;
    reg [15:0] duration = 0;

    wire full;
    wire empty;
    wire task_ready;
    wire [7:0] valid_mask;

    wire [31:0] current_time;

    wire [7:0] active_task_id;
    wire [31:0] active_deadline;
    wire [15:0] active_duration;

    wire scheduler_busy;
    wire task_completed;
    wire exec_busy;
    wire exec_start;

    wire [15:0] remaining_cycles;

    wire [7:0] deadline_miss_mask;
    wire any_deadline_miss;
    wire [3:0] miss_count;
    wire active_deadline_miss;

    wire [2:0] state;

    scheduler_top dut (
        .clk(clk),
        .rst(rst),

        .mode(mode),
        .scheduler_enable(scheduler_enable),

        .push(push),
        .task_id(task_id),
        .task_priority(task_priority),
        .deadline(deadline),
        .duration(duration),

        .full(full),
        .empty(empty),
        .task_ready(task_ready),
        .valid_mask(valid_mask),

        .current_time(current_time),

        .active_task_id(active_task_id),
        .active_deadline(active_deadline),
        .active_duration(active_duration),

        .scheduler_busy(scheduler_busy),
        .task_completed(task_completed),
        .exec_busy(exec_busy),
        .exec_start(exec_start),

        .remaining_cycles(remaining_cycles),

        .deadline_miss_mask(deadline_miss_mask),
        .any_deadline_miss(any_deadline_miss),
        .miss_count(miss_count),
        .active_deadline_miss(active_deadline_miss),

        .state(state)
    );

    always #5 clk = ~clk;

    task reset_system;
        begin
            rst = 1;
            push = 0;
            scheduler_enable = 0;

            repeat (2) @(negedge clk);

            rst = 0;
            @(negedge clk);
        end
    endtask

    task add_task;

        input [7:0] id;
        input [2:0] p;
        input [31:0] d;
        input [15:0] t;

        begin

            while (!task_ready)
                @(negedge clk);

            task_id = id;
            task_priority = p;
            deadline = d;
            duration = t;

            push = 1;

            @(negedge clk);

            push = 0;

        end

    endtask

    task load_tasks;

        begin

            add_task(1, 7, 100, 5);
            add_task(2, 5, 40, 3);
            add_task(3, 4, 80, 4);
            add_task(4, 2, 60, 2);
            add_task(5, 1, 120, 3);

        end

    endtask

    task check_completion;

        input [7:0] expected_id;
        input expected_miss;

        begin

            @(negedge clk);

            while (!task_completed)
                @(negedge clk);

            if (active_task_id !== expected_id)
                $fatal(1,
                    "FAIL: expected ID=%0d actual=%0d",
                    expected_id, active_task_id);

            if (active_deadline_miss !== expected_miss)
                $fatal(1,
                    "FAIL: deadline status ID=%0d",
                    active_task_id);

            $display(
                "PASS: ID=%0d time=%0d deadline=%0d miss=%b",
                active_task_id,
                current_time,
                active_deadline,
                active_deadline_miss
            );

            @(negedge clk);

        end

    endtask

    initial begin

        $dumpfile("results/scheduler_top.vcd");
        $dumpvars(0, scheduler_top_tb);

        // Test 1: Fixed Priority
        reset_system();

        mode = 0;
        load_tasks();

        $display("--- FIXED PRIORITY ---");

        scheduler_enable = 1;

        check_completion(1, 0);
        check_completion(2, 0);
        check_completion(3, 0);
        check_completion(4, 0);
        check_completion(5, 0);

        if (!empty)
            $fatal(1, "FAIL: Bank not empty");

        $display("PASS: Fixed Priority ordering");

        // Test 2: EDF
        reset_system();

        mode = 1;
        load_tasks();

        $display("--- EDF ---");

        scheduler_enable = 1;

        check_completion(2, 0);
        check_completion(4, 0);
        check_completion(3, 0);
        check_completion(1, 0);
        check_completion(5, 0);

        if (!empty)
            $fatal(1, "FAIL: Bank not empty");

        $display("PASS: EDF ordering");

        // Test 3: Waiting and active deadline miss
        reset_system();

        add_task(10, 7, 5, 10);

        repeat (10) @(negedge clk);

        if (!any_deadline_miss)
            $fatal(1, "FAIL: Waiting deadline miss");

        $display("PASS: Waiting deadline detection");

        scheduler_enable = 1;

        check_completion(10, 1);

        $display("PASS: Active deadline detection");

        // Test 4: Non-preemptive execution
        reset_system();

        mode = 0;

        add_task(20, 1, 1000, 20);

        scheduler_enable = 1;

        wait (exec_busy === 1'b1);
        @(negedge clk);

        add_task(21, 7, 1000, 2);

        check_completion(20, 0);
        check_completion(21, 0);

        $display("PASS: Non-preemptive execution");

        // Test 5: Exact deadline completion
        reset_system();

        add_task(30, 7, current_time + 9, 5);

        scheduler_enable = 1;

        check_completion(30, 0);

        $display("PASS: Exact deadline completion");

        $display("ALL SYSTEM TESTS PASSED");

        $finish;

    end

    initial begin
        #100000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
