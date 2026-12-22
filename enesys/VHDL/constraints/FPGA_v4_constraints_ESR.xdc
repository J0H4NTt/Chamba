# General device configuration parameters:
# 'Configuration' meaning the process of loading the FPGA design in to the silicon.
# Set operating voltage of configuration bank to 3.3V:
set_property CONFIG_VOLTAGE 3.3 [current_design]
# CFGBVS_0 Pin should be referred to VCCO meaning 3.3V. However, in our design, CFGBVS_0 is unconnected, but this config works in the past:
set_property CFGBVS VCCO [current_design]

# Clocking:
# Define the primary 100 MHz input clock. The clock is connected to a Clock-Capable input pin.
set_property IOSTANDARD LVCMOS33 [get_ports i_Clk_100MHz]
set_property PACKAGE_PIN M21 [get_ports i_Clk_100MHz]
# The clock wizard creates the relevant constrains for the input clock pin. Therefore, the next commented lines are for information only:
# Declare the i_Clk_100MHz port to be a clock with 10.0 ns period and 50% duty cycle:
# create_clock -period 10.000 -name i_Clk_100MHz -waveform {0.000 5.000} [get_ports i_Clk_100MHz]

# ADC1:
# Define the interface inputs from the first ADC. All interface pins are 3.3V based. Shared control interface pins are defined later.
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[10]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[11]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[12]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[13]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[14]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC1_BUSY]
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC1_FRSTDATA]
set_property PACKAGE_PIN U25 [get_ports {i_ADC1_DATA[0]}]
set_property PACKAGE_PIN U26 [get_ports {i_ADC1_DATA[1]}]
set_property PACKAGE_PIN V26 [get_ports {i_ADC1_DATA[2]}]
set_property PACKAGE_PIN W26 [get_ports {i_ADC1_DATA[3]}]
set_property PACKAGE_PIN AB26 [get_ports {i_ADC1_DATA[4]}]
set_property PACKAGE_PIN AC26 [get_ports {i_ADC1_DATA[5]}]
set_property PACKAGE_PIN W25 [get_ports {i_ADC1_DATA[6]}]
set_property PACKAGE_PIN Y26 [get_ports {i_ADC1_DATA[7]}]
set_property PACKAGE_PIN Y25 [get_ports {i_ADC1_DATA[8]}]
set_property PACKAGE_PIN AA25 [get_ports {i_ADC1_DATA[9]}]
set_property PACKAGE_PIN V24 [get_ports {i_ADC1_DATA[10]}]
set_property PACKAGE_PIN W24 [get_ports {i_ADC1_DATA[11]}]
set_property PACKAGE_PIN AA24 [get_ports {i_ADC1_DATA[12]}]
set_property PACKAGE_PIN AB25 [get_ports {i_ADC1_DATA[13]}]
set_property PACKAGE_PIN AA22 [get_ports {i_ADC1_DATA[14]}]
set_property PACKAGE_PIN AA23 [get_ports {i_ADC1_DATA[15]}]
set_property PACKAGE_PIN AB24 [get_ports i_ADC1_BUSY]
set_property PACKAGE_PIN AC24 [get_ports i_ADC1_FRSTDATA]

# ADC2:
# Define the interface inputs from the second ADC. All interface pins are 3.3V based. Shared control interface pins are defined later.
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[10]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[11]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[12]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[13]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[14]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC2_BUSY]
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC2_FRSTDATA]
set_property PACKAGE_PIN AE18 [get_ports {i_ADC2_DATA[0]}]
set_property PACKAGE_PIN AF18 [get_ports {i_ADC2_DATA[1]}]
set_property PACKAGE_PIN Y18 [get_ports {i_ADC2_DATA[2]}]
set_property PACKAGE_PIN AA18 [get_ports {i_ADC2_DATA[3]}]
set_property PACKAGE_PIN AE17 [get_ports {i_ADC2_DATA[4]}]
set_property PACKAGE_PIN AF17 [get_ports {i_ADC2_DATA[5]}]
set_property PACKAGE_PIN AA17 [get_ports {i_ADC2_DATA[6]}]
set_property PACKAGE_PIN AB17 [get_ports {i_ADC2_DATA[7]}]
set_property PACKAGE_PIN AC17 [get_ports {i_ADC2_DATA[8]}]
set_property PACKAGE_PIN AD17 [get_ports {i_ADC2_DATA[9]}]
set_property PACKAGE_PIN Y16 [get_ports {i_ADC2_DATA[10]}]
set_property PACKAGE_PIN Y17 [get_ports {i_ADC2_DATA[11]}]
set_property PACKAGE_PIN AB16 [get_ports {i_ADC2_DATA[12]}]
set_property PACKAGE_PIN AC16 [get_ports {i_ADC2_DATA[13]}]
set_property PACKAGE_PIN Y15 [get_ports {i_ADC2_DATA[14]}]
set_property PACKAGE_PIN AA15 [get_ports {i_ADC2_DATA[15]}]
set_property PACKAGE_PIN W14 [get_ports i_ADC2_BUSY]
set_property PACKAGE_PIN W15 [get_ports i_ADC2_FRSTDATA]

