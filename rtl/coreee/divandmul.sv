module divider(
    input  logic [31:0] a, b,
    output logic [31:0] q, r
    );


    logic [32:0] b_n;

    assign b_n = {1'b0, b};


    logic R     [0:31][0:32];
    logic c_in  [0:31][0:32];
    logic c_out [0:31][0:32];
    logic B     [0:31][0:32];
    logic R_t   [0:31][0:32];
    logic D     [0:31][0:32];
    logic N     [0:31];

    genvar i, j, k, l, m, n, p, z, h;

    generate


        for (i = 0; i < 32; i = i + 1) begin: gen_i
            assign R[i][0] = a[31-i];
            assign c_in[i][0] = 1'b1;
            assign N[i] = D[i][32];
        end


        for (h = 0; h < 32; h = h + 1) begin: gen_h
            assign q[31-h] = (b == 0) ? 1'b1 : ~D[h][32];
            assign r[h] = (b == 0) ? a[h] : R_t[31][h];
        end


        for (j = 0; j < 32; j = j + 1) begin: gen_j
            for (k = 0; k < 33; k = k + 1) begin: gen_k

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


        for (l = 1; l < 32; l = l + 1) begin: gen_l
            for (m = 1; m < 33; m = m + 1) begin: gen_sum
                assign R[l][m] = R_t[l-1][m-1];
            end
        end


        for (n = 0; n < 32; n = n + 1) begin: gen_n
            for (p = 1; p < 33; p = p + 1) begin: gen_p
                assign c_in[n][p] = c_out[n][p-1];
            end
        end


        for (z = 1; z < 33; z = z + 1) begin: gen_z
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




