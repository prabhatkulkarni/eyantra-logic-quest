transcript on
if {[file exists rtl_work]} {
	vdel -lib rtl_work -all
}
vlib rtl_work
vmap work rtl_work

vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/eYRC_26-27_Logic-Quest/Task_2/lq_6900_task2a/t2a_spi/code {/home/prabhat-kulkarni/Project/FPGA/eYRC_26-27_Logic-Quest/Task_2/lq_6900_task2a/t2a_spi/code/t2a_spi.v}

vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/eYRC_26-27_Logic-Quest/Task_2/lq_6900_task2a/t2a_spi/.test {/home/prabhat-kulkarni/Project/FPGA/eYRC_26-27_Logic-Quest/Task_2/lq_6900_task2a/t2a_spi/.test/tb.v}
vlog -vlog01compat -work work +incdir+/home/prabhat-kulkarni/Project/FPGA/eYRC_26-27_Logic-Quest/Task_2/lq_6900_task2a/t2a_spi/code {/home/prabhat-kulkarni/Project/FPGA/eYRC_26-27_Logic-Quest/Task_2/lq_6900_task2a/t2a_spi/code/t2a_spi.v}

vsim -t 1ps -L altera_ver -L lpm_ver -L sgate_ver -L altera_mf_ver -L altera_lnsim_ver -L cycloneive_ver -L rtl_work -L work -voptargs="+acc"  tb

add wave *
view structure
view signals
run 12 us
