transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/pwm_generator.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/frequency_scaling.v}

vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/test {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/test/tb.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/t1a_fs_pwm.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/frequency_scaling.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code {/home/prabhat-kulkarni/Project/FPGA/lq_6900_task1a/code/pwm_generator.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneive_ver -L rtl_work -L work -voptargs="+acc"  tb

add wave *
view structure
view signals
run -all
