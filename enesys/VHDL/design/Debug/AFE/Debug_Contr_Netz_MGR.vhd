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

entity Debug_Contr_Netz_MGR is
    Port (
        i_clk : in STD_LOGIC;
        
        i_I_Netz_alpha : in sfixed (10 downto -13);
        i_I_Netz_beta : in sfixed (10 downto -13);
        
        i_I_PCC_soll_alpha : in sfixed (10 downto -13); 
        i_I_PCC_soll_beta  : in sfixed (10 downto -13); 
        
        -- externe Vorsteuerung
        i_U_WR_UN_alpha_ref : in sfixed (10 downto -13);
        i_U_WR_UN_beta_ref : in sfixed (10 downto -13);
        -- interne Vorsteuerung
        i_U_PLL_alpha       : in sfixed (10 downto -7); 
        i_U_PLL_beta        : in sfixed (10 downto -7); 
        
        
        i_U_a_Soll  : in sfixed (10 downto -13);
        i_U_b_Soll  : in sfixed (10 downto -13);
        i_U_c_Soll  : in sfixed (10 downto -13);

        i_Trigger_Freigabe : in std_logic;
        --i_Trigger_Start_HN : in std_logic;
	    --i_Trigger_reset_Regler: in std_logic;
	    --i_Trigger_freigabe_PWM : in std_logic;

        i_hc_enabled : in std_logic;
        i_BTC_enabled : in STD_LOGIC;
        i_U_ZK_TP  : in sfixed (10 downto -13);
--        i_timer_Durchlauf_Ende : in std_logic;
--        i_Regelungszyklus_Trigger : in std_logic

		-- Ba Schierholz
        i_theta_Un  : in sfixed (2 downto -21);
        
            -- Ausgangssignale 
        i_U_ref_mod_UN_a            : in sfixed (10 downto -13);
        i_U_ref_mod_UN_b            : in sfixed (10 downto -13);
        i_U_ref_mod_UN_c            : in sfixed (10 downto -13);
        
        i_U_Netz_beta               : in sfixed (10 downto -13);
        
        i_Start                     : in STD_LOGIC;
        i_I_PCC_ref_alpha_UN        : in sfixed (10 downto -13);
        i_I_PCC_ref_beta_UN         : in sfixed (10 downto -13); 
        
        i_Reglerverst_1             : in sfixed (7 downto -5); 
        i_Reglerverst_2             : in sfixed (7 downto -5) 
    );
end Debug_Contr_Netz_MGR;

architecture Behavioral of Debug_Contr_Netz_MGR is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
--Datensignale
--signal d_I_Netz_d, d_I_Netz_q : signed(13 downto 0);
--signal d_I_Netz_d_soll, d_I_Netz_q_soll : signed(13 downto 0);
--signal d_I_Netz_d_lim : signed(13 downto 0);
--signal d_I_Netz_q_lim : signed(13 downto 0);
--signal d_U_Netz_d, d_U_Netz_q : signed(13 downto 0);
signal d_I_Netz_alpha, d_I_Netz_beta : signed(13 downto 0);
--signal d_I_Netz_a, d_I_Netz_b, d_I_Netz_c : signed(13 downto 0);

--signal d_I_soll_a, d_I_soll_b, d_I_soll_c : signed(13 downto 0);

--signal d_U_Netz_alpha, d_U_Netz_beta : signed(13 downto 0);
signal d_U_a_Soll, d_U_b_Soll, d_U_c_Soll : signed(13 downto 0);
--signal d_U_a_contr, d_U_b_contr, d_U_c_contr : signed(13 downto 0);
signal d_U_a_symm, d_U_b_symm, d_U_c_symm : signed(13 downto 0);
--signal d_U_AD_a_Soll, d_U_AD_b_Soll, d_U_AD_c_Soll : signed(13 downto 0);

--signal d_U_ZK_TP : signed(13 downto 0);

signal d_theta_PLL : signed(13 downto 0);
signal d_Trigger_Freigabe : std_logic;

