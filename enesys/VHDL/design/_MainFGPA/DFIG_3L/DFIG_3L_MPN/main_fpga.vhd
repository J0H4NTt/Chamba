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
    i_Bus_V2         : in STD_LOGIC_VECTOR(2 downto 0);
    i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0); -- 10 bit vorhanden, aber nur 0...5 angeschlossen (s. Anschlussbelegung MPN)
    i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
    i_Bus            : in STD_LOGIC_VECTOR(19 downto 0);

    -- Outputs:
    o_FPGA_quit      : out STD_LOGIC;
    o_FPGA_Freigabe  : out STD_LOGIC;
    o_dig_FPGA       : out STD_LOGIC_VECTOR(9 downto 0); -- 10 bit vorhanden, aber nur 0...7 angeschlossen (s. Anschlussbelegung MPN)
    o_Bus_V2         : out STD_LOGIC_VECTOR(6 downto 0);
    o_LWL            : out STD_LOGIC_VECTOR(11 downto 0)
);
end main_FPGA;


architecture STRUCTURE of main_FPGA is

-- ################################################################################################
-- component declaration
component clk_wiz_0 is
  Port ( 
    clk_out1 : out STD_LOGIC;
    clk_out2 : out STD_LOGIC;
    reset : in STD_LOGIC;
    clk_in1 : in STD_LOGIC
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

component ESR_main is
Port (
    -- Clock:
    i_clk_100MHz        : in std_logic;     
    i_Debug_5MHz          : in std_logic;   
    
    -- Reset:
	o_global_reset      : out STD_LOGIC;
    
    -- ADC:
    o_ADC_Sample        : out STD_LOGIC;
	i_ADC_Messwerte		: in t_ADC_Messwerte;
    i_ADC_Status        : in t_ADC_Status;
	
	-- Inputs:
    i_Bus_V2            : in STD_LOGIC_VECTOR(2 downto 0); -- 3 Bit von uC (X1) zum FPGA (SV2) => 10. bit => Index 9
    i_dig_FPGA_OPAL     : in STD_LOGIC_VECTOR(9 downto 0); -- digitale Einhänge über OPAL
    i_ext_fault         : in STD_LOGIC_VECTOR(5 downto 0); -- weitere Fehlersignale an MPN anschließbar und hier einlesbar (s. FPGA SV6)
    i_Bus_X6_SV1        : in STD_LOGIC_VECTOR(19 downto 0); -- 20 bits von uC (X6) in FPGA (SV1) einlesen

    -- Outputs:
    o_FPGA_HW_quit      : out STD_LOGIC; -- "clear_faults_uC" ==> geht auf HW-Fehlerlogik für Impulssperre!
    o_FPGA_HW_Freigabe  : out STD_LOGIC; -- "Freigabe_uC" ==> geht auf HW-Logik für Impulssperre!
    o_dig_FPGA_OPAL     : out STD_LOGIC_VECTOR(9 downto 0); -- digitale Ausgänge zu OPAL
    o_Bus_V2            : out STD_LOGIC_VECTOR(6 downto 0); -- Bussystem mit 9 bits von FPGA (SV2) zu uC (X1)
    o_LWL               : out STD_LOGIC_VECTOR(11 downto 0)	-- Gate-Signale
    );
end component;

component DFIG_3L_N_main is
Port (
    -- Clock:
    i_clk_100MHz        : in std_logic; 
    --i_clk_10MHz         : in std_logic;    
    i_Debug_5MHz          : in std_logic;  
    --i_clk_cd2           : in std_logic;  
    
    -- Reset:
	o_global_reset      : out STD_LOGIC;
    
    -- ADC:
    o_ADC_Sample        : out STD_LOGIC;
	i_ADC_Messwerte		: in t_ADC_Messwerte;
    i_ADC_Status        : in t_ADC_Status;
	
	-- Inputs:
    i_Bus_V2            : in STD_LOGIC_VECTOR(2 downto 0); -- 3 Bit von uC (X1) zum FPGA (SV2) => 10. bit => Index 9
    i_dig_FPGA_OPAL     : in STD_LOGIC_VECTOR(9 downto 0); -- digitale Einhänge über OPAL. 10 bit vorhanden, aber nur 0...5 angeschlossen (s. Anschlussbelegung MPN)
    i_ext_fault         : in STD_LOGIC_VECTOR(5 downto 0); -- weitere Fehlersignale an MPN anschließbar und hier einlesbar (s. FPGA SV6)
    i_Bus_X6_SV1        : in STD_LOGIC_VECTOR(19 downto 0); -- 20 bits von uC (X6) in FPGA (SV1) einlesen

    -- Outputs:
    o_FPGA_HW_quit      : out STD_LOGIC; -- "clear_faults_uC" ==> geht auf HW-Fehlerlogik für Impulssperre!
    o_FPGA_HW_Freigabe  : out STD_LOGIC; -- "Freigabe_uC" ==> geht auf HW-Logik für Impulssperre!
    o_dig_FPGA_OPAL     : out STD_LOGIC_VECTOR(9 downto 0); -- digitale Ausgänge zu OPAL. 10 bit vorhanden, aber nur 0...7 angeschlossen (s. Anschlussbelegung MPN)
    o_Bus_V2            : out STD_LOGIC_VECTOR(6 downto 0); -- Bussystem mit 9 bits von FPGA (SV2) zu uC (X1)
    o_LWL               : out STD_LOGIC_VECTOR(11 downto 0)	-- Gate-Signale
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

--############################ Signal Declaration ############################

-- global reset
signal global_reset         : STD_LOGIC := '0'; -- Global reset signal for the overall internal logic. 

-- clocks
signal r_clk_100MHz           : STD_LOGIC  := '0'; -- Internal clock for all logic operation. Derived by an clock wizard based MMCM.
--signal r_clk_10MHz            : STD_LOGIC  := '0'; -- Internal clock 10 MHz
signal r_clk_5MHz             : STD_LOGIC  := '0'; -- Internal clock 5 MHz
--signal r_clk_cd2              : STD_LOGIC  := '0'; -- clock domain 2 für PLL


-- ADC signals
signal r_sample_command     : STD_LOGIC;
signal r_ADC_Messwerte      : t_ADC_Messwerte := c_ADC_Messwerte_Init;
signal r_ADC_Status         : t_ADC_Status;


-- FPGA digital inpus
signal r_Bus_V2_9_in        : STD_LOGIC := '0';
signal r_Bus_V2_in          : STD_LOGIC_VECTOR(2 downto 0) := (others => '0'); 
signal r_dig_FPGA_in        : STD_LOGIC_VECTOR(9 downto 0) := "0000000000";
signal r_ext_fault_in       : STD_LOGIC_VECTOR(5 downto 0) := "000000";
signal r_Bus_in             : STD_LOGIC_VECTOR(19 downto 0) := "00000000000000000000";

-- FPGA digital outputs
signal r_FPGA_quit_out      : STD_LOGIC;
signal r_FPGA_Freigabe_out  : STD_LOGIC;
signal r_dig_FPGA_out       : STD_LOGIC_VECTOR(9 downto 0);
signal r_Bus_V2_out         : STD_LOGIC_VECTOR(6 downto 0);
signal r_LWL_S12_out        : STD_LOGIC_VECTOR(11 downto 0);

-- clocks (Frequenzteiler) für capture
signal clk_1kHz : STD_LOGIC;
signal clk_10kHz : STD_LOGIC;
signal clk_50kHz : STD_LOGIC;
signal clk_100kHz : STD_LOGIC;  
signal clk_2_5MHz : STD_LOGIC;
--signal r_dbg_clk_10MHz  : std_logic := '0';

attribute mark_debug : string;
--attribute mark_debug of r_LWL_S12_out         : signal is "true";
-- clocks für das capturing
attribute mark_debug of r_clk_5MHz, clk_1kHz, clk_10kHz, clk_50kHz, clk_100kHz, clk_2_5MHz : signal is "true";

    
begin

--############################ Component Instantiation ############################ 
clk_wiz : clk_wiz_0
    Port Map (
        clk_in1 => i_clk_100MHz,
        reset => global_reset,
        clk_out1 => r_clk_100MHz,
        clk_out2 => r_clk_5MHz
    );

ADC : ADC_Interface
    Generic Map (
        i_Clk_Period_ns => 10.0 -- 100 MHz ^= 10 ns duty circle
    )
    Port Map (
        i_Clk => r_clk_100MHz,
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

main : DFIG_3L_N_main
    Port Map(
		-- Clock:
        i_clk_100MHz        => r_clk_100MHz,
        i_Debug_5MHz        => r_clk_5MHz,
		
		-- Reset:
        o_global_reset  => global_reset,
		
		-- ADC:
        o_ADC_Sample    => r_sample_command,
		i_ADC_Messwerte => r_ADC_Messwerte,
		i_ADC_Status    => r_ADC_Status,
		
		-- Insert your generated port map from the .xdc file here:	
		-- Inputs:
        i_Bus_V2  => r_Bus_V2_in,
        i_dig_FPGA_OPAL => r_dig_FPGA_in,
        i_ext_fault     => r_ext_fault_in,
        i_Bus_X6_SV1    => r_Bus_in,

        -- Outputs:
        o_FPGA_HW_quit  => r_FPGA_quit_out,
        o_FPGA_HW_Freigabe => r_FPGA_Freigabe_out,
        o_dig_FPGA_OPAL => r_dig_FPGA_out,
        o_Bus_V2        => r_Bus_V2_out,
        o_LWL           => r_LWL_S12_out -- r_LWL_S12_out => r_LWL -- siehe Definition IGBT-Nummerierung. In "_inst" ist eine Komponente einzubinden, welche die Signale korrekt zuordnet!
    );
    
debug_clocks : debug_clockGen
    Port map (
           i_clk => r_clk_5MHz,
           o_clk_1kHz => clk_1kHz,
           o_clk_10kHz => clk_10kHz,
           o_clk_50kHz => clk_50kHz,
           o_clk_100kHz => clk_100kHz,
           o_clk_2_5MHz => clk_2_5MHz    
);


r_Bus_V2_in         <= i_Bus_V2;
--r_Bus_V2_9_in       <= i_Bus_V2_9;
r_dig_FPGA_in       <= i_dig_FPGA;   
r_ext_fault_in      <= i_ext_failure;
r_Bus_in            <= i_Bus;         
                    
                    
o_FPGA_quit         <= r_FPGA_quit_out;
o_FPGA_Freigabe     <= r_FPGA_Freigabe_out;
o_dig_FPGA          <= r_dig_FPGA_out;
o_Bus_V2            <= r_Bus_V2_out;
o_LWL               <= r_LWL_S12_out;



end architecture STRUCTURE;

