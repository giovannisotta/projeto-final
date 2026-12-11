-- Medidor de tempo: contador de N bits que conta ticks (1 ms) enquanto en = 1.
-- en = 0 zera a contagem. Satura no valor maximo em vez de voltar a zero,
-- para que um toque ou uma pausa muito longos nao sejam mal interpretados.

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity medidor_tempo is
    generic (
        N : integer := 12                        -- 12 bits: ate 4095 ms
    );
    port (
        clk  : in  std_logic;
        tick : in  std_logic;                    -- habilitacao de 1 ms
        en   : in  std_logic;                    -- 1 = contando, 0 = zerado
        cnt  : out unsigned(N-1 downto 0)        -- tempo medido em ms
    );
end entity medidor_tempo;

architecture rtl of medidor_tempo is

    constant MAXV : unsigned(N-1 downto 0) := (others => '1');

    signal c : unsigned(N-1 downto 0) := (others => '0');

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if en = '0' then
                c <= (others => '0');
            elsif tick = '1' and c /= MAXV then  -- para no maximo (saturacao)
                c <= c + 1;
            end if;
        end if;
    end process;

    cnt <= c;

end architecture rtl;
