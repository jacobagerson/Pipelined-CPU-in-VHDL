library IEEE;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ADD is
-- Adds two signed 64-bit inputs
-- output = in1 + in2
-- carry_in : 1 bit carry_in
-- carry_out : 1 bit carry_out
-- Hint: there are multiple ways to do this
--       -- cascade smaller adders to make the 64-bit adder (make a heirarchy)
--       -- use a Python script (or Excel) to automate filling in the signals
--       -- try a Gen loop (you will have to look this up)
port(
     carry_in : in STD_LOGIC;
     in0    : in  STD_LOGIC_VECTOR(63 downto 0);
     in1    : in  STD_LOGIC_VECTOR(63 downto 0);
     output : out STD_LOGIC_VECTOR(63 downto 0);
     carry_out : out STD_LOGIC
);
end ADD;

architecture structural of ADD is

     component ADD1 is
          port(
               carry_in : in STD_LOGIC;
               in0    : in  STD_LOGIC;
               in1    : in  STD_LOGIC;
               output : out STD_LOGIC;
               carry_out : out STD_LOGIC
          );
     end component;

signal carry : std_logic_vector(63 downto 0);


begin
     adder0 : ADD1 port map(
          carry_in => carry_in,
          in0 => in0(0),
          in1 => in1(0),
          output => output(0),
          carry_out => carry(0)
     );

     gen_adder : for i in 1 to 62 generate
          begin
               adder1 : ADD1 port map(
                    carry_in => carry(i-1), 
                    in0 => in0(i),
                    in1 => in1(i),
                    output => output(i),
                    carry_out => carry(i)
               );
     end generate gen_adder;

     add2: ADD1 port map(
          carry_in => carry(62),
          in0 => in0(63),
          in1 => in1(63),
          output => output(63),
          carry_out => carry_out
     );

end structural;