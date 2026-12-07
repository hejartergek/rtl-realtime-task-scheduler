`timescale 1ns/1ps

module priority_arbiter_tb;

    reg [7:0] valid_mask;
    reg [23:0] priorities;

    wire selected_valid;
    wire [2:0] selected_index;
    wire [2:0] selected_priority;

    priority_arbiter dut (
        .valid_mask(valid_mask),
        .priorities(priorities),
        .selected_valid(selected_valid),
        .selected_index(selected_index),
        .selected_priority(selected_priority)
    );

    task check_result;

        input expected_valid;
        input [2:0] expected_index;
        input [2:0] expected_priority;

        begin

            #10;

            if (selected_valid !== expected_valid ||
                selected_index !== expected_index ||
                selected_priority !== expected_priority)

                $fatal(1,
                    "FAIL: valid=%d index=%d priority=%d",
                    selected_valid,
                    selected_index,
                    selected_priority);

            $display(
                "PASS: valid=%d index=%d priority=%d",
                selected_valid,
                selected_index,
                selected_priority
            );

        end
    endtask

    initial begin

        $dumpfile("results/priority_arbiter.vcd");
        $dumpvars(0, priority_arbiter_tb);

        // Test 1: No valid task
        valid_mask = 8'b00000000;
        priorities = 24'd0;

        check_result(0, 0, 0);

        // Test 2: Single valid task
        valid_mask = 8'b00000100;
        priorities = 24'd0;
        priorities[2*3 +: 3] = 3'd4;

        check_result(1, 2, 4);

        // Test 3: Multiple tasks
        valid_mask = 8'b00011111;

        priorities = {
            3'd0, 3'd0, 3'd0, 3'd1,
            3'd4, 3'd5, 3'd7, 3'd2
        };

        check_result(1, 1, 7);

        // Test 4: Equal priorities
        valid_mask = 8'b00001111;

        priorities = {
            3'd0, 3'd0, 3'd0, 3'd0,
            3'd7, 3'd5, 3'd7, 3'd3
        };

        check_result(1, 1, 7);

        // Test 5: Ignore invalid high priority task
        valid_mask = 8'b00000001;

        priorities = 24'd0;
        priorities[0*3 +: 3] = 3'd2;
        priorities[7*3 +: 3] = 3'd7;

        check_result(1, 0, 2);

        // Test 6: Valid zero priority task
        valid_mask = 8'b10000000;
        priorities = 24'd0;

        check_result(1, 7, 0);

        $display("ALL TESTS PASSED");

        $finish;

    end

endmodule
