library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity bit_counter3 is
  port (
    clk        : in  std_logic;
    resetN     : in  std_logic;
    ena_dcount : in  std_logic;
    clr_dcount : in  std_logic;
    dcount     : out std_logic_vector(2 downto 0);
    eoc        : out std_logic
  );
end entity;

architecture rtl of bit_counter3 is
  signal c : std_logic_vector(2 downto 0);
begin
  process(clk, resetN)
  begin
    if resetN = '0' then
      c <= (others => '0');
    elsif rising_edge(clk) then
      if clr_dcount = '1' then
        c <= (others => '0');
      elsif ena_dcount = '1' then
        c <= c + 1;
      end if;
    end if;
  end process;

  dcount <= c;
  eoc    <= '1' when c = "111" else '0';
end architecture;