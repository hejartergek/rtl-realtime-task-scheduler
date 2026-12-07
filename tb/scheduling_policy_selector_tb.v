`timescale 1ns/1ps

module scheduling_policy_selector_tb;

    reg mode;
    reg [7:0] valid_mask;
    reg [23:0] priorities;
    reg [255:0] deadlines;

    wire selected_valid;
    wire [2:0] selected_index;

    scheduling_policy_selector dut (
        .mode(mode),
        .valid_mask(valid_mask),
        .priorities(priorities),
        .deadlines(deadlines),
        .selected_valid(selected_valid),
        .selected_index(selected_index)
    );

    initial begin

        $dumpfile("results/policy_selector.vcd");
        $dumpvars(0, scheduling_policy_selector_tb);

        valid_mask = 8'b00001111;

        priorities = {
            3'd0, 3'd0, 3'd0, 3'd0,
            3'd2, 3'd4, 3'd5, 3'd7
        };

        deadlines = {
            32'd0, 32'd0, 32'd0, 32'd0,
            32'd60, 32'd80, 32'd40, 32'd100
        };

        // Test 1: Fixed Priority
        mode = 0;
        #10;

        if (selected_valid !== 1'b1 ||
            selected_index !== 3'd0)
            $fatal(1, "FAIL: Fixed Priority");

        $display("PASS: Fixed Priority");

        // Test 2: EDF
        mode = 1;
        #10;

        if (selected_valid !== 1'b1 ||
            selected_index !== 3'd1)
            $fatal(1, "FAIL: EDF");

        $display("PASS: EDF");

        // Test 3: Switch back
        mode = 0;
        #10;

        if (selected_valid !== 1'b1 ||
            selected_index !== 3'd0)
            $fatal(1, "FAIL: Mode switching");

        $display("PASS: Mode switching");

        // Test 4: Empty bank
        valid_mask = 0;
        #10;

        if (selected_valid !== 1'b0)
            $fatal(1, "FAIL: Empty priority bank");

        mode = 1;
        #10;

        if (selected_valid !== 1'b0)
            $fatal(1, "FAIL: Empty EDF bank");

        $display("PASS: Empty bank in both modes");

        $display("ALL TESTS PASSED");

        $finish;

    end

endmodule
