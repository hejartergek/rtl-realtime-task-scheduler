`timescale 1ns/1ps

module edf_scheduler_tb;

    reg [7:0] valid_mask;
    reg [255:0] deadlines;

    wire selected_valid;
    wire [2:0] selected_index;
    wire [31:0] selected_deadline;

    edf_scheduler dut (
        .valid_mask(valid_mask),
        .deadlines(deadlines),
        .selected_valid(selected_valid),
        .selected_index(selected_index),
        .selected_deadline(selected_deadline)
    );

    task check_result;

        input expected_valid;
        input [2:0] expected_index;
        input [31:0] expected_deadline;

        begin

            #10;

            if (selected_valid !== expected_valid ||
                selected_index !== expected_index ||
                selected_deadline !== expected_deadline)

                $fatal(1,
                    "FAIL: valid=%d index=%d deadline=%d",
                    selected_valid,
                    selected_index,
                    selected_deadline);

            $display(
                "PASS: valid=%d index=%d deadline=%d",
                selected_valid,
                selected_index,
                selected_deadline
            );

        end
    endtask

    initial begin

        $dumpfile("results/edf_scheduler.vcd");
        $dumpvars(0, edf_scheduler_tb);

        // Test 1: Empty task bank
        valid_mask = 8'b00000000;
        deadlines = 0;

        check_result(0, 0, 32'hFFFFFFFF);

        // Test 2: Single task
        valid_mask = 8'b00000100;
        deadlines = 0;
        deadlines[2*32 +: 32] = 100;

        check_result(1, 2, 100);

        // Test 3: Multiple tasks
        valid_mask = 8'b00001111;

        deadlines = {
            32'd0, 32'd0, 32'd0, 32'd0,
            32'd60, 32'd80, 32'd40, 32'd100
        };

        check_result(1, 1, 40);

        // Test 4: Equal deadlines
        deadlines[0*32 +: 32] = 40;

        check_result(1, 0, 40);

        // Test 5: Ignore invalid tasks
        valid_mask = 8'b00000010;
        deadlines = 0;
        deadlines[1*32 +: 32] = 500;

        check_result(1, 1, 500);

        // Test 6: Zero deadline
        valid_mask = 8'b10000000;
        deadlines = 0;

        check_result(1, 7, 0);

        // Test 7: Maximum deadline
        valid_mask = 8'b00001000;
        deadlines = 0;
        deadlines[3*32 +: 32] = 32'hFFFFFFFF;

        check_result(1, 3, 32'hFFFFFFFF);

        $display("ALL TESTS PASSED");

        $finish;

    end

endmodule