# Common ADC1 and ADC2 control pins:
# Define the common control interface to both ADC. All interface pins are outputs and 3.3V based.
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_CS]
set_property PACKAGE_PIN V23 [get_ports o_ADC_CS]
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_RD]
set_property PACKAGE_PIN W23 [get_ports o_ADC_RD]
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_RESET]
set_property PACKAGE_PIN Y22 [get_ports o_ADC_RESET]
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_CONVST]
set_property PACKAGE_PIN Y23 [get_ports o_ADC_CONVST]
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_OS_0]
set_property PACKAGE_PIN U22 [get_ports o_ADC_OS_0]
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_OS_1]
set_property PACKAGE_PIN V22 [get_ports o_ADC_OS_1]
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_OS_2]
set_property PACKAGE_PIN U21 [get_ports o_ADC_OS_2]

# SV1:
# Define connection pins of the SV1 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[18]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[19]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[16]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[17]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[14]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[12]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[13]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[10]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[11]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus[1]}]
set_property PACKAGE_PIN E25 [get_ports {i_Bus[18]}]
set_property PACKAGE_PIN D25 [get_ports {i_Bus[19]}]
set_property PACKAGE_PIN G24 [get_ports {i_Bus[16]}]
set_property PACKAGE_PIN F24 [get_ports {i_Bus[17]}]
set_property PACKAGE_PIN K22 [get_ports {i_Bus[14]}]
set_property PACKAGE_PIN K23 [get_ports {i_Bus[15]}]
set_property PACKAGE_PIN F23 [get_ports {i_Bus[12]}]
set_property PACKAGE_PIN E23 [get_ports {i_Bus[13]}]
set_property PACKAGE_PIN J24 [get_ports {i_Bus[10]}]
set_property PACKAGE_PIN H24 [get_ports {i_Bus[11]}]
set_property PACKAGE_PIN G22 [get_ports {i_Bus[8]}]
set_property PACKAGE_PIN F22 [get_ports {i_Bus[9]}]
set_property PACKAGE_PIN J23 [get_ports {i_Bus[6]}]
set_property PACKAGE_PIN H23 [get_ports {i_Bus[7]}]
set_property PACKAGE_PIN H21 [get_ports {i_Bus[4]}]
set_property PACKAGE_PIN H22 [get_ports {i_Bus[5]}]
set_property PACKAGE_PIN K21 [get_ports {i_Bus[2]}]
set_property PACKAGE_PIN J21 [get_ports {i_Bus[3]}]
set_property PACKAGE_PIN G20 [get_ports {i_Bus[0]}]
set_property PACKAGE_PIN G21 [get_ports {i_Bus[1]}]

# SV2:
# Define connection pins of the SV2 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[10]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_LWL[11]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_Bus_V2[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_Bus_V2[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_Bus_V2[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_Bus_V2[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_Bus_V2[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_Bus_V2[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_Bus_V2[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus_V2[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus_V2[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_Bus_V2[2]}]
set_property PACKAGE_PIN E6 [get_ports {i_dig_FPGA[0]}]
set_property PACKAGE_PIN D6 [get_ports {i_dig_FPGA[1]}]
set_property PACKAGE_PIN H8 [get_ports {i_dig_FPGA[2]}]
set_property PACKAGE_PIN G8 [get_ports {i_dig_FPGA[3]}]
set_property PACKAGE_PIN H7 [get_ports {i_dig_FPGA[4]}]
set_property PACKAGE_PIN G7 [get_ports {i_dig_FPGA[5]}]
set_property PACKAGE_PIN F8 [get_ports {i_dig_FPGA[6]}]
set_property PACKAGE_PIN F7 [get_ports {i_dig_FPGA[7]}]
set_property PACKAGE_PIN H6 [get_ports {o_LWL[0]}]
set_property PACKAGE_PIN G6 [get_ports {o_LWL[1]}]
set_property PACKAGE_PIN H9 [get_ports {o_LWL[2]}]
set_property PACKAGE_PIN G9 [get_ports {o_LWL[3]}]
set_property PACKAGE_PIN J6 [get_ports {o_LWL[4]}]
set_property PACKAGE_PIN J5 [get_ports {o_LWL[5]}]
set_property PACKAGE_PIN L8 [get_ports {o_LWL[6]}]
set_property PACKAGE_PIN K8 [get_ports {o_LWL[7]}]
set_property PACKAGE_PIN J4 [get_ports {o_LWL[8]}]
set_property PACKAGE_PIN H4 [get_ports {o_LWL[9]}]
set_property PACKAGE_PIN K7 [get_ports {o_LWL[10]}]
set_property PACKAGE_PIN K6 [get_ports {o_LWL[11]}]
set_property PACKAGE_PIN G4 [get_ports {o_Bus_V2[0]}]
set_property PACKAGE_PIN F4 [get_ports {o_Bus_V2[1]}]
set_property PACKAGE_PIN G5 [get_ports {o_Bus_V2[2]}]
set_property PACKAGE_PIN F5 [get_ports {o_Bus_V2[3]}]
set_property PACKAGE_PIN E5 [get_ports {o_Bus_V2[4]}]
set_property PACKAGE_PIN D5 [get_ports {o_Bus_V2[5]}]
set_property PACKAGE_PIN D4 [get_ports {o_Bus_V2[6]}]
set_property PACKAGE_PIN C4 [get_ports {i_Bus_V2[0]}]
set_property PACKAGE_PIN B5 [get_ports {i_Bus_V2[1]}]
set_property PACKAGE_PIN A5 [get_ports {i_Bus_V2[2]}]

