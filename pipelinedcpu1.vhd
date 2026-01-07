library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
use ieee.numeric_std.all;

entity PipelinedCPU1 is
port(
clk :in std_logic;
rst :in std_logic;
--Probe ports used for testing
-- Forwarding control signals
DEBUG_FORWARDA : out std_logic_vector(1 downto 0);
DEBUG_FORWARDB : out std_logic_vector(1 downto 0);
--The current address (AddressOut from the PC)
DEBUG_PC : out std_logic_vector(63 downto 0);
--Value of PC.write_enable
DEBUG_PC_WRITE_ENABLE : out STD_LOGIC;
--The current instruction (Instruction output of IMEM)
DEBUG_INSTRUCTION : out std_logic_vector(31 downto 0);
--DEBUG ports from other components
DEBUG_TMP_REGS : out std_logic_vector(64*4-1 downto 0);
DEBUG_SAVED_REGS : out std_logic_vector(64*4-1 downto 0);
DEBUG_MEM_CONTENTS : out std_logic_vector(64*4-1 downto 0)
);
end PipelinedCPU1;

architecture structural of PipelinedCPU1 is

signal reg9 : std_logic_vector(63 downto 0);
signal reg10 : std_logic_vector(63 downto 0);
signal reg11 : std_logic_vector(63 downto 0);
signal reg12 : std_logic_vector(63 downto 0);
signal reg19 : std_logic_vector(63 downto 0);
signal reg20 : std_logic_vector(63 downto 0);
signal reg21 : std_logic_vector(63 downto 0);
signal reg22 : std_logic_vector(63 downto 0);
     
signal DMEM_WORD_3 : std_logic_vector(63 downto 0);
signal DMEM_WORD_2 : std_logic_vector(63 downto 0);
signal DMEM_WORD_1 : std_logic_vector(63 downto 0);
signal DMEM_WORD_0 : std_logic_vector(63 downto 0);

--All component declarations, complementary signal declarations
component signextend is
     port(
          x : in  STD_LOGIC_VECTOR(31 downto 0);
          y : out STD_LOGIC_VECTOR(63 downto 0) 
     );
end component;

signal extend_y_sig : std_logic_vector(63 downto 0);

component shiftleft2 is 
     port(
          x : in  STD_LOGIC_VECTOR(63 downto 0);
          y : out STD_LOGIC_VECTOR(63 downto 0)
     );
end component;

signal shift_y_sig : std_logic_vector(63 downto 0);

component add is
port(
     carry_in : in STD_LOGIC;
     in0    : in  STD_LOGIC_VECTOR(63 downto 0);
     in1    : in  STD_LOGIC_VECTOR(63 downto 0);
     output : out STD_LOGIC_VECTOR(63 downto 0);
     carry_out : out STD_LOGIC
);
end component;

signal add1_output : STD_LOGIC_VECTOR(63 downto 0);

component registers is
port(RR1      : in  STD_LOGIC_VECTOR (4 downto 0); 
     RR2      : in  STD_LOGIC_VECTOR (4 downto 0); 
     WR       : in  STD_LOGIC_VECTOR (4 downto 0); 
     WD       : in  STD_LOGIC_VECTOR (63 downto 0);
     RegWrite : in  STD_LOGIC;
     Clock    : in  STD_LOGIC;
     RD1      : out STD_LOGIC_VECTOR (63 downto 0);
     RD2      : out STD_LOGIC_VECTOR (63 downto 0);
     --Probe ports used for testing
     DEBUG_TMP_REGS : out STD_LOGIC_VECTOR(64*4 - 1 downto 0);
     DEBUG_SAVED_REGS : out STD_LOGIC_VECTOR(64*4 - 1 downto 0)
);
end component;

signal RR1_sig   : STD_LOGIC_VECTOR(4 downto 0); 
signal RR2_sig   : STD_LOGIC_VECTOR(4 downto 0); 
signal WR_sig    : STD_LOGIC_VECTOR(4 downto 0); 
signal WD_sig    : STD_LOGIC_VECTOR(63 downto 0); 
signal RD1_sig   : STD_LOGIC_VECTOR(63 downto 0);
signal RD2_sig   : STD_LOGIC_VECTOR(63 downto 0); 

