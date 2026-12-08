module spfdiv(
    input logic [31:0] a, b,
    output logic [31:0] q
    );

    
    
    logic a_inf, b_inf, a_nan, b_nan, a_zero, b_zero, nan_result;
    assign a_inf = (&a[30:23]) & (~|a[22:0]);
    assign a_nan = (&a[30:23]) & ( |a[22:0]);
    assign b_inf = (&b[30:23]) & (~|b[22:0]);
    assign b_nan = (&b[30:23]) & ( |b[22:0]);
    assign a_zero = (~|a[30:0]);
    assign b_zero = (~|b[30:0]);

    assign nan_result = a_nan | b_nan | (a_inf & b_inf) | (a_zero & b_zero);
    assign q[31] = nan_result ? 1'b0 : (a[31] ^ b[31]);
    logic [47:0] div_res;

    divider_48 divab(.a({1'b1, a[22:0], 24'b0}), .b({24'b0, 1'b1, b[22:0]}), .q(div_res), .r());
    
    logic signed [9:0] exp_10;
    logic              ovfl, udfl;

    assign exp_10 = $signed({2'b0, a[30:23]})
                  - $signed({2'b0, b[30:23]})
                  + 10'sd127
                  - (div_res[24] ? 10'sd0 : 10'sd1);

    logic special_case;
    assign special_case = nan_result | a_inf | b_inf | a_zero | b_zero;

    assign ovfl = (~special_case) & (exp_10 > 10'sd254);
    assign udfl = (~special_case) & (exp_10 < 10'sd1);

    assign q[22:0] = nan_result ? 23'b10000000000000000000000 : 
                                    ((a_inf | b_inf | a_zero | b_zero | ovfl | udfl) ? 23'b0 : 
                                    (div_res[24] ? div_res[23:1] : 
                                    div_res[22:0]));

    assign q[30:23] = (nan_result | a_inf | b_zero | ovfl) ? 8'b11111111 :
                        (b_inf | a_zero | udfl) ? 8'b00000000 :
                        exp_10[7:0];
endmodule

module divider_48(
    input  logic [47:0] a, b,
    output logic [47:0] q, r
    );


    logic [48:0] b_n;

    assign b_n = {1'b0, b};


    logic R     [0:47][0:48];
    logic c_in  [0:47][0:48];
    logic c_out [0:47][0:48];
    logic B     [0:47][0:48];
    logic R_t   [0:47][0:48];
    logic D     [0:47][0:48];
    logic N     [0:47];

    genvar i, j, k, l, m, n, p, z, h;

    generate


        for (i = 0; i < 48; i = i + 1) begin: gen_i
            assign R[i][0] = a[47-i];
            assign c_in[i][0] = 1'b1;
            assign N[i] = D[i][48];
        end


        for (h = 0; h < 48; h = h + 1) begin: gen_h
            assign q[47-h] = (b == 0) ? 1'b1 : ~D[h][48];
            assign r[h] = (b == 0) ? a[h] : R_t[47][h];
        end


        for (j = 0; j < 48; j = j + 1) begin: gen_j
            for (k = 0; k < 49; k = k + 1) begin: gen_k

                fulladder addfordiv(
                    .a(R[j][k]),
                    .b(B[j][k]),
                    .cin(c_in[j][k]),
                    .cout(c_out[j][k]),
                    .s(D[j][k])
                );

                mux1_2_1 muxfordiv(
                    .d1(R[j][k]),
                    .d0(D[j][k]),
                    .s(N[j]),
                    .y(R_t[j][k])
                );

                assign B[j][k] = ~b_n[k];

            end
        end


        for (l = 1; l < 48; l = l + 1) begin: gen_l
            for (m = 1; m < 49; m = m + 1) begin: gen_sum
                assign R[l][m] = R_t[l-1][m-1];
            end
        end


        for (n = 0; n < 48; n = n + 1) begin: gen_n
            for (p = 1; p < 49; p = p + 1) begin: gen_p
                assign c_in[n][p] = c_out[n][p-1];
            end
        end


        for (z = 1; z < 49; z = z + 1) begin: gen_z
            assign R[0][z] = 1'b0;
        end

    endgenerate
endmodule

module fulladder(
    input  logic a, b, cin,
    output logic s, cout
    );

    logic p, g;

    assign p = a ^ b;
    assign g = a & b;

    assign s = p ^ cin;
    assign cout = g | (p & cin);
endmodule

module mux1_2_1(
    input  logic d1, d0,
    input  logic s,
    output logic y
    );

    assign y = s ? d1 : d0;
endmodule
