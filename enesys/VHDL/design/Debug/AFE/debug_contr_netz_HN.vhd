
-- ### Debug of signals and values on second net side of AFE ###

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;


entity debug_contr_netz_HN is
    Port (
        i_clk : in STD_LOGIC;
        
        i_I_Netz_d_HN     : in sfixed (10 downto -13);
        i_I_Netz_q_HN     : in sfixed (10 downto -13);
        
        i_I_Netz_d_lim     : in sfixed (10 downto -13);
        i_I_Netz_q_lim     : in sfixed (10 downto -13);        
        
        i_I_Netz_alpha_HN : in sfixed (10 downto -13);
        i_I_Netz_beta_HN : in sfixed (10 downto -13);		
		
		
        i_d_Soll_ZK_Regler : in sfixed (10 downto -13);
        
        i_U_a_contr : in sfixed (10 downto -13);
        i_U_b_contr : in sfixed (10 downto -13);
        i_U_c_contr : in sfixed (10 downto -13);

        i_U_a_symm : in sfixed (10 downto -13);
        i_U_b_symm : in sfixed (10 downto -13);
        i_U_c_symm : in sfixed (10 downto -13);  

        i_U_AD_a_Soll  : in sfixed (10 downto -13);
        i_U_AD_b_Soll  : in sfixed (10 downto -13);
        i_U_AD_c_Soll  : in sfixed (10 downto -13);		
		
        i_U_a_Soll  : in sfixed (10 downto -13);
        i_U_b_Soll  : in sfixed (10 downto -13);
        i_U_c_Soll  : in sfixed (10 downto -13);		
		

        
        i_Trigger_Freigabe_HN : in std_logic;
        
        i_Trigger_Start_HN : in std_logic;
	    i_Trigger_reset_Regler_HN: in std_logic;
	    i_Trigger_freigabe_PWM_HN : in std_logic;
	    
        i_I_lim : in sfixed (10 downto -13);

        i_U_ZK_TP  : in sfixed (10 downto -13)
      
    );
end debug_contr_netz_HN;

architecture Behavioral of debug_contr_netz_HN is

-- ################################################################################################
-- signal declaration

-- Debug-Signals
--Datensignale
signal d_I_Netz_d_HN, d_I_Netz_q_HN : signed(13 downto 0);
signal d_U_Netz_d_HN, d_U_Netz_q_HN : signed(13 downto 0);
signal d_I_Netz_alpha_HN, d_I_Netz_beta_HN : signed(13 downto 0);
signal d_U_Netz_alpha_HN, d_U_Netz_beta_HN : signed(13 downto 0);


signal d_Trigger_Freigabe_HN : std_logic;

signal d_Trigger_Start_HN : std_logic;
signal d_Trigger_reset_Regler_HN: std_logic;
signal d_Trigger_freigabe_PWM_HN : std_logic;

signal d_U_a_Soll_HN, d_U_b_Soll_HN, d_U_c_Soll_HN : signed(13 downto 0);
signal d_U_a_contr_HN, d_U_b_contr_HN, d_U_c_contr_HN : signed(13 downto 0);
signal d_U_a_symm_HN, d_U_b_symm_HN, d_U_c_symm_HN : signed(13 downto 0);
signal d_U_AD_a_Soll_HN, d_U_AD_b_Soll_HN, d_U_AD_c_Soll_HN : signed(13 downto 0);
signal d_I_Netz_d_lim_HN, d_I_Netz_q_lim_HN : signed(13 downto 0);

signal d_I_lim : signed(13 downto 0);

signal d_U_ZK_TP : signed(13 downto 0);
signal d_U_ZK : signed(13 downto 0); 
signal d_U_ZK_Soll : signed (13 downto 0); 

signal d_d_Soll_ZK_Regler : signed(13 downto 0);

-- Trigger für DC Sprung 
signal t_Ref_1 : std_logic; 
signal t_Ref_2 : std_logic; 
signal t_Ref_3 : std_logic; 
signal t_Ref_4 : std_logic; 



--Timing Signale
--signal d_timer_Durchlauf_Ende : std_logic;
----Debug-Abtastclock
--signal d_Regelungszyklus_Trigger : std_logic;

attribute mark_debug : string;

attribute mark_debug of t_Ref_1 : signal is "true";
attribute mark_debug of t_Ref_2 : signal is "true";
attribute mark_debug of t_Ref_3 : signal is "true";
attribute mark_debug of t_Ref_4 : signal is "true";

attribute mark_debug of d_I_Netz_d_HN : signal is "true";
attribute mark_debug of d_I_Netz_q_HN  : signal is "true";

attribute mark_debug of d_I_Netz_alpha_HN : signal is "true";
attribute mark_debug of d_I_Netz_beta_HN : signal is "true";


attribute mark_debug of d_Trigger_Freigabe_HN : signal is "true";

attribute mark_debug of d_Trigger_Start_HN : signal is "true";
attribute mark_debug of d_Trigger_reset_Regler_HN : signal is "true";
attribute mark_debug of d_Trigger_freigabe_PWM_HN : signal is "true";

