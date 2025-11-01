@echo off
set xv_path=D:\\Xilinx_Vivado\\Vivado\\2016.1\\bin
call %xv_path%/xsim tb_1531_behav -key {Behavioral:sim_1:Functional:tb_1531} -tclbatch tb_1531.tcl -log simulate.log
if "%errorlevel%"=="0" goto SUCCESS
if "%errorlevel%"=="1" goto END
:END
exit 1
:SUCCESS
exit 0