component cpucontrol is
port(
     Opcode   : in  STD_LOGIC_VECTOR(10 downto 0);
     Reg2Loc   : out STD_LOGIC;
     CBranch  : out STD_LOGIC; 
     MemRead  : out STD_LOGIC;
     NZ : out STD_LOGIC;
     MemtoReg : out STD_LOGIC;
     MemWrite : out STD_LOGIC;
     ALUSrc   : out STD_LOGIC;
     RegWrite : out STD_LOGIC;
     UBranch  : out STD_LOGIC; 
     ALUOp    : out STD_LOGIC_VECTOR(1 downto 0)
);
end component;

signal CPU_Opcode_sig : std_logic_vector(10 downto 0);
signal NZ_sig : std_logic;
signal Reg2Loc_sig : STD_LOGIC;
signal CBranch_sig : STD_LOGIC;
signal MemRead_sig : STD_LOGIC;
signal MemtoReg_sig: STD_LOGIC;
signal MemWrite_sig: STD_LOGIC;
signal ALUSrc_sig  : STD_LOGIC;
signal RegWrite_sig: STD_LOGIC;
signal UBranch_sig : STD_LOGIC;
signal ALUOp_sig   : STD_LOGIC_VECTOR(1 downto 0);

component alucontrol is
port(
     ALUOp     : in  STD_LOGIC_VECTOR(1 downto 0);
     Opcode    : in  STD_LOGIC_VECTOR(10 downto 0);
     Operation : out STD_LOGIC_VECTOR(3 downto 0)
);
end component;

signal ALU_CONTROL_Operation_sig : STD_LOGIC_VECTOR(3 downto 0);

component alu is
port(
     in0       : in     STD_LOGIC_VECTOR(63 downto 0);
     in1       : in     STD_LOGIC_VECTOR(63 downto 0);
     operation : in     STD_LOGIC_VECTOR(3 downto 0);
     result    : buffer STD_LOGIC_VECTOR(63 downto 0);
     zero      : buffer STD_LOGIC;
     overflow  : buffer STD_LOGIC
);
end component;

signal ALU_extend_sig : STD_LOGIC_VECTOR(63 downto 0);

signal ALU_in0_sig      : STD_LOGIC_VECTOR(63 downto 0);
signal ALU_in1_sig      : STD_LOGIC_VECTOR(63 downto 0);
signal ALU_result_sig   : STD_LOGIC_VECTOR(63 downto 0);
signal ALU_zero_sig     : STD_LOGIC;
signal ALU_overflow_sig : STD_LOGIC;

signal ALU_A_IN_sig : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');
signal ALU_B_IN_sig : STD_LOGIC_VECTOR(63 downto 0) := (others => '0');

component dmem is 
port(
     WriteData          : in  STD_LOGIC_VECTOR(63 downto 0); -- Input data
     Address            : in  STD_LOGIC_VECTOR(63 downto 0); -- Read/Write address
     MemRead            : in  STD_LOGIC; -- Indicates a read operation
     MemWrite           : in  STD_LOGIC; -- Indicates a write operation
     Clock              : in  STD_LOGIC; -- Writes are triggered by a rising edge
     ReadData           : out STD_LOGIC_VECTOR(63 downto 0); -- Output data
     DEBUG_MEM_CONTENTS : out STD_LOGIC_VECTOR(64*4 - 1 downto 0)
);
end component;

signal DMEM_ReadData_sig  : STD_LOGIC_VECTOR(63 downto 0);

component pc is
     port(
          clk          : in  STD_LOGIC; -- Propogate AddressIn to AddressOut on rising edge of clock
          write_enable : in  STD_LOGIC; -- Only write if '1'
          rst          : in  STD_LOGIC; -- Asynchronous reset! Sets AddressOut to 0x0
          AddressIn    : in  STD_LOGIC_VECTOR(63 downto 0); -- Next PC address
          AddressOut   : out STD_LOGIC_VECTOR(63 downto 0) -- Current PC address
     );
end component;

signal PCSrc : std_logic;
signal PC_clk_sig : STD_LOGIC; 
signal PC_False_AddressIn_sig : STD_LOGIC_VECTOR(63 downto 0);
signal PC_AddressIn_sig     : STD_LOGIC_VECTOR(63 downto 0); --Next PC value
signal PC_AddressOut_sig     : STD_LOGIC_VECTOR(63 downto 0); --Next PC value
signal PCplusfour : std_logic_vector(63 downto 0);


