library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity forward is 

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
end forward;

architecture behavioral of forward is
begin

process(MEMWB_RegWrite, EXMEM_RegWrite, MEMWB_Rt, EXMEM_Rt, IDEX_Rn, IDEX_Rm, IDEX_Rt)
begin

--EX Hazard:
    if (EXMEM_RegWrite = '1' and not(EXMEM_Rt = "11111") and (EXMEM_Rt = IDEX_Rn))
        then ForwardA <= "10";
--MEM Hazard:
    elsif (MEMWB_RegWrite = '1' and not(MEMWB_Rt = "11111") and not(EXMEM_RegWrite = '1' and not(EXMEM_Rt = "11111") and not(EXMEM_Rt = IDEX_Rn)) and (MEMWB_Rt = IDEX_Rn))
        then ForwardA <= "01";
--No Hazard:
    else ForwardA <= "00";
end if;

--EX Hazard:
    if (EXMEM_RegWrite = '1' and not(EXMEM_Rt = "11111") and (EXMEM_Rt = IDEX_Rm))
        then ForwardB <= "10";
--MEM Hazard:
    elsif (MEMWB_RegWrite = '1' and not(MEMWB_Rt = "11111") and not(EXMEM_RegWrite = '1' and not(EXMEM_Rt = "11111") and not(EXMEM_Rt = IDEX_Rn)) and (MEMWB_Rt = IDEX_Rm))
        then ForwardB <= "01";
--No Hazard:
    else ForwardB <= "00";
end if;

end process;
end behavioral;