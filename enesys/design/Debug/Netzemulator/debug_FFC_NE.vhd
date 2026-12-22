----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 20.02.2022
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

entity debug_FFC_NE is
    Port (
        i_clk : in STD_LOGIC;

        i_I_Netz_alpha : in sfixed (10 downto -13);
        i_I_Netz_beta : in sfixed (10 downto -13);
        
        
        i_U_Netz_alpha : in sfixed (10 downto -13);
        i_U_Netz_beta : in sfixed (10 downto -13);
        
        i_U_a_contr : in sfixed (10 downto -13);
        i_U_b_contr : in sfixed (10 downto -13);
        i_U_c_contr : in sfixed (10 downto -13);
        
        i_U_a_symm : in sfixed (10 downto -13);
        i_U_b_symm : in sfixed (10 downto -13);
        i_U_c_symm : in sfixed (10 downto -13);
        
        i_U_a_Soll  : in sfixed (10 downto -13);
        i_U_b_Soll  : in sfixed (10 downto -13);
        i_U_c_Soll  : in sfixed (10 downto -13);
        
        i_U_ZK_TP  : in sfixed (10 downto -13);
        
        i_U_AD_a_Soll  : in sfixed (10 downto -13);
        i_U_AD_b_Soll  : in sfixed (10 downto -13);
        i_U_AD_c_Soll  : in sfixed (10 downto -13);
        
        i_Trigger_Freigabe : in std_logic;
        
        i_Trigger_Start : in std_logic;
	    i_Trigger_reset_Regler: in std_logic;
	    i_Trigger_freigabe_PWM : in std_logic;
	    
	    i_kAD : in sfixed (10 downto -13);
		
		i_PWM : in std_logic_vector(5 downto 0);
		i_PWM_BTC : in std_logic_vector(5 downto 0);	
		i_PWM_out : in std_logic_vector(5 downto 0)
    );
end debug_FFC_NE;

architecture Behavioral of debug_FFC_NE is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
--signal d_U_Netz_d, d_U_Netz_q : signed(13 downto 0);
signal d_I_Netz_alpha, d_I_Netz_beta : signed(13 downto 0);
--signal d_I_Netz_a, d_I_Netz_b, d_I_Netz_c : signed(13 downto 0);

--signal d_I_soll_a, d_I_soll_b, d_I_soll_c : signed(13 downto 0);

signal d_U_Netz_alpha, d_U_Netz_beta : signed(13 downto 0);
signal d_U_a_Soll, d_U_b_Soll, d_U_c_Soll : signed(13 downto 0);
signal d_U_a_contr, d_U_b_contr, d_U_c_contr : signed(13 downto 0);
signal d_U_a_symm, d_U_b_symm, d_U_c_symm : signed(13 downto 0);
signal d_U_AD_a_Soll, d_U_AD_b_Soll, d_U_AD_c_Soll : signed(13 downto 0);

signal d_U_ZK_TP : signed(13 downto 0);

--signal d_theta_PLL : signed(13 downto 0);
signal d_Trigger_Freigabe : std_logic;

signal d_Trigger_Start : std_logic;
signal d_Trigger_reset_Regler: std_logic;
signal d_Trigger_freigabe_PWM : std_logic;

signal	      d_kAD :               signed(13 downto 0);

signal d_PWM 		: std_logic_vector (5 downto 0); 
signal d_PWM_BTC 		: std_logic_vector (5 downto 0); 
signal d_PWM_out 		: std_logic_vector (5 downto 0); 


--Timing Signale
--signal d_timer_Durchlauf_Ende : std_logic;
----Debug-Abtastclock
--signal d_Regelungszyklus_Trigger : std_logic;

attribute mark_debug : string;
--attribute mark_debug of d_I_Netz_d : signal is "true";
--attribute mark_debug of d_I_Netz_q  : signal is "true";
--attribute mark_debug of d_I_Netz_d_lim : signal is "true";
--attribute mark_debug of d_I_Netz_q_lim  : signal is "true";
--attribute mark_debug of d_U_Netz_d : signal is "true";
--attribute mark_debug of d_U_Netz_q : signal is "true";
attribute mark_debug of d_I_Netz_alpha : signal is "true";
attribute mark_debug of d_I_Netz_beta : signal is "true";

attribute mark_debug of d_U_ZK_TP : signal is "true";

--attribute mark_debug of d_I_Netz_a : signal is "true";
--attribute mark_debug of d_I_Netz_b : signal is "true";
--attribute mark_debug of d_I_Netz_c : signal is "true";

--attribute mark_debug of d_I_soll_a : signal is "true";
--attribute mark_debug of d_I_soll_b : signal is "true";
--attribute mark_debug of d_I_soll_c : signal is "true";

