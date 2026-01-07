-- if load use - we want to stall the next instruction for a moment
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Hazard is 

port(
    IDEX_MemRead : in std_logic;
    IDEX_Rt : in std_logic_vector(4 downto 0);
    RR1 : in std_logic_vector(4 downto 0);
    RR2 : in std_logic_vector(4 downto 0);

    IFIDWrite : out std_logic;
    PCWrite : out std_logic;
    ControlMuxSel : out std_logic

);
end Hazard;

architecture behavioral of Hazard is
begin

process(IDEX_MemRead, IDEX_Rt, RR1, RR2)
begin

    if (IDEX_MemRead = '1' AND ((IDEX_Rt = RR1) OR (IDEX_Rt = RR2))) then
        IFIDWrite <= '1';
        PCWrite <= '1';
        ControlMuxSel <= '1';
    else
        IFIDWrite <= '0';
        PCWrite <= '0';
        ControlMuxSel <= '0';
    end if;

end process;

end behavioral;


