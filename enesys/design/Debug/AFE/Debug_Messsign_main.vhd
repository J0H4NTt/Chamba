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

entity Debug_Messsign_main is
    Port (
        i_clk : in STD_LOGIC;
		i_I_C_HN_1        : in sfixed (10 downto -13);
		i_I_C_HN_2        : in sfixed (10 downto -13);
		i_I_C_HN_3        : in sfixed (10 downto -13);
		i_I_WR_HN_1       : in sfixed (10 downto -13);
		i_I_WR_HN_2       : in sfixed (10 downto -13);
		i_I_WR_HN_3       : in sfixed (10 downto -13);
        i_U_HN_1          : in sfixed (10 downto -13);
        i_U_HN_2          : in sfixed (10 downto -13);
		i_U_HN_3          : in sfixed (10 downto -13);
		i_I_C_UN_1        : in sfixed (10 downto -13);
		i_I_C_UN_2        : in sfixed (10 downto -13);
		i_I_C_UN_3        : in sfixed (10 downto -13);
		i_I_WR_UN_1       : in sfixed (10 downto -13);
		i_I_WR_UN_2       : in sfixed (10 downto -13);
		i_I_WR_UN_3       : in sfixed (10 downto -13);
        i_U_UN_1          : in sfixed (10 downto -13);
        i_U_UN_2          : in sfixed (10 downto -13);
		i_U_UN_3          : in sfixed (10 downto -13);
		i_U_ZK            : in sfixed (10 downto -13);
		
		i_theta_HN        : in sfixed (2 downto -21);
		
		i_i_d_Soll_HN     : in sfixed (10 downto -13);
		i_i_q_Soll_HN     : in sfixed (10 downto -13);
		i_i_d_Soll_UN     : in sfixed (10 downto -13);
		i_i_q_Soll_UN     : in sfixed (10 downto -13);
		
        i_dig_FPGA       : in STD_LOGIC_VECTOR(9 downto 0);
        i_ext_failure    : in STD_LOGIC_VECTOR(5 downto 0);
--        i_state_controller : in STD_LOGIC_VECTOR(1 downto 0);
        
        i_failure_sum : in std_logic;
        i_failure : in std_logic_vector(13 downto 0 );
        i_state : in std_logic_vector (2 downto 0);
        i_freig_Zustandsaut_HN : in std_logic;
        i_freig_Zustandsaut_UN : in std_logic;
        i_freig_Zustandsaut_FPGA : in std_logic;
        i_freig_Contr_FPGA : in std_logic;
        i_freig_Discon : in std_logic;
        i_trigger_sprung : in std_logic;
        i_pll_null : in std_logic;
        
        i_Bus            : in STD_LOGIC_VECTOR(19 downto 0); 
        i_HN_max         : in sfixed(10 downto -13);

		-- Ba Schierholz
		i_theta_UN        : in sfixed (2 downto -21);

		i_U_PLL_UN_alpha_Db  : in sfixed (10 downto -7);  --##############################################
		i_jU_PLL_UN_beta_Db  : in sfixed (10 downto -7)  --##############################################
		--i_U_PSE_UN			: in sfixed (10 downto -7);
        --i_U_PLL_ver_alpha   : in sfixed (10 downto -13); 
        --i_U_PLL_ver_beta    : in sfixed (10 downto -13)
    );
end Debug_Messsign_main;

architecture Debug of Debug_Messsign_main is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
--Datensignale
--signal d_I_Netz_HN_1, d_I_Netz_HN_2, d_I_Netz_HN_3 : signed(13 downto 0);
signal d_I_C_HN_1, d_I_C_HN_2, d_I_C_HN_3 : signed(13 downto 0);
signal d_I_WR_HN_1, d_I_WR_HN_2, d_I_WR_HN_3 : signed(13 downto 0);
--signal d_U_HN_1, d_U_HN_2, d_U_HN_3 : signed(13 downto 0);
--signal d_I_Netz_UN_1, d_I_Netz_UN_2, d_I_Netz_UN_3 : signed(13 downto 0);
signal d_I_C_UN_1, d_I_C_UN_2, d_I_C_UN_3 : signed(13 downto 0);
signal d_I_WR_UN_1, d_I_WR_UN_2, d_I_WR_UN_3 : signed(13 downto 0);
signal d_U_UN_1, d_U_UN_2, d_U_UN_3 : signed(13 downto 0);
signal d_U_ZK : signed(13 downto 0);
--signal d_theta_HN : signed(13 downto 0);
--signal d_i_d_Soll_HN, d_i_q_Soll_HN : signed(13 downto 0);
--signal d_i_d_Soll_UN, d_i_q_Soll_UN : signed(13 downto 0);
signal d_dig_FPGA : std_logic_vector(9 downto 0);
signal d_Trigger_Sollwert   : std_logic; 
signal d_Trigger_DFT        : std_logic; 
signal d_ext_failure : std_logic_vector(5 downto 0);
signal d_Trigger_LWL_Fehler : std_logic; 
--signal d_state_controller : std_logic_vector(1 downto 0);
signal d_failure_sum : std_logic;
signal d_failure : std_logic_vector(13 downto 0 );
--signal d_state : std_logic_vector (2 downto 0);
--signal d_freig_Zustandsaut_HN : std_logic;
--signal d_freig_Zustandsaut_UN : std_logic;
--signal d_freig_Zustandsaut_FPGA : std_logic;
--signal d_freig_Contr_FPGA : std_logic;
--signal d_freig_Discon : std_logic;
--signal d_trigger_sprung : std_logic;
--signal d_pll_null : std_logic;

