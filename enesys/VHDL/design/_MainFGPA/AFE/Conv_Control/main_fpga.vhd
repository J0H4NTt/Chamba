----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke and Benedikt Spichartz
-- 
-- Create Date: 31.07.2017 17:10:00
-- Design Name: 
-- Module Name: main_FPGA - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description:  Framework for all kinds of control algorithms
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 

-- Git eingerichtet
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

library UNISIM;
use UNISIM.VComponents.all;
--use ieee.fixed_pkg.all;
use work.EigeneTypen_pkg.All;


entity main_FPGA is
Port (
    -- Clock:
    i_Clk_100MHz                                                            : in std_logic;    
    --ADC ports
    i_ADC1_BUSY, i_ADC2_BUSY, i_ADC1_FRSTDATA, i_ADC2_FRSTDATA              : in STD_LOGIC;
    i_ADC1_DATA, i_ADC2_DATA                                                : in STD_LOGIC_VECTOR ( 15 downto 0 );
    o_ADC_CONVST, o_ADC_RESET, o_ADC_CS, o_ADC_RD                           : out STD_LOGIC;
    o_ADC_OS_0, o_ADC_OS_1, o_ADC_OS_2                                      : out STD_LOGIC;  
    
    -- Insert your generated port definition from the .xdc file here:	
	-- Inputs:
    --i_Bus_V2_9       : in STD_LOGIC;
    i_Bus_V2       : in STD_LOGIC_VECTOR(2 downto 0);
    i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
    i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
    i_Bus            : in STD_LOGIC_VECTOR(19 downto 0);

    -- Outputs:
    o_FPGA_quit      : out STD_LOGIC;
    o_FPGA_Freigabe  : out STD_LOGIC;
    o_dig_FPGA       : out STD_LOGIC_VECTOR(9 downto 0);
    --o_Bus_V2         : out STD_LOGIC_VECTOR(8 downto 0);
    o_Bus_V2         : out STD_LOGIC_VECTOR(6 downto 0);
    o_LWL            : out STD_LOGIC_VECTOR(11 downto 0)
);
end main_FPGA;


architecture STRUCTURE of main_FPGA is

-- ################################################################################################
-- component declaration
component clk_wiz_0 is
    Port (
        clk_in1     : in STD_LOGIC;
        reset       : in STD_LOGIC;
        clk_out1    : out STD_LOGIC;
        clk_out2    : out STD_LOGIC;
        clk_out3    : out STD_LOGIC
    );
end component;

component debug_clockGen is
    Port (
           i_clk : in STD_LOGIC; -- 5 MHz!
           o_clk_1kHz : out STD_LOGIC;
           o_clk_10kHz : out STD_LOGIC;
           o_clk_50kHz : out STD_LOGIC;
           o_clk_100kHz : out STD_LOGIC;  
           o_clk_2_5MHz : out STD_LOGIC         
           );
end component;

component ADC_Interface is
    Generic ( i_Clk_Period_ns : real );

    Port ( 
        -- Input von anderen FPGA-Module:
        i_Clk            : in STD_LOGIC;
        i_Reset          : in STD_LOGIC;
        i_StarteCycle    : in STD_LOGIC;

        -- Input vom ADC:
        i_ADC1_BUSY      : in STD_LOGIC;
        i_ADC1_FRSTDATA  : in STD_LOGIC;
        i_ADC1_DATA      : in STD_LOGIC_VECTOR ( 15 downto 0 );

        i_ADC2_BUSY      : in STD_LOGIC;
        i_ADC2_FRSTDATA : in STD_LOGIC;
        i_ADC2_DATA      : in STD_LOGIC_VECTOR ( 15 downto 0 );

        -- Output zum ADC:
        o_ADC_CONVST     : out STD_LOGIC;
        o_ADC_RESET      : out STD_LOGIC;
        o_ADC_CS         : out STD_LOGIC;
        o_ADC_RD         : out STD_LOGIC;

        o_ADC_OS_0       : out STD_LOGIC;
        o_ADC_OS_1       : out STD_LOGIC;
        o_ADC_OS_2       : out STD_LOGIC;

        -- Output an andere FPGA-Module:
        o_ADC_Messewerte : out t_ADC_Messwerte;
        o_SamplingFertig : out STD_LOGIC;
        o_AuslesenFertig : out STD_LOGIC;
        o_FehlerKeinBusy : out STD_LOGIC;
        o_FehlerKeinFrstDataSync : out STD_LOGIC
    );
end component;

component AFE_main is
Port (
    -- Clock:
    i_Clk                  : in std_logic;    
    i_Clk_5MHz      : in std_logic;  
     i_clk_312_5MHz          : in std_logic;
    -- Reset:
	o_Reset 			   : out STD_LOGIC;
    
    -- ADC:
    o_ADC_Sample           : out STD_LOGIC;
	i_ADC_Messwerte		   : in t_ADC_Messwerte;
    i_ADC_Status           : in t_ADC_Status; 	
	
	-- Insert your generated port definition from the .xdc file here:
	-- Inputs
    i_Bus_V2       : in STD_LOGIC_VECTOR(2 downto 0);
    i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
    i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
    i_Bus            : in STD_LOGIC_VECTOR(19 downto 0);

    -- Outputs:
    o_FPGA_quit      : out STD_LOGIC;
    o_FPGA_Freigabe  : out STD_LOGIC;
    o_dig_FPGA       : out STD_LOGIC_VECTOR(9 downto 0);
    o_Bus_V2         : out STD_LOGIC_VECTOR(6 downto 0);
    o_LWL            : out STD_LOGIC_VECTOR(11 downto 0)
	
    );
