----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Jan Goericke
-- 
-- Create Date: 21.05.2024
-- Design Name: 
-- Module Name: PWM_Comparator_2L_MAJG - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Comparators calculate switching signals including blankting time compensation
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PWM_Comparator_2L_MAJG is
    Port ( 
    i_clk                : in STD_LOGIC; --100MHz clock
    i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz clock
    i_sample_and_hold    : in STD_LOGIC; -- impulse, if edge of triangle fct is reached
    i_compBlankingTime   : in STD_LOGIC; --(1) enabled; (0) disabled;
    i_ref                : in sfixed (10 downto -13); --scaled triangle fct
    i_u_des              : in sfixed (10 downto -13); --value from controller
    i_iInv               : in sfixed (10 downto -13); -- current from Inv
    i_iInv_threshold     : in sfixed (10 downto -5); --check if current is greater than noise of sensor
    i_cntrDir            : in STD_LOGIC;			-- 
    i_delta_u_set        : in sfixed (10 downto -5);
    o_S                  : out STD_LOGIC_VECTOR (1 downto 0)
           );
end PWM_Comparator_2L_MAJG;

architecture Behavioral of PWM_Comparator_2L_MAJG is


component debug_PWM_Comparator_2L is
  Port ( 
    i_clk                       : in STD_LOGIC;
    i_u_des                     : in sfixed (10 downto -13); -- Soll-Spannung
    i_I_WR                      : in sfixed (10 downto -13); -- Wechselrichterstrom Messwert
    i_WR_threshold              : in sfixed (10 downto -5);
--    i_delta_u_set_pos_sampled   : in sfixed (10 downto -5);
--    i_delta_u_set_neg_sampled   : in sfixed (10 downto -5);  
    i_delta_u_set_sampled       : in sfixed (10 downto -5);    
    i_u_des_mod                 : in sfixed (10 downto -13);
    i_Schaltsignale             : in STD_LOGIC_VECTOR (1 downto 0)
    ); 
end component;


-- #####################################################################################
-- signal declaration


signal ref                              : sfixed (10 downto -13) := (others => '0');
signal u_des, u_des_mod                 : sfixed (10 downto -13) := (others => '0');
signal delta_u_set_sampled              : sfixed (10 downto -5) := (others => '0');
signal iInv                             : sfixed (10 downto -13) := (others => '0');
signal iInv_threshold                   : sfixed (10 downto -5) := (others => '0');
signal iInv_threshold_negative          : sfixed (10 downto -5) := (others => '0');
signal cntrDir                          : STD_LOGIC := '0';
signal compBlankingTime                 : STD_LOGIC := '0';
signal switch                           : STD_LOGIC_VECTOR (1 downto 0) := (others => '0'); -- 0:T1 1:T2

-- #####################################################################################
-- debugging

--attribute mark_debug : string;

--attribute mark_debug of u_des                   : signal is "true";
--attribute mark_debug of u_des_mod               : signal is "true";
--attribute mark_debug of delta_u_set_pos_sampled : signal is "true";
--attribute mark_debug of delta_u_set_neg_sampled : signal is "true";
--attribute mark_debug of switch                  : signal is "true";



begin
-- #####################################################################################
-- read inputs

compBlankingTime    	<= i_compBlankingTime;
ref                 	<= i_ref;
--iInv                	<= i_iInv;
--iInv_threshold      	<= i_iInv_threshold;
--iInv_threshold_negative <= resize(-iInv_threshold,iInv_threshold);
--cntrDir             	<= i_CntrDir;


-- #####################################################################################
-- write output
o_S <= switch;

-- #####################################################################################
-- process

sampling : process (i_sample_and_hold)
begin
    if rising_edge(i_sample_and_hold) then
        u_des <= i_u_des;  -- sample command signal
        delta_u_set_sampled <= i_delta_u_set; --sample desired voltage to add in order to compensate BT 
        iInv                	<= i_iInv;
        iInv_threshold      	<= i_iInv_threshold;
        iInv_threshold_negative <= resize(i_iInv_threshold*to_sfixed(-1.0,4,0),i_iInv_threshold);
        cntrDir             	<= i_CntrDir;
    end if;
end process sampling;




-- perform blanking time compensation and comparison
compensation : process (i_clk)
variable v_u_des_mod : sfixed (10 downto -13) := "000000000000000000000000";
variable v_iInv_sign : std_logic := '0';
begin
    if rising_edge(i_clk) then --rising edge
        if 	(compBlankingTime = '1') then -- blanking time compensation turned on
        
				-- check current sign
				if (iInv > 0) then --check current sign
                v_iInv_sign := '0'; -- pos
				else
                v_iInv_sign := '1'; -- neg
				end if; --check current sign
				-- current smaller than threshold?
				if ((v_iInv_sign = '0' AND iInv < iInv_threshold) OR (v_iInv_sign = '1' AND iInv > iInv_threshold_negative)) then -- if yes, no need to calculate absolute value
					v_u_des_mod := u_des; -- no modification of command signal
                
				else -- perform blanking time compensation by adding or subtracting delta_u_set
			
					if (cntrDir = '1') then --pos derivivation of triangle fct
						if (v_iInv_sign = '1') then --current negative?
							v_u_des_mod := resize( u_des - delta_u_set_sampled, 10, -13); --subtract delta_u_set
						else
							v_u_des_mod := u_des; -- value as u_set
						end if; -- inv_sign
					else --neg derivivation of triangle fct
						if (v_iInv_sign = '0') then --current positive?
							v_u_des_mod := resize( u_des + delta_u_set_sampled, 10, -13); --add delta_u_set
						else
							v_u_des_mod := u_des; -- value as u_set
						end if; --inv_sign
					end if; --cntrdir
				end if; --check threshold
		else
			v_u_des_mod := u_des; -- value as u_set
        end if;
        u_des_mod <= v_u_des_mod; -- debugging
        
        -- generate switching signal
        if (v_u_des_mod > ref) then
            switch(0) <= '1'; -- T1 on
            switch(1) <= '0'; -- T2 off
        else
            switch(0) <= '0'; -- T1 off
            switch(1) <= '1'; -- T2 on
        end if;
    end if; -- rising edge
end process compensation;


--debug_PWM_Comparator_1 : debug_PWM_Comparator_2L
--  Port map( 
--    i_clk                       => i_clk_5_MHz,
--    i_u_des                     => i_u_des,
--    i_I_WR                      => i_iInv,
--    i_WR_threshold              => i_iInv_threshold,
----    i_delta_u_set_pos_sampled   => delta_u_set_pos_sampled,
----    i_delta_u_set_neg_sampled   => delta_u_set_neg_sampled,
--    i_delta_u_set_sampled       => delta_u_set_sampled,
--    i_u_des_mod                 => u_des_mod,
--    i_Schaltsignale             => switch
--    ); 

end Behavioral;