--signal d_Trigger_Start_HN : std_logic;
--signal d_Trigger_reset_Regler: std_logic;
signal d_Trigger_freigabe_PWM : std_logic;
signal d_Trigger_Switch : std_logic; 


--Timing Signale
--signal d_timer_Durchlauf_Ende : std_logic;
----Debug-Abtastclock
--signal d_Regelungszyklus_Trigger : std_logic;

-- Ba Schierholz 
signal d_I_PCC_soll_alpha       : signed (13 downto 0);
signal d_I_PCC_soll_beta        : signed (13 downto 0);

signal d_U_WR_alpha_ref_extern  : signed (13 downto 0); 
signal d_U_WR_beta_ref_extern   : signed (13 downto 0);

signal d_U_WR_alpha_ref_intern  : signed (13 downto 0); 
signal d_U_WR_beta_ref_intern   : signed (13 downto 0);

signal d_U_ref_mod_UN_alpha     : signed (13 downto 0); 
signal d_U_ref_mod_UN_beta     : signed (13 downto 0); 

signal d_theta_Un               : signed (13 downto 0); 


            -- Ausgangssignale 
signal d_U_ref_mod_UN_a         : signed (13 downto 0);
signal d_U_ref_mod_UN_b         : signed (13 downto 0);
signal d_U_ref_mod_UN_c         : signed (13 downto 0);

signal d_start                  : STD_LOGIC;
signal d_I_PCC_ref_alpha_UN     : signed (13 downto 0); 
signal d_I_PCC_ref_beta_UN      : signed (13 downto 0); 

signal d_Reglerverst_1          : signed (13 downto 0); 
signal d_Reglerverst_2          : signed (13 downto 0); 

signal d_U_PCC_beta             :signed (13 downto 0); 

attribute mark_debug : string;

attribute mark_debug of d_I_Netz_alpha : signal is "true";
attribute mark_debug of d_I_Netz_beta : signal is "true";

attribute mark_debug of d_U_PCC_beta : signal is "true";

attribute mark_debug of d_I_PCC_soll_alpha : signal is "true"; 
attribute mark_debug of d_I_PCC_soll_beta  : signal is "true"; 


attribute mark_debug of d_Trigger_Freigabe : signal is "true";
attribute mark_debug of d_Trigger_Switch : signal is "true";
--attribute mark_debug of  d_U_a_contr : signal is "true";
--attribute mark_debug of d_U_b_contr : signal is "true";
--attribute mark_debug of d_U_c_contr : signal is "true";

--attribute mark_debug of d_U_a_symm : signal is "true";
--attribute mark_debug of d_U_b_symm : signal is "true";
--attribute mark_debug of d_U_c_symm : signal is "true";


--attribute mark_debug of d_Trigger_Start_HN : signal is "true";
--attribute mark_debug of d_Trigger_reset_Regler : signal is "true";
attribute mark_debug of d_Trigger_freigabe_PWM : signal is "true";

--attribute mark_debug of d_timer_Durchlauf_Ende : signal is "true";

--attribute mark_debug of d_Regelungszyklus_Trigger : signal is "true";



-- Ba Schierholz 

attribute mark_debug of d_U_ref_mod_UN_alpha    : signal is "true";
attribute mark_debug of d_U_ref_mod_UN_beta     : signal is "true";

attribute mark_debug of d_U_ref_mod_UN_a        : signal is "true";
attribute mark_debug of d_U_ref_mod_UN_b        : signal is "true";
attribute mark_debug of d_U_ref_mod_UN_c        : signal is "true";
--attribute mark_debug of d_start                 : signal is "true";
--attribute mark_debug of d_fertig_SH_db          : signal is "true";
--attribute mark_debug of d_fertig_sollwertgnerator_db : signal is "true";
--attribute mark_debug of d_fertig_zustandsregler_db : signal is "true";
attribute mark_debug of d_theta_Un              : signal is "true"; 
attribute mark_debug of d_I_PCC_ref_alpha_UN    : signal is "true"; 
attribute mark_debug of d_I_PCC_ref_beta_UN     : signal is "true"; 

