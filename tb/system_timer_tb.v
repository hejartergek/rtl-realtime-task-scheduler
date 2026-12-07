`timescale 1ns/1ps

module system_timer_tb;

    reg clk = 0;
    reg rst = 1;
    reg enable = 0;

    wire [31:0] current_time;

    system_timer dut (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .current_time(current_time)
    );

    always #5 clk = ~clk;

    initial begin

        $dumpfile("results/system_timer.vcd");
        $dumpvars(0, system_timer_tb);

        @(negedge clk);

        // Test 1: Reset
        if (current_time !== 32'd0)
            $fatal(1, "FAIL: Reset");

        $display("PASS: Reset");

        rst = 0;
        enable = 1;

        // Test 2: Normal counting
        repeat (10) @(negedge clk);

        if (current_time !== 32'd10)
            $fatal(1, "FAIL: Counting");

        $display("PASS: Counting = %0d", current_time);

        // Test 3: Disable
        enable = 0;

        repeat (5) @(negedge clk);

        if (current_time !== 32'd10)
            $fatal(1, "FAIL: Hold");

        $display("PASS: Hold = %0d", current_time);

        // Test 4: Resume
        enable = 1;

        repeat (5) @(negedge clk);

        if (current_time !== 32'd15)
            $fatal(1, "FAIL: Resume");

        $display("PASS: Resume = %0d", current_time);

        // Test 5: Reset priority
        rst = 1;

        @(negedge clk);

        if (current_time !== 32'd0)
            $fatal(1, "FAIL: Reset priority");

        $display("PASS: Reset priority");

        $display("ALL TESTS PASSED");

        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "FAIL: Timeout");
    end

endmodule
