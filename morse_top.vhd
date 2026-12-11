-- Topo do decodificador Morse na DE10-Lite.
-- KEY0: tecla Morse | KEY1: limpa | SW1-SW0: velocidade | SW2: espaco automatico
-- Todo o circuito roda em clk_50; a base de 1 ms entra como clock-enable (tick).

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity morse_top is
    generic (
        DIV : integer := 50000                       -- 50 MHz / 50000 = 1 kHz (usar valor pequeno na simulacao)
    );
    port (
        clk_50 : in  std_logic;                      -- clock da placa, 50 MHz
        KEY    : in  std_logic_vector(1 downto 0);   -- botoes, ativos em 0
        SW     : in  std_logic_vector(9 downto 0);   -- chaves
        LEDR   : out std_logic_vector(9 downto 0);   -- LEDs de depuracao
        HEX0   : out std_logic_vector(7 downto 0);   -- displays: DP g f e d c b a, ativos em 0
        HEX1   : out std_logic_vector(7 downto 0);
        HEX2   : out std_logic_vector(7 downto 0);
        HEX3   : out std_logic_vector(7 downto 0);
        HEX4   : out std_logic_vector(7 downto 0);
        HEX5   : out std_logic_vector(7 downto 0)
    );
end entity morse_top;

architecture rtl of morse_top is

    -- base de tempo e entradas sincronizadas
    signal tick        : std_logic;                  -- pulso de 1 ciclo a cada 1 ms
    signal k0a, k0b    : std_logic := '1';           -- sincronizador do KEY0 (2 FF)
    signal k1a, k1b    : std_logic := '1';           -- sincronizador do KEY1 (2 FF)
    signal pressed     : std_logic;                  -- 1 = KEY0 apertado
    signal solto       : std_logic;                  -- 1 = KEY0 solto
    signal limpa       : std_logic;                  -- 1 = KEY1 apertado (limpa tudo)
    signal soltou      : std_logic;                  -- pulso: KEY0 acabou de ser solto

    -- medicao de tempo (em ms)
    signal t_press     : unsigned(11 downto 0);      -- tempo com o botao apertado
    signal t_gap       : unsigned(11 downto 0);      -- tempo com o botao solto
    signal t_unid      : unsigned(11 downto 0);      -- unidade T escolhida nas chaves
    signal lim_traco   : unsigned(11 downto 0);      -- 2T: limite de traco e de fim de letra
    signal lim_palavra : unsigned(11 downto 0);      -- 5T: limite de fim de palavra

    -- resultados das comparacoes (niveis) e eventos (pulsos)
    signal eh_traco    : std_logic;                  -- nivel: toque atual ja e traco
    signal gap_letra   : std_logic;                  -- nivel: pausa >= 2T
    signal gap_palavra : std_logic;                  -- nivel: pausa >= 5T
    signal ev_letra    : std_logic;                  -- pulso: pausa acabou de atingir 2T
    signal ev_palavra  : std_logic;                  -- pulso: pausa acabou de atingir 5T

    -- registrador Morse
    signal limpa_reg   : std_logic;                  -- zera o reg_morse
    signal codigo      : std_logic_vector(6 downto 0);  -- endereco sendo montado
    signal codigo_lat  : std_logic_vector(6 downto 0) := (others => '0');  -- endereco guardado p/ a ROM
    signal vazio       : std_logic;                  -- 1 = nenhum simbolo digitado

    -- controle
    signal fim_letra   : std_logic;                  -- pulso: letra valida terminou
    signal fim_palavra : std_logic;                  -- pulso: palavra terminou (com espaco ligado)
    signal tem_letra   : std_logic := '0';           -- houve letra desde o ultimo espaco
    signal p1, p2      : std_logic := '0';           -- fim_letra atrasado 1 e 2 ciclos
    signal pendente    : std_logic := '0';           -- ha um espaco esperando a proxima letra

    -- saida
    signal rom_q       : std_logic_vector(7 downto 0);  -- segmentos vindos da ROM
    signal dado        : std_logic_vector(7 downto 0);  -- byte que entra no display
    signal push        : std_logic;                  -- desloca os displays e insere 'dado'

