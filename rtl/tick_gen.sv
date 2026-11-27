// Outputs a 1-clock-cycle pulse every DIVIDE clock cycles.
// With a 100 MHz clock and DIVIDE = 1,000,000, that's 100 pulses per second.
module tick_gen #(
    parameter int DIVIDE = 1_000_000
) (
    input  logic clk,
    input  logic rst,
    output logic tick
);
    logic [$clog2(DIVIDE)-1:0] count;

    always_ff @(posedge clk) begin
        if (rst) begin
            count <= '0;
            tick  <= 1'b0;
        end else if (count == DIVIDE - 1) begin
            count <= '0;
            tick  <= 1'b1;    // pulse high for exactly one cycle
        end else begin
            count <= count + 1;
            tick  <= 1'b0;
        end
    end
endmodule