signal d_bus_uc_Routing : std_logic_vector(6 downto 0);
signal d_iHN_max        : signed(13 downto 0); 
--signal d_Bus_2 : std_logic_vector(9 downto 0);

-- Ba Schierholz
signal d_theta_UN : signed(13 downto 0);
signal d_U_PLL_UN_alpha, d_jU_PLL_UN_beta	: signed(13 downto 0); --##############################################
--signal d_U_PLL_ver_alpha, d_U_PLL_ver_beta  :signed (13 downto 0); 

--Timing Signale
--signal d_timer_Durchlauf_Ende : std_logic;
----Debug-Abtastclock
--signal d_Regelungszyklus_Trigger : std_logic;

attribute mark_debug : string;
--attribute mark_debug of d_I_Netz_HN_1 : signal is "true";
--attribute mark_debug of d_I_Netz_HN_2 : signal is "true";
--attribute mark_debug of d_I_Netz_HN_3 : signal is "true";
attribute mark_debug of d_I_C_HN_1 : signal is "true";
attribute mark_debug of d_I_C_HN_2 : signal is "true";
attribute mark_debug of d_I_C_HN_3 : signal is "true";
attribute mark_debug of d_I_WR_HN_1 : signal is "true";
attribute mark_debug of d_I_WR_HN_2 : signal is "true";
attribute mark_debug of d_I_WR_HN_3 : signal is "true";
--attribute mark_debug of d_U_HN_1 : signal is "true";
--attribute mark_debug of d_U_HN_2 : signal is "true";
--attribute mark_debug of d_U_HN_3 : signal is "true";
--attribute mark_debug of d_I_Netz_UN_1 : signal is "true";
--attribute mark_debug of d_I_Netz_UN_2 : signal is "true";
--attribute mark_debug of d_I_Netz_UN_3 : signal is "true";
attribute mark_debug of d_I_C_UN_1 : signal is "true";
attribute mark_debug of d_I_C_UN_2 : signal is "true";
attribute mark_debug of d_I_C_UN_3 : signal is "true";
attribute mark_debug of d_I_WR_UN_1 : signal is "true";
attribute mark_debug of d_I_WR_UN_2 : signal is "true";
attribute mark_debug of d_I_WR_UN_3 : signal is "true";
attribute mark_debug of d_U_UN_1 : signal is "true";
attribute mark_debug of d_U_UN_2 : signal is "true";
attribute mark_debug of d_U_UN_3 : signal is "true";
attribute mark_debug of d_U_ZK : signal is "true";
--attribute mark_debug of d_theta_HN : signal is "true";
--attribute mark_debug of d_i_d_Soll_HN : signal is "true";
--attribute mark_debug of d_i_q_Soll_HN : signal is "true";
--attribute mark_debug of d_i_d_Soll_UN : signal is "true";
--attribute mark_debug of d_i_q_Soll_UN : signal is "true";
attribute mark_debug of d_dig_FPGA          : signal is "true";
attribute mark_debug of d_Trigger_Sollwert  : signal is "true"; 
attribute mark_debug of d_Trigger_DFT       : signal is "true"; 

attribute mark_debug of d_ext_failure : signal is "true";
attribute mark_debug of d_Trigger_LWL_Fehler : signal is "true";

