module spfdivtb();
    logic clk;
    logic [31:0] a, b, q, q_ex;
    logic [31:0] vectornum, errors;
    logic [95:0] testvector [1000:0];

    spfdiv dut(.a(a), .b(b), .q(q));
    
    always begin 
    clk = 0; #2; clk = 1; #2; 
    end

    initial begin
        $dumpfile("spfdiv.vcd");
        $dumpvars(0, spfdivtb);
    end

    initial begin
        $readmemh("spfdiv_tv.tv", testvector);
            vectornum = 0;
            errors = 0;
        #1;
    end

    always @(posedge clk)
        begin
            {a, b, q_ex} = testvector[vectornum];
        end
    always @(negedge clk) begin
        if (q !== q_ex)begin
            $display("Error at vector %d: a=%h, b=%h", vectornum, a, b);
            $display("Output: %h (%h expected)", q, q_ex);
            errors = errors + 1;
        end

        vectornum = vectornum + 1;

        if (testvector[vectornum] === 96'bx) begin
            $display("Test completed. %d vectors run, Total errors: %d", vectornum, errors);
            $finish;
        end
    end
endmodule
