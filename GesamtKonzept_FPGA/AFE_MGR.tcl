#*****************************************************************************************
# Vivado (TM) v2019.1 (64-bit)
#
# AFE_MGR.tcl: Tcl script for re-creating project 'AFE_MGR'
#
# IP Build 2548770 on Fri May 24 18:01:18 MDT 2019
#
# This file contains the Vivado Tcl commands for re-creating the project to the state*
# when this script was generated. In order to re-create the project, please source this
# file in the Vivado Tcl Shell.
#
# * Note that the runs in the created project will be configured the same way as the
#   original project, however they will not be launched automatically. To regenerate the
#   run results please launch the synthesis/implementation runs as needed.
#
#*****************************************************************************************
# Set the reference directory for source file relative paths (by default the value is script directory path)
set origin_dir [file dirname [info script]]

# Use origin directory path location variable, if specified in the tcl shell
if { [info exists ::origin_dir_loc] } {
  set origin_dir $::origin_dir_loc
}

# Set the project name
set _xil_proj_name_ "AFE_MGR"

# Use project name variable, if specified in the tcl shell
if { [info exists ::user_project_name] } {
  set _xil_proj_name_ $::user_project_name
}

variable script_file
set script_file "AFE_MGR.tcl"

# Help information for this script
proc print_help {} {
  variable script_file
  puts "\nDescription:"
  puts "Recreate a Vivado project from this script. The created project will be"
  puts "functionally equivalent to the original project for which this script was"
  puts "generated. The script contains commands for creating a project, filesets,"
  puts "runs, adding/importing sources and setting properties on various objects.\n"
  puts "Syntax:"
  puts "$script_file"
  puts "$script_file -tclargs \[--origin_dir <path>\]"
  puts "$script_file -tclargs \[--project_name <name>\]"
  puts "$script_file -tclargs \[--help\]\n"
  puts "Usage:"
  puts "Name                   Description"
  puts "-------------------------------------------------------------------------"
  puts "\[--origin_dir <path>\]  Determine source file paths wrt this path. Default"
  puts "                       origin_dir path value is \".\", otherwise, the value"
  puts "                       that was set with the \"-paths_relative_to\" switch"
  puts "                       when this script was generated.\n"
  puts "\[--project_name <name>\] Create project with the specified name. Default"
  puts "                       name is the name of the project from where this"
  puts "                       script was generated.\n"
  puts "\[--help\]               Print help information for this script"
  puts "-------------------------------------------------------------------------\n"
  exit 0
}

if { $::argc > 0 } {
  for {set i 0} {$i < $::argc} {incr i} {
    set option [string trim [lindex $::argv $i]]
    switch -regexp -- $option {
      "--origin_dir"   { incr i; set origin_dir [lindex $::argv $i] }
      "--project_name" { incr i; set _xil_proj_name_ [lindex $::argv $i] }
      "--help"         { print_help }
      default {
        if { [regexp {^-} $option] } {
          puts "ERROR: Unknown option '$option' specified, please type '$script_file -tclargs --help' for usage info.\n"
          return 1
        }
      }
    }
  }
}

# Set the directory path for the original project from where this script was exported
set orig_proj_dir "[file normalize "$origin_dir/vivado_project"]"

# Create project
create_project ${_xil_proj_name_} $origin_dir/vivado_project -part xc7a200tfbg676-2L -quiet -force

