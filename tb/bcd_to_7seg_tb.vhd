library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bcd_to_7seg_tb is
end entity bcd_to_7seg_tb;

architecture sim of bcd_to_7seg_tb is

  signal LTN      : std_logic := '1';
  signal BLN      : std_logic := '0';
  signal bcd_in   : std_logic_vector(3 downto 0) := "0000";
  signal segments : std_logic_vector(6 downto 0);

begin

  -- Unit Under Test
  uut: entity work.bcd_to_7seg
    port map (
      LTN      => LTN,
      BLN      => BLN,
      bcd_in   => bcd_in,
      segments => segments
    );

  process
  begin

    -- Normal test: numbers 0 to 9
    LTN <= '1';
    BLN <= '0';

    for i in 0 to 9 loop
      bcd_in <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
    end loop;

    -- Invalid BCD values 10 to 15 -> output should be "1111111"
    for i in 10 to 15 loop
      bcd_in <= std_logic_vector(to_unsigned(i, 4));
      wait for 10 ns;
    end loop;

    -- Lamp Test: LTN = 0, BLN = 1 -> output should be "0000000"
    LTN <= '0';
    BLN <= '1';
    bcd_in <= "0000";
    wait for 10 ns;

    -- Blanking Test: LTN = 0, BLN = 0 -> output should be "1111111"
    LTN <= '0';
    BLN <= '0';
    bcd_in <= "0000";
    wait for 10 ns;

    -- Extra case not in table: LTN = 1, BLN = 1 -> output "1111111"
    LTN <= '1';
    BLN <= '1';
    bcd_in <= "0000";
    wait for 10 ns;

    wait;

  end process;

end architecture sim;
