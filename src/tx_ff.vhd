library ieee;
use ieee.std_logic_1164.all;

entity tx_ff is
  port (
    clk    : in  std_logic;
    resetN : in  std_logic;
    clr_tx : in  std_logic;  -- start bit (0)
    set_tx : in  std_logic;  -- stop/idle (1)
    ena_tx : in  std_logic;  -- drive data bit
    tx_in  : in  std_logic;  -- usually dint(0)
    tx     : out std_logic
  );
end entity;

architecture rtl of tx_ff is
  signal q : std_logic := '1';
begin
  process(clk, resetN)
  begin
    if resetN = '0' then
      q <= '1';
    elsif rising_edge(clk) then
      if clr_tx = '1' then
        q <= '0';
      elsif set_tx = '1' then
        q <= '1';
      elsif ena_tx = '1' then
        q <= tx_in;
      end if;
    end if;
  end process;

  tx <= q;
end architecture;