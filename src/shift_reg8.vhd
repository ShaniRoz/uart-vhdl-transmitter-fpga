library ieee;
use ieee.std_logic_1164.all;

entity shift_reg8 is
  port (
    clk       : in  std_logic;
    resetN    : in  std_logic;
    ena_load  : in  std_logic;
    ena_shift : in  std_logic;
    din       : in  std_logic_vector(7 downto 0);
    dint      : out std_logic_vector(7 downto 0)
  );
end entity;

architecture rtl of shift_reg8 is
  signal r : std_logic_vector(7 downto 0);
begin
  process(clk, resetN)
  begin
    if resetN = '0' then
      r <= (others => '0');
    elsif rising_edge(clk) then
      if ena_load = '1' then
        r <= din;
      elsif ena_shift = '1' then
        r <= '0' & r(7 downto 1);
      end if;
    end if;
  end process;

  dint <= r;
end architecture;