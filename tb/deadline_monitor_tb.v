`timescale 1ns/1ps

module deadline_monitor_tb;

    reg [31:0] current_time;
    reg [7:0] valid_mask;
    reg [255:0] deadlines;

    wire [7:0] deadline_miss_mask;
    wire any_deadline_miss;
    wire [3:0] miss_count;

    deadline_monitor dut (
        .current_time(current_time),
        .valid_mask(valid_mask),
        .deadlines(deadlines),
        .deadline_miss_mask(deadline_miss_mask),
        .any_deadline_miss(any_deadline_miss),
        .miss_count(miss_count)
    );

    task check_result;

        input [7:0] expected_mask;
        input [3:0] expected_count;

        begin

            #10;

            if (deadline_miss_mask !== expected_mask ||
                miss_count !== expected_count ||
                any_deadline_miss !== (|expected_mask))

                $fatal(1,
                    "FAIL: time=%0d mask=%b count=%0d",
                    current_time,
                    deadline_miss_mask,
                    miss_count);

            $display(
                "PASS: time=%0d mask=%b count=%0d",
                current_time,
                deadline_miss_mask,
                miss_count
            );

        end

    endtask

    initial begin

        $dumpfile("results/deadline_monitor.vcd");
        $dumpvars(0, deadline_monitor_tb);

        valid_mask = 8'b00001111;

        deadlines = {
            32'd0, 32'd0, 32'd0, 32'd0,
            32'd200, 32'd80, 32'd150, 32'd100
        };

        // Test 1: No deadline miss
        current_time = 50;

        check_result(8'b00000000, 0);

        // Test 2: Exact deadline boundary
        current_time = 80;

        check_result(8'b00000000, 0);

        // Test 3: Single deadline miss
        current_time = 81;

        check_result(8'b00000100, 1);

        // Test 4: Multiple deadline misses
        current_time = 110;

        check_result(8'b00000101, 2);

        // Test 5: All valid tasks missed
        current_time = 250;

        check_result(8'b00001111, 4);

        // Test 6: Ignore removed task
        valid_mask = 8'b00001110;

        check_result(8'b00001110, 3);

        // Test 7: Empty task bank
        valid_mask = 0;

        check_result(8'b00000000, 0);

        // Test 8: Maximum miss count
        valid_mask = 8'hFF;
        deadlines = 0;
        current_time = 1;

        check_result(8'hFF, 8);

        $display("ALL TESTS PASSED");

        $finish;

    end

endmodule
