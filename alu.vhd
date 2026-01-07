library ieee;
use IEEE.std_logic_1164.all;
use IEEE.numeric_std.all;

entity ALU is
-- Implement: AND, OR, ADD (signed), SUBTRACT (signed)
-- as described in Section 4.4 in the textbook.
-- The functionality of each instruction can be found on the 'ARM Reference Data' sheet at the
--    front of the textbook (or the Green Card pdf on Canvas).
port(
     in0       : in     STD_LOGIC_VECTOR(63 downto 0);
     in1       : in     STD_LOGIC_VECTOR(63 downto 0);
     operation : in     STD_LOGIC_VECTOR(3 downto 0);
     result    : buffer STD_LOGIC_VECTOR(63 downto 0);
     zero      : buffer STD_LOGIC;
     overflow  : buffer STD_LOGIC
    );
end ALU;

--lsl, lsr

architecture structural of ALU is

    component add is 
        port(
            carry_in : in STD_LOGIC;
            in0    : in  STD_LOGIC_VECTOR(63 downto 0);
            in1    : in  STD_LOGIC_VECTOR(63 downto 0);
            output : out STD_LOGIC_VECTOR(63 downto 0);
            carry_out : out STD_LOGIC
        );
    end component;

    signal add_in1 : std_logic_vector(63 downto 0);
    signal add_cin : std_logic;

    signal add_result : std_logic_vector(63 downto 0);
    signal and_result : std_logic_vector(63 downto 0);
    signal or_result  : std_logic_vector(63 downto 0);
    signal pass_b_result : std_logic_vector(63 downto 0);

    signal shift_l_result : std_logic_vector(63 downto 0);
    signal shift_r_result : std_logic_vector(63 downto 0);


    begin

        and_result <= in0 and in1;
        or_result  <= in0 or in1;
        pass_b_result <= in1;

        shift_l_result <= std_logic_vector(shift_left(unsigned(in0), to_integer(unsigned(in1))));
        shift_r_result <= std_logic_vector(shift_right(unsigned(in0), to_integer(unsigned(in1))));


        add_in1 <= not in1 when operation = "0110" else in1; -- if we're subtracting, negate in1
        add_cin <= '1' when operation = "0110" else '0'; -- if we're subtracting, set carry_in to 1 for 2's complement negation

        adder_inst : add port map(
            carry_in => add_cin,
            in0 => in0, 
            in1 => add_in1,
            output => add_result,
            carry_out => open --open means we aren't using this bit output
        );

        --determining what result should be if there is any change in operation, or any of the above results
        process(operation, and_result, or_result, add_result, shift_r_result, shift_l_result)
        begin

            case operation is
                when "0000" => --and
                    result <= and_result;
                when "0001" =>  --or
                    result <= or_result;
                when "0010" =>  --add
                    result <= add_result;
                when "0110" => --sub
                    result <= add_result;
                when "0111" => --pass b
                    result <= pass_b_result;
                when "1000" => --LSL
                    result <= shift_l_result;
                when "1100" => 
                    result <= shift_r_result;
                when others => --else
                    result <= result;
            end case;
        end process;

    process(result, operation, in0, add_in1, in1, add_result)
    begin
        -- 1. Zero Flag: Set to '1' if the final result is a vector of all zeros.
        if result = x"0000000000000000" then
            zero <= '1';
        else
            zero <= '0';
        end if;

        case operation is
            when "0010" => --add
                if (in0(63) = '0' and in1(63) = '0' and result(63) = '1') or
                    (in0(63) = '1' and in1(63) = '1' and result(63) = '0') then
                    overflow <= '1';
                else
                    overflow <= '0';
                end if;

            when "0110" => --sub
                if (in0(63) = '0' and in1(63) = '1' and result(63) = '1') or
                   (in0(63) = '1' and in1(63) = '0' and result(63) = '0') then
                    overflow <= '1';
                else
                    overflow <= '0';
                end if;
            when others => 
                    overflow <= '0';
        end case;

    end process;

end structural;