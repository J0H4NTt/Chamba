----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 18.11.2021 11:46:13
-- Design Name: 
-- Module Name: Control - Behavioral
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
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Control_AFE_HN_U_ZK_Limiter is
    Port ( 
        --Clocks
        i_clk_5MHz, i_clk_100MHz : in std_logic;
        i_Start : in std_logic;
        --Control Signals for the Controllers
        i_Regelungszyklus_Trigger : in std_logic;
        i_freig_Reg_HN, i_freig_Reg_UN, i_reset_Reg_HN, i_reset_Reg_UN, i_reset_PLL_HN, i_reset_PLL_UN, i_Umschaltung_DFT : in std_logic; -- Control Signals
        --Measured Signals
        i_I_WR_UN_1, i_I_WR_UN_2, i_I_WR_UN_3 : in sfixed (10 downto -13);
        i_I_HN_alpha, i_I_HN_beta  : in sfixed (10 downto -13);
        i_U_HN_alpha, i_U_HN_beta  : in sfixed (10 downto -13);
        i_I_C_HN_1, i_I_C_HN_2, i_I_C_HN_3 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
        i_U_ZK : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
        i_I_UN_alpha, i_I_UN_beta  : in sfixed (10 downto -13);
        i_U_UN_alpha, i_U_UN_beta  : in sfixed (10 downto -13);
        i_I_C_UN_1, i_I_C_UN_2, i_I_C_UN_3 : in sfixed (10 downto -13); -- Gemessene Ströme in (A)
        i_U_HN_1, i_U_UN_1 : in sfixed (10 downto -13); -- Gemessene Spannungen in (V)
        -- Set Values
        --i_I_d_Soll_HN, i_I_q_Soll_HN : in sfixed (10 downto -13);             -- SetValues HN (V)
        i_i_P_UN: in sfixed (10 downto -13); -- Vorgabe Strom zur Wirkleistungseinspeisung Stromregler am Untersuchungsnetz(A)
        --i_U_ZK_Soll_UN, i_I_q_Soll_UN : in sfixed (10 downto -13);             -- SetValues UN (V)
        --i_U_Soll_UN_1, i_U_Soll_UN_2, i_U_Soll_UN_3 : in sfixed (10 downto -13);
		-- Ba Schierholz
		i_I_WR_UN_alpha : in sfixed (10 downto -13);
        i_I_WR_UN_beta : in sfixed (10 downto -13);
		--i_I_PCC_ref_alpha_UN, i_I_PCC_ref_beta_UN : in sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
        i_U_PLL_UN_alpha, i_jU_PLL_UN_beta : in sfixed ( 10 downto -7);               -- Spannungsvorgabe Netz für Vorsteuerung #######################################
		i_U_WR_alpha_ref, i_U_WR_beta_ref : in sfixed (10 downto -13);   -- Spannungsreferenzvorsteuerung vom Echtzeitrechner
        --Switching Signals IGBT
        o_HN_aH, o_HN_aL, o_HN_bH, o_HN_bL, o_HN_cH, o_HN_cL    : out STD_LOGIC; --HN
        o_UN_aH, o_UN_aL, o_UN_bH, o_UN_bL, o_UN_cH, o_UN_cL    : out STD_LOGIC :='0';  --UN
        
        --o_UN_aH1, o_UN_aL1, o_UN_bH1, o_UN_bL1, o_UN_cH1, o_UN_cL1    : out STD_LOGIC :='0';  --UN
        i_theta_HN, i_theta_UN   : in sfixed (2 downto -21);
        o_freigabe_Discon : out std_logic  ;
        o_PLL_HN_not_locked : out std_logic;
        o_PLL_UN_not_locked : out std_logic;
        o_theta_HN : out sfixed (2 downto -21);
        o_theta_UN : out sfixed (2 downto -21)
        );
end Control_AFE_HN_U_ZK_Limiter;

architecture Behavioral of Control_AFE_HN_U_ZK_Limiter is

component CtrlSys_HN_MAJG_U_ZK_Limiter is
    Port ( 
        i_clk : in std_logic;
        i_Clk_5MHz_Debug      : in std_logic; 
        i_Start : in std_logic;
        i_Regelungszyklus_Trigger : in std_logic;
        i_freigabe_PWM, i_reset_PLL : in std_logic;       --Steuersignale fuer die Regler
        
        i_I_Netz_alpha, i_I_Netz_beta  : in sfixed (10 downto -13);
        i_U_Netz_alpha, i_U_Netz_beta  : in sfixed (10 downto -13);
        i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13); -- Currents Grid (A)
        i_U_ZK : in sfixed (10 downto -13);
        --i_I_d_Soll, i_I_q_Soll : in sfixed (10 downto -13); -- Gemessene Sollwerte in (V)
        --i_I_d_Limit : in sfixed (10 downto -13); -- Vorgabe Strombegrenzung Stromregler (A)
        --i_U_Netz_1 : in sfixed (10 downto -13);
        i_theta_HN : in sfixed (2 downto -21);
        o_mSa_1, o_mSa_2, o_mSb_1, o_mSb_2, o_mSc_1, o_mSc_2                    : out STD_LOGIC;
        o_theta_Netz : out sfixed (2 downto -21);
        o_freigabe_Discon : out std_logic;
        o_PLL_not_locked : out std_logic
        );
