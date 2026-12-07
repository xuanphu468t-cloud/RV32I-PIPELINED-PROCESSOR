module prefixadder_8#(parameter N = 3)
                    (input logic [2**N-1:0] a, b,
                    input logic cin,
                    output logic cout,
                    output logic [2**N-1:0] s);
    localparam WIDTH = 2**N;
    logic [WIDTH-1:-1] p[N:0], g[N:0];
    logic [WIDTH-1:0] p_sum;
    assign g[0][-1] = cin;
    assign p[0][-1] = 1'b0;
    genvar i;
        generate
    for (i=0; i < WIDTH; i++) begin: gen_pg_init
        assign g[0][i] = a[i] & b[i];
        assign p[0][i] = a[i] | b[i];
        assign p_sum[i] = a[i] ^ b[i];
    end
    endgenerate
    genvar stage, j, k;
        generate
    for (stage = 1; stage <= N; stage++) begin: gen_stages
        localparam int DIST = 2**(stage-1);//1,2,4,8
        assign g[stage][-1] = g[stage-1][-1];
        assign p[stage][-1] = p[stage-1][-1];
        
        for (j = -1; j < WIDTH; j = j + DIST) begin: gen_bits
            for (k = j;(k < j + DIST) && (k < WIDTH); k++) begin: gen_black_square
                if (((j + 1) % (2 * DIST)) >= DIST) begin: black_square
                    assign g[stage][k] = g[stage-1][k] | (p[stage-1][k] & g[stage-1][j-1]);
                    assign p[stage][k] = p[stage-1][k] & p[stage-1][j-1];
                end else if (k >= 0) begin: buffer 
                    assign g[stage][k] = g[stage-1][k];
                    assign p[stage][k] = p[stage-1][k];
                end
            end 
        end
    end
    endgenerate
        generate
        for (i = 0; i < WIDTH; i++) begin: gen_sum
            assign s[i] = p_sum[i] ^ g[N][i-1];
        end
    endgenerate

    assign cout = g[0][WIDTH-1] | (p[0][WIDTH-1] & g[N][WIDTH-2]);
endmodule

module prefixadder_32#(parameter N = 5)
                    (input logic [2**N-1:0] a, b,
                    input logic cin,
                    output logic cout,
                    output logic [2**N-1:0] s);
    localparam WIDTH = 2**N;
    logic [WIDTH-1:-1] p[N:0], g[N:0];
    logic [WIDTH-1:0] p_sum;
    assign g[0][-1] = cin;
    assign p[0][-1] = 1'b0;
    genvar i;
        generate
    for (i=0; i < WIDTH; i++) begin: gen_pg_init
        assign g[0][i] = a[i] & b[i];
        assign p[0][i] = a[i] | b[i];
        assign p_sum[i] = a[i] ^ b[i];
    end
    endgenerate
    genvar stage, j, k;
        generate
    for (stage = 1; stage <= N; stage++) begin: gen_stages
        localparam int DIST = 2**(stage-1);//1,2,4,8
        assign g[stage][-1] = g[stage-1][-1];
        assign p[stage][-1] = p[stage-1][-1];
        
        for (j = -1; j < WIDTH; j = j + DIST) begin: gen_bits
            for (k = j;(k < j + DIST) && (k < WIDTH); k++) begin: gen_black_square
                if (((j + 1) % (2 * DIST)) >= DIST) begin: black_square
                    assign g[stage][k] = g[stage-1][k] | (p[stage-1][k] & g[stage-1][j-1]);
                    assign p[stage][k] = p[stage-1][k] & p[stage-1][j-1];
                end else if (k >= 0) begin: buffer 
                    assign g[stage][k] = g[stage-1][k];
                    assign p[stage][k] = p[stage-1][k];
                end
            end 
        end
    end
    endgenerate
        generate
        for (i = 0; i < WIDTH; i++) begin: gen_sum
            assign s[i] = p_sum[i] ^ g[N][i-1];
        end
    endgenerate

    assign cout = g[0][WIDTH-1] | (p[0][WIDTH-1] & g[N][WIDTH-2]);
