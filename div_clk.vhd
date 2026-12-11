-- Base de tempo: gera um pulso 'tick' de 1 ciclo a cada DIV ciclos de clk.
-- Com clk = 50 MHz e DIV = 50000, tick ocorre a cada 1 ms.
-- O tick e usado como clock-enable; nao e um clock derivado.

library ieee;
use ieee.std_logic_1164.all;

entity div_clk is
    generic (
        DIV : integer := 50000
    );
    port (
        clk  : in  std_logic;
        tick : out std_logic
    );
end entity div_clk;

architecture rtl of div_clk is

    signal cnt : integer range 0 to DIV-1 := 0;
    signal t   : std_logic := '0';

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if cnt = DIV-1 then
                cnt <= 0;
                t   <= '1';           -- fim da contagem: pulso de 1 ciclo
            else
                cnt <= cnt + 1;
                t   <= '0';
            end if;
        end if;
    end process;

    tick <= t;

end architecture rtl;
