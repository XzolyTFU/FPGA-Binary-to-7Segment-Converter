library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity binary_to_7seg_top is
  port (
    CLOCK_50 : in  std_logic;
    KEY      : in  std_logic_vector(3 downto 0);
    SW       : in  std_logic_vector(17 downto 0);
    HEX0     : out std_logic_vector(6 downto 0);
    HEX1     : out std_logic_vector(6 downto 0);
    HEX2     : out std_logic_vector(6 downto 0);
    HEX3     : out std_logic_vector(6 downto 0);
    HEX4     : out std_logic_vector(6 downto 0);
    HEX5     : out std_logic_vector(6 downto 0);
    HEX6     : out std_logic_vector(6 downto 0);
    HEX7     : out std_logic_vector(6 downto 0);
    LEDR     : out std_logic_vector(17 downto 0)
  );
end entity binary_to_7seg_top;

architecture structural of binary_to_7seg_top is
  signal reset        : std_logic;
  signal key1_pressed : std_logic;
  signal start_sync_0 : std_logic := '0';
  signal start_sync_1 : std_logic := '0';
  signal start_old    : std_logic := '0';
  signal start_pulse  : std_logic := '0';
  signal done         : std_logic;
  signal binary_in    : std_logic_vector(7 downto 0);
  signal bcd_out      : std_logic_vector(11 downto 0);
  signal ones         : std_logic_vector(3 downto 0);
  signal tens         : std_logic_vector(3 downto 0);
  signal hundreds     : std_logic_vector(3 downto 0);
begin
  binary_in <= SW(7 downto 0);

  -- DE2-115 pushbuttons are usually active-low.
  reset        <= not KEY(0);
  key1_pressed <= not KEY(1);

  -- Synchronizer and one-clock start pulse generator.
  process(CLOCK_50)
  begin
    if rising_edge(CLOCK_50) then
      start_sync_0 <= key1_pressed;
      start_sync_1 <= start_sync_0;
      start_old    <= start_sync_1;
    end if;
  end process;

  start_pulse <= start_sync_1 and not start_old;

  -- NOTE: the Shift-Add-3 IP core (shift_add3 / binary_to_bcd) is the
  -- lab-provided core and is not included in this repository.
  u_shift_add3 : entity work.shift_add3
    generic map (
      BIN_WIDTH  => 8,
      BCD_DIGITS => 3
    )
    port map (
      clk       => CLOCK_50,
      reset     => reset,
      start     => start_pulse,
      binary_in => binary_in,
      bcd_out   => bcd_out,
      done      => done
    );

  ones     <= bcd_out(3 downto 0);
  tens     <= bcd_out(7 downto 4);
  hundreds <= bcd_out(11 downto 8);

  -- NOTE: the port names below (bcd / seg) are taken verbatim from the
  -- lab report. The bcd_to_7seg entity in src/ uses bcd_in / segments.
  -- Align these before synthesis (see README -> Notes).
  u_ones : entity work.bcd_to_7seg
    port map (LTN => '1', BLN => '1', bcd => ones, seg => HEX0);

  u_tens : entity work.bcd_to_7seg
    port map (LTN => '1', BLN => '1', bcd => tens, seg => HEX1);

  u_hundreds : entity work.bcd_to_7seg
    port map (LTN => '1', BLN => '1', bcd => hundreds, seg => HEX2);

  HEX3 <= "1111111";
  HEX4 <= "1111111";
  HEX5 <= "1111111";
  HEX6 <= "1111111";
  HEX7 <= "1111111";

  LEDR(0)           <= done;
  LEDR(8 downto 1)  <= binary_in;
  LEDR(17 downto 9) <= (others => '0');
end architecture structural;
