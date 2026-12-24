transcript on
if {[file exists gate_work]} {
	vdel -lib gate_work -all
}
vlib gate_work
vmap work gate_work

vlog -vlog01compat -work work +incdir+. {t1a_fs_pwm.vo}

vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/test {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/test/tb.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/t1a_fs_pwm.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/frequency_scaling.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/pwm_generator.v}

vsim -t 1ps -L altera_ver -L cycloneive_ver -L gate_work -L work -voptargs="+acc"  tb

add wave *
view structure
view signals
run -all
