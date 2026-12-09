library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.rate_ctrl_pkg.all;

entity top is
  port (
    sysclk          : in std_logic;
    rate_sel_toggle : in std_logic;
    bin_clock_ena   : in std_logic;
    led             : out std_logic_vector(5 downto 0)
  );
end top;

architecture structure of top is
  signal tick               : std_logic;
  signal ena_strobe         : std_logic;
  signal rate_strobe        : std_logic;
  signal rate_ctrl_wr_en    : std_logic;
  signal rate_ctrl_wr_data  : std_logic_vector(REG_WIDTH-1 downto 0);
  signal rate_ctrl_reg_data : std_logic_vector(REG_WIDTH-1 downto 0);
begin
  u_rate_ctrl_reg : entity work.rate_ctrl_reg
    port map (
      sysclk  => sysclk,
      wr_en   => rate_ctrl_wr_en,
      wr_data => rate_ctrl_wr_data,
      reg_out => rate_ctrl_reg_data
    );

  u_rate_gen : entity work.rate_gen
    port map (
      sysclk        => sysclk,
      rate_sel      =>
        rate_ctrl_reg_data(RATE_SEL_POS+RATE_SEL_WIDTH-1 downto RATE_SEL_POS),
      bin_clock_ena => rate_ctrl_reg_data(ENA_DIS_POS),
      strobe        => tick
    );

  u_binary_clock : entity work.binary_clock
    port map (
      sysclk => sysclk,
      strobe => tick,
      led    => led
    );

  u_bin_clock_ena : entity work.button
    port map (
      sysclk    => sysclk,
      pin_raw_n => bin_clock_ena,
      strobe    => ena_strobe,
      stable_n  => open
    );

  u_rate_sel_toggle : entity work.button
    port map (
      sysclk    => sysclk,
      pin_raw_n => rate_sel_toggle,
      strobe    => rate_strobe,
      stable_n  => open
    );

  process(all)
  begin
    rate_ctrl_wr_data <= rate_ctrl_reg_data;

    if rate_strobe = '1' then
      rate_ctrl_wr_data(RATE_SEL_POS+RATE_SEL_WIDTH-1 downto RATE_SEL_POS) <=
        std_logic_vector(unsigned(rate_ctrl_reg_data(RATE_SEL_POS+RATE_SEL_WIDTH-1 downto RATE_SEL_POS)) + 1);
    end if;

    if ena_strobe = '1' then
      rate_ctrl_wr_data(ENA_DIS_POS) <= not rate_ctrl_reg_data(ENA_DIS_POS);
    end if;
  end process;

  rate_ctrl_wr_en <= rate_strobe or ena_strobe;
end architecture;