--imems

component imem is
     port(
     Address  : in  STD_LOGIC_VECTOR(63 downto 0); -- Address to read from
     ReadData : out STD_LOGIC_VECTOR(31 downto 0)
);
end component;

signal IMEM_Address_sig  : STD_LOGIC_VECTOR(63 downto 0);
signal CURRENT_INSTRUCTION : STD_LOGIC_VECTOR(31 downto 0);
signal CURRENT_PC : STD_LOGIC_VECTOR(63 downto 0);

component hazard is
     port(
          IDEX_MemRead : in std_logic;
          IDEX_Rt : in std_logic_vector(4 downto 0);
          RR1 : in std_logic_vector(4 downto 0);
          RR2 : in std_logic_vector(4 downto 0);

          IFIDWrite : out std_logic;
          PCWrite : out std_logic;
          ControlMuxSel : out std_logic
);
end component;

     signal HAZ_IFIDWrite_sig : std_logic;
     --XX need to figure out how IFID write works

     signal HAZ_PCWrite_sig : std_logic;
     signal ControlMuxSel_sig : std_logic;

     signal Opcode_sig : std_logic_vector(10 downto 0);


component forward is
port(
     IDEX_Rt : in std_logic_vector(4 downto 0);
     IDEX_Rn : in std_logic_vector(4 downto 0);
     IDEX_Rm : in std_logic_vector(4 downto 0);
     EXMEM_Rt : in std_logic_vector(4 downto 0);
     MEMWB_Rt : in std_logic_vector(4 downto 0);
     EXMEM_RegWrite : in std_logic;
     MEMWB_RegWrite : in std_logic;

     ForwardA : out std_logic_vector(1 downto 0);
     ForwardB : out std_logic_vector(1 downto 0)
);
end component;

     signal ForwardA_sig : std_logic_vector(1 downto 0);
     signal ForwardB_sig : std_logic_vector(1 downto 0);

--IF/ID registers

     signal IFID_current_instruction_sig : STD_LOGIC_VECTOR(31 downto 0) := (others => '0');
     signal IFID_current_pc_sig : STD_LOGIC_VECTOR(63 downto 0);

--ID/EX registers

     --Internal WB
     signal IDEX_RegWrite_sig : STD_LOGIC;signal IDEX_MemtoReg_sig : STD_LOGIC;

     --Internal MEM
     signal IDEX_CBranch_sig : STD_LOGIC; 
     signal IDEX_UBranch_sig : STD_LOGIC;
     signal IDEX_NZ_sig : std_logic;
     signal IDEX_MemRead_sig : STD_LOGIC; 
     signal IDEX_MemWrite_sig : STD_LOGIC;

     --INTERNAL ID
     signal IDEX_ALUSrc_sig : STD_LOGIC;
     signal IDEX_ALUOp_sig : STD_LOGIC_VECTOR(1 downto 0);
     signal IDEX_PC_sig : STD_LOGIC_VECTOR(63 downto 0);
     signal IDEX_RD1_sig : STD_LOGIC_VECTOR(63 downto 0);
     signal IDEX_RD2_sig : STD_LOGIC_VECTOR(63 downto 0);
     signal IDEX_extend_sig : STD_LOGIC_VECTOR(63 downto 0);
     signal IDEX_OPCODE_sig : STD_LOGIC_VECTOR(10 downto 0);
     signal IDEX_Rt_sig : STD_LOGIC_VECTOR(4 downto 0); --Instruction[4:0]
     signal IDEX_Rn_sig : STD_LOGIC_VECTOR(4 downto 0); --Instruction[9:5]
     signal IDEX_Rm_sig : STD_LOGIC_VECTOR(4 downto 0); --Instruction[20:16]


--EX/MEM registers

     --Internal WB
     signal EXMEM_RegWrite_sig : STD_LOGIC;
     signal EXMEM_MemtoReg_sig : STD_LOGIC;

     --Internal MEM
     signal EXMEM_CBranch_sig : STD_LOGIC; 
     signal EXMEM_UBranch_sig : STD_LOGIC;
     signal EXMEM_NZ_sig : std_logic;
     signal EXMEM_MemRead_sig : STD_LOGIC; 
     signal EXMEM_MemWrite_sig : STD_LOGIC;

     --Internal EX
     signal EXMEM_PCbranch_sig : STD_LOGIC_VECTOR(63 downto 0); --ADD RESULT

     signal EXMEM_ALUzero_sig : STD_LOGIC;
     signal EXMEM_aluoverflow_sig : STD_LOGIC;
     signal EXMEM_ALUresult_sig : STD_LOGIC_VECTOR(63 downto 0);

     signal EXMEM_RD2_sig : STD_LOGIC_VECTOR(63 downto 0);
     signal EXMEM_Rt_sig : STD_LOGIC_VECTOR(4 downto 0); --Instruction[4:0]

