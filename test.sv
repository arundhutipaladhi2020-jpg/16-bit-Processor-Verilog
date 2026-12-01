
module testbench;

  reg clk;
  reg reset;

  Processor dut(
  .clk(clk),
  .reset(reset)
);

  always #5 clk = ~clk;

  initial begin
    clk = 0;
    reset = 1;

    #10;
    reset = 0;

    #100;

    $display("-------------------------------");
    $display("CPU BRANCH AND JUMP TEST");
    $display("-------------------------------");

    $display("R1 = %d", dut.rf.registers[1]);
    $display("R2 = %d", dut.rf.registers[2]);
    $display("R3 = %d", dut.rf.registers[3]);
    $display("PC = %d", dut.pc_out);

    if (dut.rf.registers[1] == 16'd5 &&
        dut.rf.registers[2] == 16'd5 &&
        dut.rf.registers[3] == 16'd10 &&
        dut.pc_out == 16'd7)
      $display("BRANCH AND JUMP TEST PASSED!");
    else
      $display("BRANCH AND JUMP TEST FAILED!");

    $display("-------------------------------");

    $finish;
  end

endmodule
