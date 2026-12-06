module testbench();
    logic clk;
    logic [7:0] a, b;
    logic [15:0] y, y_ex;
    logic [31:0] vectornum, errors;
    logic [31:0] testvector [1000:0];

    multiplier dut(.a(a), .b(b), .y(y));

    always begin
        clk = 1; #2; clk = 0; #2;
    end

    initial begin
        $dumpfile("multiplier.vcd");
        $dumpvars(0, testbench);
    end

    initial begin
        $readmemh("tvformultiplier.tv", testvector);
            vectornum = 0;
            errors = 0;
        #1;
    end

    always @(posedge clk)
        begin
            {a, b, y_ex} = testvector[vectornum];
        end
    always @(negedge clk) begin
        if (y !== y_ex)begin
            $display("Error at vector %d: a=%h, b=%h", vectornum, a, b);
            $display("Output: %h (%h expected)", y, y_ex);
            errors = errors + 1;
        end

        vectornum = vectornum + 1;
         
        if (testvector[vectornum] === 32'bx) begin
            $display("Test completed. %d vectors run, Total errors: %d", vectornum, errors);
            $finish;
        end
    end
endmodule

