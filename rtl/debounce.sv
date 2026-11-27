// Cleans up a raw push-button signal.
//   clean: debounced button level (1 while held)
//   press: one-clock-cycle pulse when the button is pressed
module debounce #(
    parameter int STABLE_CYCLES = 1_000_000   // 10 ms at 100 MHz
) (
    input  logic clk,
    input  logic btn_in,
    output logic clean,
    output logic press
);
    // Registers with power-up values (also used by simulation)
    logic sync0 = 1'b0, sync1 = 1'b0;
    logic stable = 1'b0, stable_prev = 1'b0;
    logic [$clog2(STABLE_CYCLES)-1:0] count = '0;

    // 1) Synchronizer: two flip-flops in a row
    always_ff @(posedge clk) begin
        sync0 <= btn_in;
        sync1 <= sync0;
    end

    // 2) Debouncer: accept a new value only after it holds steady for STABLE_CYCLES
    always_ff @(posedge clk) begin
        if (sync1 == stable) begin
            count <= '0;
        end else if (count == STABLE_CYCLES - 1) begin
            stable <= sync1;
            count  <= '0;
        end else begin
            count <= count + 1;
        end
    end

    // 3) Edge detector: pulse when stable goes 0 -> 1
    always_ff @(posedge clk)
        stable_prev <= stable;

    assign clean = stable;
    assign press = stable & ~stable_prev;
endmodule