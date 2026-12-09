
module ebps (
    input  wire        clk           ,
    input  wire        rst_n         ,
    input  wire        ebps_clk      ,
    input  wire        ebps_mosi     ,
    input  wire        ebps_cs       ,
    output wire        ebps_miso     ,
    output wire        ebps_tri      ,
    output reg         bit_done      ,
    output reg         spi_bs_en     ,
    output reg         spi_bs_data   ,
    output reg  [63:0] gpio_efpga_oen
);

    localparam IDLE      = 2'b00;
    localparam SEND_OEN  = 2'b01;
    localparam SEND_BIT  = 2'b10;
    localparam SEND_DONE = 2'b11;

    reg  [7:0] spi_tx_data   ;
    wire [7:0] spi_rx_data   ;
    wire       spi_data_valid;
    wire       read          ;
    wire       busy          ;

    reg [3:0] oen_count ;
    reg [3:0] done_count;

    reg [1:0] state;

    reg [63:0] gpio_efpga_oen_buf;

    always @(posedge clk or negedge rst_n)
        begin
            if (!rst_n)
                begin
                    spi_tx_data <= 8'b0;
                    end
                else
                    begin
                        if (spi_data_valid)
                        begin
                            spi_tx_data <= spi_rx_data;
                        end
                end
        end

    always @(posedge clk or negedge rst_n)
        begin
            if (!rst_n)
                begin
                    state              <= 2'b0;
                    oen_count          <= 4'b0;
                    done_count         <= 4'b0;
                    bit_done           <= 1'b0;
                    spi_bs_en          <= 1'b0;
                    spi_bs_data        <= 1'b0;
                    gpio_efpga_oen_buf <= 64'b0;
                    gpio_efpga_oen     <= 64'b0;
                end
            else
                begin

                    case (state)
                        IDLE :
                            begin
                                if (spi_data_valid)
                                    begin
                                        case (spi_rx_data)
                                            8'haa :
                                                begin
                                                    state     <= SEND_OEN;
                                                    oen_count <= 0;
                                                end
                                            8'hbb :
                                                begin
                                                    state       <= SEND_BIT;
                                                    bit_done    <= 1'b0;
                                                    spi_bs_en   <= 1'b1;
                                                    spi_bs_data <= 1'b0;
                                                end
                                            8'hcc :
                                                begin
                                                    state       <= SEND_BIT;
                                                    bit_done    <= 1'b0;
                                                    spi_bs_en   <= 1'b1;
                                                    spi_bs_data <= 1'b1;
                                                end
                                            8'hdd :
                                                begin
                                                    state     <= SEND_DONE;
                                                    oen_count <= 0;
                                                end
                                            default :
                                                ;
                                        endcase
                                    end
                            end
                        SEND_OEN :
                            begin
                                if (spi_data_valid)
                                    begin
                                        gpio_efpga_oen_buf <= {spi_rx_data, gpio_efpga_oen_buf[63:8]};
                                        oen_count          <= oen_count + 1;
                                        if (oen_count == 4'd7)
                                            begin
                                                gpio_efpga_oen <= {spi_rx_data, gpio_efpga_oen_buf[63:8]};
                                                state          <= IDLE;
                                            end
                                    end
                            end

                        SEND_BIT :
                            begin
                                spi_bs_en <= 1'b0;
                                state     <= IDLE;
                            end

                        SEND_DONE :
                            begin
                                if (spi_data_valid)
                                    begin
                                        if (spi_rx_data == 8'hdd)
                                            begin
                                                done_count <= done_count + 1'b1;
                                                if (done_count == 4'd2)
                                                    begin
                                                        bit_done <= 1'b1;
                                                        state    <= IDLE;
                                                    end
                                            end
                                        else
                                            begin
                                                state <= IDLE;
                                            end
                                    end
                            end
                        default :
                            state <= IDLE;  // Default to IDLE state if unknown state
                    endcase
                end
        end



    espi u_espi (
        .clk     (clk           ),
        .rst_n   (rst_n         ),
        .ss_n    (ebps_cs       ),
        .sclk0   (ebps_clk      ),
        .mosi    (ebps_mosi     ),
        .tx_data (spi_tx_data   ),
        .miso    (ebps_miso     ),
        .miso_tri(ebps_tri      ),
        .read    (read          ),
        .valid   (spi_data_valid),
        .rx_data (spi_rx_data   ),
        .busy    (busy          )
    );


    ebps ebps_inst (
        .clk           (clk           ),
        .rst_n         (rst_n         ),
        .ebps_clk      (ebps_clk      ),
        .ebps_mosi     (ebps_mosi     ),
        .ebps_cs       (ebps_cs       ),
        .ebps_miso     (ebps_miso     ),
        .ebps_tri      (ebps_tri      ),
        .bit_done      (bit_done      ),
        .spi_bs_en     (spi_bs_en     ),
        .spi_bs_data   (spi_bs_data   ),
        .gpio_efpga_oen(gpio_efpga_oen)
    );

endmodule

