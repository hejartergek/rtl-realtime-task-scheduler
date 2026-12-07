`timescale 1ns/1ps

module task_register_bank_tb;

    reg clk = 0;
    reg rst = 1;

    reg push = 0;
    reg [7:0] task_id = 0;
    reg [2:0] task_priority = 0;
    reg [31:0] deadline = 0;
    reg [15:0] duration = 0;

    reg remove = 0;
    reg [2:0] remove_index = 0;

    wire full;
    wire empty;
    wire [7:0] valid_mask;

    wire [63:0] task_ids;
    wire [23:0] priorities;
    wire [255:0] deadlines;
    wire [127:0] durations;

    integer k;

    task_register_bank dut (
        .clk(clk),
        .rst(rst),

        .push(push),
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

    always #5 clk = ~clk;

    task add_task;

        input [7:0] id;
        input [2:0] p;
        input [31:0] d;
        input [15:0] t;

        begin

            task_id = id;
            task_priority = p;
            deadline = d;
            duration = t;

            push = 1;

            @(negedge clk);

            push = 0;

        end

    endtask

    initial begin

        $dumpfile("results/task_register_bank.vcd");
        $dumpvars(0, task_register_bank_tb);

        @(negedge clk);

        rst = 0;

        // Test 1: Empty bank
        if (empty !== 1'b1)
            $fatal(1, "FAIL: Empty bank");

        $display("PASS: Empty bank");

        // Test 2: Insert task
        add_task(1, 5, 100, 20);

        if (valid_mask !== 8'b00000001)
            $fatal(1, "FAIL: Task insertion");

        if (task_ids[7:0] !== 8'd1 ||
            priorities[2:0] !== 3'd5 ||
            deadlines[31:0] !== 32'd100 ||
            durations[15:0] !== 16'd20)
            $fatal(1, "FAIL: Stored data");

        $display("PASS: Task insertion");

        // Test 3: Fill all remaining slots
        for (k = 2; k <= 8; k = k + 1)
            add_task(k, 3, 200, 10);

        if (full !== 1'b1)
            $fatal(1, "FAIL: Full bank");

        $display("PASS: Full bank");

        // Test 4: Reject insertion when full
        add_task(99, 7, 500, 50);

        if (task_ids !== 64'h0807060504030201 ||
            valid_mask !== 8'hFF)
            $fatal(1, "FAIL: Overflow protection");

        $display("PASS: Overflow protection");

        // Test 5: Remove task from slot 3
        remove_index = 3;
        remove = 1;

        @(negedge clk);

        remove = 0;

        if (valid_mask !== 8'b11110111)
            $fatal(1, "FAIL: Task removal");

        $display("PASS: Task removal");

        // Test 6: Reuse empty slot
        add_task(99, 7, 500, 50);

        if (task_ids[31:24] !== 8'd99 ||
            full !== 1'b1)
            $fatal(1, "FAIL: Slot reuse");

        $display("PASS: Slot reuse");

        // Test 7: Reset
        rst = 1;

        @(negedge clk);

        if (empty !== 1'b1)
            $fatal(1, "FAIL: Reset");

        $display("PASS: Reset");

        $display("ALL TESTS PASSED");

        $finish;

    end

    initial begin
        #10000;
        $fatal(1, "FAIL: Timeout");
    end

endmodule
