library ieee;
use ieee.std_logic_1164.all;

entity tx_fsm is
  port (
    clk        : in  std_logic;
    resetN     : in  std_logic;
    write_din  : in  std_logic;
    t1         : in  std_logic;
    eoc        : in  std_logic;

    -- control outputs
    te         : out std_logic;
    tx_busy    : out std_logic;

    ena_load   : out std_logic;
    ena_shift  : out std_logic;

    ena_dcount : out std_logic;
    clr_dcount : out std_logic;

    clr_tx     : out std_logic;
    set_tx     : out std_logic;
    ena_tx     : out std_logic
  );
end entity;

architecture rtl of tx_fsm is
  type state_t is (
    idle,
    write_din_start,
    clear_timer,
    write_din_data,
    test_eoc,
    shift_count,
    write_din_stop
  );

  signal ps, ns : state_t := idle;
begin
  -- state register
  process(clk, resetN)
  begin
    if resetN = '0' then
      ps <= idle;
    elsif rising_edge(clk) then
      ps <= ns;
    end if;
  end process;

  -- next-state
  process(ps, write_din, t1, eoc)
  begin
    ns <= ps;
    case ps is
      when idle =>
        if write_din = '1' then
          ns <= write_din_start;
        end if;

      when write_din_start =>
        if t1 = '1' then
          ns <= clear_timer;
        end if;

      when clear_timer =>
        ns <= write_din_data;

      when write_din_data =>
        if t1 = '1' then
          ns <= test_eoc;
        end if;

      when test_eoc =>
        if eoc = '1' then
          ns <= write_din_stop;
        else
          ns <= shift_count;
        end if;

      when shift_count =>
        ns <= write_din_data;

      when write_din_stop =>
        if t1 = '1' then
          ns <= idle;
        end if;
    end case;
  end process;

  -- outputs (Moore)
  process(ps)
  begin
    -- defaults
    te         <= '0';
    ena_load   <= '0';
    ena_shift  <= '0';
    ena_dcount <= '0';
    clr_dcount <= '0';
    clr_tx     <= '0';
    set_tx     <= '0';
    ena_tx     <= '0';

    case ps is
      when idle =>
        set_tx     <= '1';   -- keep line idle high
        ena_load   <= '1';   -- continuously sample switches (OK)
        clr_dcount <= '1';
        te         <= '0';

      when write_din_start =>
        te     <= '1';
        clr_tx <= '1';       -- start bit (0)

      when clear_timer =>
        te <= '0';           -- force timer reset for 1 clk

      when write_din_data =>
        te     <= '1';
        ena_tx <= '1';       -- output data bit (dint(0))

      when test_eoc =>
        te <= '1';           -- keep timing running

      when shift_count =>
        te         <= '1';
        ena_shift  <= '1';
        ena_dcount <= '1';

      when write_din_stop =>
        te     <= '1';
        set_tx <= '1';       -- stop bit (1)
    end case;
  end process;

  -- busy flag: 0 only in idle
  tx_busy <= '0' when ps = idle else '1';
end architecture;