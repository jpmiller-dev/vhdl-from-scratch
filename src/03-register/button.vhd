library ieee;
use ieee.std_logic_1164.all;

entity synchroniser is
  port (
    sysclk : in std_logic;
    pin_n  : in std_logic;
    pout_n : out std_logic
  );
end synchroniser;

architecture rtl of synchroniser is
  signal sync : std_logic_vector(1 downto 0) := (others => '1');
begin
  process(sysclk)
  begin
    if rising_edge(sysclk) then
      sync <= sync(0) & pin_n;
    end if;
  end process;

  pout_n <= sync(1);
end rtl;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity debouncer is
  port (
    sysclk   : in std_logic;
    sync_n   : in std_logic;
    stable_n : out std_logic := '1'
  );
end debouncer;

architecture rtl of debouncer is
  signal cnt : unsigned(17 downto 0) := (others => '0');
  signal samples : std_logic_vector(2 downto 0) := (others => '1');
begin
  process(sysclk)
  begin
    if rising_edge(sysclk) then
      cnt <= cnt + 1;

      if cnt = 161_999 then
        samples <= samples(1 downto 0) & sync_n;
        cnt <= (others => '0');
      end if;

      case samples is
        when "111" => stable_n <= '1';
        when "000" => stable_n <= '0';
        when others => null;
      end case;
    end if;
  end process;
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity edge_detector is
  port (
    sysclk   : in std_logic;
    stable_n : in std_logic;
    strobe   : out std_logic := '0'
  );
end edge_detector;

architecture rtl of edge_detector is
  signal prev : std_logic := '1';
begin
  process(sysclk)
  begin
    if rising_edge(sysclk) then
      prev <= stable_n;
    end if;
  end process;

  -- one-cycle pulse on the press (falling) edge of the active-low button
  strobe <= prev and (not stable_n);
end architecture;

library ieee;
use ieee.std_logic_1164.all;

entity button is
  port (
    sysclk    : in std_logic;
    pin_raw_n : in std_logic;
    stable_n  : out std_logic;
    strobe    : out std_logic
  );
end button;

architecture rtl of button is
  signal sync_int_n : std_logic;
begin
  u_synchroniser : entity work.synchroniser
    port map (
      sysclk => sysclk,
      pin_n  => pin_raw_n,
      pout_n => sync_int_n
    );

  u_debouncer : entity work.debouncer
    port map (
      sysclk   => sysclk,
      sync_n   => sync_int_n,
      stable_n => stable_n
    );

  u_edge_detector : entity work.edge_detector
    port map (
      sysclk   => sysclk,
      stable_n => stable_n,
      strobe   => strobe
    );
end architecture;
