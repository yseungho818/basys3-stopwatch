module top (
    input  logic       clk,
    input  logic       btnC,    // start / stop
    input  logic       btnU,    // reset
    output logic [6:0] seg,
    output logic       dp,
    output logic [3:0] an
);
    // ---------- Buttons ----------
    logic start_stop;   // one pulse per center press
    logic rst;          // high while the up button is held

    debounce u_db_center (
        .clk(clk), .btn_in(btnC), .clean(), .press(start_stop)
    );

    debounce u_db_up (
        .clk(clk), .btn_in(btnU), .clean(rst), .press()
    );

    // ---------- Control ----------
    logic running;
    stopwatch_fsm u_fsm (
        .clk(clk), .rst(rst), .start_stop(start_stop), .running(running)
    );

    // ---------- 100 Hz tick ----------
    logic tick;
    tick_gen #(.DIVIDE(1_000_000)) u_tick (
        .clk(clk), .rst(rst), .tick(tick)
    );

    // ---------- Digit counters ----------
    logic [3:0] hund_ones, hund_tens, sec_ones, sec_tens;
    time_counter u_counter (
        .clk(clk), .rst(rst), .en(tick & running),   // only count while running
        .hund_ones(hund_ones), .hund_tens(hund_tens),
        .sec_ones(sec_ones),   .sec_tens(sec_tens)
    );

    // ---------- Display multiplexing ----------
    logic [19:0] refresh;
    always_ff @(posedge clk)
        refresh <= refresh + 1;

    logic [1:0] digit_sel;
    assign digit_sel = refresh[19:18];

    logic [3:0] current;
    always_comb begin
        dp = 1'b1;
        case (digit_sel)
            2'd0: begin an = 4'b1110; current = hund_ones; end
            2'd1: begin an = 4'b1101; current = hund_tens; end
            2'd2: begin an = 4'b1011; current = sec_ones; dp = 1'b0; end
            2'd3: begin an = 4'b0111; current = sec_tens; end
            default: begin an = 4'b1111; current = 4'h0; end
        endcase
    end

    hex_to_7seg u_decoder (
        .hex(current), .seg(seg)
    );
endmodule