end component;

component Ctrl_UN_MAJG_HN_ZK is
    Port (  
        i_clk : in std_logic;
        i_Clk_5MHz_Debug      : in std_logic; 
        i_Start : in std_logic;
        i_Regelungszyklus_Trigger : in std_logic;
        i_freigabe_PWM, i_reset_PLL, i_Umschaltung_DFT : in std_logic;       --Steuersignale fuer die Regler
        i_I_WR_UN_1, i_I_WR_UN_2, i_I_WR_UN_3 : in sfixed (10 downto -13); 
        i_I_Netz_alpha, i_I_Netz_beta  : in sfixed (10 downto -13);
        i_U_Netz_alpha, i_U_Netz_beta  : in sfixed (10 downto -13);
        --i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13); -- Currents Grid (A)
        i_U_ZK : in sfixed (10 downto -13);
        --i_I_d_Soll, i_I_q_Soll : in sfixed (10 downto -13); -- Gemessene Sollwerte in (V)
        i_U_Netz_1 : in sfixed (10 downto -13);
        i_theta_UN : in sfixed (2 downto -21);
        --i_U_Soll_a, i_U_Soll_b, i_U_Soll_c  : in sfixed (10 downto -13);


        i_U_WR_UN_alpha_ref, i_U_WR_UN_beta_ref    : in sfixed (10 downto -13); -- Spannungsvorsteuerung (extern)
        i_U_PLL_UN_alpha, i_jU_PLL_UN_beta : in sfixed ( 10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung (intern)
		i_i_P_UN : in sfixed(10 downto -13); 
		i_I_WR_UN_alpha : in sfixed (10 downto -13);
        i_I_WR_UN_beta : in sfixed (10 downto -13);

        o_mSa_1, o_mSa_2, o_mSb_1, o_mSb_2, o_mSc_1, o_mSc_2                    : out STD_LOGIC;
        o_theta_Netz : out sfixed (2 downto -21);
        o_freigabe_Discon : out std_logic;
        o_PLL_not_locked : out std_logic
        );
end component;


--Clocks
signal clk, clk_5MHz, clk_100MHz, clk_10kHz, clk_100kHz : std_logic := '0';
--Control Signals for the Controllers
signal r_freig_Reg_HN, r_reset_Reg_HN, r_reset_PLL_HN : std_logic; -- Control Signals
signal r_freig_Reg_UN, r_reset_Reg_UN, r_reset_PLL_UN : std_logic; -- Control Signals
--Measured Signals
signal r_I_HN_alpha, r_I_HN_beta : sfixed (10 downto -13); -- Currents Grid (A)
signal r_U_HN_alpha, r_U_HN_beta: sfixed (10 downto -13);  -- Voltages Grid (V)
signal r_I_UN_alpha, r_I_UN_beta : sfixed (10 downto -13); -- Currents Grid (A)
signal r_U_UN_alpha, r_U_UN_beta: sfixed (10 downto -13);  -- Voltages Grid (V)
signal r_I_C_HN_1, r_I_C_HN_2, r_I_C_HN_3 : sfixed (10 downto -13); -- Currents HN (A)
signal r_I_C_UN_1, r_I_C_UN_2, r_I_C_UN_3 : sfixed (10 downto -13);    -- Currents UN (A)
signal r_I_WR_UN_1, r_I_WR_UN_2, r_I_WR_UN_3 : sfixed (10 downto -13); -- Currents VSI UN (A)
signal r_U_ZK : sfixed (10 downto -13);                             --Voltage DC link (V)
signal r_I_d_Soll_HN, r_I_q_Soll_HN : sfixed (10 downto -13);        -- SetValues Grid (V)
signal r_U_ZK_Soll_UN, r_I_q_Soll_UN : sfixed (10 downto -13);          -- SetValues Generator (V)
-- Ba Schierholz 
signal r_I_d_Limit_HN : sfixed(10 downto -13) := to_sfixed(0, 10, -13); -- Kann gelöscht werden in Zukunft
signal r_i_P_UN       : sfixed(10 downto -13) := to_sfixed(0,10,-13); -- Stromamplitude für Stromregler zur Regelung einer Wirkstromkomponente
signal r_I_PCC_ref_alpha_UN, r_I_PCC_ref_beta_UN :  sfixed (10 downto -13); -- Referenzgröße für die Vorseuerung
signal r_U_PLL_UN_alpha, r_jU_PLL_UN_beta :  sfixed ( 10 downto -7);    -- Spannungsvorgabe Netz für Vorsteuerung #######################################
signal r_I_WR_UN_alpha :  sfixed (10 downto -13); -- Currents Wechselrichter 
signal r_I_WR_UN_beta :  sfixed (10 downto -13); -- Currents Wechselrichter 

