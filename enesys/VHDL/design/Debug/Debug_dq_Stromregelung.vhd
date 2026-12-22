----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 04.07.2017 21:10:55
-- Design Name: 
-- Module Name: U_transf - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Calculates real phase-to-ground voltages from ADC integer phase-to-phaes voltages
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

entity Debug_dq_Stromregelung is
    Port (
        i_clk           : in STD_LOGIC;
        i_kp            : in sfixed (4 downto -5);
        i_ki            : in sfixed (14 downto 0);
        i_limVal        : in integer range 0 to 1023;	
        i_I_Soll_d      : in sfixed (10 downto -13); --Netzstr me d,q;
        i_I_Soll_q      : in sfixed (10 downto -13); --Netzstr me d,q
        i_I_Netz_d      : in sfixed (10 downto -13); --Netzstr me d,q
        i_I_Netz_q      : in sfixed (10 downto -13); --Netzstr me d,q
        i_U_Netz_d      : in sfixed (10 downto -13); --Netzspannungen d,q
        i_U_Netz_q      : in sfixed (10 downto -13); --Netzspannungen d,q
        i_lim_flag      : in STD_LOGIC;
        i_U_RM_d_soll   : in sfixed (10 downto -13);
        i_U_RM_q_soll   : in sfixed (10 downto -13);
        i_URd_soll_lim  : in sfixed (10 downto -13);
        i_URq_soll_lim  : in sfixed (10 downto -13);
        i_e_d           : in sfixed (11 downto -13);
        i_e_q           : in sfixed (11 downto -13)
    );
end Debug_dq_Stromregelung;

architecture Behavioral of Debug_dq_Stromregelung is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
signal d_kp             : signed(14 downto 0); --Faktor 10
signal d_ki             : signed(14 downto 0); --Faktor 1
signal d_limVal         : integer range 0 to 1023;
signal d_I_Soll_d       : signed(14 downto 0); --Faktor 10
signal d_I_Soll_q       : signed(14 downto 0); --Faktor 10
signal d_I_Netz_d       : signed(14 downto 0); --Faktor 10
signal d_I_Netz_q       : signed(14 downto 0); --Faktor 10
signal d_lim_flag       : std_logic;
signal d_U_RM_d_soll    : signed(14 downto 0); --Faktor 10
signal d_U_RM_q_soll    : signed(14 downto 0); --Faktor 10
signal d_URd_soll_lim   : signed(14 downto 0); --Faktor 10
signal d_URq_soll_lim   : signed(14 downto 0); --Faktor 10

signal d_e_d            : signed(14 downto 0); --Faktor 10
signal d_e_q            : signed(14 downto 0); --Faktor 10

signal d_timer : std_logic;

attribute mark_debug : string;

attribute mark_debug of d_kp           : signal is "true";
attribute mark_debug of d_ki           : signal is "true";
attribute mark_debug of d_limVal       : signal is "true";
attribute mark_debug of d_I_Soll_d     : signal is "true";
attribute mark_debug of d_I_Soll_q     : signal is "true";
attribute mark_debug of d_I_Netz_d     : signal is "true";
attribute mark_debug of d_I_Netz_q     : signal is "true";
attribute mark_debug of d_lim_flag     : signal is "true";
attribute mark_debug of d_U_RM_d_soll  : signal is "true";
attribute mark_debug of d_U_RM_q_soll  : signal is "true";
attribute mark_debug of d_URd_soll_lim : signal is "true";
attribute mark_debug of d_URq_soll_lim : signal is "true";

attribute mark_debug of d_e_d : signal is "true";
attribute mark_debug of d_e_q : signal is "true";




signal clk : std_logic;

begin                 
 -- ################################################################################################
-- signal assignment


 -- ################################################################################################
 -- process

clk <= i_clk;

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then 
    -- Resize debug signals
        --Test <= resize(i_I_Netz_1*100, 14, 0);
        
        d_kp           <= to_signed( resize(i_kp*to_sfixed( 100, 7,0), 14, 0) , d_kp);
        d_ki           <= to_signed( resize(i_ki, 14, 0) , d_ki);
        d_limVal       <= i_limVal;
        d_I_Soll_d     <= to_signed( resize(i_I_Soll_d*to_sfixed( 10, 4,0), 14, 0) , d_I_Soll_d);
        d_I_Soll_q     <= to_signed( resize(i_I_Soll_q*to_sfixed( 10, 4,0), 14, 0) , d_I_Soll_q);
        d_I_Netz_d     <= to_signed( resize(i_I_Netz_d*to_sfixed( 10, 4,0), 14, 0) , d_I_Netz_d);
        d_I_Netz_q     <= to_signed( resize(i_I_Netz_q*to_sfixed( 10, 4,0), 14, 0) , d_I_Netz_q);
        d_lim_flag     <= i_lim_flag;
        d_U_RM_d_soll  <= to_signed( resize(i_U_RM_d_soll*to_sfixed( 10, 4,0), 14, 0) , d_U_RM_d_soll);
        d_U_RM_q_soll  <= to_signed( resize(i_U_RM_q_soll*to_sfixed( 10, 4,0), 14, 0) , d_U_RM_q_soll);
        d_URd_soll_lim <= to_signed( resize(i_URd_soll_lim*to_sfixed( 10, 4,0), 14, 0) , d_URd_soll_lim);
        d_URq_soll_lim <= to_signed( resize(i_URq_soll_lim*to_sfixed( 10, 4,0), 14, 0) , d_URq_soll_lim);
        
        d_e_d <= to_signed( resize(i_e_d*to_sfixed( 10, 4,0), 14, 0) , d_e_d);
        d_e_q <= to_signed( resize(i_e_q*to_sfixed( 10, 4,0), 14, 0) , d_e_q);
        
        
--        d_e  <= to_signed( resize(i_e*to_sfixed( 10, 4,0), 15, 0) , d_e);
--        d_e_AWU  <= to_signed( resize(i_e_AWU*to_sfixed( 10, 4,0), 15, 0) , d_e_AWU);
        
--        d_DI_Integr  <= to_signed( resize(i_DI_Integr*to_sfixed( 1000, 10,0), 15, 0) , d_DI_Integr);
        
--        d_I_Wert  <= to_signed( resize(i_I_Wert*to_sfixed( 10, 4,0), 14, 0) , d_I_Wert);
--        d_P_Wert  <= to_signed( resize(i_P_Wert*to_sfixed( 10, 4,0), 14, 0) , d_P_Wert);
        
--        d_Summe  <= to_signed( resize(i_Summe*to_sfixed( 10, 4,0), 14, 0) , d_Summe);
--        d_kp     <= to_signed( resize(i_kp*to_sfixed( 10, 4,0), 14, 0) , d_kp);
--        d_ki     <= to_signed( resize(i_ki, 19, 0) , d_ki);
--        d_timer <= i_timer;
    end if;
end process resize_process;
 
end Behavioral;
