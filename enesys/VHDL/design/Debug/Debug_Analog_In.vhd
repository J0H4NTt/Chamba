----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 22.04.2022
-- Design Name: 
-- Module Name: Debug_Contr_Netz - Behavioral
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
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Debug_Analog_In is
    Port (
        i_clk : in STD_LOGIC;
        
		i_IL_1    : in  integer range -8192 to 8191;
		i_IL_2    : in  integer range -8192 to 8191;
		i_IL_3    : in  integer range -8192 to 8191;
		i_IL_4    : in  integer range -8192 to 8191;
		i_IL_5    : in  integer range -8192 to 8191;
		i_IL_6    : in  integer range -8192 to 8191;
		i_UL_1    : in  integer range -8192 to 8191;
		i_UL_2    : in  integer range -8192 to 8191;
		i_UL_3    : in  integer range -8192 to 8191;
		i_UL_4    : in  integer range -8192 to 8191;
		i_UL_5    : in  integer range -8192 to 8191;
		i_UL_6    : in  integer range -8192 to 8191;
		i_ana3    : in  integer range -8192 to 8191;
		i_ana4    : in  integer range -8192 to 8191;
		i_N_U     : in  integer range -8192 to 8191;
		i_M_U     : in  integer range -8192 to 8191  ;
		i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0)
    );
end Debug_Analog_In;

architecture Debug of Debug_Analog_In is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
--Datensignale
signal d_I_HN_1    : integer range -8192 to 8191;
signal d_I_HN_2    : integer range -8192 to 8191;
signal d_I_C_HN_1    : integer range -8192 to 8191;
signal d_I_UN_1    : integer range -8192 to 8191;
signal d_I_UN_2    : integer range -8192 to 8191;
signal d_I_UN_3    : integer range -8192 to 8191;
signal d_I_C_HN_2    : integer range -8192 to 8191;
signal d_U_ZK    : integer range -8192 to 8191;
signal d_U_d_Soll    : integer range -8192 to 8191;
signal d_U_q_Soll    : integer range -8192 to 8191;
signal d_U_HN_12    : integer range -8192 to 8191;
signal d_U_HN_23    : integer range -8192 to 8191;
signal d_U_UN_12    : integer range -8192 to 8191;
signal d_U_UN_23    : integer range -8192 to 8191;
signal d_I_C_UN_1     : integer range -8192 to 8191;
signal d_I_C_UN_2     : integer range -8192 to 8191;
signal d_dig_FPGA       : STD_LOGIC_VECTOR(9 downto 0);

--Timing Signale
--signal d_timer_Durchlauf_Ende : std_logic;
----Debug-Abtastclock
--signal d_Regelungszyklus_Trigger : std_logic;

attribute mark_debug : string;
attribute mark_debug of d_I_HN_1 : signal is "true";
attribute mark_debug of d_I_HN_2 : signal is "true";
attribute mark_debug of d_I_C_HN_2 : signal is "true";
attribute mark_debug of d_I_UN_1 : signal is "true";
attribute mark_debug of d_I_UN_2 : signal is "true";
attribute mark_debug of d_I_UN_3 : signal is "true";
attribute mark_debug of d_I_C_HN_1 : signal is "true";
attribute mark_debug of d_U_ZK : signal is "true";
attribute mark_debug of d_U_d_Soll : signal is "true";
attribute mark_debug of d_U_q_Soll : signal is "true";
attribute mark_debug of d_U_HN_12 : signal is "true";
attribute mark_debug of d_U_HN_23 : signal is "true";
attribute mark_debug of d_U_UN_12 : signal is "true";
attribute mark_debug of d_U_UN_23 : signal is "true";
attribute mark_debug of d_I_C_UN_1 : signal is "true";
attribute mark_debug of d_I_C_UN_2 : signal is "true";
attribute mark_debug of d_dig_FPGA : signal is "true";


begin                 
 -- ################################################################################################
-- signal assignment


 -- ################################################################################################
 -- process

debug_process : process (i_clk)
begin
    if rising_edge (i_clk) then 
    -- Resize debug signals
        d_I_HN_1 <= i_IL_1;
		d_I_HN_2 <= i_IL_2;
		d_I_C_HN_2 <= i_IL_3;
		d_I_UN_1 <= i_IL_4;
		d_I_UN_2 <= i_IL_5;
		d_I_UN_3 <= i_IL_6;
		d_I_C_HN_1 <= i_M_U;
		d_U_ZK <= i_N_U;
		d_U_d_Soll <= i_UL_1;
		d_U_q_Soll <= i_UL_2;
		d_U_HN_12 <= i_UL_3;
		d_U_HN_23 <= i_UL_4;
		d_U_UN_12 <= i_UL_5;
		d_U_UN_23 <= i_UL_6;
		d_I_C_UN_1 <= i_ana3;
		d_I_C_UN_2 <= i_ana4;
		
		d_dig_FPGA <= i_dig_FPGA;
        
    end if;
end process debug_process;
 
end Debug;
