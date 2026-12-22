----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.05.2026 13:32:33
-- Design Name: 
-- Module Name: Debug_ZA_and_Triggersignals - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Debug_ZA_and_Triggersignals is
Port (
    clk : in std_logic;
    failure : in std_logic_vector (8 downto 0); 
    failure_sum : in std_logic;
    fertig_Signaltrafo : in std_logic;  
    fertig_PLL : in std_logic;  
    state : in std_logic_vector(2 downto 0); 
    Freig_FPGA : in std_logic; 
    quit_FPGA : in std_logic; 
    reset_PLL : in std_logic; 
    digital_IN_gef : in std_logic_vector (9 downto 0); 
    ext_Failure_IN_gef : in std_logic_vector (5 downto 0) 
    
); 
end Debug_ZA_and_Triggersignals;

architecture Debug of Debug_ZA_and_Triggersignals is

signal D_Failure :  std_logic_vector (8 downto 0); 
signal D_failure_sum :  std_logic;
signal D_fertig_Signaltrafo :  std_logic;  
signal D_fertig_PLL :  std_logic;  
signal D_state :  std_logic_vector(2 downto 0); 
signal D_Freig_FPGA :  std_logic; 
signal D_quit_FPGA :  std_logic; 
signal D_reset_PLL :  std_logic;
signal D_digital_IN_gef :  std_logic_vector (9 downto 0); 
signal D_ext_Failure_IN_gef :  std_logic_vector (5 downto 0);  


 

attribute mark_debug : string;  
attribute mark_debug of D_Failure : signal is "true";
attribute mark_debug of D_failure_sum : signal is "true";
attribute mark_debug of D_fertig_Signaltrafo : signal is "true";
attribute mark_debug of D_fertig_PLL : signal is "true";
attribute mark_debug of D_state : signal is "true";
attribute mark_debug of D_Freig_FPGA : signal is "true";
attribute mark_debug of D_quit_FPGA : signal is "true";
attribute mark_debug of D_reset_PLL : signal is "true";
attribute mark_debug of D_digital_IN_gef : signal is "true";
attribute mark_debug of D_ext_Failure_IN_gef : signal is "true";



begin

debug_process : process (clk)
begin 
    if rising_edge(clk) then 
        D_Failure <= failure; 
        D_failure_sum <= failure_sum; 
        D_fertig_Signaltrafo <= fertig_Signaltrafo; 
        D_fertig_PLL <= fertig_PLL;  
        D_state <= state;  
        D_Freig_FPGA <= Freig_FPGA;  
        D_quit_FPGA <= quit_FPGA; 
        D_reset_PLL <= reset_PLL;
        D_digital_IN_gef <= digital_IN_gef; 
        D_ext_Failure_IN_gef <= ext_Failure_IN_gef; 
    end if; 
end process debug_process; 
end Debug;
