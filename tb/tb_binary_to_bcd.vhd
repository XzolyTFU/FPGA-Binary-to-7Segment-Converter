library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_binary_to_bcd is
end entity tb_binary_to_bcd;

architecture sim of tb_binary_to_bcd is

  -- ------------------------------------------------------------------
  -- Constants
  -- ------------------------------------------------------------------
  constant C_BCD_DIGITS  : integer := 2;
  constant C_INPUT_WIDTH : integer := 7;
  constant C_CLK_PERIOD  : time    := 10 ns;

  -- ------------------------------------------------------------------
  -- DUT signals
  -- ------------------------------------------------------------------
  signal clk_in    : std_logic := '0';
  signal rst_in    : std_logic := '0';
  signal binary_in : std_logic_vector(C_INPUT_WIDTH - 1 downto 0) := (others => '0');
  signal start_in  : std_logic := '0';
  signal bcd_out   : std_logic_vector((C_BCD_DIGITS * 4) - 1 downto 0);
  signal busy_out  : std_logic;

begin

  -- ------------------------------------------------------------------
  -- Instantiate DUT (lab-provided IP core, not included in this repo)
  -- ------------------------------------------------------------------
  dut: entity work.binary_to_bcd
    generic map (
      G_BCD_DIGITS  => C_BCD_DIGITS,
      G_INPUT_WIDTH => C_INPUT_WIDTH
    )
    port map (
      clk_in    => clk_in,
      rst_in    => rst_in,
      binary_in => binary_in,
      start_in  => start_in,
      bcd_out   => bcd_out,
      busy_out  => busy_out
    );

  -- ------------------------------------------------------------------
  -- Clock generation
  -- ------------------------------------------------------------------
  clk_process: process
  begin
    while true loop
      clk_in <= '0';
      wait for C_CLK_PERIOD / 2;
      clk_in <= '1';
      wait for C_CLK_PERIOD / 2;
    end loop;
  end process clk_process;

  -- ------------------------------------------------------------------
  -- Stimulus process
  -- ------------------------------------------------------------------
  stim_process: process

    -- Helper procedure: start conversion and check the result
    procedure run_test(
      constant input_value  : in integer;
      constant expected_bcd : in std_logic_vector
    ) is
    begin
      -- Apply binary input
      binary_in <= std_logic_vector(to_unsigned(input_value, C_INPUT_WIDTH));

      -- Start conversion for one clock cycle
      start_in <= '1';
      wait until rising_edge(clk_in);
      start_in <= '0';

      -- Wait until the converter becomes busy
      wait until rising_edge(clk_in);

      -- Wait until the conversion is finished
      wait until busy_out = '0';
      wait until rising_edge(clk_in);

      -- Check the result
      assert bcd_out = expected_bcd
        report "Test failed for input " & integer'image(input_value) &
               ". Expected BCD = " & integer'image(to_integer(unsigned(expected_bcd))) &
               ", got BCD = " & integer'image(to_integer(unsigned(bcd_out)))
        severity error;

      report "Test passed for input " & integer'image(input_value)
        severity note;

      wait for C_CLK_PERIOD;
    end procedure;

  begin

    -- Initial reset
    rst_in <= '1';
    wait until rising_edge(clk_in);
    wait until rising_edge(clk_in);
    rst_in <= '0';
    wait until rising_edge(clk_in);

    -- Test cases
    -- For 2 BCD digits:
    --   bcd_out(7 downto 4) = tens digit
    --   bcd_out(3 downto 0) = ones digit
    run_test(0,  x"00");
    run_test(1,  x"01");
    run_test(5,  x"05");
    run_test(9,  x"09");
    run_test(10, x"10");
    run_test(13, x"13");
    run_test(25, x"25");
    run_test(42, x"42");
    run_test(57, x"57");
    run_test(99, x"99");

    report "All tests completed." severity note;
    wait;

  end process stim_process;

end architecture sim;
