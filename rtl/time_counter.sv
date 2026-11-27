// Four-digit stopwatch counter: SS.hh (00.00 to 59.99), counts one step per enable pulse.
module time_counter (
    input  logic       clk,
    input  logic       rst,
    input  logic       en,          // count one step when high
    output logic [3:0] hund_ones,   // 0-9  (hundredths)
    output logic [3:0] hund_tens,   // 0-9  (tenths)
    output logic [3:0] sec_ones,    // 0-9
    output logic [3:0] sec_tens     // 0-5
);
    always_ff @(posedge clk) begin
        if (rst) begin
            hund_ones <= '0;
            hund_tens <= '0;
            sec_ones  <= '0;
            sec_tens  <= '0;
        end else if (en) begin
            if (hund_ones == 9) begin
                hund_ones <= '0;
                if (hund_tens == 9) begin
                    hund_tens <= '0;
                    if (sec_ones == 9) begin
                        sec_ones <= '0;
                        if (sec_tens == 5)
                            sec_tens <= '0;          // 59.99 -> 00.00
                        else
                            sec_tens <= sec_tens + 1;
                    end else
                        sec_ones <= sec_ones + 1;
                end else
                    hund_tens <= hund_tens + 1;
            end else
                hund_ones <= hund_ones + 1;
        end
    end
endmodule