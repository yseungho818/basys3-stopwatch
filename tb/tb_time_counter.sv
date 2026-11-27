`timescale 1ns/1ps

module tb_time_counter;
    // ---------- Signals ----------
    logic       clk = 0;
    logic       rst, en;
    logic [3:0] hund_ones, hund_tens, sec_ones, sec_tens;

    // ---------- Design under test ----------
    time_counter dut (.*);   // connect ports to signals with matching names

    // ---------- 100 MHz clock: flips every 5 ns ----------
    always #5 clk = ~clk;

    // ---------- Reference model + checker ----------
    int expected;            // expected time, in hundredths (0 to 5999)
    int errors = 0;

    task automatic check(string label);
        int ho, ht, so, st;
        ho = expected % 10;
        ht = (expected / 10) % 10;
        so = (expected / 100) % 10;
        st = expected / 1000;
        if (hund_ones !== ho || hund_tens !== ht || sec_ones !== so || sec_tens !== st) begin
            errors++;
            $display("[%s] MISMATCH at %0t ns: got %0d%0d.%0d%0d, expected %0d%0d.%0d%0d",
                     label, $time, sec_tens, sec_ones, hund_tens, hund_ones, st, so, ht, ho);
        end
    endtask

    // ---------- Test sequence ----------
    initial begin
        // Test 1: reset
        rst = 1; en = 0;
        repeat (3) @(posedge clk);
        @(negedge clk) rst = 0;
        expected = 0;
        check("reset");

        // Test 2: count through a full minute and past the wrap (59.99 -> 00.00)
        for (int i = 0; i < 6005; i++) begin
            @(negedge clk) en = 1;
            @(negedge clk) en = 0;
            expected = (expected + 1) % 6000;
            check("count");
        end

        // Test 3: holds its value while en is low
        repeat (20) @(negedge clk);
        check("hold");

        // Test 4: reset in the middle of counting
        @(negedge clk) rst = 1;
        @(negedge clk) rst = 0;
        expected = 0;
        check("mid-reset");

        // ---------- Result ----------
        if (errors == 0)
            $display("*** PASS: all checks passed ***");
        else
            $display("*** FAIL: %0d errors ***", errors);
        $finish;
    end
endmodule