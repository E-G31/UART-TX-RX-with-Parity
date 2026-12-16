module uart_rx(
  input clk,
  input reset,
  input rx,
  output reg [7:0] rx_data,
  output reg rx_valid,
  output reg parity_error);

  parameter CLKS_PER_BIT = 16;
  reg [15:0] clk_count;
  reg [2:0] bit_index;
  reg [2:0] state;
  reg received_parity;

  localparam IDLE   = 3'b000;
  localparam START  = 3'b001;
  localparam DATA   = 3'b010;
  localparam PARITY = 3'b011;
  localparam STOP   = 3'b100;

  always @(posedge clk or posedge reset) begin

      if (reset) begin
          state <= IDLE;
          clk_count <= 0;
          bit_index <= 0;
          rx_data <= 0;
          rx_valid <= 0;
          parity_error <= 0;
          received_parity <= 0;
      end

    else begin

        rx_valid <= 0;

        case(state)

            IDLE: begin
                clk_count <= 0;
                bit_index <= 0;

                if (rx == 0) begin
                    state <= START;
                    parity_error <= 0;
                end
            end

            START: begin

                if (clk_count < (CLKS_PER_BIT/2) - 1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;

                    if (rx == 0)
                        state <= DATA;
                    else
                        state <= IDLE;
                end
            end

            DATA: begin

                if (clk_count < CLKS_PER_BIT - 1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;
                    rx_data[bit_index] <= rx;

                    if (bit_index < 7)
                        bit_index <= bit_index + 1;
                    else begin
                        bit_index <= 0;
                        state <= PARITY;
                    end
                end
            end

            PARITY: begin

                if (clk_count < CLKS_PER_BIT - 1)
                    clk_count <= clk_count + 1;
                else begin
                    clk_count <= 0;
                    received_parity <= rx;

                    if (rx != (^rx_data))
                        parity_error <= 1'b1;
                    else
                        parity_error <= 1'b0;

                    state <= STOP;
                end
            end

              STOP: begin

                  if (clk_count < CLKS_PER_BIT - 1)
                      clk_count <= clk_count + 1;
                  else begin
                      clk_count <= 0;

                      if (rx == 1'b1 && parity_error == 0)
                          rx_valid <= 1'b1;

                      state <= IDLE;
                  end
              end

              default: state <= IDLE;

          endcase
      end
  end
endmodule
