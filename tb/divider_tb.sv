module divider_tb();
    logic clk;
    logic [31:0] a, b, q, r, q_ex, r_ex;
    logic [31:0] vectornum, errors;
    logic [127:0] testvector [10000:0];

    divider dut(.a(a), .b(b), .q(q), .r(r));

    always begin
        clk = 1; #2; clk = 0; #2;
    end

    initial begin
        $dumpfile("divider.vcd");
        $dumpvars(0, divider_tb);
    end

    initial begin
        $readmemh("divider_tv.tv", testvector);
            vectornum = 0;
            errors = 0;
    end

    always @(posedge clk)
        begin
            #1; {a, b, q_ex, r_ex} = testvector[vectornum];
        end
    always @(negedge clk)
        begin
            #2;
            if (q !== q_ex || r !== r_ex) begin
                $display("Error at vector %d: a=%h, b=%h",vectornum, a, b);
                $display("output: %h (%h expected)", q, q_ex);
                $display("remainder: %h (%h expected)", r, r_ex);
                errors = errors + 1;
            end

            vectornum = vectornum + 1;

            if (testvector[vectornum] === 128'bx) begin
                $display("Test completed. %d vectors run, Total errors: %d", vectornum, errors);           
                $finish;
            end
        end
endmodule