attribute mark_debug of d_U_Netz_alpha : signal is "true";
attribute mark_debug of d_U_Netz_beta : signal is "true";
attribute mark_debug of d_U_a_Soll : signal is "true";
attribute mark_debug of d_U_b_Soll : signal is "true";
attribute mark_debug of d_U_c_Soll : signal is "true";
attribute mark_debug of d_U_AD_a_Soll : signal is "true";
attribute mark_debug of d_U_AD_b_Soll : signal is "true";
attribute mark_debug of d_U_AD_c_Soll : signal is "true";
--attribute mark_debug of d_theta_PLL : signal is "true";
attribute mark_debug of d_Trigger_Freigabe : signal is "true";

attribute mark_debug of  d_U_a_contr : signal is "true";
attribute mark_debug of d_U_b_contr : signal is "true";
attribute mark_debug of d_U_c_contr : signal is "true";

attribute mark_debug of  d_U_a_symm : signal is "true";
attribute mark_debug of d_U_b_symm : signal is "true";
attribute mark_debug of d_U_c_symm : signal is "true";

attribute mark_debug of  d_kAD :                signal is "true";
--attribute mark_debug of  d_kp :                signal is "true";
--attribute mark_debug of  d_ki :                signal is "true";
--attribute mark_debug of  d_kp_UZK :            signal is "true";
--attribute mark_debug of  d_ki_UZK :            signal is "true";
--attribute mark_debug of  d_limVal_i_Soll :     signal is "true";
--attribute mark_debug of  d_ki_res :            signal is "true";


attribute mark_debug of d_Trigger_Start : signal is "true";
attribute mark_debug of d_Trigger_reset_Regler : signal is "true";
attribute mark_debug of d_Trigger_freigabe_PWM : signal is "true";

--attribute mark_debug of d_timer_Durchlauf_Ende : signal is "true";
attribute mark_debug of d_PWM : signal is "true";
attribute mark_debug of d_PWM_BTC : signal is "true";
attribute mark_debug of d_PWM_out : signal is "true";


--attribute mark_debug of d_Regelungszyklus_Trigger : signal is "true";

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
       
        d_U_ZK_TP  <= to_signed( resize(i_U_ZK_TP*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK_TP);
        
        
        d_I_Netz_alpha  <= to_signed( resize(i_I_Netz_alpha*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_alpha);
        d_I_Netz_beta  <= to_signed( resize(i_I_Netz_beta*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_beta);
        
        
        d_U_Netz_alpha  <= to_signed( resize(i_U_Netz_alpha*to_sfixed( 10, 4,0), 13, 0) , d_U_Netz_alpha);
        d_U_Netz_beta  <= to_signed( resize(i_U_Netz_beta*to_sfixed( 10, 4,0), 13, 0) , d_U_Netz_beta);
        
        d_U_a_Soll <= to_signed( resize(i_U_a_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_a_Soll);
        d_U_b_Soll <= to_signed( resize(i_U_b_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_b_Soll);
        d_U_c_Soll <= to_signed( resize(i_U_c_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_c_Soll);
        
        d_U_AD_a_Soll <= to_signed( resize(i_U_AD_a_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_AD_a_Soll);
        d_U_AD_b_Soll <= to_signed( resize(i_U_AD_b_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_AD_b_Soll);
        d_U_AD_c_Soll <= to_signed( resize(i_U_AD_c_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_AD_c_Soll);
        
        
        d_U_a_contr <= to_signed( resize(i_U_a_contr*to_sfixed( 10, 4,0), 13, 0) ,  d_U_a_contr);
        d_U_b_contr <= to_signed( resize(i_U_b_contr*to_sfixed( 10, 4,0), 13, 0) ,  d_U_b_contr);
        d_U_c_contr <= to_signed( resize(i_U_c_contr*to_sfixed( 10, 4,0), 13, 0) ,  d_U_c_contr);
        
        d_U_a_symm <= to_signed( resize(i_U_a_symm*to_sfixed( 10, 4,0), 13, 0) ,  d_U_a_symm);
        d_U_b_symm <= to_signed( resize(i_U_b_symm*to_sfixed( 10, 4,0), 13, 0) ,  d_U_b_symm);
        d_U_c_symm <= to_signed( resize(i_U_c_symm*to_sfixed( 10, 4,0), 13, 0) ,  d_U_c_symm);
        
        
        d_kAD <= to_signed( resize(i_kAD*to_sfixed( 10, 4,0), 13, 0) ,  d_kAD);

        
        
        --d_theta_PLL <= to_signed( resize(i_theta_PLL*to_sfixed( 10, 4,0), 13, 0) , d_theta_PLL);
        
        d_Trigger_Freigabe <= i_Trigger_Freigabe;
--        d_timer_Durchlauf_Ende <= i_timer_Durchlauf_Ende;
--        d_Regelungszyklus_Trigger <= i_Regelungszyklus_Trigger;

        d_Trigger_Start <= i_Trigger_Start;
        d_Trigger_reset_Regler <= i_Trigger_reset_Regler;
        d_Trigger_freigabe_PWM <= i_Trigger_freigabe_PWM;
		-- PWM Signale
		d_PWM <= i_PWM; 
		d_PWM_BTC <= i_PWM_BTC; 
		d_PWM_out <= i_PWM_out; 
		
		
        
    end if;
end process resize_process;
 
end Behavioral;
