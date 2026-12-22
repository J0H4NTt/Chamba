# General device configuration parameters:
# 'Configuration' meaning the process of loading the FPGA design in to the silicon.
# Set operating voltage of configuration bank to 3.3V:
set_property CONFIG_VOLTAGE 3.3 [current_design]; # <InUse>
# CFGBVS_0 Pin should be referred to VCCO meaning 3.3V. However, in our design, CFGBVS_0 is unconnected, but this config works in the past:
set_property CFGBVS VCCO [current_design]; # <InUse>

# Clocking:
# Define the primary 100 MHz input clock. The clock is connected to a Clock-Capable input pin.
set_property IOSTANDARD LVCMOS33 [get_ports i_Clk_100MHz]; # <InUse>
set_property PACKAGE_PIN M21 [get_ports i_Clk_100MHz]; # <InUse>
# The clock wizard creates the relevant constrains for the input clock pin. Therefore, the next commented lines are for information only:
# Declare the i_Clk_100MHz port to be a clock with 10.0 ns period and 50% duty cycle:
# create_clock -period 10.000 -name i_Clk_100MHz -waveform {0.000 5.000} [get_ports i_Clk_100MHz]

# ADC1:
# Define the interface inputs from the first ADC. All interface pins are 3.3V based. Shared control interface pins are defined later.
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[0]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[1]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[2]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[3]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[4]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[5]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[6]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[7]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[8]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[9]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[10]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[11]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[12]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[13]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[14]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC1_DATA[15]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC1_BUSY]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC1_FRSTDATA]; # <InUse>
set_property PACKAGE_PIN U25 [get_ports {i_ADC1_DATA[0]}]; # <InUse>
set_property PACKAGE_PIN U26 [get_ports {i_ADC1_DATA[1]}]; # <InUse>
set_property PACKAGE_PIN V26 [get_ports {i_ADC1_DATA[2]}]; # <InUse>
set_property PACKAGE_PIN W26 [get_ports {i_ADC1_DATA[3]}]; # <InUse>
set_property PACKAGE_PIN AB26 [get_ports {i_ADC1_DATA[4]}]; # <InUse>
set_property PACKAGE_PIN AC26 [get_ports {i_ADC1_DATA[5]}]; # <InUse>
set_property PACKAGE_PIN W25 [get_ports {i_ADC1_DATA[6]}]; # <InUse>
set_property PACKAGE_PIN Y26 [get_ports {i_ADC1_DATA[7]}]; # <InUse>
set_property PACKAGE_PIN Y25 [get_ports {i_ADC1_DATA[8]}]; # <InUse>
set_property PACKAGE_PIN AA25 [get_ports {i_ADC1_DATA[9]}]; # <InUse>
set_property PACKAGE_PIN V24 [get_ports {i_ADC1_DATA[10]}]; # <InUse>
set_property PACKAGE_PIN W24 [get_ports {i_ADC1_DATA[11]}]; # <InUse>
set_property PACKAGE_PIN AA24 [get_ports {i_ADC1_DATA[12]}]; # <InUse>
set_property PACKAGE_PIN AB25 [get_ports {i_ADC1_DATA[13]}]; # <InUse>
set_property PACKAGE_PIN AA22 [get_ports {i_ADC1_DATA[14]}]; # <InUse>
set_property PACKAGE_PIN AA23 [get_ports {i_ADC1_DATA[15]}]; # <InUse>
set_property PACKAGE_PIN AB24 [get_ports i_ADC1_BUSY]; # <InUse>
set_property PACKAGE_PIN AC24 [get_ports i_ADC1_FRSTDATA]; # <InUse>

