-- Registrador Morse: SIPO de 7 bits com bit marcador.
-- Comeca em 0000001; a cada simbolo desloca para a esquerda e insere
-- bit_in (0 = ponto, 1 = traco). O 1 mais a esquerda marca o inicio da
-- sequencia, entao cada codigo Morse gera um endereco unico da ROM.
-- Exemplo: A (.-) -> 0000001 -> 0000010 -> 0000101 = endereco 5.

library ieee;
use ieee.std_logic_1164.all;

entity reg_morse is
    port (
        clk     : in  std_logic;
        limpa   : in  std_logic;                     -- volta a 0000001 (tem prioridade)
        desloca : in  std_logic;                     -- pulso: guarda um simbolo
        bit_in  : in  std_logic;                     -- 0 = ponto, 1 = traco
        codigo  : out std_logic_vector(6 downto 0);  -- endereco da ROM
        vazio   : out std_logic                      -- 1 = nenhum simbolo
    );
end entity reg_morse;

architecture rtl of reg_morse is

    signal r : std_logic_vector(6 downto 0) := "0000001";

begin

    process (clk)
    begin
        if rising_edge(clk) then
            if limpa = '1' then
                r <= "0000001";
            elsif desloca = '1' then
                -- 7o simbolo (marcador ja no bit 6) ou ja invalido:
                -- vai para 0000000, endereco do padrao de erro
                if r(6) = '1' or r = "0000000" then
                    r <= "0000000";
                else
                    r <= r(5 downto 0) & bit_in;
                end if;
            end if;
        end if;
    end process;

    codigo <= r;
    vazio  <= '1' when r = "0000001" else '0';       -- so o marcador

end architecture rtl;
