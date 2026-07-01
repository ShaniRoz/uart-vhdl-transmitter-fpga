library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;
use work.uart_constants.all;

entity uart_timer is
  port (
    clk    : in  std_logic;
    resetN : in  std_logic;
    te     : in  std_logic;                     -- enable
    tcount : out std_logic_vector(8 downto 0);  -- width like skeleton
    t1     : out std_logic                      -- 1-cycle pulse
  );
end entity;

architecture rtl of uart_timer is
  signal cnt : std_logic_vector(8 downto 0) := (others => '0');
  signal p1  : std_logic := '0';
begin
  process(clk, resetN)
  begin
    if resetN = '0' then
      cnt <= (others => '0');
      p1  <= '0';
    elsif rising_edge(clk) then
      if te = '0' then
        cnt <= (others => '0');
        p1  <= '0';
      else
        if cnt = (t1_count-1) then
          cnt <= (others => '0');
          p1  <= '1';
        else
          cnt <= cnt + 1;
          p1  <= '0';
        end if;
      end if;
    end if;
  end process;

  tcount <= cnt;
  t1     <= p1;
end architecture;