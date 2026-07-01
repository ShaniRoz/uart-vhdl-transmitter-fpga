package uart_constants is
   constant clockfreq  : integer := 50000000;
   constant baud       : integer := 115200;
   constant t1_count   : integer := clockfreq / baud ; -- 434
   constant t2_count   : integer := t1_count / 2     ; -- 217 (לא חובה כאן)
end uart_constants;