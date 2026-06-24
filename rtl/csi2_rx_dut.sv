module csi2_rx_dut (
  input  logic        clk,
  input  logic        rst_n,

  input  logic [15:0] rx_word,
  input  logic        rx_valid,
  output logic        rx_ready,

  input  logic [31:0] haddr,
  input  logic [1:0]  htrans,
  input  logic        hwrite,
  input  logic [31:0] hwdata,
  output logic [31:0] hrdata,
  output logic        hready,
  output logic        hresp,

  output logic        payload_valid,
  output logic [7:0]  payload_data,
  output logic        payload_last,

  output logic [7:0]  irq
);

  localparam logic [5:0] DT_FS   = 6'h00;
  localparam logic [5:0] DT_FE   = 6'h01;
  localparam logic [5:0] DT_LS   = 6'h02;
  localparam logic [5:0] DT_LE   = 6'h03;
  localparam logic [5:0] DT_GSP1 = 6'h08;
  localparam logic [5:0] DT_GSP8 = 6'h0f;
  localparam logic [5:0] DT_RAW8 = 6'h2a;

  localparam logic [31:0] REG_CTRL     = 32'h00;
  localparam logic [31:0] REG_STATUS0  = 32'h04;
  localparam logic [31:0] REG_STATUS1  = 32'h08;
  localparam logic [31:0] REG_IRQ_EN   = 32'h0c;
  localparam logic [31:0] REG_IRQ_STAT = 32'h10;

  typedef enum logic [2:0] {
    S_HDR0,
    S_HDR1,
    S_HDR2,
    S_HDR3,
    S_PAYLOAD,
    S_CRC0,
    S_CRC1
  } state_t;

  state_t state_q;

  logic [7:0]  byte_q;
  logic        byte_valid_q;
  logic        second_byte_pending_q;

  logic [7:0]  data_id_q;
  logic [7:0]  hdr_b1_q;
  logic [7:0]  hdr_b2_q;
  logic [7:0]  crc_lsb_q;
  logic [1:0]  vc_q;
  logic [5:0]  dt_q;
  logic [15:0] wc_q;
  logic [15:0] payload_count_q;
  logic [15:0] frame_num_q;
  logic [15:0] line_num_q;
  logic        frame_active_q;
  logic        line_active_q;
  logic        long_pkt_seen_q;
  logic        header_ecc_error_q;
  logic        payload_crc_error_q;

  logic [1:0]  cfg_vc_q;
  logic        cfg_enable_q;
  logic        cfg_raw8_enable_q;
  logic [7:0]  irq_enable_q;
  logic [7:0]  irq_status_q;

  logic ahb_access;
  logic byte_fire;

  assign hready     = 1'b1;
  assign hresp      = 1'b0;
  assign ahb_access = htrans[1];

  assign rx_ready  = !second_byte_pending_q;
  assign byte_fire = byte_valid_q;

  assign irq = irq_status_q & irq_enable_q;

  function automatic logic is_short_dt(input logic [5:0] dt);
    begin
      is_short_dt = (dt <= 6'h0f);
    end
  endfunction

  function automatic logic is_gsp_dt(input logic [5:0] dt);
    begin
      is_gsp_dt = (dt >= DT_GSP1) && (dt <= DT_GSP8);
    end
  endfunction

  function automatic logic [7:0] calc_ecc(input logic [23:0] d);
    begin
      calc_ecc[0] = d[0]  ^ d[1]  ^ d[2]  ^ d[4]  ^ d[5]  ^ d[7]  ^
                    d[10] ^ d[11] ^ d[13] ^ d[16] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[1] = d[0]  ^ d[1]  ^ d[3]  ^ d[4]  ^ d[6]  ^ d[8]  ^
                    d[10] ^ d[12] ^ d[14] ^ d[17] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[2] = d[0]  ^ d[2]  ^ d[3]  ^ d[5]  ^ d[6]  ^ d[9]  ^
                    d[11] ^ d[12] ^ d[15] ^ d[18] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[3] = d[1]  ^ d[2]  ^ d[3]  ^ d[7]  ^ d[8]  ^ d[9]  ^
                    d[13] ^ d[14] ^ d[15] ^ d[19] ^ d[20] ^ d[21] ^
                    d[22] ^ d[23];

      calc_ecc[4] = d[4]  ^ d[5]  ^ d[6]  ^ d[7]  ^ d[8]  ^ d[9]  ^
                    d[16] ^ d[17] ^ d[18] ^ d[19] ^ d[20] ^ d[22] ^
                    d[23];

      calc_ecc[5] = d[10] ^ d[11] ^ d[12] ^ d[13] ^ d[14] ^ d[15] ^
                    d[16] ^ d[17] ^ d[18] ^ d[19] ^ d[21] ^ d[22] ^
                    d[23];

      calc_ecc[7:6] = 2'b00;
    end
  endfunction

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      byte_q                <= 8'h00;
      byte_valid_q          <= 1'b0;
      second_byte_pending_q <= 1'b0;
    end else begin
      if (second_byte_pending_q) begin
        byte_q                <= rx_word[15:8];
        byte_valid_q          <= 1'b1;
        second_byte_pending_q <= 1'b0;
      end else if (rx_valid && rx_ready) begin
        byte_q                <= rx_word[7:0];
        byte_valid_q          <= 1'b1;
        second_byte_pending_q <= 1'b1;
      end else begin
        byte_valid_q <= 1'b0;
      end
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    logic accept_now;

    if (!rst_n) begin
      cfg_enable_q        <= 1'b1;
      cfg_vc_q            <= 2'b00;
      cfg_raw8_enable_q   <= 1'b1;
      irq_enable_q        <= 8'hff;
      irq_status_q        <= 8'h00;
      state_q             <= S_HDR0;

      data_id_q           <= 8'h00;
      hdr_b1_q            <= 8'h00;
      hdr_b2_q            <= 8'h00;
      crc_lsb_q           <= 8'h00;
      vc_q                <= 2'b00;
      dt_q                <= 6'h00;
      wc_q                <= 16'h0000;
      payload_count_q     <= 16'h0000;
      frame_num_q         <= 16'h0000;
      line_num_q          <= 16'h0000;
      frame_active_q      <= 1'b0;
      line_active_q       <= 1'b0;
      long_pkt_seen_q     <= 1'b0;
      header_ecc_error_q  <= 1'b0;
      payload_crc_error_q <= 1'b0;

      payload_valid       <= 1'b0;
      payload_data        <= 8'h00;
      payload_last        <= 1'b0;
      hrdata              <= 32'h0000_0000;
    end else begin
      payload_valid <= 1'b0;
      payload_last  <= 1'b0;

      if (ahb_access && hwrite) begin
        case (haddr)
          REG_CTRL: begin
            cfg_enable_q      <= hwdata[0];
            cfg_vc_q          <= hwdata[2:1];
            cfg_raw8_enable_q <= hwdata[3];
          end

          REG_IRQ_EN: begin
            irq_enable_q <= hwdata[7:0];
          end

          REG_IRQ_STAT: begin
            irq_status_q <= irq_status_q & ~hwdata[7:0];
          end

          default: begin
          end
        endcase
      end

      if (ahb_access && !hwrite) begin
        case (haddr)
          REG_CTRL: begin
            hrdata <= {28'h0, cfg_raw8_enable_q, cfg_vc_q, cfg_enable_q};
          end

          REG_STATUS0: begin
            hrdata <= {
              12'h0,
              payload_crc_error_q,
              header_ecc_error_q,
              long_pkt_seen_q,
              line_active_q,
              frame_active_q,
              dt_q,
              vc_q,
              6'h0
            };
          end

          REG_STATUS1: begin
            hrdata <= {frame_num_q, line_num_q};
          end

          REG_IRQ_EN: begin
            hrdata <= {24'h0, irq_enable_q};
          end

          REG_IRQ_STAT: begin
            hrdata <= {24'h0, irq_status_q};
          end

          default: begin
            hrdata <= 32'hdead_baad;
          end
        endcase
      end

      if (byte_fire && cfg_enable_q) begin
        accept_now = 1'b0;

        case (state_q)
          S_HDR0: begin
            data_id_q <= byte_q;
            vc_q      <= byte_q[7:6];
            dt_q      <= byte_q[5:0];
            state_q   <= S_HDR1;
          end

          S_HDR1: begin
            hdr_b1_q <= byte_q;
            state_q  <= S_HDR2;
          end

          S_HDR2: begin
            hdr_b2_q <= byte_q;
            wc_q     <= {byte_q, hdr_b1_q};
            state_q  <= S_HDR3;
          end

          S_HDR3: begin
            accept_now = (data_id_q[7:6] == cfg_vc_q);

            if (byte_q != calc_ecc({hdr_b2_q, hdr_b1_q, data_id_q})) begin
              header_ecc_error_q <= 1'b1;
              irq_status_q[3]    <= 1'b1;
              accept_now         = 1'b0;
            end

            if (is_short_dt(data_id_q[5:0])) begin
              if (accept_now) begin
                case (data_id_q[5:0])
                  DT_FS: begin
                    frame_active_q  <= 1'b1;
                    frame_num_q     <= {hdr_b2_q, hdr_b1_q};
                    irq_status_q[0] <= 1'b1;
                  end

                  DT_FE: begin
                    frame_active_q  <= 1'b0;
                    frame_num_q     <= {hdr_b2_q, hdr_b1_q};
                    irq_status_q[1] <= 1'b1;
                  end

                  DT_LS: begin
                    line_active_q <= 1'b1;
                    line_num_q    <= {hdr_b2_q, hdr_b1_q};
                  end

                  DT_LE: begin
                    line_active_q <= 1'b0;
                    line_num_q    <= {hdr_b2_q, hdr_b1_q};
                  end

                  default: begin
                    if (is_gsp_dt(data_id_q[5:0])) begin
                      irq_status_q[2] <= 1'b1;
                    end
                  end
                endcase
              end

              state_q <= S_HDR0;
            end else if ((data_id_q[5:0] == DT_RAW8) && cfg_raw8_enable_q) begin
              long_pkt_seen_q <= accept_now;

              if (accept_now) begin
                irq_status_q[4] <= 1'b1;
              end

              payload_count_q <= {hdr_b2_q, hdr_b1_q};

              if ({hdr_b2_q, hdr_b1_q} == 16'h0000) begin
                state_q <= S_CRC0;
              end else begin
                state_q <= S_PAYLOAD;
              end
            end else begin
              state_q <= S_HDR0;
            end
          end

          S_PAYLOAD: begin
            payload_valid <= long_pkt_seen_q;
            payload_data  <= byte_q;
            payload_last  <= long_pkt_seen_q && (payload_count_q == 16'h0001);

            if (payload_count_q == 16'h0001) begin
              state_q <= S_CRC0;
            end

            payload_count_q <= payload_count_q - 16'h0001;
          end

          S_CRC0: begin
            crc_lsb_q <= byte_q;
            state_q   <= S_CRC1;
          end

          S_CRC1: begin
            payload_crc_error_q <= 1'b0;
            state_q             <= S_HDR0;
          end

          default: begin
            state_q <= S_HDR0;
          end
        endcase
      end
    end
  end

endmodule