# ADC2:
# Define the interface inputs from the second ADC. All interface pins are 3.3V based. Shared control interface pins are defined later.
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[0]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[1]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[2]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[3]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[4]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[5]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[6]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[7]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[8]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[9]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[10]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[11]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[12]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[13]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[14]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports {i_ADC2_DATA[15]}]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC2_BUSY]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports i_ADC2_FRSTDATA]; # <InUse>
set_property PACKAGE_PIN AE18 [get_ports {i_ADC2_DATA[0]}]; # <InUse>
set_property PACKAGE_PIN AF18 [get_ports {i_ADC2_DATA[1]}]; # <InUse>
set_property PACKAGE_PIN Y18 [get_ports {i_ADC2_DATA[2]}]; # <InUse>
set_property PACKAGE_PIN AA18 [get_ports {i_ADC2_DATA[3]}]; # <InUse>
set_property PACKAGE_PIN AE17 [get_ports {i_ADC2_DATA[4]}]; # <InUse>
set_property PACKAGE_PIN AF17 [get_ports {i_ADC2_DATA[5]}]; # <InUse>
set_property PACKAGE_PIN AA17 [get_ports {i_ADC2_DATA[6]}]; # <InUse>
set_property PACKAGE_PIN AB17 [get_ports {i_ADC2_DATA[7]}]; # <InUse>
set_property PACKAGE_PIN AC17 [get_ports {i_ADC2_DATA[8]}]; # <InUse>
set_property PACKAGE_PIN AD17 [get_ports {i_ADC2_DATA[9]}]; # <InUse>
set_property PACKAGE_PIN Y16 [get_ports {i_ADC2_DATA[10]}]; # <InUse>
set_property PACKAGE_PIN Y17 [get_ports {i_ADC2_DATA[11]}]; # <InUse>
set_property PACKAGE_PIN AB16 [get_ports {i_ADC2_DATA[12]}]; # <InUse>
set_property PACKAGE_PIN AC16 [get_ports {i_ADC2_DATA[13]}]; # <InUse>
set_property PACKAGE_PIN Y15 [get_ports {i_ADC2_DATA[14]}]; # <InUse>
set_property PACKAGE_PIN AA15 [get_ports {i_ADC2_DATA[15]}]; # <InUse>
set_property PACKAGE_PIN W14 [get_ports i_ADC2_BUSY]; # <InUse>
set_property PACKAGE_PIN W15 [get_ports i_ADC2_FRSTDATA]; # <InUse>

# Common ADC1 and ADC2 control pins:
# Define the common control interface to both ADC. All interface pins are outputs and 3.3V based.
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_CS]; # <InUse>
set_property PACKAGE_PIN V23 [get_ports o_ADC_CS]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_RD]; # <InUse>
set_property PACKAGE_PIN W23 [get_ports o_ADC_RD]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_RESET]; # <InUse>
set_property PACKAGE_PIN Y22 [get_ports o_ADC_RESET]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_CONVST]; # <InUse>
set_property PACKAGE_PIN Y23 [get_ports o_ADC_CONVST]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_OS_0]; # <InUse>
set_property PACKAGE_PIN U22 [get_ports o_ADC_OS_0]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_OS_1]; # <InUse>
set_property PACKAGE_PIN V22 [get_ports o_ADC_OS_1]; # <InUse>
set_property IOSTANDARD LVCMOS33 [get_ports o_ADC_OS_2]; # <InUse>
set_property PACKAGE_PIN U21 [get_ports o_ADC_OS_2]; # <InUse>

# SV1:
# Define connection pins of the SV1 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_1}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_2}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_3}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_4}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_5}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_6}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_7}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_8}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_9}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_10}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_11}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_12}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_13}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_14}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_15}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_16}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_17}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_18}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_19}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV1_20}];
set_property PACKAGE_PIN E25 [get_ports {io_SV1_1}]; 
set_property PACKAGE_PIN D25 [get_ports {io_SV1_2}]; 
set_property PACKAGE_PIN G24 [get_ports {io_SV1_3}]; 
set_property PACKAGE_PIN F24 [get_ports {io_SV1_4}]; 
set_property PACKAGE_PIN K22 [get_ports {io_SV1_5}]; 
set_property PACKAGE_PIN K23 [get_ports {io_SV1_6}]; 
set_property PACKAGE_PIN F23 [get_ports {io_SV1_7}]; 
set_property PACKAGE_PIN E23 [get_ports {io_SV1_8}]; 
set_property PACKAGE_PIN J24 [get_ports {io_SV1_9}]; 
set_property PACKAGE_PIN H24 [get_ports {io_SV1_10}];
set_property PACKAGE_PIN G22 [get_ports {io_SV1_11}];
set_property PACKAGE_PIN F22 [get_ports {io_SV1_12}];
set_property PACKAGE_PIN J23 [get_ports {io_SV1_13}];
set_property PACKAGE_PIN H23 [get_ports {io_SV1_14}];
set_property PACKAGE_PIN H21 [get_ports {io_SV1_15}];
set_property PACKAGE_PIN H22 [get_ports {io_SV1_16}];
set_property PACKAGE_PIN K21 [get_ports {io_SV1_17}];
set_property PACKAGE_PIN J21 [get_ports {io_SV1_18}];
set_property PACKAGE_PIN G20 [get_ports {io_SV1_19}];
set_property PACKAGE_PIN G21 [get_ports {io_SV1_20}];

