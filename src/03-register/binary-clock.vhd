library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity binary_clock is
  port (
    sysclk : in std_logic;
    strobe : in std_logic;
    led    : out std_logic_vector(5 downto 0)
  );
end binary_clock;

architecture rtl of binary_clock is
  signal secs : unsigned(5 downto 0) := (others => '0');
begin
  process(sysclk)
  begin
    if rising_edge(sysclk) then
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
