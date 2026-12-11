-- Buffer dos 6 displays: fila de 6 registradores de 8 bits.
-- A cada push, todos deslocam uma posicao para a esquerda (HEX0 -> HEX5)
-- e 'dado' entra em HEX0. limpa apaga todos (FF = segmentos apagados).

library ieee;
use ieee.std_logic_1164.all;

entity buffer_display is
    port (
        clk   : in  std_logic;
        limpa : in  std_logic;
        push  : in  std_logic;
        dado  : in  std_logic_vector(7 downto 0);
        HEX0  : out std_logic_vector(7 downto 0);
        HEX1  : out std_logic_vector(7 downto 0);
        HEX2  : out std_logic_vector(7 downto 0);
        HEX3  : out std_logic_vector(7 downto 0);
        HEX4  : out std_logic_vector(7 downto 0);
        HEX5  : out std_logic_vector(7 downto 0)
    );
end entity buffer_display;

architecture rtl of buffer_display is

    type t_buf is array (0 to 5) of std_logic_vector(7 downto 0);

    signal b : t_buf := (others => x"FF");   -- comeca com tudo apagado

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if limpa = '1' then
                b <= (others => x"FF");
            elsif push = '1' then
                for i in 5 downto 1 loop
                    b(i) <= b(i-1);          -- desloca para a esquerda
                end loop;
                b(0) <= dado;                -- caractere novo em HEX0
            end if;
        end if;
    end process;

    HEX0 <= b(0);
    HEX1 <= b(1);
    HEX2 <= b(2);
    HEX3 <= b(3);
    HEX4 <= b(4);
    HEX5 <= b(5);

end architecture rtl;