# SV3:
# This connector is directly connected to the analog inputs of the ADC. Therefore, no direct connection to the FPGA exists and no constrains are neccessary.

# SV4:
# Define connection pins of the SV4 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
# This pin header was typically used for the IGBT Gate driver signals. This is also visible in the naming and the consideration as output only ports.
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[5]}]
set_property PACKAGE_PIN K1 [get_ports {o_dig_FPGA[0]}]
set_property PACKAGE_PIN J1 [get_ports {o_dig_FPGA[1]}]
set_property PACKAGE_PIN L3 [get_ports {o_dig_FPGA[2]}]
set_property PACKAGE_PIN K2 [get_ports {o_dig_FPGA[3]}]
set_property PACKAGE_PIN N1 [get_ports {o_dig_FPGA[4]}]
set_property PACKAGE_PIN M1 [get_ports {o_dig_FPGA[5]}]

# SV5:
# Not existing.

# SV6:
# Define connection pins of the SV6 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {i_ext_failure[5]}]
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_16}]; # Pin direction: inout Substitution history: io_SV6_2 -> io_SV6_16;  <NotInUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ext_failure[4]}]
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_14}]; # Pin direction: inout Substitution history: io_SV6_4 -> io_SV6_14;  <NotInUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ext_failure[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports o_FPGA_quit]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ext_failure[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports o_FPGA_Freigabe]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ext_failure[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_ext_failure[0]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[9]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[7]}]
set_property IOSTANDARD LVCMOS33 [get_ports {i_dig_FPGA[8]}]
set_property IOSTANDARD LVCMOS33 [get_ports {o_dig_FPGA[6]}]
set_property PACKAGE_PIN W1 [get_ports {i_ext_failure[5]}]
#set_property PACKAGE_PIN Y1 [get_ports {io_SV6_16}]; # Pin direction: inout Substitution history: io_SV6_2 -> io_SV6_16;  <NotInUse>
set_property PACKAGE_PIN AC1 [get_ports {i_ext_failure[4]}]
#set_property PACKAGE_PIN AB1 [get_ports {io_SV6_14}]; # Pin direction: inout Substitution history: io_SV6_4 -> io_SV6_14;  <NotInUse>
set_property PACKAGE_PIN AE1 [get_ports {i_ext_failure[3]}]
set_property PACKAGE_PIN AD1 [get_ports o_FPGA_quit]
set_property PACKAGE_PIN AF3 [get_ports {i_ext_failure[2]}]
set_property PACKAGE_PIN AF2 [get_ports o_FPGA_Freigabe]
set_property PACKAGE_PIN AF5 [get_ports {i_ext_failure[1]}]
set_property PACKAGE_PIN AF4 [get_ports {o_dig_FPGA[9]}]
set_property PACKAGE_PIN AF20 [get_ports {i_ext_failure[0]}]
set_property PACKAGE_PIN AF19 [get_ports {o_dig_FPGA[8]}]
set_property PACKAGE_PIN AF23 [get_ports {i_dig_FPGA[9]}]
set_property PACKAGE_PIN AF22 [get_ports {o_dig_FPGA[7]}]
set_property PACKAGE_PIN AF25 [get_ports {i_dig_FPGA[8]}]
set_property PACKAGE_PIN AF24 [get_ports {o_dig_FPGA[6]}]

# SV7:
# Define connection pins of the SV7 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_1}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_2}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_3}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_4}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_5}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_6}]; # <NotInUse>
#set_property PACKAGE_PIN A22 [get_ports {io_SV7_1}];  # <NotInUse>
#set_property PACKAGE_PIN A23 [get_ports {io_SV7_2}];  # <NotInUse>
#set_property PACKAGE_PIN A24 [get_ports {io_SV7_3}];  # <NotInUse>
#set_property PACKAGE_PIN A25 [get_ports {io_SV7_4}];  # <NotInUse>
#set_property PACKAGE_PIN B26 [get_ports {io_SV7_5}];  # <NotInUse>
#set_property PACKAGE_PIN C26 [get_ports {io_SV7_6}];  # <NotInUse>

