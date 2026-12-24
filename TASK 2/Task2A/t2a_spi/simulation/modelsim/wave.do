onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb/clk_50MHz
add wave -noupdate /tb/reset_n
add wave -noupdate /tb/start
add wave -noupdate /tb/tx_data
add wave -noupdate /tb/miso_input
add wave -noupdate /tb/sclk_out
add wave -noupdate /tb/cs_out
add wave -noupdate /tb/mosi_output
add wave -noupdate /tb/rx_data
add wave -noupdate /tb/busy
add wave -noupdate /tb/expected_rx_data
add wave -noupdate /tb/mosi_shadow_reg
add wave -noupdate /tb/expected_sclk
add wave -noupdate /tb/sclk_gen_bit
add wave -noupdate /tb/error_count
add wave -noupdate /tb/fw
add wave -noupdate /tb/i
add wave -noupdate /tb/mosi_bit_idx
add wave -noupdate /tb/miso_bit_idx
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {11997390 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {11389401 ps} {12436857 ps}