-- Failures
signal failure : std_logic_vector (10 downto 0);
signal r_ext_failure : std_logic_vector (5 downto 0);

begin

Reg_HN_MAJG : CtrlSys_HN_MAJG_U_ZK_Limiter port map
 (   
     i_clk => clk,
     --i_clk_312_5MHz => i_clk_312_5MHz,
     i_Clk_5MHz_Debug => clk_5MHz,
     i_Start => i_Start,
     i_Regelungszyklus_Trigger => i_Regelungszyklus_Trigger,
     i_freigabe_PWM => r_freig_Reg_HN,
     i_reset_PLL =>  r_reset_PLL_HN,
     i_theta_HN => i_theta_HN,
     i_I_Netz_alpha => r_I_HN_alpha,
     i_I_Netz_beta => r_I_HN_beta,
     i_U_Netz_alpha => r_U_HN_alpha,
     i_U_Netz_beta => r_U_HN_beta,
     i_I_C_1 => r_I_C_HN_1,
     i_I_C_2 => r_I_C_HN_2,
     i_I_C_3 => r_I_C_HN_3,
     
     i_U_ZK => r_U_ZK,
     --i_I_d_Soll => r_I_d_Soll_HN,
     --i_I_q_Soll => r_I_q_Soll_HN,
     --i_I_d_Limit => r_I_d_Limit_HN,
     --i_U_Netz_1 => i_U_HN_1,
     
     o_mSa_1                => o_HN_aH,
     o_mSa_2                => o_HN_aL,
     o_mSb_1                => o_HN_bH,
     o_mSb_2                => o_HN_bL,
     o_mSc_1                => o_HN_cH,
     o_mSc_2                => o_HN_cL,
     
     o_theta_Netz => o_theta_HN,
     o_freigabe_Discon => o_freigabe_Discon,
     o_PLL_not_locked => o_PLL_HN_not_locked
);


--Reg_WR_UN : CtrlSys_UN_I_Netz port map
-- (   
--     i_clk => clk,
--     i_clk_10kHz => clk_10kHz,
--     i_Clk_5MHz_Debug => clk_5MHz,
--     i_Start => i_Start,
--     i_Regelungszyklus_Trigger => i_Regelungszyklus_Trigger,
--     i_freigabe_PWM => r_freig_Reg_UN,
--     i_reset_PLL =>  r_reset_PLL_UN,
     
--     i_I_Netz_alpha => r_I_UN_alpha,
--     i_I_Netz_beta => r_I_UN_beta,
--     i_U_Netz_alpha => r_U_UN_alpha,
--     i_U_Netz_beta => r_U_UN_beta,
--     i_I_C_1 => r_I_C_UN_1,
--     i_I_C_2 => r_I_C_UN_2,
--     i_I_C_3 => r_I_C_UN_3,
     
--     i_U_ZK => r_U_ZK,
--     i_I_d_Soll => r_U_ZK_Soll_UN,
--     i_I_q_Soll => r_I_q_Soll_UN,
--     i_U_Netz_1 => i_U_UN_1,
     
--     o_mSa_1                => o_UN_aH,
--     o_mSa_2                => o_UN_aL,
--     o_mSb_1                => o_UN_bH,
--     o_mSb_2                => o_UN_bL,
--     o_mSc_1                => o_UN_cH,
--     o_mSc_2                => o_UN_cL,   
     
--     o_theta_Netz => o_theta_UN,
--     o_freigabe_Discon => open,
--     o_PLL_not_locked => o_PLL_UN_not_locked
--);

--wieder einkommentieren!