attribute mark_debug of  d_U_a_contr_HN : signal is "true";
attribute mark_debug of d_U_b_contr_HN : signal is "true";
attribute mark_debug of d_U_c_contr_HN : signal is "true";
attribute mark_debug of d_U_a_Soll_HN : signal is "true";
attribute mark_debug of d_U_b_Soll_HN : signal is "true";
attribute mark_debug of d_U_c_Soll_HN : signal is "true";
attribute mark_debug of d_U_AD_a_Soll_HN : signal is "true";
attribute mark_debug of d_U_AD_b_Soll_HN : signal is "true";
attribute mark_debug of d_U_AD_c_Soll_HN : signal is "true";
attribute mark_debug of  d_U_a_symm_HN : signal is "true";
attribute mark_debug of d_U_b_symm_HN : signal is "true";
attribute mark_debug of d_U_c_symm_HN : signal is "true";

attribute mark_debug of d_I_Netz_d_lim_HN : signal is "true";
attribute mark_debug of d_I_Netz_q_lim_HN  : signal is "true";

attribute mark_debug of d_I_lim  : signal is "true";

attribute mark_debug of  d_U_ZK_TP :       signal is "true";
attribute mark_debug of  d_U_ZK :       signal is "true";
attribute mark_debug of  d_U_ZK_Soll :       signal is "true";



attribute mark_debug of  d_d_Soll_ZK_Regler :       signal is "true";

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
        d_I_Netz_d_HN  <= to_signed( resize(i_I_Netz_d_HN*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_d_HN);
        d_I_Netz_q_HN  <= to_signed( resize(i_I_Netz_q_HN*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_q_HN);

        
        d_I_Netz_alpha_HN  <= to_signed( resize(i_I_Netz_alpha_HN*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_alpha_HN);
        d_I_Netz_beta_HN  <= to_signed( resize(i_I_Netz_beta_HN*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_beta_HN);



        
        d_Trigger_Freigabe_HN <= i_Trigger_Freigabe_HN;
--        d_timer_Durchlauf_Ende <= i_timer_Durchlauf_Ende;
--        d_Regelungszyklus_Trigger <= i_Regelungszyklus_Trigger;

        d_Trigger_Start_HN <= i_Trigger_Start_HN;
        d_Trigger_reset_Regler_HN <= i_Trigger_reset_Regler_HN;
        d_Trigger_freigabe_PWM_HN <= i_Trigger_freigabe_PWM_HN;
        
		
        d_U_a_Soll_HN <= to_signed( resize(i_U_a_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_a_Soll_HN);
        d_U_b_Soll_HN <= to_signed( resize(i_U_b_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_b_Soll_HN);
        d_U_c_Soll_HN <= to_signed( resize(i_U_c_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_c_Soll_HN);
        
        d_U_AD_a_Soll_HN <= to_signed( resize(i_U_AD_a_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_AD_a_Soll_HN);
        d_U_AD_b_Soll_HN <= to_signed( resize(i_U_AD_b_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_AD_b_Soll_HN);
        d_U_AD_c_Soll_HN <= to_signed( resize(i_U_AD_c_Soll*to_sfixed( 10, 4,0), 13, 0) , d_U_AD_c_Soll_HN);
        
        
        d_U_a_contr_HN <= to_signed( resize(i_U_a_contr*to_sfixed( 10, 4,0), 13, 0) ,  d_U_a_contr_HN);
        d_U_b_contr_HN <= to_signed( resize(i_U_b_contr*to_sfixed( 10, 4,0), 13, 0) ,  d_U_b_contr_HN);
        d_U_c_contr_HN <= to_signed( resize(i_U_c_contr*to_sfixed( 10, 4,0), 13, 0) ,  d_U_c_contr_HN);
        
        d_U_a_symm_HN <= to_signed( resize(i_U_a_symm*to_sfixed( 10, 4,0), 13, 0) ,  d_U_a_symm_HN);
        d_U_b_symm_HN <= to_signed( resize(i_U_b_symm*to_sfixed( 10, 4,0), 13, 0) ,  d_U_b_symm_HN);
        d_U_c_symm_HN <= to_signed( resize(i_U_c_symm*to_sfixed( 10, 4,0), 13, 0) ,  d_U_c_symm_HN);		
		
        d_I_Netz_d_lim_HN  <= to_signed( resize(i_I_Netz_d_lim*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_d_lim_HN);
        --d_I_Netz_q_lim_HN  <= to_signed( resize(i_I_Netz_q_lim*to_sfixed( 10, 4,0), 13, 0) , d_I_Netz_q_lim_HN);
        d_U_ZK       <= to_signed( resize(i_I_Netz_q_lim*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK);    
        
        t_Ref_1 <= i_I_lim(1); 
        t_Ref_2 <= i_I_lim(2);
        t_Ref_3 <= i_I_lim(3);
        t_Ref_4 <= i_I_lim(4);	
		
        d_U_ZK_Soll <= to_signed( resize(i_I_lim*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK_Soll); 	
        
        d_U_ZK_TP  <= to_signed( resize(i_U_ZK_TP*to_sfixed( 10, 4,0), 13, 0) , d_U_ZK_TP);
        
        d_d_Soll_ZK_Regler  <= to_signed( resize(i_d_Soll_ZK_Regler*to_sfixed( 10, 4,0), 13, 0) , d_d_Soll_ZK_Regler);
        
    end if;
end process resize_process;
 
end Behavioral;