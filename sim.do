vlib work
vcom -93 div_clk.vhd detector_borda.vhd medidor_tempo.vhd reg_morse.vhd rom_morse.vhd buffer_display.vhd morse_top.vhd tb_morse.vhd
vsim -L altera_mf work.tb_morse

add wave -divider entrada
add wave /tb_morse/KEY
add wave /tb_morse/SW
add wave /tb_morse/dut/pressed
add wave /tb_morse/dut/soltou
add wave /tb_morse/dut/eh_traco
add wave -divider reg_morse
add wave -radix binary /tb_morse/dut/codigo
add wave /tb_morse/dut/vazio
add wave -divider controle
add wave /tb_morse/dut/ev_letra
add wave /tb_morse/dut/ev_palavra
add wave /tb_morse/dut/fim_letra
add wave /tb_morse/dut/pendente
add wave /tb_morse/dut/p1
add wave /tb_morse/dut/p2
add wave -radix unsigned /tb_morse/dut/codigo_lat
add wave -radix hex /tb_morse/dut/rom_q
add wave /tb_morse/dut/push
add wave -divider displays
add wave -radix hex /tb_morse/HEX0
add wave -radix hex /tb_morse/HEX1
add wave -radix hex /tb_morse/HEX2
add wave -radix hex /tb_morse/HEX3

run -all
wave zoom full
