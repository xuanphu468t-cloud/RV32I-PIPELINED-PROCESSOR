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

module multiplier#(parameter N = 5) 
                    (input logic [2**N-1:0]a, b,
                    output logic [2**(N+1)-1:0]y);
    logic [2**(N+1)-1:0] m [2**N-1:0];
    genvar i;
    generate 
        for(i = 0; i < 2**N; i = i + 1) begin: gen_i 
            assign m[i] = b[i] ? ({{(2**N){1'b0}}, a} << i) : {(2**(N+1)){1'b0}};
        end
    endgenerate
    logic [2**(N+1)-1:0] n [2**N-2:0];
    genvar k, l;
    generate
        for(k = 1; k <= N; k = k + 1)begin: gen_k
            localparam int DIST  = 2**(N-k+1);
            localparam int ABOVE = (2**N) - 2**(N-k);         
            localparam int BELOW = (2**N) - 2**(N-k+1);       
            for(l = BELOW; l < ABOVE; l = l + 1)begin: gen_l
                if(k == 1)
                      assign n[l] = m[2*l] + m[2*l+1];
                else
                    assign n[l] = n[(BELOW-DIST)+(l%DIST)*2] + n[(BELOW-DIST)+(l%DIST)*2+1];
            end
        end
    endgenerate
    assign y = n[2**N-2];
endmodule

module ppe#(parameter N = 6)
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

module leftshifter#(parameter N = 6)(input logic [2**N-1:0]a,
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

module spfpmulti(input logic [31:0]a, b,
                output logic [31:0]y);
    logic sign;
    assign sign = a[31] ^ b[31];
    logic a_inf, b_inf, a_nan, b_nan, a_zero, b_zero, nan_result;
    assign a_inf = (&a[30:23]) & (~|a[22:0]);
    assign a_nan = (&a[30:23]) & ( |a[22:0]);
    assign b_inf = (&b[30:23]) & (~|b[22:0]);
    assign b_nan = (&b[30:23]) & ( |b[22:0]);
    assign a_zero = (~|a[30:0]);
    assign b_zero = (~|b[30:0]);
    assign nan_result = a_nan | b_nan | (a_inf & b_zero) | (b_inf & a_zero);
    assign y[31] = nan_result ? 1'b0 : sign;
    logic [7:0]exp, exp_cooked[2:0], exp_add;
    logic c_out[2:0];
    prefixadder_8 exp_cacul_1(.a(a[30:23]), .b(8'b10000000), .cin(1'b1), .cout(c_out[0]), .s(exp));
    prefixadder_8 exp_cacul_2(.a(exp), .b(b[30:23]), .cin(1'b0), .cout(c_out[1]), .s(exp_cooked[0]));
    logic [63:0] frac_rough;
    multiplier frac_cacul(.a({1'b1, a[22:0], 8'b0}), .b({1'b1, b[22:0], 8'b0}), .y(frac_rough));
    logic [22:0] frac_cooked, frac_cooked_2;
    assign frac_cooked = frac_rough[63] ? frac_rough[62:40] : frac_rough[61:39];
    assign frac_cooked_2 = ((c_out[0]&c_out[1]) | c_out[2] | ((&exp_cooked[1]) & ~(&a[30:23]) | (&b[30:23])) | ~(c_out[0]|c_out[1]|c_out[2])) ? 23'b0 : frac_cooked;
    assign y[22:0] = nan_result ? 23'b10000000000000000000000 : frac_cooked_2;
    assign exp_add = frac_rough[63] ? 8'b00000001 : 8'b0;
    prefixadder_8 exp_cacul_3(.a(exp_cooked[0]), .b(exp_add), .cin(1'b0), .cout(c_out[2]), .s(exp_cooked[1]));
    assign exp_cooked[2] = (~(|a[30:0]) | ~(|b[30:0]) | ~(c_out[0]|c_out[1]|c_out[2])) ? 8'b0 : exp_cooked[1];
    assign y[30:23] = ((c_out[0]&c_out[1]) | c_out[2] | (&a[30:23]) | (&b[30:23])) ? 8'b11111111 : exp_cooked[2];
endmodule
    
