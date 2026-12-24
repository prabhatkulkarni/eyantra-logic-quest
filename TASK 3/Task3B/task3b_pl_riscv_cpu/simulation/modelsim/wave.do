onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /tb/clk
add wave -noupdate /tb/reset
add wave -noupdate /tb/Ext_MemWrite
add wave -noupdate /tb/Ext_WriteData
add wave -noupdate /tb/Ext_DataAdr
add wave -noupdate /tb/WriteData
add wave -noupdate /tb/DataAdr
add wave -noupdate /tb/ReadData
add wave -noupdate /tb/MemWrite
add wave -noupdate /tb/PCW
add wave -noupdate /tb/Result
add wave -noupdate /tb/DataAdrW
add wave -noupdate /tb/WriteDataW
add wave -noupdate /tb/restart
add wave -noupdate /tb/error_count
add wave -noupdate /tb/cycles
add wave -noupdate /tb/run
add wave -noupdate /tb/fw
add wave -noupdate /tb/fd
add wave -noupdate /tb/i
add wave -noupdate /tb/num_values
add wave -noupdate /tb/j
add wave -noupdate /tb/num_next
add wave -noupdate /tb/running
add wave -noupdate /tb/code_dir
add wave -noupdate /tb/file_name
add wave -noupdate /tb/is_encrypted
add wave -noupdate /tb/current_node
add wave -noupdate /tb/next_node
add wave -noupdate /tb/enc_block
add wave -noupdate /tb/known
add wave -noupdate /tb/known_plain
add wave -noupdate /tb/exp_done
add wave -noupdate /tb/exp_pickup
add wave -noupdate /tb/exp_drop
add wave -noupdate /tb/exp_message
add wave -noupdate /tb/cpu_message
add wave -noupdate /tb/cpu_is_encrypted
add wave -noupdate /tb/cpu_next_node
add wave -noupdate /tb/cpu_current_node
add wave -noupdate /tb/run2_from
add wave -noupdate /tb/run2_to
add wave -noupdate /tb/start_run2
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ps} 0}
quietly wave cursor active 0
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
WaveRestoreZoom {1621214050 ps} {1621215050 ps}