endmodule

module mux1_2#(parameter N = 3)
                (input logic [2**N-1:0] d1, d0,
                input logic s,
                output logic [2**N-1:0] y);
    assign y = s ? d1 : d0;
endmodule

module mux1_2_plus#(parameter N = 5)
                (input logic [2**N-1:0] d1, d0,
                input logic s,
                output logic [2**N-1:0] y);
    assign y = s ? d1 : d0;
endmodule

module rightshifter#(parameter N = 5)(input logic [2**N-1:0]a,
                    input logic [N-1:0]shamt,
                    output logic [2**N-1:0]y);
    logic [2**N:0] m [N:0];
    assign m[N] = a;
    genvar i, j;
    generate 
        for(j = N-1; j >= 0; j = j - 1)begin: gen_j
            localparam int DIST = 2**j;
            for(i = 0; i <= 2**N-1; i = i + 1)begin: gen_i
                if ((i + DIST) <= 2**N-1)
                    assign m[j][i] = shamt[j] ? m[j+1][i+DIST] : m[j+1][i];
                else
                    assign m[j][i] = shamt[j] ? 1'b0 : m[j+1][i];
            end
        end
    endgenerate
    assign y = m[0];
endmodule

module leftshifter#(parameter N = 5)(input logic [2**N-1:0]a,
                    input logic [N-1:0]shamt,
                    output logic [2**N-1:0]y);
    logic [2**N:0] m [N:0];
    assign m[N] = a;
    genvar i, j;
    generate 
        for(j = N-1; j >= 0; j = j - 1)begin: gen_j
            localparam int DIST = 2**j;
            for(i = 2**N-1; i >= 0; i = i - 1)begin: gen_i
                if ((i - DIST) >= 0)
                    assign m[j][i] = shamt[j] ? m[j+1][i-DIST] : m[j+1][i];
                else
                    assign m[j][i] = shamt[j] ? 1'b0 : m[j+1][i];
            end
        end
    endgenerate
    assign y = m[0];
endmodule

module ppe#(parameter N = 5)
            (input logic [2**N-1:0] a,
            output logic [N-1:0] y);
    localparam WIDTH = 2**N;

    logic [WIDTH-1:0] x;
    logic [WIDTH-1:1] c[N:0];

    genvar i;
    generate 
        for (i = 1; i < WIDTH; i++) begin: gen_base
            assign c[0][i] = ~a[i];
        end
    endgenerate

    genvar stage, j;
    generate
        for (stage = 1; stage <= N; stage++) begin: gen_stages
            localparam int DIST = 2**(stage-1);
            for (j = 1; j < WIDTH; j++) begin: gen_j
                if ((j % (2 * DIST)) < DIST) begin: gen_m
                    localparam int HEHE = j % DIST;
                    assign c[stage][j] = c[stage-1][j] & c[stage-1][j+DIST-HEHE];
                end else begin: gen_n
                    assign c[stage][j] = c[stage-1][j];
                end
            end
        end
    endgenerate

    genvar k;
    generate 
        for (k = 0; k<WIDTH-1; k++) begin: gen_x
            assign x[k] = a[k] & c[N][k+1];
        end
    endgenerate
    assign x[WIDTH-1] = a[WIDTH-1];   

    logic [(WIDTH / 2) - 1:0] y_bits [N:0];
    genvar gl, ge, gn;
    generate
        for (gl = 0; gl < N; gl++) begin: gen_y_out
            for (ge = 0; ge < ((WIDTH / 2) / (2**gl)); ge++) begin: gen_y_groups
                localparam int _start = (2**gl) * (1 + 2*ge);
                localparam int _end   = (2**(gl+1)) * (1 + ge);
                for (gn = _start; (gn < _end) && (gn < WIDTH); gn++) begin: gen_y_assign
                    assign y_bits[gl][gn - _start + (2**gl)*ge] = x[gn];
                end
            end
            assign y[gl] = |y_bits[gl]; 
        end
    endgenerate
endmodule

