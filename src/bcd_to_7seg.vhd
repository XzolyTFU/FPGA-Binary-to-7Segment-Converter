library ieee;
use ieee.std_logic_1164.all;

entity bcd_to_7seg is
  port (
    LTN      : in  std_logic;                     -- Lamp Test Negative
    BLN      : in  std_logic;                     -- Blanking Negative
    bcd_in   : in  std_logic_vector(3 downto 0);  -- Input bits b3, b2, b1, b0
    segments : out std_logic_vector(6 downto 0)   -- Output segments a, b, c, d, e, f, g
  );
end entity bcd_to_7seg;

architecture behavioral of bcd_to_7seg is
begin

  process(LTN, BLN, bcd_in)
  begin

    -- From the table:
    -- LTN = 0 and BLN = 0 => all segments OFF
    if LTN = '0' and BLN = '0' then
      segments <= "1111111";

    -- From the table:
    -- LTN = 0 and BLN = 1 => lamp test, all segments ON
    elsif LTN = '0' and BLN = '1' then
      segments <= "0000000";

    -- Normal BCD mode:
    -- LTN = 1 and BLN = 0
    elsif LTN = '1' and BLN = '0' then
      case bcd_in is
        when "0000" => segments <= "0000001"; -- 0
        when "0001" => segments <= "1001111"; -- 1
        when "0010" => segments <= "0010010"; -- 2
        when "0011" => segments <= "0000110"; -- 3
        when "0100" => segments <= "1001100"; -- 4
        when "0101" => segments <= "0100100"; -- 5
        when "0110" => segments <= "0100000"; -- 6
        when "0111" => segments <= "0001111"; -- 7
        when "1000" => segments <= "0000000"; -- 8
        when "1001" => segments <= "0000100"; -- 9
        when others => segments <= "1111111"; -- 10 to 15 OFF
      end case;

    -- Case not shown in table: LTN = 1 and BLN = 1
    -- Keep display OFF
    else
      segments <= "1111111";
    end if;

  end process;

end architecture behavioral;
