proc start_step { step } {
  set stopFile ".stop.rst"
  if {[file isfile .stop.rst]} {
    puts ""
    puts "*** Halting run - EA reset detected ***"
    puts ""
    puts ""
    return -code error
  }
  set beginFile ".$step.begin.rst"
  set platform "$::tcl_platform(platform)"
  set user "$::tcl_platform(user)"
  set pid [pid]
  set host ""
  if { [string equal $platform unix] } {
    if { [info exist ::env(HOSTNAME)] } {
      set host $::env(HOSTNAME)
    }
  } else {
    if { [info exist ::env(COMPUTERNAME)] } {
      set host $::env(COMPUTERNAME)
    }
  }
  set ch [open $beginFile w]
  puts $ch "<?xml version=\"1.0\"?>"
  puts $ch "<ProcessHandle Version=\"1\" Minor=\"0\">"
  puts $ch "    <Process Command=\".planAhead.\" Owner=\"$user\" Host=\"$host\" Pid=\"$pid\">"
  puts $ch "    </Process>"
  puts $ch "</ProcessHandle>"
  close $ch
}

proc end_step { step } {
  set endFile ".$step.end.rst"
  set ch [open $endFile w]
  close $ch
}

proc step_failed { step } {
  set endFile ".$step.error.rst"
  set ch [open $endFile w]
  close $ch
}

set_msg_config -id {HDL 9-1061} -limit 100000
set_msg_config -id {HDL 9-1654} -limit 100000

start_step init_design
set rc [catch {
  create_msg_db init_design.pb
  create_project -in_memory -part xc7a100tcsg324-1
  set_property board_part digilentinc.com:nexys4_ddr:part0:1.1 [current_project]
  set_property design_mode GateLvl [current_fileset]
  set_param project.singleFileAddWarning.threshold 0
  set_property webtalk.parent_dir {D:/TECHNICAL/Embedded_Systems/HARDWARE/FPGA/fpga-bootcamp/VHDL/Basic Projects/Basic VHDL Codes/fpga-from-zero/Arrow Oryx Arm CortexM0 CPU/Arm_Cortex_M0_CPU/Arm_Cortex_M0_CPU.cache/wt} [current_project]
  set_property parent.project_path {D:/TECHNICAL/Embedded_Systems/HARDWARE/FPGA/fpga-bootcamp/VHDL/Basic Projects/Basic VHDL Codes/fpga-from-zero/Arrow Oryx Arm CortexM0 CPU/Arm_Cortex_M0_CPU/Arm_Cortex_M0_CPU.xpr} [current_project]
  set_property ip_repo_paths {{d:/TECHNICAL/Embedded_Systems/HARDWARE/FPGA/fpga-bootcamp/VHDL/Basic Projects/Basic VHDL Codes/fpga-from-zero/Arrow Oryx Arm CortexM0 CPU/Arm_Cortex_M0_CPU/Arm_Cortex_M0_CPU.cache/ip}} [current_project]
  set_property ip_output_repo {{d:/TECHNICAL/Embedded_Systems/HARDWARE/FPGA/fpga-bootcamp/VHDL/Basic Projects/Basic VHDL Codes/fpga-from-zero/Arrow Oryx Arm CortexM0 CPU/Arm_Cortex_M0_CPU/Arm_Cortex_M0_CPU.cache/ip}} [current_project]
  add_files -quiet {{D:/TECHNICAL/Embedded_Systems/HARDWARE/FPGA/fpga-bootcamp/VHDL/Basic Projects/Basic VHDL Codes/fpga-from-zero/Arrow Oryx Arm CortexM0 CPU/Arm_Cortex_M0_CPU/Arm_Cortex_M0_CPU.runs/synth_1/top_1531.dcp}}
  read_xdc {{D:/TECHNICAL/Embedded_Systems/HARDWARE/FPGA/fpga-bootcamp/VHDL/Basic Projects/Basic VHDL Codes/fpga-from-zero/Arrow Oryx Arm CortexM0 CPU/Arm_Cortex_M0_CPU/Arm_Cortex_M0_CPU.srcs/constrs_1/imports/Downloads/Nexys-4-DDR-Master.xdc}}
  link_design -top top_1531 -part xc7a100tcsg324-1
  write_hwdef -file top_1531.hwdef
  close_msg_db -file init_design.pb
} RESULT]
if {$rc} {
  step_failed init_design
  return -code error $RESULT
} else {
  end_step init_design
}

start_step opt_design
set rc [catch {
  create_msg_db opt_design.pb
  opt_design 
  write_checkpoint -force top_1531_opt.dcp
  report_drc -file top_1531_drc_opted.rpt
  close_msg_db -file opt_design.pb
} RESULT]
if {$rc} {
  step_failed opt_design
  return -code error $RESULT
} else {
  end_step opt_design
}

start_step place_design
set rc [catch {
  create_msg_db place_design.pb
  implement_debug_core 
  place_design 
  write_checkpoint -force top_1531_placed.dcp
  report_io -file top_1531_io_placed.rpt
  report_utilization -file top_1531_utilization_placed.rpt -pb top_1531_utilization_placed.pb
  report_control_sets -verbose -file top_1531_control_sets_placed.rpt
  close_msg_db -file place_design.pb
} RESULT]
if {$rc} {
  step_failed place_design
  return -code error $RESULT
} else {
  end_step place_design
}

start_step route_design
set rc [catch {
  create_msg_db route_design.pb
  route_design 
  write_checkpoint -force top_1531_routed.dcp
  report_drc -file top_1531_drc_routed.rpt -pb top_1531_drc_routed.pb
  report_timing_summary -warn_on_violation -max_paths 10 -file top_1531_timing_summary_routed.rpt -rpx top_1531_timing_summary_routed.rpx
  report_power -file top_1531_power_routed.rpt -pb top_1531_power_summary_routed.pb -rpx top_1531_power_routed.rpx
  report_route_status -file top_1531_route_status.rpt -pb top_1531_route_status.pb
  report_clock_utilization -file top_1531_clock_utilization_routed.rpt
  close_msg_db -file route_design.pb
} RESULT]
if {$rc} {
  step_failed route_design
  return -code error $RESULT
} else {
  end_step route_design
}

start_step write_bitstream
set rc [catch {
  create_msg_db write_bitstream.pb
  catch { write_mem_info -force top_1531.mmi }
  write_bitstream -force top_1531.bit 
  catch { write_sysdef -hwdef top_1531.hwdef -bitfile top_1531.bit -meminfo top_1531.mmi -file top_1531.sysdef }
  catch {write_debug_probes -quiet -force debug_nets}
  close_msg_db -file write_bitstream.pb
} RESULT]
if {$rc} {
  step_failed write_bitstream
  return -code error $RESULT
} else {
  end_step write_bitstream
}