# SV8:
# Not existing.

# SV9:
# Define connection pins of the SV9 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_1}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_2}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_3}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_4}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_5}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_6}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_7}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_8}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_9}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_10}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_11}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_12}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_13}]; # <NotInUse>
#set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_14}]; # <NotInUse>
#set_property PACKAGE_PIN R3 [get_ports {io_SV9_1}]; # <NotInUse>
#set_property PACKAGE_PIN P4 [get_ports {io_SV9_2}]; # <NotInUse>
#set_property PACKAGE_PIN R1 [get_ports {io_SV9_3}]; # <NotInUse>
#set_property PACKAGE_PIN P3 [get_ports {io_SV9_4}]; # <NotInUse>
#set_property PACKAGE_PIN N3 [get_ports {io_SV9_5}]; # <NotInUse>
#set_property PACKAGE_PIN N2 [get_ports {io_SV9_6}]; # <NotInUse>
#set_property PACKAGE_PIN L2 [get_ports {io_SV9_7}]; # <NotInUse>
#set_property PACKAGE_PIN M2 [get_ports {io_SV9_8}]; # <NotInUse>
#set_property PACKAGE_PIN H1 [get_ports {io_SV9_9}]; # <NotInUse>
#set_property PACKAGE_PIN B1 [get_ports {io_SV9_10}]; # <NotInUse>
#set_property PACKAGE_PIN C1 [get_ports {io_SV9_11}]; # <NotInUse>
#set_property PACKAGE_PIN P1 [get_ports {io_SV9_12}]; # <NotInUse>
#set_property PACKAGE_PIN U1 [get_ports {io_SV9_13}]; # <NotInUse>
#set_property PACKAGE_PIN V1 [get_ports {io_SV9_14}]; # <NotInUse>


# Generated template for the VHDL entity port definition:
#
# -- Inputs:
# i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
# i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 5);
# i_Bus_V2         : in STD_LOGIC_VECTOR(3 downto 1);
# i_Bus            : in STD_LOGIC_VECTOR(19 downto 18);
#
# -- Outputs:
# o_FPGA_quit      : in STD_LOGIC;
# o_FPGA_Freigabe  : in STD_LOGIC;
# o_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
# o_Bus_V2         : in STD_LOGIC_VECTOR(6 downto 0);
# o_LWL            : in STD_LOGIC_VECTOR(11 downto 0);


# Generated template for the VHDL port map in the main_fpga.vhd file:
#
# -- Inputs:
# i_dig_FPGA => i_dig_FPGA,
# i_ext_failure => i_ext_failure,
# i_Bus_V2 => i_Bus_V2,
# i_Bus => i_Bus,
#
# -- Outputs:
# o_FPGA_quit => o_FPGA_quit,
# o_FPGA_Freigabe => o_FPGA_Freigabe,
# o_dig_FPGA => o_dig_FPGA,
# o_Bus_V2 => o_Bus_V2,
# o_LWL => o_LWL,











set_property BITSTREAM.CONFIG.CONFIGRATE 50 [current_design]
set_property BITSTREAM.CONFIG.EXTMASTERCCLK_EN DIV-1 [current_design]
set_property BITSTREAM.CONFIG.SPI_BUSWIDTH 4 [current_design]
set_property CONFIG_MODE SPIx4 [current_design]


