library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity blink is
  port(
    sysclk : in  std_logic;
    reset  : in  std_logic;
    led    : out std_logic_vector(5 downto 0)
  );
end blink;

architecture rtl of blink is
  constant TICKS : unsigned(24 downto 0) := (others => '1');
  signal cnt     : unsigned(24 downto 0) := (others => '0');
  signal pos     : unsigned(2 downto 0) := "000";
begin
  process(sysclk, reset)
    begin
      if reset = '0' then
        cnt <= (others => '0');
        pos <= "000";
      elsif rising_edge(sysclk) then
        cnt <= cnt + 1;

        if cnt = TICKS then
          if pos = "101" then
            pos <= "000";
          else
            pos <= pos + 1;
          end if;
        end if;
      end if;
  end process;

  with pos select led <=
    not "000001" when "000",
    not "000010" when "001",
    not "000100" when "010",
    not "001000" when "011",
    not "010000" when "100",
    not "100000" when "101",
     "000000" when others; -- unreachable; all LEDs on flags a fault
end rtl;