# SV2:
# Define connection pins of the SV2 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_1}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_2}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_3}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_4}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_5}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_6}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_7}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_8}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_9}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_10}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_11}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_12}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_13}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_14}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_15}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_16}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_17}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_18}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_19}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_20}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_21}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_22}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_23}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_24}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_25}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_26}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_27}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_28}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_29}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV2_30}];
set_property PACKAGE_PIN E6 [get_ports {io_SV2_1}];
set_property PACKAGE_PIN D6 [get_ports {io_SV2_2}];
set_property PACKAGE_PIN H8 [get_ports {io_SV2_3}];
set_property PACKAGE_PIN G8 [get_ports {io_SV2_4}];
set_property PACKAGE_PIN H7 [get_ports {io_SV2_5}];
set_property PACKAGE_PIN G7 [get_ports {io_SV2_6}];
set_property PACKAGE_PIN F8 [get_ports {io_SV2_7}];
set_property PACKAGE_PIN F7 [get_ports {io_SV2_8}];
set_property PACKAGE_PIN H6 [get_ports {io_SV2_9}];
set_property PACKAGE_PIN G6 [get_ports {io_SV2_10}];
set_property PACKAGE_PIN H9 [get_ports {io_SV2_11}];
set_property PACKAGE_PIN G9 [get_ports {io_SV2_12}];
set_property PACKAGE_PIN J6 [get_ports {io_SV2_13}];
set_property PACKAGE_PIN J5 [get_ports {io_SV2_14}];
set_property PACKAGE_PIN L8 [get_ports {io_SV2_15}];
set_property PACKAGE_PIN K8 [get_ports {io_SV2_16}];
set_property PACKAGE_PIN J4 [get_ports {io_SV2_17}];
set_property PACKAGE_PIN H4 [get_ports {io_SV2_18}];
set_property PACKAGE_PIN K7 [get_ports {io_SV2_19}];
set_property PACKAGE_PIN K6 [get_ports {io_SV2_20}];
set_property PACKAGE_PIN G4 [get_ports {io_SV2_21}];
set_property PACKAGE_PIN F4 [get_ports {io_SV2_22}];
set_property PACKAGE_PIN G5 [get_ports {io_SV2_23}];
set_property PACKAGE_PIN F5 [get_ports {io_SV2_24}];
set_property PACKAGE_PIN E5 [get_ports {io_SV2_25}];
set_property PACKAGE_PIN D5 [get_ports {io_SV2_26}];
set_property PACKAGE_PIN D4 [get_ports {io_SV2_27}];
set_property PACKAGE_PIN C4 [get_ports {io_SV2_28}];
set_property PACKAGE_PIN B5 [get_ports {io_SV2_29}];
set_property PACKAGE_PIN A5 [get_ports {io_SV2_30}];

# SV3:
# This connector is directly connected to the analog inputs of the ADC. Therefore, no direct connection to the FPGA exists and no constrains are neccessary.

# SV4:
# Define connection pins of the SV4 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
# This pin header was typically used for the IGBT Gate driver signals. This is also visible in the naming and the consideration as output only ports.
set_property IOSTANDARD LVCMOS33 [get_ports o_SV4_S1_U];
set_property IOSTANDARD LVCMOS33 [get_ports o_SV4_S2_U];
set_property IOSTANDARD LVCMOS33 [get_ports o_SV4_S1_V];
set_property IOSTANDARD LVCMOS33 [get_ports o_SV4_S2_V];
set_property IOSTANDARD LVCMOS33 [get_ports o_SV4_S1_W];
set_property IOSTANDARD LVCMOS33 [get_ports o_SV4_S2_W];
set_property PACKAGE_PIN K1 [get_ports o_SV4_S1_U];
set_property PACKAGE_PIN J1 [get_ports o_SV4_S2_U];
set_property PACKAGE_PIN L3 [get_ports o_SV4_S1_V];
set_property PACKAGE_PIN K2 [get_ports o_SV4_S2_V];
set_property PACKAGE_PIN N1 [get_ports o_SV4_S1_W];
set_property PACKAGE_PIN M1 [get_ports o_SV4_S2_W];

