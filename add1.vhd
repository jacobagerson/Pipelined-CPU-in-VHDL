library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.all;

entity ADD1 is
-- Adds two unsigned 1-bit inputs
-- output = in0 + in1
-- carry_in : 1 bit carry_in
-- carry_out : 1 bit carry_out
port(
     carry_in : in STD_LOGIC;
     in0    : in  STD_LOGIC;
     in1    : in  STD_LOGIC;
     output : out STD_LOGIC;
     carry_out : out STD_LOGIC
);
end ADD1;

architecture dataflow of ADD1 is
     begin
          carry_out <= (in0 AND in1) OR (carry_in AND (in0 XOR in1));
          output <= in0 XOR in1 XOR carry_in;
     end dataflow;