--attribute mark_debug of d_state_controller : signal is "true";
attribute mark_debug of d_failure_sum : signal is "true";
attribute mark_debug of d_failure : signal is "true";
--attribute mark_debug of d_state : signal is "true";
--attribute mark_debug of d_freig_Zustandsaut_HN : signal is "true";
--attribute mark_debug of d_freig_Zustandsaut_UN : signal is "true";
--attribute mark_debug of d_freig_Zustandsaut_FPGA : signal is "true";
--attribute mark_debug of d_freig_Contr_FPGA : signal is "true";
--attribute mark_debug of d_freig_Discon : signal is "true";
--attribute mark_debug of d_trigger_sprung : signal is "true";
--attribute mark_debug of d_pll_null : signal is "true";

--attribute mark_debug of d_Bus_1 : signal is "true";
--attribute mark_debug of d_Bus_2 : signal is "true";
attribute mark_debug of d_bus_uc_Routing : signal is "true";
attribute mark_debug of d_iHN_max        : signal is "true";
--attribute mark_debug of d_timer_Durchlauf_Ende : signal is "true";

--attribute mark_debug of d_Regelungszyklus_Trigger : signal is "true";

-- Ba Schierholz --############################################################################################
attribute mark_debug of d_theta_UN : signal is "true";
attribute mark_debug of d_U_PLL_UN_alpha : signal is "true";  
attribute mark_debug of d_jU_PLL_UN_beta : signal is "true";  
--attribute mark_debug of d_U_PLL_ver_alpha   : signal is "true"; 
--attribute mark_debug of d_U_PLL_ver_beta    : signal is "true"; 
--attribute mark_debug of d_U_PSE_UN			: signal is "true";


begin                 
 -- ################################################################################################
-- signal assignment


 -- ################################################################################################
 -- process

resize_process : process (i_clk)
begin
    if rising_edge (i_clk) then 
    -- Resize debug signals
