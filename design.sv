module PC(
  input wire clk,
  input wire reset,
  input wire pc_enable,
  input wire [15:0] next_pc,
  output reg[15:0] pc
);
  always @(posedge clk) begin
    if(reset)
      pc<=16'b0;
    else if(pc_enable)
      pc<=next_pc; //this helps incase of BEQ
  end
endmodule

module RegisterFile(
  input wire clk, input wire reset, input wire we,
  input wire [2:0]read_addr1, //address
  input wire [2:0]read_addr2, //address
  input wire [2:0]write_addr, //address
  //we are defining the address values separately so we can choose exactly where to store the values
  input wire [15:0]write_data, 
  output wire [15:0]read_data1,
  output wire [15:0]read_data2
);
  reg[15:0] registers[0:7];
 //this is incase the reset vaue to cycle throug all registers and set them to 0, we dont need their addresses for this
  integer i;
  always @(posedge clk) begin
    if(reset) begin
      for(i=0;i<8;i=i+1)
        registers[i]<=16'b0;
    end
    else if(we) begin
      registers[write_addr]<=write_data;
    end
  end
  assign read_data1=registers[read_addr1];
 //done so that instead of hardcoding the given address is matched to the register to then transfe its content 
  assign read_data2=registers[read_addr2];
endmodule

module ALU (
  input wire[15:0]a,  input wire[15:0]b,input wire[3:0]alu_sel,output reg[15:0] result,output reg z);
  
  always @(*) begin //we dont need to wait for positive edge of clk to run ALU
    case (alu_sel)
      4'b0000: result=a+b;
      4'b0001: result=a-b;
      4'b0010: result=a&b;
      4'b0011: result=a|b;
      4'b0100: result=a^b;
      4'b0101: result=~a;
      4'b0110: result=a;
      4'b0111: result=b;
      
      default: result=0;
    endcase
    
    if (result==0)
       z=1;
    else
       z=0;
  end
endmodule
    
module control_unit(
  input wire [15:0] instruction,
     output reg reg_write,
    output reg alu_src,
    output reg mem_read,
    output reg mem_write,
    output reg mem_to_reg,
    output reg branch,
  output reg branch_ne,
    output reg jump,
    output reg halt,
    output reg [3:0] alu_sel
);
  reg [3:0]opcode;
  always@(*) begin
    reg_write=0;
    alu_src=0;
    mem_read=0;
    mem_write=0;
    mem_to_reg=0;
    branch=0;
    branch_ne=0;
    jump=0;
    halt=0;
    alu_sel=4'b0000;
    opcode=instruction[15:12];
  
  case(opcode)
    4'b0000: begin //ADD
      reg_write=1;
      alu_sel=4'b0000; //the write function is on the 0000 identifies addition 
    end
      4'b0001: begin //SUB
      reg_write=1;
      alu_sel=4'b0001;
      end
      4'b0010: begin  //AND
      reg_write=1;
      alu_sel=4'b0010;
      end
      4'b0011: begin  //OR
      reg_write=1;
      alu_sel=4'b0011;
      end
      4'b0100: begin  //XOR
      reg_write=1;
      alu_sel=4'b0100;
      end
      4'b0101: begin  //NOT
      reg_write=1;
      alu_sel=4'b0101;
      end
    4'b0110: begin  //ADDI
      reg_write=1;
      alu_src=1;
      alu_sel=4'b0000;
    end
     4'b0111: begin  //LDI
      reg_write=1;
      alu_src=1;
      alu_sel=4'b0111;
    end
     4'b1000: begin  //LD
      reg_write=1;
      alu_src=0;
       mem_to_reg=1;
      mem_read=1;
    end
     4'b1001: begin  //ST
      mem_write=1;
      alu_src=0;
       mem_to_reg=0;
      mem_read=0;
    end
      4'b1010: begin  //BEQ
       branch=1;
        alu_sel=4'b0001;
    end
     4'b1011: begin  //BNE
       branch_ne=1;
       branch=1;
        alu_sel=4'b0001;
    end
     4'b1100: begin  //JMP
       jump=1;
     end
     4'b1101: begin  //MOV
      reg_write=1;
      alu_src=0;
       mem_to_reg=0;
      mem_read=0;
       alu_sel=4'b0110;
    end
    4'b1110: begin  //HALT
       halt=1;
     end
    default: begin
end
  endcase
  end
endmodule

module data_memory(
  input wire [15:0] address,
  input wire [15:0] write_data,
  input wire mem_write,
  input wire clk,
  output reg [15:0] read_data
);
  reg[15:0] mem[0:15];
  
  always@(posedge clk) begin  //WRITE block
    if(mem_write) //if its enabled
      mem[address[3:0]]<=write_data; //value is written in the address of the last 3 bits
  end
  
  always@(*) begin //READ block (just reads the content stored at the block)
   read_data= mem[address[3:0]];
  end
