library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_binary_to_7seg_core is
end entity tb_binary_to_7seg_core;

architecture sim of tb_binary_to_7seg_core is
  constant CLK_PERIOD : time := 20 ns;
  signal clk       : std_logic := '0';
  signal reset     : std_logic := '0';
  signal start     : std_logic := '0';
  signal binary_in : std_logic_vector(7 downto 0) := (others => '0');
  signal hex0      : std_logic_vector(6 downto 0);
  signal hex1      : std_logic_vector(6 downto 0);
  signal hex2      : std_logic_vector(6 downto 0);
  signal done      : std_logic;
begin

  -- NOTE: binary_to_7seg_core is the wrapper kept in the lab project
  -- folder and is not included in this repository.
  dut : entity work.binary_to_7seg_core
    port map (clk => clk, reset => reset, start => start, binary_in => binary_in,
              hex0 => hex0, hex1 => hex1, hex2 => hex2, done => done);

  clk <= not clk after CLK_PERIOD / 2;

  stimulus : process
    procedure run_test(constant value        : in integer;
                       constant exp_hundreds : in std_logic_vector(6 downto 0);
                       constant exp_tens     : in std_logic_vector(6 downto 0);
                       constant exp_ones     : in std_logic_vector(6 downto 0)) is
    begin
      binary_in <= std_logic_vector(to_unsigned(value, 8));
      start <= '1'; wait for CLK_PERIOD; start <= '0';
      wait until done = '1';
      wait for CLK_PERIOD;

      assert hex2 = exp_hundreds
        report "Hundreds digit failed for value " & integer'image(value) severity error;
      assert hex1 = exp_tens
        report "Tens digit failed for value " & integer'image(value) severity error;
      assert hex0 = exp_ones
        report "Ones digit failed for value " & integer'image(value) severity error;
      wait for CLK_PERIOD;
    end procedure;
  begin
    reset <= '1'; wait for 3 * CLK_PERIOD; reset <= '0'; wait for CLK_PERIOD;

    run_test(0,   "0000001", "0000001", "0000001"); -- 000
    run_test(1,   "0000001", "0000001", "1001111"); -- 001
    run_test(42,  "0000001", "1001100", "0010010"); -- 042
    run_test(100, "1001111", "0000001", "0000001"); -- 100
    run_test(255, "0010010", "0100100", "0100100"); -- 255

    report "Complete binary-to-seven-segment simulation finished successfully."
      severity note;
    wait;
  end process;

end architecture sim;