--        d_I_Netz_HN_1  <= to_signed( resize(i_I_Netz_HN_1*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_HN_1);
--        d_I_Netz_HN_2  <= to_signed( resize(i_I_Netz_HN_2*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_HN_2);
--        d_I_Netz_HN_3  <= to_signed( resize(i_I_Netz_HN_3*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_HN_3);
        
        d_I_C_HN_1  <= to_signed( resize(i_I_C_HN_1*to_sfixed( 10, 4,0), 13, 0) , d_I_C_HN_1);
        d_I_C_HN_2  <= to_signed( resize(i_I_C_HN_2*to_sfixed( 10, 4,0), 13, 0) , d_I_C_HN_2);
        d_I_C_HN_3  <= to_signed( resize(i_I_C_HN_3*to_sfixed( 10, 4,0), 13, 0) , d_I_C_HN_3);
        
        d_I_WR_HN_1  <= to_signed( resize(i_I_WR_HN_1*to_sfixed( 10, 4,0), 13, 0) , d_I_WR_HN_1);
        d_I_WR_HN_2  <= to_signed( resize(i_I_WR_HN_2*to_sfixed( 10, 4,0), 13, 0) , d_I_WR_HN_2);
        d_I_WR_HN_3  <= to_signed( resize(i_I_WR_HN_3*to_sfixed( 10, 4,0), 13, 0) , d_I_WR_HN_3);
        
--		d_U_HN_1  <= to_signed( resize(i_U_HN_1*to_sfixed( 10, 4,0), 13, 0) , d_U_HN_1);
--        d_U_HN_2  <= to_signed( resize(i_U_HN_2*to_sfixed( 10, 4,0), 13, 0) , d_U_HN_2);
--        d_U_HN_3  <= to_signed( resize(i_U_HN_3*to_sfixed( 10, 4,0), 13, 0) , d_U_HN_3);
        
--        d_I_Netz_UN_1  <= to_signed( resize(i_I_Netz_UN_1*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_UN_1);
--        d_I_Netz_UN_2  <= to_signed( resize(i_I_Netz_UN_2*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_UN_2);
--        d_I_Netz_UN_3  <= to_signed( resize(i_I_Netz_UN_3*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_UN_3);

        d_I_C_UN_1  <= to_signed( resize(i_I_C_UN_1 *to_sfixed( 10, 4,0), 13, 0) , d_I_C_UN_1);
        d_I_C_UN_2  <= to_signed( resize(i_I_C_UN_2*to_sfixed( 10, 4,0), 13, 0) , d_I_C_UN_2);
        d_I_C_UN_3  <= to_signed( resize(i_I_C_UN_3*to_sfixed( 10, 4,0), 13, 0) , d_I_C_UN_3);
        
        d_I_WR_UN_1  <= to_signed( resize(i_I_WR_UN_1*to_sfixed( 10, 4,0), 13, 0) , d_I_WR_UN_1);
        d_I_WR_UN_2  <= to_signed( resize(i_I_WR_UN_2*to_sfixed( 10, 4,0), 13, 0) , d_I_WR_UN_2);
        d_I_WR_UN_3  <= to_signed( resize(i_I_WR_UN_3*to_sfixed( 10, 4,0), 13, 0) , d_I_WR_UN_3);
        
		d_U_UN_1  <= to_signed( resize(i_U_UN_1*to_sfixed( 10, 4,0), 13, 0) , d_U_UN_1);
        d_U_UN_2  <= to_signed( resize(i_U_UN_2*to_sfixed( 10, 4,0), 13, 0) , d_U_UN_2);
        d_U_UN_3  <= to_signed( resize(i_U_UN_3*to_sfixed( 10, 4,0), 13, 0) , d_U_UN_3);
        
        d_U_ZK  <= to_signed( resize(i_U_ZK*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK);
        
--        d_theta_HN <= to_signed( resize(i_theta_HN*to_sfixed( 1000, 11,0), 13, 0) , d_theta_HN);
        
--        d_i_d_Soll_HN  <= to_signed( resize(i_i_d_Soll_HN*to_sfixed( 10, 4,0), 13, 0) , d_i_d_Soll_HN);
--        d_i_q_Soll_HN  <= to_signed( resize(i_i_q_Soll_HN*to_sfixed( 10, 4,0), 13, 0) , d_i_q_Soll_HN);
--        d_i_d_Soll_UN  <= to_signed( resize(i_i_d_Soll_UN*to_sfixed( 10, 4,0), 13, 0) , d_i_d_Soll_UN);
--        d_i_q_Soll_UN  <= to_signed( resize(i_i_q_Soll_UN*to_sfixed( 10, 4,0), 13, 0) , d_i_q_Soll_UN);
        
         d_dig_FPGA <= i_dig_FPGA;
         d_Trigger_Sollwert <= i_dig_FPGA(5); 
         d_Trigger_DFT <= i_dig_FPGA(6); 
         --d_ext_failure <= i_ext_failure;
         d_Trigger_LWL_Fehler <= i_ext_failure(0); 
        --d_state_controller <= i_state_controller;
        
         d_failure_sum <= i_failure_sum;
         d_failure <= i_failure;
--        d_state <= i_state;
--        d_freig_Zustandsaut_HN <= i_freig_Zustandsaut_HN;
--        d_freig_Zustandsaut_UN <= i_freig_Zustandsaut_UN;
--        d_freig_Zustandsaut_FPGA <= i_freig_Zustandsaut_FPGA;
--        d_freig_Contr_FPGA <= i_freig_Contr_FPGA;
--        d_freig_Discon <= i_freig_Discon;
--        d_trigger_sprung <= i_trigger_sprung;
--        d_pll_null <= i_pll_null;
        
        --d_Bus_1 <= i_Bus(9 downto 0);
        --d_Bus_2 <= i_Bus(19 downto 10);
        d_bus_uc_Routing <= i_Bus(6 downto 0); 
        d_iHN_max <= to_signed( resize(i_HN_max*to_sfixed( 10, 4,0), 13, 0) , d_iHN_max);
        
		-- Ba Schierholz #############################################
		d_theta_UN <= to_signed( resize(i_theta_UN*to_sfixed( 1000, 11,0), 13, 0) , d_theta_UN);
        d_U_PLL_UN_alpha  <= to_signed( resize(i_U_PLL_UN_alpha_Db	* to_sfixed( 10, 4, 0)	,13,0) , d_U_PLL_UN_alpha);
        d_jU_PLL_UN_beta  <= to_signed( resize(i_jU_PLL_UN_beta_Db	* to_sfixed(10, 4, 0)	,13,0) , d_jU_PLL_UN_beta);
        --d_U_PLL_ver_alpha <= to_signed( resize(i_U_PLL_ver_alpha	* to_sfixed(10,4,0)		,13,0) , d_U_PLL_ver_alpha); 
        --d_U_PLL_ver_beta  <= to_signed( resize(i_U_PLL_ver_beta		* to_sfixed(10,4,0)		,13,0) , d_U_PLL_ver_beta); 
		--d_U_PSE_UN  	  <= to_signed( resize(i_U_PSE_UN			* to_sfixed(10,4,0)		,13,0) , d_U_PSE_UN); 
		
    end if;
end process resize_process;

end Debug;
