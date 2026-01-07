library ieee;
use ieee.std_logic_1164.all;
use std.textio.all;
use ieee.numeric_std.all;

entity PipeCPU1_tb is
end PipeCPU1_tb;

-- when your testbench is complete you should report error with severity failure.
-- this will end the simulation. Do not add stop times to the Makefile

architecture structural of PipeCPU1_tb is

    component pipelinedcpu1 is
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
    end component;

    signal clk_tb, rst_tb : std_logic := '0';
    signal DEBUG_PC_tb : std_logic_vector(63 downto 0);
    signal DEBUG_PC_WRITE_ENABLE_tb : std_logic;
    signal DEBUG_FORWARDA_tb : std_logic_vector(1 downto 0);
    signal DEBUG_FORWARDB_tb : std_logic_vector(1 downto 0);
    signal DEBUG_INSTRUCTION_tb : std_logic_vector(31 downto 0);
    signal DEBUG_TMP_REGS_tb : std_logic_vector(64*4 - 1 downto 0);
    signal DEBUG_SAVED_REGS_tb : std_logic_vector(64*4 - 1 downto 0);
    signal DEBUG_MEM_CONTENTS_tb : std_logic_vector(64*4 - 1 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin
    -- Instantiate CPU
    uut : pipelinedcpu1
        port map(
            clk => clk_tb,
            rst => rst_tb,
            DEBUG_PC => DEBUG_PC_tb,
            DEBUG_PC_WRITE_ENABLE => DEBUG_PC_WRITE_ENABLE_tb,
            DEBUG_FORWARDA => DEBUG_FORWARDA_tb,
            DEBUG_FORWARDB => DEBUG_FORWARDB_tb,
            DEBUG_INSTRUCTION => DEBUG_INSTRUCTION_tb,
            DEBUG_TMP_REGS => DEBUG_TMP_REGS_tb,
            DEBUG_SAVED_REGS => DEBUG_SAVED_REGS_tb,
            DEBUG_MEM_CONTENTS => DEBUG_MEM_CONTENTS_tb

        );
    clk_process : process
    begin
        clk_tb <= '1';
        wait for CLK_PERIOD/2;
        clk_tb <= '0';
        wait for CLK_PERIOD/2;
    end process;

    stim_proc: process
    begin
        -- hold reset state for 20 ns.
        rst_tb <= '1';
        wait for 4 ns;
        rst_tb <= '0';
        wait for 130 ns;
        report "Simulation finished" severity note;
        assert false report "End of simulation" severity failure;
        end process;
        
end structural;
    

