library ieee;
use ieee.std_logic_1164.all;

-- make the fields globally available to avoid indices manually everywhere
package rate_ctrl_pkg is
  constant ENA_DIS_POS    : natural := 0;
  constant ENA_DIS_WIDTH  : natural := 1;
  constant RATE_SEL_POS   : natural := ENA_DIS_POS + ENA_DIS_WIDTH;
  constant RATE_SEL_WIDTH : natural := 2;
  constant REG_WIDTH      : natural := RATE_SEL_POS + RATE_SEL_WIDTH;
  constant REG_RESET      : std_logic_vector(REG_WIDTH-1 downto 0) := "001";
end package;

library ieee;
use ieee.std_logic_1164.all;
use work.rate_ctrl_pkg.all;

entity rate_ctrl_reg is
  port (
    sysclk  : in std_logic;
    wr_en   : in std_logic;
    wr_data : in std_logic_vector(REG_WIDTH-1 downto 0);
    reg_out : out std_logic_vector(REG_WIDTH-1 downto 0)
  );
end rate_ctrl_reg;

architecture rtl of rate_ctrl_reg is
  signal reg_data : std_logic_vector(REG_WIDTH-1 downto 0) := REG_RESET;
begin
  process(sysclk)
  begin
    if rising_edge(sysclk) then
      reg_data <= wr_data when wr_en = '1';
    end if;
  end process;

  reg_out <= reg_data;
end architecture;
