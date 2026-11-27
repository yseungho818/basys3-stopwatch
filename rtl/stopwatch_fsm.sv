// Start/stop control: toggles between STOPPED and RUNNING on each press.
module stopwatch_fsm (
    input  logic clk,
    input  logic rst,
    input  logic start_stop,   // one-cycle pulse from the debouncer
    output logic running
);
    typedef enum logic {STOPPED, RUNNING} state_t;
    state_t state, next_state;

    // State register: updates on every clock edge
    always_ff @(posedge clk) begin
        if (rst)
            state <= STOPPED;
        else
            state <= next_state;
    end

    // Next-state logic: decides where to go
    always_comb begin
        next_state = state;                     // default: stay put
        case (state)
            STOPPED: if (start_stop) next_state = RUNNING;
            RUNNING: if (start_stop) next_state = STOPPED;
            default: next_state = STOPPED;
        endcase
    end

    // Output: depends only on the current state
    assign running = (state == RUNNING);
endmodule