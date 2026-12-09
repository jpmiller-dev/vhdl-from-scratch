library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rate_gen is
  port (
    sysclk        : in std_logic;
    rate_sel      : in std_logic_vector(1 downto 0) := "00";
    bin_clock_ena : in std_logic;
    strobe        : out std_logic
  );
end rate_gen;

architecture rtl of rate_gen is
  constant TICKS_1HZ : natural := 26_999_999;
  signal ticks : natural := TICKS_1HZ;
  signal cnt : unsigned(24 downto 0) := (others => '0');
begin
  with rate_sel select ticks <=
    TICKS_1HZ   when "00",
    TICKS_1HZ/2 when "01",
    TICKS_1HZ/4 when "10",
    TICKS_1HZ/8 when "11",
    TICKS_1HZ   when others;

  process(sysclk)
  begin
    if rising_edge(sysclk) then
      strobe <= '0';

      if bin_clock_ena = '1' then
        if cnt >= ticks then
          strobe <= '1';
          cnt <= (others => '0');
        else
          cnt <= cnt + 1;
        end if;
      end if;
    end if;
  end process;
end architecture;
