library ieee;
use ieee.std_logic_1164.all;

entity de0_uart_tx is
  port (
    CLOCK_50 : in  std_logic;
    KEY      : in  std_logic_vector(2 downto 0);
    SW       : in  std_logic_vector(9 downto 0);
    LEDG     : out std_logic_vector(9 downto 0);

    HEX0S    : out std_logic_vector(6 downto 0); -- g..a, active-low
    HEX1S    : out std_logic_vector(6 downto 0); -- g..a, active-low

    UART_TXD : out std_logic
  );
end entity;

architecture rtl of de0_uart_tx is
  signal resetN    : std_logic;
  signal din       : std_logic_vector(7 downto 0);
  signal write_din : std_logic;

  signal tx_busy   : std_logic;
  signal tx_ready  : std_logic;
  signal tx_sig    : std_logic;

  signal k0_ff1, k0_ff2 : std_logic := '1';
  signal send_pulse     : std_logic := '0';

  signal seg0, seg1 : std_logic_vector(6 downto 0); -- abcdefg [6:0], active-low

  function hex7seg_abcdefg_active_low(n : std_logic_vector(3 downto 0)) return std_logic_vector is
    variable s : std_logic_vector(6 downto 0);
  begin
    case n is
      when "0000" => s := "1000000";
      when "0001" => s := "1111001";
      when "0010" => s := "0100100";
      when "0011" => s := "0110000";
      when "0100" => s := "0011001";
      when "0101" => s := "0010010";
      when "0110" => s := "0000010";
      when "0111" => s := "1111000";
      when "1000" => s := "0000000";
      when "1001" => s := "0010000";
      when "1010" => s := "0001000";
      when "1011" => s := "0000011";
      when "1100" => s := "1000110";
      when "1101" => s := "0100001";
      when "1110" => s := "0000110";
      when others => s := "0001110";
    end case;
    return s;
  end function;

begin
  resetN <= KEY(1);
  din    <= SW(7 downto 0);

  -- KEY0 press pulse (CLOCK_50 domain)
  process(CLOCK_50)
  begin
    if rising_edge(CLOCK_50) then
      k0_ff1 <= KEY(0);
      k0_ff2 <= k0_ff1;
      if (k0_ff2 = '1' and k0_ff1 = '0') then
        send_pulse <= '1';
      else
        send_pulse <= '0';
      end if;
    end if;
  end process;

  tx_ready <= not tx_busy;

  -- send only when ready (single clock domain)
  write_din <= send_pulse and tx_ready;

  -- transmitter on CLOCK_50
  u_tx: entity work.transmitter
    port map (
      resetN    => resetN,
      clk       => CLOCK_50,
      write_din => write_din,
      din       => din,
      tx        => tx_sig,
      tx_busy   => tx_busy
    );

  UART_TXD <= tx_sig;

  -- LEDs
  LEDG(0) <= tx_ready;
  LEDG(1) <= tx_sig;
  LEDG(2) <= SW(0);
  LEDG(3) <= SW(1);
  LEDG(4) <= SW(2);
  LEDG(5) <= SW(3);
  LEDG(6) <= SW(4);
  LEDG(7) <= SW(5);
  LEDG(8) <= SW(6);
  LEDG(9) <= SW(7);

  -- 7-seg (HEX1 high nibble, HEX0 low nibble)
  seg0 <= hex7seg_abcdefg_active_low(din(3 downto 0));
  seg1 <= hex7seg_abcdefg_active_low(din(7 downto 4));

  -- abcdefg -> gfedcba for HEXxS[0]=g..[6]=a
  HEX0S <= seg0(0) & seg0(1) & seg0(2) & seg0(3) & seg0(4) & seg0(5) & seg0(6);
  HEX1S <= seg1(0) & seg1(1) & seg1(2) & seg1(3) & seg1(4) & seg1(5) & seg1(6);

end architecture;