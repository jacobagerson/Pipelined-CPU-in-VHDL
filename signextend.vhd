library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity SignExtend is
port(
     x : in  STD_LOGIC_VECTOR(31 downto 0);
     y : out STD_LOGIC_VECTOR(63 downto 0) -- sign-extend(x)
);
end SignExtend;

architecture behavioral of SignExtend is 
begin
    process(x)
    --additional instructions to implement  AND, ANDI, CBNZ, LSL, LSR, NOP (an instruction with all 0’s, as shown in the test program), ORR, ORRI
    begin
        -- If I-type ():
        if (x(31 downto 22) = "1001000100" or 
            x(31 downto 22) = "1101000100" or x(31 downto 22) = "1001001000" or 
            x(31 downto 22) = "1011001000") then
               -- I-type immediate is 12 bits: bits [21:10]
               y(63 downto 12) <= (others => x(21)); -- Extend sign bit of immediate
               y(11 downto 0)  <= x(21 downto 10);
        -- If D type
        elsif (x(31 downto 21) = "11111000010" or x(31 downto 21) = "11111000000") then 
                y(63 downto 9) <= (others => x(20)); -- Extend sign bit of DT_address
                y(8 downto 0) <= x(20 downto 12); -- Keep DT_address bits

        -- If B-type: BR_address is 26-bits 
        elsif (x(31 downto 26) = "000101") then 
                y(63 downto 26) <= (others => x(25)); -- Extend sign bit of BR_address
                y(25 downto 0) <= x(25 downto 0); -- Keep BR_address bits
        -- If CB-type: --INCLUDE CBNZ
        elsif (x(31 downto 24) = "10110100" or x(31 downto 24) = "10110101") then 
                y(63 downto 19) <= (others => x(23)); -- Extend sign bit of CB_address
               y(18 downto 0) <= x(23 downto 5); -- Keep CB_address bits
        -- Default case:
        elsif (x(31 downto 21) = "11010011010" or x(31 downto 21) = "11010011011") then --LSR, LSL
                y(63 downto 6) <= (others => x(16)) ;
                y(5 downto 0) <= x(15 downto 10);
        else
            y <= (others => '0');
            
        end if;

        end process;

end behavioral;

