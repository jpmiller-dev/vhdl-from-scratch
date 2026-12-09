library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity strobe_1hz is
  port (
    sysclk : in std_logic;
    reset  : in std_logic;
    strobe : out std_logic
  );
end strobe_1hz;

architecture rtl of strobe_1hz is
  constant TICKS : natural := 26_999_999;
  signal cnt : unsigned(24 downto 0) := (others => '0');
begin
  process(sysclk, reset)
  begin
    if reset = '0' then
      strobe <= '0';
      cnt <= (others => '0');
    elsif rising_edge(sysclk) then
      strobe <= '0';

      if cnt = TICKS then
        strobe <= '1';
        cnt <= (others => '0');
      else
        cnt <= cnt + 1;
      end if;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity binary_clock is
  port (
    sysclk : in std_logic;
    reset  : in std_logic;
    strobe : in std_logic;
    led    : out std_logic_vector(5 downto 0)
  );
end binary_clock;

architecture rtl of binary_clock is
  signal secs : unsigned(5 downto 0) := (others => '0');
begin
  process(sysclk, reset)
  begin
    if reset = '0' then
      secs <= (others => '0');
    elsif rising_edge(sysclk) then
      if strobe = '1' then
        -- we need to roll-over at 60-seconds not 63
        secs <=
          "000000" when secs = 59 else
          secs + 1;
      end if;
    end if;
  end process;

  led <= std_logic_vector(not secs);
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity top is
  port (
    sysclk : in std_logic;
    reset  : in std_logic;
    led    : out std_logic_vector(5 downto 0)
  );
end top;

architecture structure of top is
  signal tick : std_logic;
begin
  u_strobe : entity work.strobe_1hz
    port map (
      sysclk => sysclk,
      reset  => reset,
      strobe => tick
    );

  u_binary_clock : entity work.binary_clock
    port map (
      sysclk => sysclk,
      reset  => reset,
      strobe => tick,
      led    => led
    );
end architecture;
