module scheduling_policy_selector (
    input wire mode,

    input wire [7:0] valid_mask,
    input wire [23:0] priorities,
    input wire [255:0] deadlines,

    output wire selected_valid,
    output wire [2:0] selected_index
);

    wire priority_valid;
    wire [2:0] priority_index;
    wire [2:0] priority_value;

    wire edf_valid;
    wire [2:0] edf_index;
    wire [31:0] edf_deadline;

    priority_arbiter priority_unit (
        .valid_mask(valid_mask),
        .priorities(priorities),
        .selected_valid(priority_valid),
        .selected_index(priority_index),
        .selected_priority(priority_value)
    );

    edf_scheduler edf_unit (
        .valid_mask(valid_mask),
        .deadlines(deadlines),
        .selected_valid(edf_valid),
        .selected_index(edf_index),
        .selected_deadline(edf_deadline)
    );

    assign selected_valid =
        mode ? edf_valid : priority_valid;

    assign selected_index =
        mode ? edf_index : priority_index;

endmodule