endmodule

module instruction_mem(
  input wire[15:0] address,
  output reg[15:0] instruction);
  reg[15:0] mem[0:15];//stores 16 instruction 16 bit wide
  
  initial begin
  integer i;
  for(i=0;i<16;i++)
    mem[i]=16'h0000; //initial content is zero at all locations
    // Test program
  mem[0] = 16'h7205; // LDI R1, 5
  mem[1] = 16'h7405; // LDI R2, 5

  mem[2] = 16'hA280; // BEQ R1, R2, +2
  mem[3] = 16'h7601; // LDI R3, 1 (should be skipped)
  mem[4] = 16'h760A; // LDI R3, 10

  mem[5] = 16'hC007; // JMP 7
  mem[6] = 16'h7602; // LDI R3, 2 (should be skipped)

  mem[7] = 16'hE000; // HALT
end

  always@(*) begin
   instruction = mem[address[3:0]];
  end
endmodule


module Processor(
  input wire clk,
  input wire reset
);

  // 1. Wires
  wire [15:0] pc_out;
  wire [15:0] instruction;

  wire reg_write;
  wire alu_src;
  wire mem_read;
  wire mem_write;
  wire mem_to_reg;
  wire branch;
  wire branch_ne;
  wire jump;
  wire halt;
  wire [3:0] alu_sel;

  wire [2:0] read_addr1;
  wire [2:0] read_addr2;

  wire [15:0] read_data1;
  wire [15:0] read_data2;
  wire [15:0] write_data;

  wire [15:0] alu_b;
  wire [15:0] alu_result;
  wire zero_flag;

  wire [15:0] immediate;
  wire [15:0] memory_data;
  wire [15:0] memory_address;
  wire [15:0] memory_write_data;

  wire [15:0] jump_target;
  wire [15:0] next_pc;
  wire pc_enable;

  wire take_branch;
  wire [15:0] branch_offset;
  wire [15:0] branch_target;

  // 2. Register Address Selection
  assign read_addr1 =
      (instruction[15:12] == 4'b1010 ||
       instruction[15:12] == 4'b1011 ||
       instruction[15:12] == 4'b1001)
      ? instruction[11:9]
      : instruction[8:6];

  assign read_addr2 =
      (instruction[15:12] == 4'b1010 ||
       instruction[15:12] == 4'b1011)
      ? instruction[8:6]
      : instruction[5:3];

  // 3. Program Counter
  PC pc_unit(
    .clk(clk),
    .reset(reset),
    .pc_enable(pc_enable),
    .next_pc(next_pc),
    .pc(pc_out)
  );

  // 4. Instruction Memory
  instruction_mem imem(
    .address(pc_out),
    .instruction(instruction)
  );

  // 5. Control Unit
  control_unit cu(
    .instruction(instruction),
    .reg_write(reg_write),
    .alu_src(alu_src),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .mem_to_reg(mem_to_reg),
    .branch(branch),
    .branch_ne(branch_ne),
    .jump(jump),
    .halt(halt),
    .alu_sel(alu_sel)
  );

  // 6. Register File
  RegisterFile rf(
    .clk(clk),
    .reset(reset),
    .we(reg_write),
    .read_addr1(read_addr1),
    .read_addr2(read_addr2),
    .write_addr(instruction[11:9]),
    .write_data(write_data),
    .read_data1(read_data1),
    .read_data2(read_data2)
  );

  // 7. ALU
  assign immediate = {{7{instruction[8]}}, instruction[8:0]};

  assign alu_b = (instruction[15:12] == 4'b0111)
                 ? {7'b0000000, instruction[8:0]}
                 : (alu_src ? immediate : read_data2);

  ALU alu(
    .a(read_data1),
    .b(alu_b),
    .alu_sel(alu_sel),
    .result(alu_result),
    .z(zero_flag)
  );

  // 8. Data Memory
  assign memory_address = {7'b0000000, instruction[8:0]};
  assign memory_write_data = read_data1;

  data_memory dmem(
    .address(memory_address),
    .write_data(memory_write_data),
    .mem_write(mem_write),
    .clk(clk),
    .read_data(memory_data)
  );

  // 9. Writeback Selection
  assign write_data = mem_to_reg ? memory_data : alu_result;

  // 10. Branch Logic
  assign take_branch = branch &&
                       ((branch_ne && !zero_flag) ||
                        (!branch_ne && zero_flag));

  assign branch_offset = {{10{instruction[5]}}, instruction[5:0]};

  assign branch_target = pc_out + 16'd1 + branch_offset;

  // 11. Jump and Next PC Logic
  assign jump_target = {4'b0000, instruction[11:0]};

  assign next_pc = jump ? jump_target :
                   take_branch ? branch_target :
                   pc_out + 16'd1;

  assign pc_enable = !halt;

endmodule


