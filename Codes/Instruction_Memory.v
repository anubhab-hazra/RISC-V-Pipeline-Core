/*
Address 0  → Instruction 0
Address 4  → Instruction 1
Address 8  → Instruction 2
Address 12 → Instruction 3
Address 16 → Instruction 4

The two least significant address bits are always zero for a 4-byte-aligned instruction.
*/
module Instruction_Memory(rst,A,RD);

  input rst;
  input [31:0]A;   //32bit address from PC
  output [31:0]RD; //32bit instruction output

  reg [31:0] mem [1023:0];  //1024 registers of 32bits each --> 4KB
  
  //output everything to RD which is in Address A
  assign RD = (rst == 1'b0) ? {32{1'b0}} : mem[A[31:2]];

  initial begin
    $readmemh("memfile.hex",mem);
  end

/*
  As the PC changes, the Instruction Memory supplies the corresponding instruction.
  | Clock cycle | PC (A) | Memory location | RD       |
  | 1           | 0      | mem[0]          | 00500293 |
  | 2           | 4      | mem[1]          | 00300313 |
  | 3           | 8      | mem[2]          | 006283B3 |
  | 4           | 12     | mem[3]          | 00002403 |
  | 5           | 16     | mem[4]          | 00100493 |
  | 6           | 20     | mem[5]          | 00940533 |

*/
endmodule