create_debug_core u_ila_0 ila
set_property ALL_PROBE_SAME_MU true [get_debug_cores u_ila_0]
set_property ALL_PROBE_SAME_MU_CNT 4 [get_debug_cores u_ila_0]
set_property C_ADV_TRIGGER true [get_debug_cores u_ila_0]
set_property C_DATA_DEPTH 8192 [get_debug_cores u_ila_0]
set_property C_EN_STRG_QUAL true [get_debug_cores u_ila_0]
set_property C_INPUT_PIPE_STAGES 0 [get_debug_cores u_ila_0]
set_property C_TRIGIN_EN false [get_debug_cores u_ila_0]
set_property C_TRIGOUT_EN false [get_debug_cores u_ila_0]
set_property port_width 1 [get_debug_ports u_ila_0/clk]
connect_debug_port u_ila_0/clk [get_nets [list clk_wiz/inst/clk_out2]]
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe0]
set_property port_width 10 [get_debug_ports u_ila_0/probe0]
connect_debug_port u_ila_0/probe0 [get_nets [list {Letze_DEBUG_Chance/d_digFPGA_out[0]} {Letze_DEBUG_Chance/d_digFPGA_out[1]} {Letze_DEBUG_Chance/d_digFPGA_out[2]} {Letze_DEBUG_Chance/d_digFPGA_out[3]} {Letze_DEBUG_Chance/d_digFPGA_out[4]} {Letze_DEBUG_Chance/d_digFPGA_out[5]} {Letze_DEBUG_Chance/d_digFPGA_out[6]} {Letze_DEBUG_Chance/d_digFPGA_out[7]} {Letze_DEBUG_Chance/d_digFPGA_out[8]} {Letze_DEBUG_Chance/d_digFPGA_out[9]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe1]
set_property port_width 15 [get_debug_ports u_ila_0/probe1]
connect_debug_port u_ila_0/probe1 [get_nets [list {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[0]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[1]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[2]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[3]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[4]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[5]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[6]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[7]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[8]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[9]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[10]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[11]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[12]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[13]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_d[14]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe2]
set_property port_width 15 [get_debug_ports u_ila_0/probe2]
connect_debug_port u_ila_0/probe2 [get_nets [list {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[0]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[1]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[2]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[3]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[4]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[5]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[6]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[7]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[8]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[9]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[10]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[11]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[12]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[13]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_d_soll[14]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe3]
set_property port_width 15 [get_debug_ports u_ila_0/probe3]
connect_debug_port u_ila_0/probe3 [get_nets [list {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[0]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[1]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[2]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[3]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[4]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[5]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[6]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[7]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[8]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[9]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[10]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[11]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[12]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[13]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_U_RM_q_soll[14]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe4]
set_property port_width 15 [get_debug_ports u_ila_0/probe4]
connect_debug_port u_ila_0/probe4 [get_nets [list {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[0]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[1]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[2]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[3]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[4]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[5]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[6]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[7]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[8]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[9]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[10]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[11]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[12]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[13]} {main/DC_Voltage_Control/Regler_I_Netz_dq/Debug_dq_Stromregelung_1/d_I_Soll_q[14]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe5]
set_property port_width 14 [get_debug_ports u_ila_0/probe5]
connect_debug_port u_ila_0/probe5 [get_nets [list {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[0]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[1]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[2]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[3]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[4]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[5]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[6]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[7]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[8]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[9]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[10]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[11]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[12]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_b_symm[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe6]
set_property port_width 14 [get_debug_ports u_ila_0/probe6]
connect_debug_port u_ila_0/probe6 [get_nets [list {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[0]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[1]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[2]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[3]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[4]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[5]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[6]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[7]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[8]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[9]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[10]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[11]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[12]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_c_symm[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe7]
set_property port_width 14 [get_debug_ports u_ila_0/probe7]
connect_debug_port u_ila_0/probe7 [get_nets [list {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[0]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[1]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[2]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[3]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[4]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[5]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[6]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[7]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[8]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[9]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[10]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[11]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[12]} {main/DC_Voltage_Control/Debug_Meas_Values/d_theta_PLL[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe8]
set_property port_width 10 [get_debug_ports u_ila_0/probe8]
connect_debug_port u_ila_0/probe8 [get_nets [list {main/d_ZA_ESR/D_digital_IN_gef[0]} {main/d_ZA_ESR/D_digital_IN_gef[1]} {main/d_ZA_ESR/D_digital_IN_gef[2]} {main/d_ZA_ESR/D_digital_IN_gef[3]} {main/d_ZA_ESR/D_digital_IN_gef[4]} {main/d_ZA_ESR/D_digital_IN_gef[5]} {main/d_ZA_ESR/D_digital_IN_gef[6]} {main/d_ZA_ESR/D_digital_IN_gef[7]} {main/d_ZA_ESR/D_digital_IN_gef[8]} {main/d_ZA_ESR/D_digital_IN_gef[9]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe9]
set_property port_width 9 [get_debug_ports u_ila_0/probe9]
connect_debug_port u_ila_0/probe9 [get_nets [list {main/d_ZA_ESR/D_Failure[0]} {main/d_ZA_ESR/D_Failure[1]} {main/d_ZA_ESR/D_Failure[2]} {main/d_ZA_ESR/D_Failure[3]} {main/d_ZA_ESR/D_Failure[4]} {main/d_ZA_ESR/D_Failure[5]} {main/d_ZA_ESR/D_Failure[6]} {main/d_ZA_ESR/D_Failure[7]} {main/d_ZA_ESR/D_Failure[8]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe10]
set_property port_width 14 [get_debug_ports u_ila_0/probe10]
connect_debug_port u_ila_0/probe10 [get_nets [list {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[0]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[1]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[2]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[3]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[4]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[5]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[6]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[7]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[8]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[9]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[10]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[11]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[12]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_beta[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe11]
set_property port_width 14 [get_debug_ports u_ila_0/probe11]
connect_debug_port u_ila_0/probe11 [get_nets [list {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[0]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[1]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[2]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[3]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[4]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[5]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[6]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[7]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[8]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[9]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[10]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[11]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[12]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_Netz_alpha[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe12]
set_property port_width 14 [get_debug_ports u_ila_0/probe12]
connect_debug_port u_ila_0/probe12 [get_nets [list {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[0]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[1]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[2]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[3]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[4]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[5]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[6]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[7]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[8]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[9]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[10]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[11]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[12]} {main/DC_Voltage_Control/Debug_Meas_Values/d_U_a_symm[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe13]
set_property port_width 14 [get_debug_ports u_ila_0/probe13]
connect_debug_port u_ila_0/probe13 [get_nets [list {main/d_SKond/d_I_C_2[0]} {main/d_SKond/d_I_C_2[1]} {main/d_SKond/d_I_C_2[2]} {main/d_SKond/d_I_C_2[3]} {main/d_SKond/d_I_C_2[4]} {main/d_SKond/d_I_C_2[5]} {main/d_SKond/d_I_C_2[6]} {main/d_SKond/d_I_C_2[7]} {main/d_SKond/d_I_C_2[8]} {main/d_SKond/d_I_C_2[9]} {main/d_SKond/d_I_C_2[10]} {main/d_SKond/d_I_C_2[11]} {main/d_SKond/d_I_C_2[12]} {main/d_SKond/d_I_C_2[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe14]
set_property port_width 14 [get_debug_ports u_ila_0/probe14]
connect_debug_port u_ila_0/probe14 [get_nets [list {main/d_SKond/d_I_C_1[0]} {main/d_SKond/d_I_C_1[1]} {main/d_SKond/d_I_C_1[2]} {main/d_SKond/d_I_C_1[3]} {main/d_SKond/d_I_C_1[4]} {main/d_SKond/d_I_C_1[5]} {main/d_SKond/d_I_C_1[6]} {main/d_SKond/d_I_C_1[7]} {main/d_SKond/d_I_C_1[8]} {main/d_SKond/d_I_C_1[9]} {main/d_SKond/d_I_C_1[10]} {main/d_SKond/d_I_C_1[11]} {main/d_SKond/d_I_C_1[12]} {main/d_SKond/d_I_C_1[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe15]
set_property port_width 14 [get_debug_ports u_ila_0/probe15]
connect_debug_port u_ila_0/probe15 [get_nets [list {main/d_SKond/d_I_C_3[0]} {main/d_SKond/d_I_C_3[1]} {main/d_SKond/d_I_C_3[2]} {main/d_SKond/d_I_C_3[3]} {main/d_SKond/d_I_C_3[4]} {main/d_SKond/d_I_C_3[5]} {main/d_SKond/d_I_C_3[6]} {main/d_SKond/d_I_C_3[7]} {main/d_SKond/d_I_C_3[8]} {main/d_SKond/d_I_C_3[9]} {main/d_SKond/d_I_C_3[10]} {main/d_SKond/d_I_C_3[11]} {main/d_SKond/d_I_C_3[12]} {main/d_SKond/d_I_C_3[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe16]
set_property port_width 14 [get_debug_ports u_ila_0/probe16]
connect_debug_port u_ila_0/probe16 [get_nets [list {main/d_SKond/d_I_RN_2[0]} {main/d_SKond/d_I_RN_2[1]} {main/d_SKond/d_I_RN_2[2]} {main/d_SKond/d_I_RN_2[3]} {main/d_SKond/d_I_RN_2[4]} {main/d_SKond/d_I_RN_2[5]} {main/d_SKond/d_I_RN_2[6]} {main/d_SKond/d_I_RN_2[7]} {main/d_SKond/d_I_RN_2[8]} {main/d_SKond/d_I_RN_2[9]} {main/d_SKond/d_I_RN_2[10]} {main/d_SKond/d_I_RN_2[11]} {main/d_SKond/d_I_RN_2[12]} {main/d_SKond/d_I_RN_2[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe17]
set_property port_width 14 [get_debug_ports u_ila_0/probe17]
connect_debug_port u_ila_0/probe17 [get_nets [list {main/d_SKond/d_I_RN_1[0]} {main/d_SKond/d_I_RN_1[1]} {main/d_SKond/d_I_RN_1[2]} {main/d_SKond/d_I_RN_1[3]} {main/d_SKond/d_I_RN_1[4]} {main/d_SKond/d_I_RN_1[5]} {main/d_SKond/d_I_RN_1[6]} {main/d_SKond/d_I_RN_1[7]} {main/d_SKond/d_I_RN_1[8]} {main/d_SKond/d_I_RN_1[9]} {main/d_SKond/d_I_RN_1[10]} {main/d_SKond/d_I_RN_1[11]} {main/d_SKond/d_I_RN_1[12]} {main/d_SKond/d_I_RN_1[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe18]
set_property port_width 14 [get_debug_ports u_ila_0/probe18]
connect_debug_port u_ila_0/probe18 [get_nets [list {main/d_SKond/d_I_RN_3[0]} {main/d_SKond/d_I_RN_3[1]} {main/d_SKond/d_I_RN_3[2]} {main/d_SKond/d_I_RN_3[3]} {main/d_SKond/d_I_RN_3[4]} {main/d_SKond/d_I_RN_3[5]} {main/d_SKond/d_I_RN_3[6]} {main/d_SKond/d_I_RN_3[7]} {main/d_SKond/d_I_RN_3[8]} {main/d_SKond/d_I_RN_3[9]} {main/d_SKond/d_I_RN_3[10]} {main/d_SKond/d_I_RN_3[11]} {main/d_SKond/d_I_RN_3[12]} {main/d_SKond/d_I_RN_3[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe19]
set_property port_width 14 [get_debug_ports u_ila_0/probe19]
connect_debug_port u_ila_0/probe19 [get_nets [list {main/d_SKond/d_U_UN_12[0]} {main/d_SKond/d_U_UN_12[1]} {main/d_SKond/d_U_UN_12[2]} {main/d_SKond/d_U_UN_12[3]} {main/d_SKond/d_U_UN_12[4]} {main/d_SKond/d_U_UN_12[5]} {main/d_SKond/d_U_UN_12[6]} {main/d_SKond/d_U_UN_12[7]} {main/d_SKond/d_U_UN_12[8]} {main/d_SKond/d_U_UN_12[9]} {main/d_SKond/d_U_UN_12[10]} {main/d_SKond/d_U_UN_12[11]} {main/d_SKond/d_U_UN_12[12]} {main/d_SKond/d_U_UN_12[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe20]
set_property port_width 14 [get_debug_ports u_ila_0/probe20]
connect_debug_port u_ila_0/probe20 [get_nets [list {main/d_SKond/d_U_UN_23[0]} {main/d_SKond/d_U_UN_23[1]} {main/d_SKond/d_U_UN_23[2]} {main/d_SKond/d_U_UN_23[3]} {main/d_SKond/d_U_UN_23[4]} {main/d_SKond/d_U_UN_23[5]} {main/d_SKond/d_U_UN_23[6]} {main/d_SKond/d_U_UN_23[7]} {main/d_SKond/d_U_UN_23[8]} {main/d_SKond/d_U_UN_23[9]} {main/d_SKond/d_U_UN_23[10]} {main/d_SKond/d_U_UN_23[11]} {main/d_SKond/d_U_UN_23[12]} {main/d_SKond/d_U_UN_23[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe21]
set_property port_width 14 [get_debug_ports u_ila_0/probe21]
connect_debug_port u_ila_0/probe21 [get_nets [list {main/d_SKond/d_U_UN_31[0]} {main/d_SKond/d_U_UN_31[1]} {main/d_SKond/d_U_UN_31[2]} {main/d_SKond/d_U_UN_31[3]} {main/d_SKond/d_U_UN_31[4]} {main/d_SKond/d_U_UN_31[5]} {main/d_SKond/d_U_UN_31[6]} {main/d_SKond/d_U_UN_31[7]} {main/d_SKond/d_U_UN_31[8]} {main/d_SKond/d_U_UN_31[9]} {main/d_SKond/d_U_UN_31[10]} {main/d_SKond/d_U_UN_31[11]} {main/d_SKond/d_U_UN_31[12]} {main/d_SKond/d_U_UN_31[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe22]
set_property port_width 14 [get_debug_ports u_ila_0/probe22]
connect_debug_port u_ila_0/probe22 [get_nets [list {main/d_SKond/d_U_UN_EG_12[0]} {main/d_SKond/d_U_UN_EG_12[1]} {main/d_SKond/d_U_UN_EG_12[2]} {main/d_SKond/d_U_UN_EG_12[3]} {main/d_SKond/d_U_UN_EG_12[4]} {main/d_SKond/d_U_UN_EG_12[5]} {main/d_SKond/d_U_UN_EG_12[6]} {main/d_SKond/d_U_UN_EG_12[7]} {main/d_SKond/d_U_UN_EG_12[8]} {main/d_SKond/d_U_UN_EG_12[9]} {main/d_SKond/d_U_UN_EG_12[10]} {main/d_SKond/d_U_UN_EG_12[11]} {main/d_SKond/d_U_UN_EG_12[12]} {main/d_SKond/d_U_UN_EG_12[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe23]
set_property port_width 14 [get_debug_ports u_ila_0/probe23]
connect_debug_port u_ila_0/probe23 [get_nets [list {main/d_SKond/d_U_ZK[0]} {main/d_SKond/d_U_ZK[1]} {main/d_SKond/d_U_ZK[2]} {main/d_SKond/d_U_ZK[3]} {main/d_SKond/d_U_ZK[4]} {main/d_SKond/d_U_ZK[5]} {main/d_SKond/d_U_ZK[6]} {main/d_SKond/d_U_ZK[7]} {main/d_SKond/d_U_ZK[8]} {main/d_SKond/d_U_ZK[9]} {main/d_SKond/d_U_ZK[10]} {main/d_SKond/d_U_ZK[11]} {main/d_SKond/d_U_ZK[12]} {main/d_SKond/d_U_ZK[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe24]
set_property port_width 14 [get_debug_ports u_ila_0/probe24]
connect_debug_port u_ila_0/probe24 [get_nets [list {main/d_SKond/d_U_UN_EG_23[0]} {main/d_SKond/d_U_UN_EG_23[1]} {main/d_SKond/d_U_UN_EG_23[2]} {main/d_SKond/d_U_UN_EG_23[3]} {main/d_SKond/d_U_UN_EG_23[4]} {main/d_SKond/d_U_UN_EG_23[5]} {main/d_SKond/d_U_UN_EG_23[6]} {main/d_SKond/d_U_UN_EG_23[7]} {main/d_SKond/d_U_UN_EG_23[8]} {main/d_SKond/d_U_UN_EG_23[9]} {main/d_SKond/d_U_UN_EG_23[10]} {main/d_SKond/d_U_UN_EG_23[11]} {main/d_SKond/d_U_UN_EG_23[12]} {main/d_SKond/d_U_UN_EG_23[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe25]
set_property port_width 14 [get_debug_ports u_ila_0/probe25]
connect_debug_port u_ila_0/probe25 [get_nets [list {main/d_SKond/d_U_UN_EG_31[0]} {main/d_SKond/d_U_UN_EG_31[1]} {main/d_SKond/d_U_UN_EG_31[2]} {main/d_SKond/d_U_UN_EG_31[3]} {main/d_SKond/d_U_UN_EG_31[4]} {main/d_SKond/d_U_UN_EG_31[5]} {main/d_SKond/d_U_UN_EG_31[6]} {main/d_SKond/d_U_UN_EG_31[7]} {main/d_SKond/d_U_UN_EG_31[8]} {main/d_SKond/d_U_UN_EG_31[9]} {main/d_SKond/d_U_UN_EG_31[10]} {main/d_SKond/d_U_UN_EG_31[11]} {main/d_SKond/d_U_UN_EG_31[12]} {main/d_SKond/d_U_UN_EG_31[13]}]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE TRIGGER [get_debug_ports u_ila_0/probe26]
set_property port_width 1 [get_debug_ports u_ila_0/probe26]
connect_debug_port u_ila_0/probe26 [get_nets [list clk_1kHz]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE TRIGGER [get_debug_ports u_ila_0/probe27]
set_property port_width 1 [get_debug_ports u_ila_0/probe27]
connect_debug_port u_ila_0/probe27 [get_nets [list clk_2_5MHz]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE TRIGGER [get_debug_ports u_ila_0/probe28]
set_property port_width 1 [get_debug_ports u_ila_0/probe28]
connect_debug_port u_ila_0/probe28 [get_nets [list clk_10kHz]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE TRIGGER [get_debug_ports u_ila_0/probe29]
set_property port_width 1 [get_debug_ports u_ila_0/probe29]
connect_debug_port u_ila_0/probe29 [get_nets [list clk_50kHz]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE TRIGGER [get_debug_ports u_ila_0/probe30]
set_property port_width 1 [get_debug_ports u_ila_0/probe30]
connect_debug_port u_ila_0/probe30 [get_nets [list clk_100kHz]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe31]
set_property port_width 1 [get_debug_ports u_ila_0/probe31]
connect_debug_port u_ila_0/probe31 [get_nets [list main/d_ZA_ESR/D_failure_sum]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA_AND_TRIGGER [get_debug_ports u_ila_0/probe32]
set_property port_width 1 [get_debug_ports u_ila_0/probe32]
connect_debug_port u_ila_0/probe32 [get_nets [list Letze_DEBUG_Chance/d_FPGA_Freigabe]]
create_debug_port u_ila_0 probe
set_property PROBE_TYPE DATA [get_debug_ports u_ila_0/probe33]
set_property port_width 1 [get_debug_ports u_ila_0/probe33]
connect_debug_port u_ila_0/probe33 [get_nets [list Letze_DEBUG_Chance/d_FPGA_quit]]
set_property C_CLK_INPUT_FREQ_HZ 300000000 [get_debug_cores dbg_hub]
set_property C_ENABLE_CLK_DIVIDER false [get_debug_cores dbg_hub]
set_property C_USER_SCAN_CHAIN 1 [get_debug_cores dbg_hub]
connect_debug_port dbg_hub/clk [get_nets clk_out1]
