@echo off
set xv_path=D:\\Xilinx_Vivado\\Vivado\\2016.1\\bin
call %xv_path%/xelab  -wto 2eb0b2d390d4466a848e33a7174f7ed6 -m64 --debug typical --relax --mt 2 -L xil_defaultlib -L secureip --snapshot tb_1531_behav xil_defaultlib.tb_1531 -log elaborate.log
if "%errorlevel%"=="0" goto SUCCESS
if "%errorlevel%"=="1" goto END
:END
exit 1
:SUCCESS
exit 0
