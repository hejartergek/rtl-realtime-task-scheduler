`timescale 1ns/1ps

module scheduler_benchmark_tb;

    reg clk = 0;
    reg rst = 1;
    reg mode = 0;
    reg scheduler_enable = 0;

    reg push = 0;
    reg [7:0] task_id = 0;
    reg [2:0] task_priority = 0;
    reg [31:0] deadline = 0;
    reg [15:0] duration = 0;

    wire task_ready;
    wire empty;
    wire [31:0] current_time;

    wire [7:0] active_task_id;
    wire [31:0] active_deadline;
    wire [15:0] active_duration;

    wire exec_start;
    wire exec_busy;
    wire task_completed;
    wire active_deadline_miss;
    wire [2:0] state;

    integer arrival_time [0:255];
    integer start_time [0:255];
    integer finish_time [0:255];
    integer select_time;

    integer csv_file;
    integer completed_count = 0;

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

        .task_ready(task_ready),
        .empty(empty),
        .current_time(current_time),

        .active_task_id(active_task_id),
        .active_deadline(active_deadline),
        .active_duration(active_duration),

        .exec_start(exec_start),
        .exec_busy(exec_busy),
        .task_completed(task_completed),
        .active_deadline_miss(active_deadline_miss),
        .state(state)
    );

    always #5 clk = ~clk;

    // Record events using pre-edge signal values.
    always @(posedge clk) begin

        if (!rst) begin

            if (push && task_ready)
                arrival_time[task_id] =
                    current_time + 1;

            if (state == 3'd1)
                select_time = current_time;

            if (exec_start)
                start_time[active_task_id] =
                    current_time + 1;

            if (dut.exec_done)
                finish_time[active_task_id] =
                    current_time;

            if (task_completed) begin

                completed_count =
                    completed_count + 1;

                $fwrite(csv_file,
                    "%0d,%0d,%0d,%0d,%0d,%0d,%0d,%0d\n",
                    mode,
                    active_task_id,
                    arrival_time[active_task_id],
                    start_time[active_task_id],
                    finish_time[active_task_id],
                    active_deadline,
                    active_deadline_miss,
                    start_time[active_task_id] -
                    select_time
                );

                $display(
                    "Mode=%0d ID=%0d Finish=%0d Miss=%0d",
                    mode,
                    active_task_id,
                    finish_time[active_task_id],
                    active_deadline_miss
                );

            end
        end
    end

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

    task load_workload;
        begin

            add_task(1, 7, 100, 20);
            add_task(2, 5, 25, 5);
            add_task(3, 4, 60, 10);
            add_task(4, 2, 40, 5);
            add_task(5, 1, 150, 10);
            add_task(6, 6, 90, 8);
            add_task(7, 3, 50, 4);
            add_task(8, 0, 200, 6);

        end
    endtask

    task run_benchmark;

        input policy_mode;

        begin

            rst = 1;
            scheduler_enable = 0;
            push = 0;

            repeat (2) @(negedge clk);

            mode = policy_mode;
            completed_count = 0;
            rst = 0;

            @(negedge clk);

            load_workload();

            scheduler_enable = 1;

            while (completed_count < 8)
                @(negedge clk);

            if (!empty)
                $fatal(1, "FAIL: Queue not empty");

            scheduler_enable = 0;

            $display(
                "BENCHMARK COMPLETE: mode=%0d",
                mode
            );

        end
    endtask

    initial begin

        csv_file = $fopen(
            "results/benchmark.csv", "w"
        );

        if (csv_file == 0)
            $fatal(1, "Cannot open CSV file");

        $fwrite(csv_file,
            "mode,task_id,arrival,start,finish,deadline,miss,scheduling_latency\n"
        );

        $dumpfile("results/benchmark.vcd");
        $dumpvars(0, scheduler_benchmark_tb);

        run_benchmark(0);
        run_benchmark(1);

        $fclose(csv_file);

        $display("ALL BENCHMARKS COMPLETED");

        $finish;

    end

    initial begin
        #100000;
        $fatal(1, "Benchmark timeout");
    end

endmodule
