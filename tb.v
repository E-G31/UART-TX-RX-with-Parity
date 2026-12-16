`timescale 1ns/1ps

module uart_parity_tb;

parameter CLKS_PER_BIT = 16;
parameter BIT_PERIOD = CLKS_PER_BIT * 20;

reg clk;
reg reset;
reg tx_start;
reg [7:0] data_in;
wire tx;
wire tx_busy;
reg manual_mode;
reg manual_rx;
wire rx_serial;
wire [7:0] rx_data;
wire rx_valid;
wire parity_error;

assign rx_serial = manual_mode ? manual_rx : tx;

uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) transmitter (
    .clk(clk),
    .reset(reset),
    .tx_start(tx_start),
    .data_in(data_in),
    .tx(tx),
    .tx_busy(tx_busy));

uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) receiver (
    .clk(clk),
    .reset(reset),
    .rx(rx_serial),
    .rx_data(rx_data),
    .rx_valid(rx_valid),
    .parity_error(parity_error));

always #5 clk = ~clk;

// Normal communication
task send_data;
    input [7:0] test_data;

    begin
        wait(tx_busy == 0);

        @(negedge clk);
        data_in = test_data;
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        wait(rx_valid == 1);
        #1;

        if (rx_data == test_data && parity_error == 0)
            $display("PASS: Data = %h", test_data);
        else
            $display("FAIL: Sent = %h Received = %h",
                     test_data, rx_data);

        @(negedge clk);
    end
endtask

// Manually sending a frame with a chosen parity bit
task send_manual_frame;
    input [7:0] test_data;
    input test_parity;
    integer i;

    begin
        @(negedge clk);
        manual_rx = 0;

        repeat(CLKS_PER_BIT)
            @(negedge clk);

        // 8 data bits, LSB first
        for (i = 0; i < 8; i = i + 1) begin
            manual_rx = test_data[i];

            repeat(CLKS_PER_BIT)
                @(negedge clk);
        end

        // parity bit
        manual_rx = test_parity;

        repeat(CLKS_PER_BIT)
            @(negedge clk);

        // Stop bit
        manual_rx = 1;

        repeat(CLKS_PER_BIT + 2)
            @(negedge clk);
    end
endtask

initial begin

    clk = 0;
    reset = 1;
    tx_start = 0;
    data_in = 0;
    manual_mode = 0;
    manual_rx = 1;

    #50;
    reset = 0;

    #50;

    $display("NORMAL UART TEST");

    send_data(8'hB1);
    send_data(8'hB0);
    send_data(8'hFF);
    send_data(8'h00);
    send_data(8'h55);

    $display("INCORRECT PARITY TEST");

    manual_mode = 1;

    // deliberately send parity = 1.
    send_manual_frame(8'hB1, 1'b1);

    #1;

    if (parity_error == 1 && rx_valid == 0)
        $display("PASS: Incorrect parity detected");
    else
        $display("FAIL: Incorrect parity not detected");

    manual_rx = 1;

    #100;

  $display("Done");

    $finish;

end

initial begin
    $dumpfile("uart_parity.vcd");
    $dumpvars(0, uart_parity_tb);
end

endmodule