Reg_UN_MAJG : Ctrl_UN_MAJG_HN_ZK port map
 (   
     i_clk => clk,
     i_Clk_5MHz_Debug => clk_5MHz,
     --i_clk_312_5MHz => i_clk_312_5MHz,
     i_Start => i_Start,
     i_Regelungszyklus_Trigger => i_Regelungszyklus_Trigger, 
     i_freigabe_PWM => r_freig_Reg_UN,
     i_Umschaltung_DFT => i_Umschaltung_DFT, 
     i_reset_PLL =>  r_reset_PLL_UN,
     i_theta_UN => i_theta_UN,
     i_I_Netz_alpha => r_I_UN_alpha,
     i_I_Netz_beta => r_I_UN_beta,
     i_U_Netz_alpha => r_U_UN_alpha,
     i_U_Netz_beta => r_U_UN_beta,
     --i_I_C_1 => r_I_C_UN_1,
     --i_I_C_2 => r_I_C_UN_2,
     --i_I_C_3 => r_I_C_UN_3,
     
     i_I_WR_UN_1 => r_I_WR_UN_1,
     i_I_WR_UN_2 => r_I_WR_UN_2,
     i_I_WR_UN_3 => r_I_WR_UN_3,
     
     i_U_ZK => r_U_ZK,
     --i_I_d_Soll => r_U_ZK_Soll_UN,
     --i_I_q_Soll => r_I_q_Soll_UN,
     i_U_Netz_1 => i_U_UN_1,
     
     --i_U_Soll_a => open,
     --i_U_Soll_b => open,
     --i_U_Soll_c => open,
	 
	 -- Ba Schierholz
	 i_U_WR_UN_alpha_ref => i_U_WR_alpha_ref,
	 i_U_WR_UN_beta_ref => i_U_WR_beta_ref,
     i_U_PLL_UN_alpha => r_U_PLL_UN_alpha,
     i_jU_PLL_UN_beta => r_jU_PLL_UN_beta,
     i_i_P_UN => r_i_P_UN, 
     i_I_WR_UN_alpha => r_I_WR_UN_alpha,
     i_I_WR_UN_beta => r_I_WR_UN_beta,
	 
	 
     o_mSa_1                => o_UN_aH,
     o_mSa_2                => o_UN_aL,
     o_mSb_1                => o_UN_bH,
     o_mSb_2                => o_UN_bL,
     o_mSc_1                => o_UN_cH,
     o_mSc_2                => o_UN_cL,   
     
     o_theta_Netz => o_theta_UN,
     o_freigabe_Discon => open,
     o_PLL_not_locked => o_PLL_UN_not_locked
);


--Inputs
clk <= i_clk_100MHz;
clk_100MHz <= i_clk_100MHz;
clk_5MHz  <= i_clk_5MHz;


r_freig_Reg_HN <= i_freig_Reg_HN;
r_freig_Reg_UN <= i_freig_Reg_UN;
r_reset_Reg_HN <= i_reset_Reg_HN;
r_reset_Reg_UN <= i_reset_Reg_UN;
r_reset_PLL_HN <= i_reset_PLL_HN;
r_reset_PLL_UN <= i_reset_PLL_UN;

r_I_HN_alpha <= i_I_HN_alpha;
r_I_HN_beta  <= i_I_HN_beta;
r_U_HN_alpha <= i_U_HN_alpha;
r_U_HN_beta  <= i_U_HN_beta;
r_I_C_HN_1 <= i_I_C_HN_1;
r_I_C_HN_2 <= i_I_C_HN_2;
r_I_C_HN_3 <= i_I_C_HN_3;
--r_I_d_Soll_HN <= i_I_d_Soll_HN;
--r_I_q_Soll_HN <= i_I_q_Soll_HN;

r_U_ZK <= i_U_ZK;

r_I_UN_alpha <= i_I_UN_alpha;
r_I_UN_beta  <= i_I_UN_beta;
r_U_UN_alpha <= i_U_UN_alpha;
r_U_UN_beta  <= i_U_UN_beta;
r_I_C_UN_1 <= i_I_C_UN_1;
r_I_C_UN_2 <= i_I_C_UN_2;
r_I_C_UN_3 <= i_I_C_UN_3;
--r_U_ZK_Soll_UN <= i_U_ZK_Soll_UN;
--r_I_q_Soll_UN <= i_I_q_Soll_UN;

r_I_WR_UN_1 <= i_I_WR_UN_1;
r_I_WR_UN_2 <= i_I_WR_UN_2;
r_I_WR_UN_3 <= i_I_WR_UN_3;


-- Ba Schierholz
r_U_PLL_UN_alpha <= i_U_PLL_UN_alpha;
r_jU_PLL_UN_beta <= i_jU_PLL_UN_beta;
r_i_P_UN <= i_i_P_UN; 
r_I_WR_UN_alpha <= i_I_WR_UN_alpha; 
r_I_WR_UN_beta <= i_I_WR_UN_beta; 
end Behavioral;
