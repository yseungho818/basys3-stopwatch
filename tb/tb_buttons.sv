`timescale 1ns/1ps

module tb_buttons;
    // ---------- Clock ----------
    logic clk = 0;
    always #5 clk = ~clk;

    // ---------- Signals ----------
    logic btn = 0, rst = 0;
    logic clean, press, running;

    // ---------- Designs under test ----------
    // STABLE_CYCLES = 20 so we don't have to simulate 10 ms
    debounce #(.STABLE_CYCLES(20)) u_db (
        .clk(clk), .btn_in(btn), .clean(clean), .press(press)
    );

    stopwatch_fsm u_fsm (
        .clk(clk), .rst(rst), .start_stop(press), .running(running)
    );

    // ---------- Count every press pulse ----------
    int press_count = 0;
    always @(posedge clk)
        if (press) press_count++;

    // ---------- Simulate a real, bouncy button ----------
    task automatic bouncy_press(int hold_cycles);
        // contacts bounce when pressed
        repeat (6) begin
            @(negedge clk) btn = 1;
            repeat ($urandom_range(1, 4)) @(negedge clk);
            btn = 0;
            repeat ($urandom_range(1, 4)) @(negedge clk);
        end
        // held down
        btn = 1;
        repeat (hold_cycles) @(negedge clk);
        // contacts bounce when released
        repeat (6) begin
            btn = 0;
            repeat ($urandom_range(1, 4)) @(negedge clk);
            btn = 1;
            repeat ($urandom_range(1, 4)) @(negedge clk);
        end
        btn = 0;
        repeat (60) @(negedge clk);   // let everything settle
    endtask

    // ---------- Checker ----------
    int errors = 0;
    task automatic expect_state(string label, int exp_presses, logic exp_running);
        if (press_count !== exp_presses || running !== exp_running) begin
            errors++;
            $display("[%s] MISMATCH at %0t ns: presses=%0d (expected %0d), running=%b (expected %b)",
                     label, $time, press_count, exp_presses, running, exp_running);
        end
    endtask

    // ---------- Test sequence ----------
    initial begin
        rst = 1;
        repeat (5) @(negedge clk);
        rst = 0;
        repeat (30) @(negedge clk);
        expect_state("idle", 0, 0);

        bouncy_press(100);   expect_state("press 1 -> start", 1, 1);
        bouncy_press(100);   expect_state("press 2 -> stop",  2, 0);
        bouncy_press(1000);  expect_state("long hold = one press", 3, 1);

        @(negedge clk) rst = 1;
        @(negedge clk) rst = 0;
        expect_state("reset -> stopped", 3, 0);

        // a short glitch (shorter than STABLE_CYCLES) should be ignored
        @(negedge clk) btn = 1;
        repeat (5) @(negedge clk);
        btn = 0;
        repeat (60) @(negedge clk);
        expect_state("glitch ignored", 3, 0);

        if (errors == 0)
            $display("*** PASS: all checks passed ***");
        else
            $display("*** FAIL: %0d errors ***", errors);
        $finish;
    end
endmodule