# SV5:
# Not existing.

# SV6:
# Define connection pins of the SV6 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_1}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_2}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_3}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_4}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_5}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_6}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_7}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_8}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_9}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_10}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_11}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_12}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_13}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_14}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_15}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV6_16}];
set_property PACKAGE_PIN W1 [get_ports {io_SV6_1}];
set_property PACKAGE_PIN Y1 [get_ports {io_SV6_2}];
set_property PACKAGE_PIN AC1 [get_ports {io_SV6_3}];
set_property PACKAGE_PIN AB1 [get_ports {io_SV6_4}];
set_property PACKAGE_PIN AE1 [get_ports {io_SV6_5}];
set_property PACKAGE_PIN AD1 [get_ports {io_SV6_6}];
set_property PACKAGE_PIN AF3 [get_ports {io_SV6_7}];
set_property PACKAGE_PIN AF2 [get_ports {io_SV6_8}];
set_property PACKAGE_PIN AF5 [get_ports {io_SV6_9}];
set_property PACKAGE_PIN AF4 [get_ports {io_SV6_10}];
set_property PACKAGE_PIN AF20 [get_ports {io_SV6_11}];
set_property PACKAGE_PIN AF19 [get_ports {io_SV6_12}];
set_property PACKAGE_PIN AF23 [get_ports {io_SV6_13}];
set_property PACKAGE_PIN AF22 [get_ports {io_SV6_14}];
set_property PACKAGE_PIN AF25 [get_ports {io_SV6_15}];
set_property PACKAGE_PIN AF24 [get_ports {io_SV6_16}];

# SV7:
# Define connection pins of the SV7 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_1}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_2}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_3}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_4}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_5}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV7_6}];
set_property PACKAGE_PIN A22 [get_ports {io_SV7_1}]; 
set_property PACKAGE_PIN A23 [get_ports {io_SV7_2}]; 
set_property PACKAGE_PIN A24 [get_ports {io_SV7_3}]; 
set_property PACKAGE_PIN A25 [get_ports {io_SV7_4}]; 
set_property PACKAGE_PIN B26 [get_ports {io_SV7_5}]; 
set_property PACKAGE_PIN C26 [get_ports {io_SV7_6}]; 

# SV8:
# Not existing.

# SV9:
# Define connection pins of the SV9 pin header. All IOs configured for 3.3V as this rail powers the repective FPGA-IO-Bank in the PCB design.
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_1}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_2}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_3}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_4}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_5}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_6}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_7}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_8}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_9}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_10}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_11}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_12}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_13}];
set_property IOSTANDARD LVCMOS33 [get_ports {io_SV9_14}];
set_property PACKAGE_PIN R3 [get_ports {io_SV9_1}];
set_property PACKAGE_PIN P4 [get_ports {io_SV9_2}];
set_property PACKAGE_PIN R1 [get_ports {io_SV9_3}];
set_property PACKAGE_PIN P3 [get_ports {io_SV9_4}];
set_property PACKAGE_PIN N3 [get_ports {io_SV9_5}];
set_property PACKAGE_PIN N2 [get_ports {io_SV9_6}];
set_property PACKAGE_PIN L2 [get_ports {io_SV9_7}];
set_property PACKAGE_PIN M2 [get_ports {io_SV9_8}];
set_property PACKAGE_PIN H1 [get_ports {io_SV9_9}];
set_property PACKAGE_PIN B1 [get_ports {io_SV9_10}];
set_property PACKAGE_PIN C1 [get_ports {io_SV9_11}];
set_property PACKAGE_PIN P1 [get_ports {io_SV9_12}];
set_property PACKAGE_PIN U1 [get_ports {io_SV9_13}];
set_property PACKAGE_PIN V1 [get_ports {io_SV9_14}];