end component;

--############################ Signal Declaration ############################
signal clk : STD_LOGIC  := '0'; -- Internal clock for all logic operation. Derived by an clock wizard based MMCM.
signal clk_5MHz : STD_LOGIC  := '0'; -- Internal clock 10 MHz
signal global_reset : STD_LOGIC := '0'; -- Global reset signal for the overall internal logic. 
signal r_sample_command : STD_LOGIC;
signal r_ADC_Messwerte : t_ADC_Messwerte := c_ADC_Messwerte_Init;
signal r_ADC_Status : t_ADC_Status;

signal clk_1kHz : STD_LOGIC;
signal clk_10kHz : STD_LOGIC;
signal clk_50kHz : STD_LOGIC;
signal clk_100kHz : STD_LOGIC;  
signal clk_2_5MHz : STD_LOGIC;
signal clk_312_5MHz : STD_LOGIC;

--Triggersignale fuer den Debug_Core
attribute mark_debug : string;
attribute mark_debug of clk_5MHz, clk_1kHz, clk_10kHz, clk_50kHz, clk_100kHz, clk_2_5MHz : signal is "true";

begin

--############################ Component Instantiation ############################ 
clk_wiz : clk_wiz_0
    Port Map (
        clk_in1 => i_Clk_100MHz,
        reset => global_reset,
        clk_out1 => clk,
        clk_out2 => clk_5MHz,
        clk_out3 => clk_312_5MHz
    );

debug_clocks : debug_clockGen
    Port map (
           i_clk => clk_5MHz,
           o_clk_1kHz => clk_1kHz,
           o_clk_10kHz => clk_10kHz,
           o_clk_50kHz => clk_50kHz,
           o_clk_100kHz => clk_100kHz,
           o_clk_2_5MHz => clk_2_5MHz    
    );

ADC : ADC_Interface
    Generic Map (
        i_Clk_Period_ns => 10.0 -- 100 MHz ^= 10 ns duty circle
    )
    Port Map (
        i_Clk => Clk,
        i_Reset => global_reset,
        i_StarteCycle => r_sample_command,

        -- Input vom ADC:
        i_ADC1_BUSY => i_ADC1_BUSY,
        i_ADC1_FRSTDATA => i_ADC1_FRSTDATA,
        i_ADC1_DATA => i_ADC1_DATA,

        i_ADC2_BUSY => i_ADC2_BUSY,
        i_ADC2_FRSTDATA => i_ADC2_FRSTDATA,
        i_ADC2_DATA => i_ADC2_DATA,

        -- Output zum ADC:
        o_ADC_CONVST => o_ADC_CONVST,
        o_ADC_RESET => o_ADC_RESET,
        o_ADC_CS => o_ADC_CS,
        o_ADC_RD => o_ADC_RD,

        o_ADC_OS_0 => o_ADC_OS_0,
        o_ADC_OS_1 => o_ADC_OS_1,
        o_ADC_OS_2 => o_ADC_OS_2,
        
        -- Output an andere FPGA-Module:
        o_ADC_Messewerte => r_ADC_Messwerte,
        o_SamplingFertig => r_ADC_Status.SamplingFertig,
        o_AuslesenFertig => r_ADC_Status.AuslesenFertig,
        o_FehlerKeinBusy => r_ADC_Status.FehlerKeinBusy,
        o_FehlerKeinFrstDataSync => r_ADC_Status.FehlerKeinFirstDataSync
    );

AFE_main_inst : AFE_main
    Port Map(
		-- Clock:
        i_Clk => clk,
        i_Clk_5MHz => clk_5MHz,
		i_clk_312_5Mhz => clk_312_5MHz,
		-- Reset:
        o_Reset => global_reset,
		
		-- ADC:
        o_ADC_Sample => r_sample_command,
		i_ADC_Messwerte => r_ADC_Messwerte,
		i_ADC_Status => r_ADC_Status,
		
		-- Insert your generated port map from the .xdc file here:	
		-- Inputs:
        i_Bus_V2 => i_Bus_V2,
        i_dig_FPGA => i_dig_FPGA,
        i_ext_failure => i_ext_failure,
        i_Bus => i_Bus,

        -- Outputs:
        o_FPGA_quit => o_FPGA_quit,
        o_FPGA_Freigabe => o_FPGA_Freigabe,
        o_dig_FPGA => o_dig_FPGA,
        o_Bus_V2 => o_Bus_V2,
        o_LWL => o_LWL		
    );

end architecture STRUCTURE;
