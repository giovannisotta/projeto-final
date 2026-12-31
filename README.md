# Projeto final: decodificador de código Morse

Você digita Morse em um botão e as letras aparecem nos displays. Feito em VHDL, na DE10-Lite.

- `KEY0`: tecla Morse
- `KEY1`: limpa tudo
- `SW1-SW0`: velocidade, tempo T de 100, 150, 200 ou 300 ms
- `SW2`: espaço automático entre palavras

Segurar menos de 2T é ponto; 2T ou mais é traço. Soltar por 2T termina a letra e por 5T a palavra.

O código vira um endereço da `rom_morse`, que já devolve o desenho da letra no display.
Abrir `projeto-final.qpf`. O topo é `morse_top.vhd`.
