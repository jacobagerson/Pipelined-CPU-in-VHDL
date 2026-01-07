library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ALUControl is
-- Functionality should match truth table shown in Figure 4.12 in the textbook. Avoid Figure 4.13 as it may 
--  cause confusion.
-- Check table on page2 of ISA.pdf on canvas. Pay attention to opcode of operations and type of operations. 
-- If an operation doesn't use ALU, you don't need to check for its case in the ALU control implemenetation.	
-- To ensure proper functionality, you must implement the "don't-care" values in the funct field,
--  for example when ALUOp = '00", Operation must be "0010" regardless of what Funct is.
port(
     ALUOp     : in  STD_LOGIC_VECTOR(1 downto 0);
     Opcode    : in  STD_LOGIC_VECTOR(10 downto 0);
     Operation : out STD_LOGIC_VECTOR(3 downto 0)
    );
end ALUControl;

architecture behavioral of ALUControl is
    begin 
    process(ALUOp, Opcode)
    begin
        case ALUOp is 
            when "00" => 
                Operation <= "0010"; -- Load/Store (ADD)
            when "01" => 
                Operation <= "0111"; --Pass input B
            when "10" => 
                case Opcode is 
                    when "10001011000" =>
                        Operation <= "0010"; -- ADD
                    when "11001011000" =>
                        Operation <= "0110"; -- SUB
                    when "10001010000" =>
                        Operation <= "0000"; -- AND
                    when "10101010000" =>
                        Operation <= "0001"; -- OR
                    when "11010011011" => --LSL
                        Operation <= "1000";
                    when "11010011010" => --LSR
                        Operation <= "1100";
 
                    when others => 
                        case Opcode(10 downto 1) is
                            when "1001000100" =>
                                Operation <= "0010"; -- ADDI
                            when "1101000100" =>
                                Operation <= "0110"; -- SUBI
                            when "1001001000" => --ANDI
                                Operation <= "0000";
                            when "1011001000" => -- ORRI
                                Operation <= "0001";
                            when others =>
                                Operation <= "UUUU"; -- Undefined
                            end case;
                end case;
            when others => 
                Operation <= "UUUU"; -- Undefined
        end case;
        end process;
    end behavioral;