--MEM/WB registers

     --Internal WB
     signal MEMWB_RegWrite_sig : STD_LOGIC;
     signal MEMWB_MemtoReg_sig : STD_LOGIC;

     --Internal MEM
     signal MEMWB_ReadData_sig : STD_LOGIC_VECTOR(63 downto 0);
     signal MEMWB_ALUresult_sig : STD_LOGIC_VECTOR(63 downto 0);
     signal MEMWB_Rt_sig : STD_LOGIC_VECTOR(4 downto 0); --Instruction[4:0]



begin

     --WB/IF

     pc_inst : pc
     port map(
          clk=>clk,
          write_enable=>not(HAZ_PCWrite_sig),
          rst=>rst,
          AddressIn=>PC_AddressIn_sig,    
          AddressOut=>PC_AddressOut_sig 
     );



     DEBUG_PC <= PC_AddressOut_sig;
     CURRENT_PC <= PC_AddressOut_sig;

     add2_inst : add
     port map(
          carry_in => '0',
          in0 => PC_AddressOut_sig,
          in1 => "0000000000000000000000000000000000000000000000000000000000000100",
          output => PCplusfour,
          carry_out => open
     );

     --instruction memory 
     imem_inst : imem
     port map(
          Address => PC_AddressOut_sig,
          ReadData => CURRENT_INSTRUCTION
     );

     DEBUG_INSTRUCTION <= CURRENT_INSTRUCTION;
     
     process(clk, rst)
     begin
     if rst = '1' then

     elsif rising_edge(clk) and not(HAZ_IFIDWrite_sig = '1') then

          --IF/ID signals:
          IFID_current_pc_sig <= DEBUG_PC;
          IFID_current_instruction_sig <= CURRENT_INSTRUCTION;

     end if;
     end process;

     --ID

     hazard_inst : hazard
     port map(
          IDEX_MemRead => IDEX_MemRead_sig,
          IDEX_Rt => IDEX_Rt_sig,
          RR1 => RR1_sig,
          RR2 => RR2_sig,
          IFIDWrite => HAZ_IFIDWrite_sig,
          PCWrite => HAZ_PCWrite_sig,
          ControlMuxSel => ControlMuxSel_sig
     );

     Opcode_sig <= IFID_current_instruction_sig(31 downto 21) when ControlMuxSel_sig = '0' else (others => '0');

     cpucontrol_inst : cpucontrol
     port map(
          Opcode => Opcode_sig, --Input instruction from IMEM instruction x
          Reg2Loc => Reg2Loc_sig, --select line for input reg file mux x
          CBranch => CBranch_sig, --Conditional logic x
          NZ => NZ_sig,
          MemRead => MemRead_sig, -- Dmem read signal x
          MemtoReg => MemtoReg_sig, --Select line oout of dmem to reg file x
          MemWrite => MemWrite_sig, --Dmem write signal x
          ALUSrc => ALUSrc_sig, --Select line for MUX feeding ALU X
          RegWrite => RegWrite_sig, --To Reg fiel x
          UBranch => UBranch_sig, --Conditional Logic x
          ALUOp => ALUOp_sig --To ALU Control x
     );

     regfile_inst : registers 
     port map(

          RR1 => RR1_sig,
          RR2 => RR2_sig,
          WR => WR_sig,
          WD => WD_sig,
          RegWrite => MEMWB_RegWrite_sig, --from CPU control
          Clock => clk,
          RD1 => RD1_sig,
          RD2 => RD2_sig,
          DEBUG_TMP_REGS => DEBUG_TMP_REGS,
          DEBUG_SAVED_REGS => DEBUG_SAVED_REGS
     );

     RR1_sig <= IFID_current_instruction_sig(9 downto 5);
     RR2_sig <= IFID_current_instruction_sig(20 downto 16) when Reg2Loc_sig = '0' else IFID_current_instruction_sig(4 downto 0);

     sign_extend_inst : signextend
     port map(
          x => IFID_current_instruction_sig(31 downto 0),
          y => IDEX_extend_sig
     );

     process(clk, rst)
     begin 
     if rst = '1' then
          --Reset back to 0? Figure out later
          IDEX_PC_sig <= (others => '0');
          UBranch_sig <= '0';
          IDEX_RegWrite_sig <= '0';
          IDEX_CBranch_sig <= '0';
          IDEX_UBranch_sig <= '0';
          IDEX_MemRead_sig <= '0';
          IDEX_MemWrite_sig <= '0';
          IDEX_MemtoReg_sig <= '0';
          IDEX_ALUSrc_sig <= '0';
          IDEX_NZ_sig <= '0';

          IDEX_RD2_sig <= (others => '0');

          IDEX_OPCODE_sig <= (others => '0');
          IDEX_Rt_sig <= (others => '0');
          IDEX_Rn_sig <= (others => '0');
          IDEX_Rm_sig <= (others => '0');


     elsif (rising_edge(clk)) then 

          IDEX_PC_sig <= IFID_current_pc_sig;

      --Internal WB
          IDEX_RegWrite_sig <= RegWrite_sig;

          -- --Internal MEM
          IDEX_NZ_sig <= NZ_sig;
          IDEX_CBranch_sig <= CBranch_sig;
          IDEX_UBranch_sig <= UBranch_sig;
          IDEX_MemRead_sig <= MemRead_sig; 
          IDEX_MemWrite_sig <= MemWrite_sig;
          IDEX_MemtoReg_sig <= MemtoReg_sig;
          IDEX_ALUSrc_sig <= ALUSrc_sig;
          
     -- --INTERNAL ID
          IDEX_ALUOp_sig <= ALUOp_sig;

          IDEX_RD1_sig <= RD1_sig;
          IDEX_RD2_sig <= RD2_sig;

          ALU_extend_sig <= IDEX_extend_sig;

          IDEX_OPCODE_sig <= IFID_current_instruction_sig(31 downto 21);
          IDEX_Rt_sig <= IFID_current_instruction_sig(4 downto 0);
          IDEX_Rn_sig <= IFID_current_instruction_sig(9 downto 5);
          IDEX_Rm_sig <= IFID_current_instruction_sig(20 downto 16);
          

     end if;
     end process;

     --EX

     forward_inst : forward
     port map(
          IDEX_Rt => IDEX_Rt_sig,
          IDEX_Rn => IDEX_Rn_sig,
          IDEX_Rm => IDEX_Rm_sig,
          EXMEM_Rt => EXMEM_Rt_sig,
          MEMWB_Rt => MEMWB_Rt_sig,
          EXMEM_RegWrite => EXMEM_RegWrite_sig,
          MEMWB_RegWrite => MEMWB_RegWrite_sig,
          ForwardA => ForwardA_sig,
          ForwardB => ForwardB_sig
     );
     
     alucontrol_inst : alucontrol
     port map(
          ALUOp => IDEX_ALUOp_sig,
          Opcode => IDEX_OPCODE_sig,
          Operation =>  ALU_CONTROL_Operation_sig--Output to ALU!
     );

     ALU_in1_sig <= IDEX_RD2_sig when IDEX_ALUSrc_sig = '0' else ALU_extend_sig;

     ALU_A_IN_sig <= IDEX_RD1_sig when ForwardA_sig = "00" 
                    else EXMEM_ALUresult_sig when ForwardA_sig = "10"
                    else WD_sig when ForwardA_sig = "01"; 

     ALU_B_IN_sig <= ALU_in1_sig when ForwardB_sig = "00"
                    else EXMEM_ALUresult_sig when ForwardB_sig = "10"
                    else WD_sig when ForwardB_sig = "01";

     alu_inst : alu
     port map(
          in0 => ALU_A_in_sig,
          in1 => ALU_B_in_sig,
          operation => ALU_CONTROL_Operation_sig,
          result => ALU_result_sig,
          zero => ALU_zero_sig,
          overflow => ALU_overflow_sig
     );

     shiftleft2_inst : shiftleft2
     port map(
          x => ALU_extend_sig,
          y => shift_y_sig
     );

     add1_inst : add
     port map(
          carry_in => '0',
          in0 => IDEX_PC_sig,
          in1 => shift_y_sig,
          output => EXMEM_PCbranch_sig,
          carry_out => open
     );

     process(clk,rst)
     begin
     if rst = '1' then

          --EXMEM_ALUzero_sig <= '0';
          EXMEM_ALUoverflow_sig <= '0';

          --EXMEM_NZ_sig <= '0';
          EXMEM_RegWrite_sig <= '0';
          EXMEM_MemtoReg_sig <= '0';
          EXMEM_CBranch_sig <= '0';
          EXMEM_UBranch_sig <= '0';
          EXMEM_MemRead_sig <= '0';
          EXMEM_MemWrite_sig <= '0';

          --EXMEM_PCbranch_sig <= (others => '0');
          EXMEM_RD2_sig <= (others => '0');
          EXMEM_Rt_sig <= (others => '0');

     elsif rising_edge(clk) then

          EXMEM_ALUresult_sig <= ALU_result_sig;
          EXMEM_ALUzero_sig <= ALU_zero_sig;
          EXMEM_ALUoverflow_sig <= ALU_overflow_sig;


          EXMEM_RegWrite_sig <= IDEX_RegWrite_sig;
          EXMEM_MemtoReg_sig <= IDEX_MemtoReg_sig;
          EXMEM_CBranch_sig <= IDEX_CBranch_sig;
          EXMEM_UBranch_sig <= IDEX_UBranch_sig;
          EXMEM_NZ_sig <= IDEX_NZ_sig;
          EXMEM_MemRead_sig <= IDEX_MemRead_sig;
          EXMEM_MemWrite_sig <= IDEX_MemWrite_sig;

          EXMEM_RD2_sig <= IDEX_RD2_sig;

          EXMEM_Rt_sig <= IDEX_Rt_sig;
     end if;
     end process;

     --MEM
     dmem_inst : dmem
     port map(
          WriteData => EXMEM_RD2_sig,
          Address => EXMEM_ALUresult_sig,
          MemRead => EXMEM_MemRead_sig, --From CPUControl
          MemWrite => EXMEM_MemWrite_sig, 
          Clock => clk,
          ReadData => DMEM_ReadData_sig,
          DEBUG_MEM_CONTENTS => DEBUG_MEM_CONTENTS
     );

     process(clk, rst)
     begin 
     if rst = '1' then
          MEMWB_RegWrite_sig <= '0';
          MEMWB_MemtoReg_sig <= '0';

     elsif rising_edge(clk) then
          MEMWB_RegWrite_sig <= EXMEM_RegWrite_sig;
          MEMWB_MemtoReg_sig <= EXMEM_MemtoReg_sig;

          MEMWB_ALUresult_sig <= EXMEM_ALUresult_sig;
          MEMWB_ReadData_sig <= DMEM_ReadData_sig;

          MEMWB_Rt_sig <= EXMEM_Rt_sig;
     end if;
     end process;


     PCSrc <= EXMEM_UBranch_sig OR (EXMEM_CBranch_sig AND (EXMEM_ALUzero_sig OR (EXMEM_NZ_sig AND not EXMEM_ALUzero_sig)));

     
     DEBUG_PC_WRITE_ENABLE <= HAZ_PCWrite_sig;


     PC_AddressIn_sig <= EXMEM_PCbranch_sig when PCSrc = '1' else PCplusfour;

     
     WR_sig <= MEMWB_Rt_sig;
     WD_sig <= MEMWB_ReadData_sig when MEMWB_MemtoReg_sig = '1' else MEMWB_ALUresult_sig;

     reg9  <= DEBUG_TMP_REGS(255 downto 192);
     reg10 <= DEBUG_TMP_REGS(191 downto 128);
     reg11 <= DEBUG_TMP_REGS(127 downto 64);
     reg12 <= DEBUG_TMP_REGS(63  downto 0);

     reg19 <= DEBUG_SAVED_REGS(255 downto 192);
     reg20 <= DEBUG_SAVED_REGS(191 downto 128);
     reg21 <= DEBUG_SAVED_REGS(127 downto 64);
     reg22 <= DEBUG_SAVED_REGS(63  downto 0);

     DEBUG_FORWARDA <= ForwardA_sig;
     DEBUG_FORWARDB <= ForwardB_sig;

end structural;