module spfpadder(input logic [31:0]a, b,
                    output logic [31:0]y);
    logic [7:0]exp_rough, exp_cooked;
    logic exp_sign;
    prefixadder_8 exp_cacul(.a({a[30:23]}), .b({~b[30:23]}), .cin(1'b1), .s(exp_rough), .cout(exp_sign));
    mux1_2 mux_exp(.d1(exp_rough), .d0(~exp_rough + 1'b1), .s(exp_sign), .y(exp_cooked));
    logic [4:0]shamt[2:0];
    assign shamt[0][4] = |exp_cooked[7:4];
    assign shamt[0][3:0] = exp_cooked[3:0]; 
    assign shamt[2][4] = |exp_cooked[7:5];
    assign shamt[2][3:0] = 4'b0;
    logic [31:0] a_frac_cooked[1:0], b_frac_cooked[1:0], a_frac_chosen[1:0], b_frac_chosen[1:0], frac_final[2:0];
    logic frac_out;
    logic [4:0] one_location;
    rightshifter a_frac_shift(.a({1'b1, a[22:0], 8'b0}), .shamt(shamt[0]), .y(a_frac_cooked[0]));
    rightshifter a_frac_shift_2(.a(a_frac_cooked[0]), .shamt(shamt[2]), .y(a_frac_cooked[1]));
    rightshifter b_frac_shift(.a({1'b1, b[22:0], 8'b0}), .shamt(shamt[0]), .y(b_frac_cooked[0]));
    rightshifter b_frac_shift_2(.a(b_frac_cooked[0]), .shamt(shamt[2]), .y(b_frac_cooked[1]));
    mux1_2_plus a_frac_chose(.d1({1'b1, a[22:0], 8'b0}), .d0(a_frac_cooked[1]), .s(exp_sign), .y(a_frac_chosen[0]));
    mux1_2_plus b_frac_chose(.d1(b_frac_cooked[1]), .d0({1'b1, b[22:0], 8'b0}), .s(exp_sign), .y(b_frac_chosen[0]));
    mux1_2_plus a_frac_chose_2(.d1(~a_frac_chosen[0]), .d0(a_frac_chosen[0]), .s(a[31] & ~b[31]), .y(a_frac_chosen[1]));
    mux1_2_plus b_frac_chose_2(.d1(~b_frac_chosen[0]), .d0(b_frac_chosen[0]), .s(b[31] & ~a[31]), .y(b_frac_chosen[1]));
    prefixadder_32 frac_cacul(.a(a_frac_chosen[1]), .b(b_frac_chosen[1]), .cin((a[31] ^ b[31])), .s(frac_final[0]), .cout(frac_out));
    mux1_2_plus frac_cacul_2(.d1(~frac_final[0] + 1'b1), .d0(frac_final[0]), .s((a[31] ^ b[31]) & ~frac_out), .y(frac_final[1]));
    assign y[31] = ((a[31] ^ b[31]) & ~frac_out) | (a[31] & b[31]);
    ppe one_deter(.a(frac_final[1]), .y(one_location));
    assign shamt[1] = ~one_location;
    leftshifter frac_shift(.a(frac_final[1]), .shamt(shamt[1]), .y(frac_final[2]));
  assign y[22:0] = ((frac_out) & ~(a[31] ^ b[31])) ? frac_final[1][31:9] : frac_final[2][30:8];
    logic[7:0]exp_final[1:0];
    mux1_2 exp_cacul_2(.d1(a[30:23]), .d0(b[30:23]), .s(exp_sign), .y(exp_final[0]));
    mux1_2 exp_cacul_3(.d1(exp_final[0] + 1'b1), .d0(exp_final[0] - {3'b0, shamt[1]}), .s(~(a[31] ^ b[31]) & frac_out), .y(exp_final[1]));
    mux1_2 exp_cacul_4(.d1(8'b0), .d0(exp_final[1]), .s(&(~(a_frac_chosen[0] ^ b_frac_chosen[0])) & (a[31] ^ b[31])), .y(y[30:23]));
endmodule


    
    

    
