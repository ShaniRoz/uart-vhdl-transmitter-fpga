use work.uart_constants.all;
library ieee;
use ieee.std_logic_1164.all;
use ieee.std_logic_unsigned.all;

entity transmitter is
  port (
    resetN    : in  std_logic;
    clk       : in  std_logic;
    write_din : in  std_logic;
    din       : in  std_logic_vector(7 downto 0);
    tx        : out std_logic;
    tx_busy   : out std_logic
  );
end transmitter;

architecture arc_transmitter of transmitter is
  -- timer
  signal tcount : std_logic_vector(8 downto 0);
  signal te     : std_logic;
  signal t1     : std_logic;

  -- data counter
  signal dcount     : std_logic_vector(2 downto 0);
  signal ena_dcount : std_logic;
  signal clr_dcount : std_logic;
  signal eoc        : std_logic;

  -- shift register
  signal dint      : std_logic_vector(7 downto 0);
  signal ena_shift : std_logic;
  signal ena_load  : std_logic;

  -- output flip-flop
  signal clr_tx : std_logic;
  signal set_tx : std_logic;
  signal ena_tx : std_logic;
begin

  u_fsm : entity work.tx_fsm
    port map (
      clk        => clk,
      resetN     => resetN,
      write_din  => write_din,
      t1         => t1,
      eoc        => eoc,
      te         => te,
      tx_busy    => tx_busy,
      ena_load   => ena_load,
      ena_shift  => ena_shift,
      ena_dcount => ena_dcount,
      clr_dcount => clr_dcount,
      clr_tx     => clr_tx,
      set_tx     => set_tx,
      ena_tx     => ena_tx
    );

  u_timer : entity work.uart_timer
    port map (
      clk    => clk,
      resetN => resetN,
      te     => te,
      tcount => tcount,
      t1     => t1
    );

  u_cnt : entity work.bit_counter3
    port map (
      clk        => clk,
      resetN     => resetN,
      ena_dcount => ena_dcount,
      clr_dcount => clr_dcount,
      dcount     => dcount,
      eoc        => eoc
    );

  u_shift : entity work.shift_reg8
    port map (
      clk       => clk,
      resetN    => resetN,
      ena_load  => ena_load,
      ena_shift => ena_shift,
      din       => din,
      dint      => dint
    );

  u_txff : entity work.tx_ff
    port map (
      clk    => clk,
      resetN => resetN,
      clr_tx => clr_tx,
      set_tx => set_tx,
      ena_tx => ena_tx,
      tx_in  => dint(0),   -- LSB first
      tx     => tx
    );

end architecture;