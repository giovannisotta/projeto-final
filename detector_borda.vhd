-- Detector de borda sincrono: transforma um nivel em pulsos de 1 ciclo.
-- subida  = 1 no ciclo em que x passa de 0 para 1
-- descida = 1 no ciclo em que x passa de 1 para 0
-- A entrada x deve ser sincrona com clk.

library ieee;
use ieee.std_logic_1164.all;

entity detector_borda is
    port (
        clk     : in  std_logic;
        x       : in  std_logic;
        subida  : out std_logic;
        descida : out std_logic
    );
end entity detector_borda;

architecture rtl of detector_borda is

    signal ant : std_logic := '0';    -- valor de x no ciclo anterior

begin

    process (clk)
    begin
        if rising_edge(clk) then
            ant <= x;
        end if;
    end process;

    subida  <= x and not ant;
    descida <= ant and not x;

end architecture rtl;