# Restore changes in project folder due to overwriting the folder when creating the project before:
# (Modified for this repo: calls the git executable directly from the project folder,
#  uses "sim_1/*" because "sim_1/" does not match any file as a git pathspec,
#  so it works with or without the EneSys vivado-git wrapper and from any working directory.)
set _cwd_before_restore [pwd]
cd $origin_dir
exec git restore vivado_project/*.xci vivado_project/*.srcs/sim_1/*
cd $_cwd_before_restore

# Set the directory path for the new project
set proj_dir [get_property directory [current_project]]

# Set project properties
set obj [current_project]
set_property -name "default_lib" -value "xil_defaultlib" -objects $obj
set_property -name "enable_vhdl_2008" -value "1" -objects $obj
set_property -name "ip_cache_permissions" -value "read write" -objects $obj
set_property -name "ip_output_repo" -value "$proj_dir/${_xil_proj_name_}.cache/ip" -objects $obj
set_property -name "mem.enable_memory_map_generation" -value "1" -objects $obj
set_property -name "part" -value "xc7a200tfbg676-2L" -objects $obj
set_property -name "sim.central_dir" -value "$proj_dir/${_xil_proj_name_}.ip_user_files" -objects $obj
set_property -name "sim.ip.auto_export_scripts" -value "1" -objects $obj
set_property -name "simulator_language" -value "VHDL" -objects $obj
set_property -name "target_language" -value "VHDL" -objects $obj
set_property -name "webtalk.activehdl_export_sim" -value "7" -objects $obj
set_property -name "webtalk.ies_export_sim" -value "7" -objects $obj
set_property -name "webtalk.modelsim_export_sim" -value "7" -objects $obj
set_property -name "webtalk.questa_export_sim" -value "7" -objects $obj
set_property -name "webtalk.riviera_export_sim" -value "7" -objects $obj
set_property -name "webtalk.vcs_export_sim" -value "7" -objects $obj
set_property -name "webtalk.xsim_export_sim" -value "7" -objects $obj
set_property -name "webtalk.xsim_launch_sim" -value "36" -objects $obj
set_property -name "xpm_libraries" -value "XPM_CDC" -objects $obj

# Create 'sources_1' fileset (if not found)
if {[string equal [get_filesets -quiet sources_1] ""]} {
  create_fileset -srcset sources_1
}

# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
set files [list \
 [file normalize "${origin_dir}/../enesys/VHDL/packages/fixed_pkg_2008.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/packages/EigeneTypen_pkg.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/ADC/ADC_interface.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/_Main_Strukturen/AFE/AFE_MGR/AFE_main.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/AND_Gatter.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/ANF/ANF.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/AWU.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/ActiveDamping.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Addition_Winkel.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Regler_U_ZK/Begrenzung_Einachsig.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/ANF/Bestimme_ANF_Ausgang.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Bilde_Betrag_Complex.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/CO/CO.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/Clarke.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/Clarke_Inverse.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Counter_0_to_5.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Reglerstrukturen/AFE/Struktur_HN/CtrlSys_HN_MAJG_U_ZK_Limiter.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Reglerstrukturen/AFE/Struktur_UN/Ctrl_UN_GFC_Interface.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/DI/DI_Trapez_24_24_48.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/CO/DI_mod_pm_pi_24_24_48.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/DQ_Transformationen.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Debug/AFE/Debug_Contr_Netz_MGR.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Debug/AFE/Debug_Messsign_main.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/ANF/Differenz_ANF.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Kommunikation/DigOut_BUS_2StBit.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/EPLL.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Entkopplung_Netz_Strom_in_Umrichter.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Fehlerautomat/AFE/Failure_Detection_variabel_AFE.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Fehlerautomat/AFE/Failure_Storage_AFE.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PWM/PWM_2L/Freigabe_PWM_2L.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/CO/Frequenzabweichung.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Reglerstrukturen/AFE/Gesamtregler_HN_U_ZK_UN_MGR.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/I_Dreieck_transf.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/KS_Orientierung.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/KS_Rotation.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/LF/LF.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/LF/LF_Produkte.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/Medianfilter_Eingaenge.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/Medianrauschfilter_Digital.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Mehrgroessenregler_I_WR.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/ANF/Mischer_ANF.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/PD/Mischer_PD.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Multiport_Reglergain.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/PD/PD.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/PI_Regler.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Regler_U_ZK/PI_Regler_Kleine_Reglerpar.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/PLL_Structure/PLL_AFE_Structure.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/PLL_locked_pipeline.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PWM/PWM_2L/PWM_2L_Generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PWM/Shared/PWM_BlankingTime.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PWM/Shared/PWM_BlankingTime_S6.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PWM/PWM_2L/PWM_Comparator_2L_MAJG.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PWM/PWM_2L/PWM_TriangleGenerator_2L_Generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/CO/Phasenintegrator_CO.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/Pos_Seq_Extraction.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/Quadrierer_Generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/DQ_Stromregler/Regler_Strom_Netz_dq_HN.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Regler_U_ZK/Regler_ZK_Spannung.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Reset_Trigger_logic_V2.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/ANF/Rueckkopplung_ANF.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/Rueckkopplung_cos_sin.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/SR_Latch/SR_latch_sum_11.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/SR_Latch/SR_latch_sum_16.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/SR_Latch/SR_latch_sum_2.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/SR_Latch/SR_latch_sum_3.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/SR_Latch/SR_latch_sum_8.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/SVEPLL.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/Sample_Hold.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/Sample_Hold_one_Comp.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/Signaltransformationen/Signaltransformationen_AFE.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Sollwertgenerator_main.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Regler_U_ZK/Strombegrenzung_Pythagoras.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Regler_U_ZK/Stromsollwertbegrenzung.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Sum_AD_Contr.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/Tiefpass/Tiefpass_generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/Tiefpass/Tiefpass_generic_Initialisierung_Variabel.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/U_star_transf.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/VIO/AFE/VIO_MAJG_Control_Par_HN.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/VIO/AFE/VIO_interface_Control_Par_MGR.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/VIO/AFE/VIO_interface_Set_Limit_Values_FD.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Watchdog/Watchdog.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/ANF/Zustandsautomat_ANF.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/Zustandsautomat_EPLL.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/Zustandsautomat_SVEPLL.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Zustandsautomat/AFE_2L/Zustandsautomat_HN_U_ZK_Regler/Zustandsautomat_Structure_HN_U_ZK.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Zustandsautomat/AFE_2L/Zustandsautomat_HN_U_ZK_Regler/Zustandsautomat_Vorverarb_HN_U_ZK.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Zustandsautomat/AFE_2L/Zustandsautomat_HN_U_ZK_Regler/Zustandsautomat_ohneStartFertig_HN_U_ZK.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Zustandsregler.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Zustandsregler_main.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/addierer_sf_generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Transformationen/clock_divider.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/ADC_Pruefstand/ADC_HN_U_ZK_GFC/convert_ADC_to_absolute_AFE1_HN_U_ZK.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/CO/cos_sin_CO.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Debug/debug_clockGen.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Debug/AFE/debug_contr_netz_HN.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/dq_Limiter.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/invertierung_sf_generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/ANF/konvertiere_k_ANF.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/multiplizierer_of2_sf_generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/multiplizierer_of3_sf_generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/Tiefpass/rate_Limiter_initialised.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/resize_sfixed.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_1ph_startFertig.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_3ph_2inputs_2Faktoren_startFertig.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_3ph_2inputs_startFertig.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_3ph_3inputs_startFertig.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Signalkonditionierung/signal_offsetfrei.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/subtrahierer_sf_generic.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/switch_Vorsteuerung.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Taktgeber/sync_PWM_zu_Freigabe.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PLL/sync_sollwert.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Mathematische_Fkt/thirdHarmonicInjection.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/Taktgeber/trigger_generator.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/PWM/PWM_2L/voltageError_BTC_2L.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/design/_MainFGPA/AFE/AFE_MGR/main_fpga.vhd"] \
 [file normalize "${origin_dir}/../enesys/VHDL/packages/fixed_float_types.vhdl"] \
]
add_files -norecurse -fileset $obj $files

# Set 'sources_1' fileset file properties for remote files
set file "$origin_dir/../enesys/VHDL/packages/fixed_pkg_2008.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj
set_property -name "library" -value "IEEE" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/packages/EigeneTypen_pkg.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/ADC/ADC_interface.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/_Main_Strukturen/AFE/AFE_MGR/AFE_main.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/AND_Gatter.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/ANF/ANF.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/AWU.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/ActiveDamping.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Addition_Winkel.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Regler_U_ZK/Begrenzung_Einachsig.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/ANF/Bestimme_ANF_Ausgang.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Bilde_Betrag_Complex.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/CO/CO.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/Clarke.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/Clarke_Inverse.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Counter_0_to_5.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Reglerstrukturen/AFE/Struktur_HN/CtrlSys_HN_MAJG_U_ZK_Limiter.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Reglerstrukturen/AFE/Struktur_UN/Ctrl_UN_GFC_Interface.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/DI/DI_Trapez_24_24_48.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/CO/DI_mod_pm_pi_24_24_48.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/DQ_Transformationen.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Debug/AFE/Debug_Contr_Netz_MGR.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Debug/AFE/Debug_Messsign_main.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/ANF/Differenz_ANF.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Kommunikation/DigOut_BUS_2StBit.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/EPLL.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Entkopplung_Netz_Strom_in_Umrichter.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Fehlerautomat/AFE/Failure_Detection_variabel_AFE.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Fehlerautomat/AFE/Failure_Storage_AFE.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PWM/PWM_2L/Freigabe_PWM_2L.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/CO/Frequenzabweichung.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Reglerstrukturen/AFE/Gesamtregler_HN_U_ZK_UN_MGR.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/I_Dreieck_transf.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/KS_Orientierung.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/KS_Rotation.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/LF/LF.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/LF/LF_Produkte.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/Medianfilter_Eingaenge.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/Medianrauschfilter_Digital.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Mehrgroessenregler_I_WR.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/ANF/Mischer_ANF.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/PD/Mischer_PD.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Multiport_Reglergain.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/PD/PD.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/PI_Regler.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Regler_U_ZK/PI_Regler_Kleine_Reglerpar.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/PLL_Structure/PLL_AFE_Structure.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/PLL_locked_pipeline.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PWM/PWM_2L/PWM_2L_Generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PWM/Shared/PWM_BlankingTime.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PWM/Shared/PWM_BlankingTime_S6.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PWM/PWM_2L/PWM_Comparator_2L_MAJG.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PWM/PWM_2L/PWM_TriangleGenerator_2L_Generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/CO/Phasenintegrator_CO.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/Pos_Seq_Extraction.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/Quadrierer_Generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/DQ_Stromregler/Regler_Strom_Netz_dq_HN.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Regler_U_ZK/Regler_ZK_Spannung.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Reset_Trigger_logic_V2.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/ANF/Rueckkopplung_ANF.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/Rueckkopplung_cos_sin.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/SR_Latch/SR_latch_sum_11.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/SR_Latch/SR_latch_sum_16.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/SR_Latch/SR_latch_sum_2.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/SR_Latch/SR_latch_sum_3.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/SR_Latch/SR_latch_sum_8.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/SVEPLL.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/Sample_Hold.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/Sample_Hold_one_Comp.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/Signaltransformationen/Signaltransformationen_AFE.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Sollwertgenerator_main.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Regler_U_ZK/Strombegrenzung_Pythagoras.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Regler_U_ZK/Stromsollwertbegrenzung.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Sum_AD_Contr.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/Tiefpass/Tiefpass_generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/Tiefpass/Tiefpass_generic_Initialisierung_Variabel.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/U_star_transf.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/VIO/AFE/VIO_MAJG_Control_Par_HN.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/VIO/AFE/VIO_interface_Control_Par_MGR.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/VIO/AFE/VIO_interface_Set_Limit_Values_FD.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Watchdog/Watchdog.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/ANF/Zustandsautomat_ANF.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/Zustandsautomat_EPLL.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/Zustandsautomat_SVEPLL.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Zustandsautomat/AFE_2L/Zustandsautomat_HN_U_ZK_Regler/Zustandsautomat_Structure_HN_U_ZK.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Zustandsautomat/AFE_2L/Zustandsautomat_HN_U_ZK_Regler/Zustandsautomat_Vorverarb_HN_U_ZK.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Zustandsautomat/AFE_2L/Zustandsautomat_HN_U_ZK_Regler/Zustandsautomat_ohneStartFertig_HN_U_ZK.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Zustandsregler.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/Zustandsregler_main.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/addierer_sf_generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Transformationen/clock_divider.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/ADC_Pruefstand/ADC_HN_U_ZK_GFC/convert_ADC_to_absolute_AFE1_HN_U_ZK.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/CO/cos_sin_CO.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Debug/debug_clockGen.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Debug/AFE/debug_contr_netz_HN.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/dq_Limiter.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/invertierung_sf_generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/ANF/konvertiere_k_ANF.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/multiplizierer_of2_sf_generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/multiplizierer_of3_sf_generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/Tiefpass/rate_Limiter_initialised.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/resize_sfixed.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_1ph_startFertig.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_3ph_2inputs_2Faktoren_startFertig.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_3ph_2inputs_startFertig.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/signal_conversion_3ph_3inputs_startFertig.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Signalkonditionierung/signal_offsetfrei.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/subtrahierer_sf_generic.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Regler/Zustandsregler_Sollwertgenerator/switch_Vorsteuerung.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Taktgeber/sync_PWM_zu_Freigabe.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PLL/sync_sollwert.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Mathematische_Fkt/thirdHarmonicInjection.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/Taktgeber/trigger_generator.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/PWM/PWM_2L/voltageError_BTC_2L.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/design/_MainFGPA/AFE/AFE_MGR/main_fpga.vhd"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj

set file "$origin_dir/../enesys/VHDL/packages/fixed_float_types.vhdl"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj


# Set 'sources_1' fileset file properties for local files
# None

# Set 'sources_1' fileset properties
set obj [get_filesets sources_1]
set_property -name "top" -value "main_FPGA" -objects $obj
set_property -name "top_auto_set" -value "0" -objects $obj

# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/clk_wiz_0/clk_wiz_0.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "clk_wiz_0/clk_wiz_0.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/CORDIC_Rotation_DQ_Transformation/CORDIC_Rotation_DQ_Transformation.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "CORDIC_Rotation_DQ_Transformation/CORDIC_Rotation_DQ_Transformation.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/cordic_sqrt/cordic_sqrt.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "cordic_sqrt/cordic_sqrt.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/add_dsp_48_48_48/add_dsp_48_48_48.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "add_dsp_48_48_48/add_dsp_48_48_48.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/mult_dsp_24_24_48/mult_dsp_24_24_48.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "mult_dsp_24_24_48/mult_dsp_24_24_48.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/vio_Reglerpar/vio_Reglerpar.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "vio_Reglerpar/vio_Reglerpar.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/DC_Offset_Substractor/DC_Offset_Substractor.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "DC_Offset_Substractor/DC_Offset_Substractor.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/div_14_Multiplier/div_14_Multiplier.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "div_14_Multiplier/div_14_Multiplier.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/vio_Reglerpar_HN/vio_Reglerpar_HN.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "vio_Reglerpar_HN/vio_Reglerpar_HN.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/sub_dsp48_24_24_24/sub_dsp48_24_24_24.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "sub_dsp48_24_24_24/sub_dsp48_24_24_24.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/vio_Failure_Det/vio_Failure_Det.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "vio_Failure_Det/vio_Failure_Det.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/CORDIC_sin_cos/CORDIC_sin_cos.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "CORDIC_sin_cos/CORDIC_sin_cos.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/mult_dsp_19_24_43/mult_dsp_19_24_43.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "mult_dsp_19_24_43/mult_dsp_19_24_43.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Set 'sources_1' fileset object
set obj [get_filesets sources_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sources_1/ip/sub_dsp48_18_18_19/sub_dsp48_18_18_19.xci" ]\
]
set added_files [add_files -fileset sources_1 $files]

# Set 'sources_1' fileset file properties for remote files
# None

# Set 'sources_1' fileset file properties for local files
set file "sub_dsp48_18_18_19/sub_dsp48_18_18_19.xci"
set file_obj [get_files -of_objects [get_filesets sources_1] [list "*$file"]]
set_property -name "generate_files_for_reference" -value "0" -objects $file_obj
set_property -name "registered_with_manager" -value "1" -objects $file_obj
if { ![get_property "is_locked" $file_obj] } {
  set_property -name "synth_checkpoint_mode" -value "Singular" -objects $file_obj
}


# Create 'constrs_1' fileset (if not found)
if {[string equal [get_filesets -quiet constrs_1] ""]} {
  create_fileset -constrset constrs_1
}

# Set 'constrs_1' fileset object
set obj [get_filesets constrs_1]

# Add/Import constrs file and set constrs file properties
set file "[file normalize "$origin_dir/../enesys/VHDL/constraints/AFE/FPGA_v4_constraints_AFE_MGR.xdc"]"
set file_added [add_files -norecurse -fileset $obj [list $file]]
set file "$origin_dir/../enesys/VHDL/constraints/AFE/FPGA_v4_constraints_AFE_MGR.xdc"
set file [file normalize $file]
set file_obj [get_files -of_objects [get_filesets constrs_1] [list "*$file"]]
set_property -name "file_type" -value "XDC" -objects $file_obj

# Set 'constrs_1' fileset properties
set obj [get_filesets constrs_1]
set_property -name "target_constrs_file" -value "[file normalize "$origin_dir/../enesys/VHDL/constraints/AFE/FPGA_v4_constraints_AFE_MGR.xdc"]" -objects $obj
set_property -name "target_part" -value "xc7a200tfbg676-2L" -objects $obj
set_property -name "target_ucf" -value "[file normalize "$origin_dir/../enesys/VHDL/constraints/AFE/FPGA_v4_constraints_AFE_MGR.xdc"]" -objects $obj

# Create 'sim_1' fileset (if not found)
if {[string equal [get_filesets -quiet sim_1] ""]} {
  create_fileset -simset sim_1
}

# Set 'sim_1' fileset object
set obj [get_filesets sim_1]
# Add local files from the original project (-no_copy_sources specified)
set files [list \
 [file normalize "${origin_dir}/vivado_project/AFE_MGR.srcs/sim_1/new/tb_PLL_AFE_Structure.vhd" ]\
]
set added_files [add_files -fileset sim_1 $files]

# Set 'sim_1' fileset file properties for remote files
# None

# Set 'sim_1' fileset file properties for local files
set file "new/tb_PLL_AFE_Structure.vhd"
set file_obj [get_files -of_objects [get_filesets sim_1] [list "*$file"]]
set_property -name "file_type" -value "VHDL" -objects $file_obj


# Set 'sim_1' fileset properties
set obj [get_filesets sim_1]
set_property -name "incremental" -value "0" -objects $obj
set_property -name "top" -value "tb_PLL_AFE_Structure" -objects $obj
set_property -name "top_auto_set" -value "0" -objects $obj
set_property -name "top_lib" -value "xil_defaultlib" -objects $obj

# Set 'utils_1' fileset object
set obj [get_filesets utils_1]
# Empty (no sources present)

# Set 'utils_1' fileset properties
set obj [get_filesets utils_1]

# Create 'synth_1' run (if not found)
if {[string equal [get_runs -quiet synth_1] ""]} {
    create_run -name synth_1 -part xc7a200tfbg676-2L -flow {Vivado Synthesis 2019} -strategy "Vivado Synthesis Defaults" -report_strategy {No Reports} -constrset constrs_1
} else {
  set_property strategy "Vivado Synthesis Defaults" [get_runs synth_1]
  set_property flow "Vivado Synthesis 2019" [get_runs synth_1]
}
set obj [get_runs synth_1]
set_property set_report_strategy_name 1 $obj
set_property report_strategy {Vivado Synthesis Default Reports} $obj
set_property set_report_strategy_name 0 $obj
# Create 'synth_1_synth_report_utilization_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs synth_1] synth_1_synth_report_utilization_0] "" ] } {
  create_report_config -report_name synth_1_synth_report_utilization_0 -report_type report_utilization:1.0 -steps synth_design -runs synth_1
}
set obj [get_report_configs -of_objects [get_runs synth_1] synth_1_synth_report_utilization_0]
if { $obj != "" } {

}
set obj [get_runs synth_1]
set_property -name "part" -value "xc7a200tfbg676-2L" -objects $obj
set_property -name "strategy" -value "Vivado Synthesis Defaults" -objects $obj

# set the current synth run
current_run -synthesis [get_runs synth_1]

# Create 'impl_1' run (if not found)
if {[string equal [get_runs -quiet impl_1] ""]} {
    create_run -name impl_1 -part xc7a200tfbg676-2L -flow {Vivado Implementation 2019} -strategy "Vivado Implementation Defaults" -report_strategy {No Reports} -constrset constrs_1 -parent_run synth_1
} else {
  set_property strategy "Vivado Implementation Defaults" [get_runs impl_1]
  set_property flow "Vivado Implementation 2019" [get_runs impl_1]
}
set obj [get_runs impl_1]
set_property set_report_strategy_name 1 $obj
set_property report_strategy {Vivado Implementation Default Reports} $obj
set_property set_report_strategy_name 0 $obj
# Create 'impl_1_init_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_init_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_init_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps init_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_init_report_timing_summary_0]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj
set_property -name "options.max_paths" -value "10" -objects $obj

}
# Create 'impl_1_opt_report_drc_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_opt_report_drc_0] "" ] } {
  create_report_config -report_name impl_1_opt_report_drc_0 -report_type report_drc:1.0 -steps opt_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_opt_report_drc_0]
if { $obj != "" } {

}
# Create 'impl_1_opt_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_opt_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_opt_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps opt_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_opt_report_timing_summary_0]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj
set_property -name "options.max_paths" -value "10" -objects $obj

}
# Create 'impl_1_power_opt_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_power_opt_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_power_opt_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps power_opt_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_power_opt_report_timing_summary_0]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj
set_property -name "options.max_paths" -value "10" -objects $obj

}
# Create 'impl_1_place_report_io_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_io_0] "" ] } {
  create_report_config -report_name impl_1_place_report_io_0 -report_type report_io:1.0 -steps place_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_io_0]
if { $obj != "" } {

}
# Create 'impl_1_place_report_utilization_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_utilization_0] "" ] } {
  create_report_config -report_name impl_1_place_report_utilization_0 -report_type report_utilization:1.0 -steps place_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_utilization_0]
if { $obj != "" } {

}
# Create 'impl_1_place_report_control_sets_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_control_sets_0] "" ] } {
  create_report_config -report_name impl_1_place_report_control_sets_0 -report_type report_control_sets:1.0 -steps place_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_control_sets_0]
if { $obj != "" } {
set_property -name "options.verbose" -value "1" -objects $obj

}
# Create 'impl_1_place_report_incremental_reuse_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_incremental_reuse_0] "" ] } {
  create_report_config -report_name impl_1_place_report_incremental_reuse_0 -report_type report_incremental_reuse:1.0 -steps place_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_incremental_reuse_0]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj

}
# Create 'impl_1_place_report_incremental_reuse_1' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_incremental_reuse_1] "" ] } {
  create_report_config -report_name impl_1_place_report_incremental_reuse_1 -report_type report_incremental_reuse:1.0 -steps place_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_incremental_reuse_1]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj

}
# Create 'impl_1_place_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_place_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps place_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_place_report_timing_summary_0]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj
set_property -name "options.max_paths" -value "10" -objects $obj

}
# Create 'impl_1_post_place_power_opt_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_post_place_power_opt_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_post_place_power_opt_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps post_place_power_opt_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_post_place_power_opt_report_timing_summary_0]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj
set_property -name "options.max_paths" -value "10" -objects $obj

}
# Create 'impl_1_phys_opt_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_phys_opt_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_phys_opt_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps phys_opt_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_phys_opt_report_timing_summary_0]
if { $obj != "" } {
set_property -name "is_enabled" -value "0" -objects $obj
set_property -name "options.max_paths" -value "10" -objects $obj

}
# Create 'impl_1_route_report_drc_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_drc_0] "" ] } {
  create_report_config -report_name impl_1_route_report_drc_0 -report_type report_drc:1.0 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_drc_0]
if { $obj != "" } {

}
# Create 'impl_1_route_report_methodology_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_methodology_0] "" ] } {
  create_report_config -report_name impl_1_route_report_methodology_0 -report_type report_methodology:1.0 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_methodology_0]
if { $obj != "" } {

}
# Create 'impl_1_route_report_power_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_power_0] "" ] } {
  create_report_config -report_name impl_1_route_report_power_0 -report_type report_power:1.0 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_power_0]
if { $obj != "" } {

}
# Create 'impl_1_route_report_route_status_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_route_status_0] "" ] } {
  create_report_config -report_name impl_1_route_report_route_status_0 -report_type report_route_status:1.0 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_route_status_0]
if { $obj != "" } {

}
# Create 'impl_1_route_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_route_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_timing_summary_0]
if { $obj != "" } {
set_property -name "options.max_paths" -value "10" -objects $obj

}
# Create 'impl_1_route_report_incremental_reuse_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_incremental_reuse_0] "" ] } {
  create_report_config -report_name impl_1_route_report_incremental_reuse_0 -report_type report_incremental_reuse:1.0 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_incremental_reuse_0]
if { $obj != "" } {

}
# Create 'impl_1_route_report_clock_utilization_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_clock_utilization_0] "" ] } {
  create_report_config -report_name impl_1_route_report_clock_utilization_0 -report_type report_clock_utilization:1.0 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_clock_utilization_0]
if { $obj != "" } {

}
# Create 'impl_1_route_report_bus_skew_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_bus_skew_0] "" ] } {
  create_report_config -report_name impl_1_route_report_bus_skew_0 -report_type report_bus_skew:1.1 -steps route_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_route_report_bus_skew_0]
if { $obj != "" } {
set_property -name "options.warn_on_violation" -value "1" -objects $obj

}
# Create 'impl_1_post_route_phys_opt_report_timing_summary_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_post_route_phys_opt_report_timing_summary_0] "" ] } {
  create_report_config -report_name impl_1_post_route_phys_opt_report_timing_summary_0 -report_type report_timing_summary:1.0 -steps post_route_phys_opt_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_post_route_phys_opt_report_timing_summary_0]
if { $obj != "" } {
set_property -name "options.max_paths" -value "10" -objects $obj
set_property -name "options.warn_on_violation" -value "1" -objects $obj

}
# Create 'impl_1_post_route_phys_opt_report_bus_skew_0' report (if not found)
if { [ string equal [get_report_configs -of_objects [get_runs impl_1] impl_1_post_route_phys_opt_report_bus_skew_0] "" ] } {
  create_report_config -report_name impl_1_post_route_phys_opt_report_bus_skew_0 -report_type report_bus_skew:1.1 -steps post_route_phys_opt_design -runs impl_1
}
set obj [get_report_configs -of_objects [get_runs impl_1] impl_1_post_route_phys_opt_report_bus_skew_0]
if { $obj != "" } {
set_property -name "options.warn_on_violation" -value "1" -objects $obj

}
set obj [get_runs impl_1]
set_property -name "part" -value "xc7a200tfbg676-2L" -objects $obj
set_property -name "strategy" -value "Vivado Implementation Defaults" -objects $obj
set_property -name "steps.write_bitstream.args.readback_file" -value "0" -objects $obj
set_property -name "steps.write_bitstream.args.verbose" -value "0" -objects $obj

# set the current impl run
current_run -implementation [get_runs impl_1]

# Change current directory to project folder
cd [file dirname [info script]]

puts "INFO: Project created:${_xil_proj_name_}"
# Create 'drc_1' gadget (if not found)
if {[string equal [get_dashboard_gadgets  [ list "drc_1" ] ] ""]} {
create_dashboard_gadget -name {drc_1} -type drc
}
set obj [get_dashboard_gadgets [ list "drc_1" ] ]
set_property -name "reports" -value "impl_1#impl_1_route_report_drc_0" -objects $obj

# Create 'methodology_1' gadget (if not found)
if {[string equal [get_dashboard_gadgets  [ list "methodology_1" ] ] ""]} {
create_dashboard_gadget -name {methodology_1} -type methodology
}
set obj [get_dashboard_gadgets [ list "methodology_1" ] ]
set_property -name "reports" -value "impl_1#impl_1_route_report_methodology_0" -objects $obj

# Create 'power_1' gadget (if not found)
if {[string equal [get_dashboard_gadgets  [ list "power_1" ] ] ""]} {
create_dashboard_gadget -name {power_1} -type power
}
set obj [get_dashboard_gadgets [ list "power_1" ] ]
set_property -name "reports" -value "impl_1#impl_1_route_report_power_0" -objects $obj

# Create 'timing_1' gadget (if not found)
if {[string equal [get_dashboard_gadgets  [ list "timing_1" ] ] ""]} {
create_dashboard_gadget -name {timing_1} -type timing
}
set obj [get_dashboard_gadgets [ list "timing_1" ] ]
set_property -name "reports" -value "impl_1#impl_1_route_report_timing_summary_0" -objects $obj

# Create 'utilization_1' gadget (if not found)
if {[string equal [get_dashboard_gadgets  [ list "utilization_1" ] ] ""]} {
create_dashboard_gadget -name {utilization_1} -type utilization
}
set obj [get_dashboard_gadgets [ list "utilization_1" ] ]
set_property -name "reports" -value "synth_1#synth_1_synth_report_utilization_0" -objects $obj
set_property -name "run.step" -value "synth_design" -objects $obj
set_property -name "run.type" -value "synthesis" -objects $obj

# Create 'utilization_2' gadget (if not found)
if {[string equal [get_dashboard_gadgets  [ list "utilization_2" ] ] ""]} {
create_dashboard_gadget -name {utilization_2} -type utilization
}
set obj [get_dashboard_gadgets [ list "utilization_2" ] ]
set_property -name "reports" -value "impl_1#impl_1_place_report_utilization_0" -objects $obj

move_dashboard_gadget -name {utilization_1} -row 0 -col 0
move_dashboard_gadget -name {power_1} -row 1 -col 0
move_dashboard_gadget -name {drc_1} -row 2 -col 0
move_dashboard_gadget -name {timing_1} -row 0 -col 1
move_dashboard_gadget -name {utilization_2} -row 1 -col 1
move_dashboard_gadget -name {methodology_1} -row 2 -col 1

# Unlock potentially locked project IP *.xci files:
catch {set_property is_locked false [get_files *.xci]}

# (Added for this repo) The .xci files were created with Vivado 2019.1. In a newer Vivado
# (e.g. 2019.2) they are locked until upgraded. This modifies the .xci files in vivado_project/.
if {[catch {upgrade_ip [get_ips]} _upgrade_msg]} {
  puts "WARNING: upgrade_ip: $_upgrade_msg"
}

# Generation and partial ip synthesis of all project IP *.xci files:
generate_target all [get_files *.xci]