begin

    -- base de tempo: tick a cada 1 ms (clock-enable, nao e um clock novo)
    u_div : entity work.div_clk
        generic map (DIV => DIV)
        port map (clk => clk_50, tick => tick);

    -- sincronizador: 2 flip-flops por botao para evitar metaestabilidade
    process (clk_50)
    begin
        if rising_edge(clk_50) then
            k0a <= KEY(0);
            k0b <= k0a;
            k1a <= KEY(1);
            k1b <= k1a;
        end if;
    end process;

    -- botoes sao ativos em 0: inverte para 1 = apertado
    pressed <= not k0b;
    limpa   <= not k1b;

    -- mux 4:1: unidade de tempo T (ms) escolhida por SW1-SW0
    with SW(1 downto 0) select
        t_unid <= to_unsigned(100, 12) when "00",
                  to_unsigned(150, 12) when "01",
                  to_unsigned(200, 12) when "10",
                  to_unsigned(300, 12) when others;

    lim_traco   <= shift_left(t_unid, 1);            -- 2T (deslocar n bits = multiplicar por 2^n)
    lim_palavra <= shift_left(t_unid, 2) + t_unid;   -- 5T = 4T + T

    solto <= not pressed;

    -- conta o tempo com o botao apertado (zera ao soltar)
    u_tpress : entity work.medidor_tempo
        port map (clk => clk_50, tick => tick, en => pressed, cnt => t_press);

    -- conta o tempo com o botao solto (zera ao apertar)
    u_tgap : entity work.medidor_tempo
        port map (clk => clk_50, tick => tick, en => solto, cnt => t_gap);

    -- comparadores
    eh_traco    <= '1' when t_press >= lim_traco   else '0';   -- ponto (0) ou traco (1)
    gap_letra   <= '1' when t_gap   >= lim_traco   else '0';   -- fim de letra
    gap_palavra <= '1' when t_gap   >= lim_palavra else '0';   -- fim de palavra

    -- descida de pressed: um pulso por toque (manda o reg_morse guardar o simbolo)
    u_borda_btn : entity work.detector_borda
        port map (clk => clk_50, x => pressed, subida => open, descida => soltou);

    -- subida de gap_letra: um pulso por pausa de letra
    u_borda_letra : entity work.detector_borda
        port map (clk => clk_50, x => gap_letra, subida => ev_letra, descida => open);

    -- subida de gap_palavra: um pulso por pausa de palavra
    u_borda_palavra : entity work.detector_borda
        port map (clk => clk_50, x => gap_palavra, subida => ev_palavra, descida => open);

    -- o registrador zera no fim de cada letra ou ao apertar KEY1
    limpa_reg <= ev_letra or limpa;

    -- SIPO com bit marcador: monta o endereco da ROM simbolo a simbolo
    u_reg : entity work.reg_morse
        port map (
            clk     => clk_50,
            limpa   => limpa_reg,
            desloca => soltou,
            bit_in  => eh_traco,
            codigo  => codigo,
            vazio   => vazio
        );

    -- so ha letra se pelo menos um simbolo foi digitado
    fim_letra   <= ev_letra and not vazio;
    -- so marca espaco se houve letra antes e se SW2 = 1
    fim_palavra <= ev_palavra and tem_letra and SW(2);

    -- logica de controle
    process (clk_50)
    begin
        if rising_edge(clk_50) then
            -- atraso de 2 ciclos: casa o comando com a latencia da ROM
            -- (k: codigo_lat captura | k+1: ROM registra o endereco | k+2: dado valido)
            p1 <= fim_letra;
            p2 <= p1;

            -- guarda o codigo antes de o reg_morse ser zerado na mesma borda
            if fim_letra = '1' then
                codigo_lat <= codigo;
            end if;

            -- tem_letra: evita espaco sem letra antes
            if limpa = '1' then
                tem_letra <= '0';
            elsif fim_letra = '1' then
                tem_letra <= '1';
            elsif fim_palavra = '1' then
                tem_letra <= '0';
            end if;

            -- pendente: o espaco so entra antes da proxima letra,
            -- para a ultima letra digitada ficar parada em HEX0
            if limpa = '1' then
                pendente <= '0';
            elsif fim_palavra = '1' then
                pendente <= '1';
            elsif p1 = '1' then
                pendente <= '0';          -- espaco consumido neste ciclo
            end if;
        end if;
    end process;

    -- ROM 128x8: codigo Morse -> segmentos
    u_rom : entity work.rom_morse
        port map (clk => clk_50, endereco => codigo_lat, q => rom_q);

    -- p1 (com pendente): insere espaco | p2: insere a letra
    push <= p2 or (p1 and pendente);
    -- mux 2:1: letra da ROM ou display apagado (espaco)
    dado <= rom_q when p2 = '1' else x"FF";

    -- fila dos 6 displays: caractere novo entra em HEX0
    u_buf : entity work.buffer_display
        port map (
            clk   => clk_50,
            limpa => limpa,
            push  => push,
            dado  => dado,
            HEX0  => HEX0,
            HEX1  => HEX1,
            HEX2  => HEX2,
            HEX3  => HEX3,
            HEX4  => HEX4,
            HEX5  => HEX5
        );

    -- depuracao
    LEDR(0)          <= pressed;                     -- botao apertado
    LEDR(1)          <= pressed and eh_traco;        -- toque atual ja virou traco
    LEDR(2)          <= '0';
    LEDR(9 downto 3) <= codigo;                      -- conteudo do reg_morse (LEDR3 = marcador)

end architecture rtl;
