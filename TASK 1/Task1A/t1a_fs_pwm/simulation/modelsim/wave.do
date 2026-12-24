onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb/clk_50MHz
add wave -noupdate /tb/reset_n
add wave -noupdate /tb/pulse_width
add wave -noupdate /tb/clk_5MHz
add wave -noupdate /tb/clk_500Hz
add wave -noupdate /tb/pwm_signal
add wave -noupdate /tb/clk_50MHz
add wave -noupdate /tb/reset_n
add wave -noupdate /tb/pulse_width
add wave -noupdate /tb/clk_5MHz
add wave -noupdate /tb/clk_500Hz
add wave -noupdate /tb/pwm_signal
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {4998436327 ps} 0}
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
configure wave -timelineunits ps
update
WaveRestoreZoom {4998185120 ps} {5000095520 ps}
