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

entity Debug_Contr_Netz is
    Port (
        i_clk : in STD_LOGIC;
        
        i_I_Netz_d     : in sfixed (10 downto -13);
        i_I_Netz_q     : in sfixed (10 downto -13);
        --i_U_Netz_d     : in sfixed (10 downto -13);
        --i_U_Netz_q     : in sfixed (10 downto -13);    
        
        i_I_Netz_d_soll     : in sfixed (10 downto -13);
        i_I_Netz_q_soll     : in sfixed (10 downto -13);

        i_I_Netz_d_lim     : in sfixed (10 downto -13);
        i_I_Netz_q_lim     : in sfixed (10 downto -13);
        
        
        i_I_Netz_alpha : in sfixed (10 downto -13);
        i_I_Netz_beta : in sfixed (10 downto -13);
        
        --i_I_Netz_a : in sfixed (10 downto -13);
        --i_I_Netz_b : in sfixed (10 downto -13);
        --i_I_Netz_c : in sfixed (10 downto -13);
        
        
--        i_I_soll_a : in sfixed (10 downto -13);
--        i_I_soll_b : in sfixed (10 downto -13);
--        i_I_soll_c : in sfixed (10 downto -13);
        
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
        
        i_theta_PLL : in sfixed (2 downto -21);
        
        --i_Trigger_Freigabe : in std_logic;
        
        --i_Trigger_Start_HN : in std_logic;
	    --i_Trigger_reset_Regler: in std_logic;
	    --i_Trigger_freigabe_PWM : in std_logic;
	    
	    i_kAD : in sfixed (10 downto -13);
        --i_kp : in sfixed (8 downto -1);
        --i_ki : in sfixed (19 downto 5);
        i_kp_UZK : in sfixed (-4 downto -14);
        i_ki_UZK : in sfixed (0 downto -10)
        --i_limVal_i_Soll : in sfixed(10 downto -13);
        --i_ki_res : in sfixed (19 downto 5);
        --i_hc_enabled : in std_logic;
        --i_BTC_enabled : in STD_LOGIC
        
        
        
--        i_timer_Durchlauf_Ende : in std_logic;
--        i_Regelungszyklus_Trigger : in std_logic
    );
end Debug_Contr_Netz;

architecture Behavioral of Debug_Contr_Netz is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
--Datensignale
--signal d_I_Netz_d, d_I_Netz_q : signed(13 downto 0);
signal d_I_Netz_d_soll, d_I_Netz_q_soll : signed(13 downto 0);
--signal d_I_Netz_d_lim : signed(13 downto 0);
--signal d_I_Netz_q_lim : signed(13 downto 0);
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

signal d_theta_PLL : signed(13 downto 0);
signal d_Trigger_Freigabe : std_logic;

signal d_Trigger_Start_HN : std_logic;
signal d_Trigger_reset_Regler: std_logic;
signal d_Trigger_freigabe_PWM : std_logic;

signal	      d_kAD :               signed(13 downto 0);
--signal        d_kp :                signed(13 downto 0);
--signal        d_ki :                signed(13 downto 0);
signal        d_kp_UZK :            signed(13 downto 0);
signal        d_ki_UZK :            signed(13 downto 0);
--signal        d_limVal_i_Soll :     signed(13 downto 0);
--signal        d_ki_res :            signed(13 downto 0);
signal        d_hc_enabled :        std_logic;
signal        d_BTC_enabled :       STD_LOGIC;
        

--Timing Signale
--signal d_timer_Durchlauf_Ende : std_logic;
----Debug-Abtastclock
--signal d_Regelungszyklus_Trigger : std_logic;

attribute mark_debug : string;
--attribute mark_debug of d_I_Netz_d : signal is "true";
--attribute mark_debug of d_I_Netz_q  : signal is "true";
attribute mark_debug of d_I_Netz_d_soll : signal is "true";
attribute mark_debug of d_I_Netz_q_soll  : signal is "true";
--attribute mark_debug of d_I_Netz_d_lim : signal is "true";
--attribute mark_debug of d_I_Netz_q_lim  : signal is "true";
--attribute mark_debug of d_U_Netz_d : signal is "true";
--attribute mark_debug of d_U_Netz_q : signal is "true";
attribute mark_debug of d_I_Netz_alpha : signal is "true";
attribute mark_debug of d_I_Netz_beta : signal is "true";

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
attribute mark_debug of d_theta_PLL : signal is "true";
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
attribute mark_debug of  d_kp_UZK :            signal is "true";
attribute mark_debug of  d_ki_UZK :            signal is "true";
--attribute mark_debug of  d_limVal_i_Soll :     signal is "true";
--attribute mark_debug of  d_ki_res :            signal is "true";
attribute mark_debug of  d_hc_enabled :        signal is "true";
attribute mark_debug of  d_BTC_enabled :       signal is "true";

