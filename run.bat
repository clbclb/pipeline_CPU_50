@echo off
iverilog -g2012 -I E:/cpu_design/lab6/lab6.srcs/sources_1/new -s mips_tb -f files.f -o simv
vvp simv > mips.out