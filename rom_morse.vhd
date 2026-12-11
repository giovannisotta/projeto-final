-- ROM 128x8 do decodificador: codigo Morse (7 bits) -> segmentos (8 bits).
-- Usa o bloco de memoria da FPGA (altsyncram), inicializado por rom_morse.mif.
-- Endereco registrado e saida nao registrada: o dado sai 1 ciclo apos o endereco.
-- Dado: DP g f e d c b a, ativo em 0. Exige o modo de configuracao com ERAM.

library ieee;
use ieee.std_logic_1164.all;

library altera_mf;
use altera_mf.altera_mf_components.all;

entity rom_morse is
    port (
        clk      : in  std_logic;
        endereco : in  std_logic_vector(6 downto 0);
        q        : out std_logic_vector(7 downto 0)
    );
end entity rom_morse;

architecture rtl of rom_morse is
begin

    u_rom : altsyncram
        generic map (
            operation_mode         => "ROM",
            width_a                => 8,                 -- 8 bits por palavra
            widthad_a              => 7,                 -- 7 bits de endereco
            numwords_a             => 128,               -- 2^7 palavras
            init_file              => "rom_morse.mif",   -- conteudo da ROM
            outdata_reg_a          => "UNREGISTERED",    -- saida sem registrador extra
            address_aclr_a         => "NONE",
            outdata_aclr_a         => "NONE",
            clock_enable_input_a   => "BYPASS",
            clock_enable_output_a  => "BYPASS",
            intended_device_family => "MAX 10",
            lpm_hint               => "ENABLE_RUNTIME_MOD=NO",
            lpm_type               => "altsyncram"
        )
        port map (
            clock0    => clk,
            address_a => endereco,
            q_a       => q
        );

end architecture rtl;