attribute mark_debug of d_U_WR_alpha_ref_extern     : signal is "true"; 
attribute mark_debug of d_U_WR_beta_ref_extern     : signal is "true"; 

attribute mark_debug of d_U_WR_alpha_ref_intern     : signal is "true"; 
attribute mark_debug of d_U_WR_beta_ref_intern     : signal is "true"; 

attribute mark_debug of d_Reglerverst_1          : signal is "true";
attribute mark_debug of d_Reglerverst_2          : signal is "true"; 

signal clk : std_logic;




begin                 
 -- ################################################################################################
-- signal assignment


 -- ################################################################################################
 -- process

--clk <= i_clk;

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then 
    -- Resize debug signals

        d_I_Netz_alpha  <= to_signed( resize(i_I_Netz_alpha*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_alpha);
        d_I_Netz_beta  <= to_signed( resize(i_I_Netz_beta*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_beta);
        
        d_I_PCC_soll_alpha  <= to_signed( resize(i_I_PCC_soll_alpha*to_sfixed( 10, 4,0), 13, 0) , d_I_PCC_soll_alpha);
        d_I_PCC_soll_beta  <= to_signed( resize(i_I_PCC_soll_beta*to_sfixed( 10, 4,0), 13, 0) , d_I_PCC_soll_beta);
        
        d_U_WR_alpha_ref_extern  <= to_signed( resize(i_U_WR_UN_alpha_ref*to_sfixed( 10, 4,0), 13, 0) , d_U_WR_alpha_ref_extern);
        d_U_WR_beta_ref_extern  <= to_signed( resize(i_U_WR_UN_beta_ref*to_sfixed( 10, 4,0), 13, 0) , d_U_WR_beta_ref_extern);
                 
        d_U_WR_alpha_ref_intern  <= to_signed( resize(i_U_PLL_alpha*to_sfixed( 10, 4,0), 13, 0) , d_U_WR_alpha_ref_intern);
        d_U_WR_beta_ref_intern  <= to_signed( resize(i_U_PLL_beta*to_sfixed( 10, 4,0), 13, 0) , d_U_WR_beta_ref_intern);
        
        --Debug von Vorsteuerungsswitch 
        d_U_ref_mod_UN_a  <= to_signed( resize(i_U_ref_mod_UN_a*to_sfixed( 10, 4,0), 13, 0) , d_U_ref_mod_UN_a);
        d_U_ref_mod_UN_b  <= to_signed( resize(i_U_ref_mod_UN_b*to_sfixed( 10, 4,0), 13, 0) , d_U_ref_mod_UN_a);
        d_U_ref_mod_UN_c  <= to_signed( resize(i_U_ref_mod_UN_c*to_sfixed( 10, 4,0), 13, 0) , d_U_ref_mod_UN_a);
        
        d_U_PCC_beta <= to_signed( resize(i_U_Netz_beta*to_sfixed( 10, 4,0), 13, 0) , d_U_PCC_beta);
        
        d_Trigger_Freigabe <= i_Trigger_Freigabe;
        d_Trigger_Switch <= i_hc_enabled; 
--        d_timer_Durchlauf_Ende <= i_timer_Durchlauf_Ende;
--        d_Regelungszyklus_Trigger <= i_Regelungszyklus_Trigger;
        d_Reglerverst_1  <= to_signed(resize(i_Reglerverst_1*to_sfixed( 10, 4,0), 13, 0) , d_Reglerverst_1);
        d_Reglerverst_2  <= to_signed(resize(i_Reglerverst_2*to_sfixed(100, 4,0), 13, 0) , d_Reglerverst_2);
--        d_Trigger_Start_HN <= i_Trigger_Start_HN;
--        d_Trigger_reset_Regler <= i_Trigger_reset_Regler;
        --d_Trigger_freigabe_PWM <= i_Trigger_freigabe_PWM;
		
		 
		-- Ba Schierholz
		
        d_theta_Un              <= to_signed( resize( i_theta_Un * to_sfixed(10 ,4,0)               ,13,0) , d_theta_Un);
        
  
    end if;
end process resize_process;
 
end Behavioral;
