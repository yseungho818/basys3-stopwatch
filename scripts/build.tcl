# Recreates the Vivado project from the repo sources and builds the bitstream.
# Usage (Vivado Tcl Console):  source <path-to-repo>/scripts/build.tcl

set repo_dir [file normalize [file join [file dirname [info script]] ..]]

create_project stopwatch $repo_dir/build/stopwatch -part xc7a35tcpg236-1 -force

add_files -norecurse [glob $repo_dir/rtl/*.sv]
add_files -fileset constrs_1 -norecurse $repo_dir/constraints/basys3.xdc
add_files -fileset sim_1 -norecurse [glob $repo_dir/tb/*.sv]

set_property top top [current_fileset]
set_property top tb_time_counter [get_filesets sim_1]
update_compile_order -fileset sources_1

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1

puts "Bitstream: $repo_dir/build/stopwatch/stopwatch.runs/impl_1/top.bit"
