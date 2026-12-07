`timescale 1ns/1ps

module task_execution_model_tb;

    reg clk = 0;
    reg rst = 1;
    reg start = 0;
    reg [15:0] duration = 0;

    wire busy;
    wire done;
    wire [15:0] remaining_cycles;

    task_execution_model dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .duration(duration),
        .busy(busy),
        .done(done),
        .remaining_cycles(remaining_cycles)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("results/task_execution_model.vcd");
        $dumpvars(0, task_execution_model_tb);

        @(negedge clk);
        rst = 0;

        // Test 1: Normal execution
        duration = 5;
        start = 1;

        @(negedge clk);
        start = 0;

        if (busy !== 1'b1 ||
            remaining_cycles !== 16'd5)
            $fatal(1, "FAIL: Task start");

        repeat (4) @(negedge clk);

        if (remaining_cycles !== 16'd1 ||
            done !== 1'b0)
            $fatal(1, "FAIL: Execution counter");

        @(negedge clk);

        if (done !== 1'b1 || busy !== 1'b0)
            $fatal(1, "FAIL: Task completion");

        $display("PASS: Normal execution");

        @(negedge clk);

        if (done !== 1'b0)
            $fatal(1, "FAIL: Done pulse");

        $display("PASS: Single-cycle done pulse");

        // Test 2: Zero duration
        duration = 0;
        start = 1;

        @(negedge clk);
        start = 0;

        if (done !== 1'b1 || busy !== 1'b0)
            $fatal(1, "FAIL: Zero duration");

        $display("PASS: Zero duration");

        // Test 3: Start while busy
        duration = 5;
        start = 1;

        @(negedge clk);
        start = 0;

        @(negedge clk);

        duration = 100;
        start = 1;

        @(negedge clk);
        start = 0;

        if (remaining_cycles !== 16'd3)
            $fatal(1, "FAIL: Busy protection");

        $display("PASS: Busy protection");

        repeat (3) @(negedge clk);

        if (done !== 1'b1)
            $fatal(1, "FAIL: Original task completion");

        // Test 4: Reset during execution
        duration = 10;
        start = 1;

        @(negedge clk);
        start = 0;

        rst = 1;

        @(negedge clk);

        if (busy !== 1'b0 ||
            done !== 1'b0 ||
            remaining_cycles !== 16'd0)
            $fatal(1, "FAIL: Reset");

        $display("PASS: Reset during execution");

        $display("ALL TESTS PASSED");

        $finish;

    end

    initial begin
        #10000;
        $fatal(1, "FAIL: Timeout");
    end

endmodule