attribute mark_debug of  d_U_ZK_TP :       signal is "true";


attribute mark_debug of d_Trigger_Start_HN : signal is "true";
attribute mark_debug of d_Trigger_reset_Regler : signal is "true";
attribute mark_debug of d_Trigger_freigabe_PWM : signal is "true";

--attribute mark_debug of d_timer_Durchlauf_Ende : signal is "true";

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
        --Test <= resize(i_I_Netz_1*100, 14, 0);
        --d_I_Netz_d  <= to_signed( resize(i_I_Netz_d*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_d);
        --d_I_Netz_q  <= to_signed( resize(i_I_Netz_q*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_q);
        
        d_I_Netz_d_soll  <= to_signed( resize(i_I_Netz_d_soll*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_d_soll);
        d_I_Netz_q_soll  <= to_signed( resize(i_I_Netz_q_soll*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_q_soll);   
        
--        d_I_Netz_d_lim  <= to_signed( resize(i_I_Netz_d_lim*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_d_lim);
        --d_I_Netz_q_lim  <= to_signed( resize(i_I_Netz_q_lim*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_q_lim);              
        
        --d_U_Netz_d  <= to_signed( resize(i_U_Netz_d*to_sfixed( 10, 4,0), 13, 0) , d_U_Netz_d);
        --d_U_Netz_q  <= to_signed( resize(i_U_Netz_q*to_sfixed( 10, 4,0), 13, 0) , d_U_Netz_q);
        
        d_U_ZK_TP  <= to_signed( resize(i_U_ZK_TP*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK_TP);
        
        
        d_I_Netz_alpha  <= to_signed( resize(i_I_Netz_alpha*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_alpha);
        d_I_Netz_beta  <= to_signed( resize(i_I_Netz_beta*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_beta);
        
        --d_I_Netz_a  <= to_signed( resize(i_I_Netz_a*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_a);
        --d_I_Netz_b  <= to_signed( resize(i_I_Netz_b*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_b);
        --d_I_Netz_c  <= to_signed( resize(i_I_Netz_c*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_c);
        
--        d_I_soll_a  <= to_signed( resize(i_I_soll_a*to_sfixed( 10, 4,0), 13, 0) , d_I_soll_a);
--        d_I_soll_b  <= to_signed( resize(i_I_soll_b*to_sfixed( 10, 4,0), 13, 0) , d_I_soll_b);
--        d_I_soll_c  <= to_signed( resize(i_I_soll_c*to_sfixed( 10, 4,0), 13, 0) , d_I_soll_c);
        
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
--        d_kp <= to_signed( resize(i_kp*to_sfixed( 10, 4,0), 13, 0) ,  d_kp);
--        d_ki <= to_signed( resize(i_ki*to_sfixed( 1, 4,0), 13, 0) ,  d_ki);       
        d_kp_UZK <= to_signed( resize(i_kp_UZK*to_sfixed(1000, 10,0), 13, 0) ,  d_kp_UZK);
        d_ki_UZK <= to_signed( resize(i_ki_UZK*to_sfixed(1000, 10,0), 13, 0) ,  d_ki_UZK);
        --d_limVal_i_Soll <= to_signed( resize(i_limVal_i_Soll*to_sfixed( 10, 4,0), 13, 0) ,  d_limVal_i_Soll);
        --d_ki_res <= to_signed( resize(i_ki_res*to_sfixed( 1, 4,0), 13, 0) ,  d_ki_res);   
                   
    
        
        
        d_theta_PLL <= to_signed( resize(i_theta_PLL*to_sfixed( 100, 8,0), 13, 0) , d_theta_PLL);
  
    end if;
end process resize_process;
 
end Behavioral;
