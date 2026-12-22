----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 17.06.2017 20:23:34
-- Design Name: 
-- Module Name: Compare - Behavioral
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

entity PWM_Comparator_3L is
    Port ( 
        i_clk                : in STD_LOGIC; -- 100 MHz clock
        i_clk_5_MHz          : in STD_LOGIC; -- 5 MHz clock
        i_sample_and_hold    : in STD_LOGIC; -- sample and hold Impuls
        i_compBlankingTime   : in STD_LOGIC; -- WSZ-Kompensation ja(1) oder nein (0)
        i_pos_ref            : in sfixed (10 downto -13); -- oberes Dreieck-Referenzsignal
        i_neg_ref            : in sfixed (10 downto -13); -- unteres Dreieck-Referenzsignal
        i_u_des              : in sfixed (10 downto -13); -- Soll-Spannung
        i_iInv               : in sfixed (10 downto -13); -- Wechselrichterstrom Messwert
        i_iInv_threshold     : in sfixed (10 downto -5);  -- Schwellenwert für WSZ-Kompensation (Messrauschen herausfiltern)
        i_cntrDir            : in STD_LOGIC; -- Steigung des Dreieck-Referenzsignals
        i_delta_u_set_pos    : in sfixed (10 downto -5); -- Spannungsfehler durch WSZ. 1 / 100us * 3us * UDC_top = voltage error
        i_delta_u_set_neg    : in sfixed (10 downto -5); -- Spannungsfehler durch WSZ. 1 / 100us * 3us * UDC_top = voltage error
        o_S                  : out STD_LOGIC_VECTOR (3 downto 0) -- Schaltsignale S12 eines Strangs (4 IGBT)
           );
end PWM_Comparator_3L;

architecture Behavioral of PWM_Comparator_3L is


component debug_PWM_Comparator_3L is
  Port ( 
    i_clk                       : in STD_LOGIC;
    i_u_des                     : in sfixed (10 downto -13); -- Soll-Spannung
    i_I_WR                      : in sfixed (10 downto -13); -- Wechselrichterstrom Messwert
    i_WR_threshold              : in sfixed (10 downto -5);
    i_delta_u_set_pos_sampled   : in sfixed (10 downto -5);
    i_delta_u_set_neg_sampled   : in sfixed (10 downto -5);    
    i_u_des_mod                 : in sfixed (10 downto -13);
    i_Schaltsignale             : in STD_LOGIC_VECTOR (3 downto 0)
    ); 
end component;


-- #####################################################################################
-- signal declaration

signal pos_ref, neg_ref                 : sfixed (10 downto -13) := (others => '0');
signal u_des, u_des_mod                 : sfixed (10 downto -13) := (others => '0');
signal delta_u_set_pos_sampled          : sfixed (10 downto -5) := (others => '0');
signal delta_u_set_neg_sampled          : sfixed (10 downto -5) := (others => '0');
signal iInv                             : sfixed (10 downto -13) := (others => '0');
signal iInv_threshold                   : sfixed (10 downto -5) := (others => '0');
signal iInv_threshold_negative          : sfixed (10 downto -5) := (others => '0');
signal cntrDir                          : STD_LOGIC := '0';
signal compBlankingTime                 : STD_LOGIC := '0';
signal switch                           : STD_LOGIC_VECTOR (3 downto 0) := (others => '0'); -- 0:T1 1:T2 2:T3 3:T4

-- #####################################################################################

begin
-- #####################################################################################
-- read inputs

compBlankingTime    <= i_compBlankingTime;
--pos_ref             <= i_pos_ref;
--neg_ref             <= i_neg_ref;
--iInv                <= i_iInv;
--iInv_threshold      <= i_iInv_threshold;
--cntrDir             <= i_CntrDir;


-- #####################################################################################
-- write output
o_S <= switch;

-- #####################################################################################
-- process

sampling : process (i_sample_and_hold)
begin
    if rising_edge(i_sample_and_hold) then
    
        -- sample command signal
        u_des <= i_u_des;
        iInv                	<= i_iInv;
        iInv_threshold      	<= i_iInv_threshold;
        iInv_threshold_negative <= resize(i_iInv_threshold*to_sfixed(-1.0,4,0),i_iInv_threshold);
        cntrDir             	<= i_CntrDir;
        -- sample delta_u_set
        delta_u_set_pos_sampled <= i_delta_u_set_pos;
        delta_u_set_neg_sampled <= i_delta_u_set_neg;
        
    end if;
end process sampling;




-- perform blanking time compensation and comparison
compensation : process (i_clk)
variable v_u_des_mod : sfixed (10 downto -13) := "000000000000000000000000";
variable v_iInv_sign : std_logic := '0';
begin
    if rising_edge(i_clk) then
        if compBlankingTime = '1' then -- blanking time compensation turned on
        
            -- ckeck current sign
            if iInv > 0 then
                v_iInv_sign := '0'; -- pos
            else
                v_iInv_sign := '1'; -- neg
            end if;
            
            -- current smaller than threshold?
            if ((v_iInv_sign = '0' AND iInv < iInv_threshold) OR (v_iInv_sign = '1' AND iInv > iInv_threshold)) then -- no need to calculate absolute value
                v_u_des_mod := u_des; -- no modification of command signal
                
            else -- perform blanking time compensation
                if u_des > 0 then  -- positive command voltage. -> use positive reference signal
                    if cntrDir = '1' then -- positive slope in positive ref. signal
                        if v_iInv_sign='1' then -- current negative?
                            v_u_des_mod := resize( u_des - delta_u_set_pos_sampled, 10, -13);
                        else -- negative current
                            v_u_des_mod := u_des;
                        end if;
                    else -- negative slope
                        if v_iInv_sign='0' then -- current positive?
                            v_u_des_mod := resize( u_des + delta_u_set_pos_sampled, 10, -13);
                        else 
                            v_u_des_mod := u_des;
                        end if;
                    end if;            
                else -- negative command voltage, use negative reference signal
                    if cntrDir = '0' then -- positive slope in negative ref. signal
                        if v_iInv_sign='1' then -- current negative?
                            v_u_des_mod := resize( u_des - delta_u_set_neg_sampled, 10, -13);
                        else -- negative current
                            v_u_des_mod := u_des;
                        end if;
                    else -- negative slope
                        if v_iInv_sign='0' then -- current positive?
                            v_u_des_mod := resize( u_des + delta_u_set_neg_sampled, 10, -13);
                        else 
                            v_u_des_mod := u_des;
                        end if;
                    end if;
                end if; -- end of current direction
            end if; -- end of threshold check
        else -- blanking time compensation turned off
            v_u_des_mod := u_des;
        end if;
        
        
        u_des_mod <= v_u_des_mod; -- debugging
        
        -- generate switching signals
        if (v_u_des_mod > pos_ref) then
            switch(0) <= '1'; -- T1 on
            switch(2) <= '0'; -- T3 off
        else
            switch(0) <= '0'; -- T1 off
            switch(2) <= '1'; -- T3 on
        end if;
        
        if (v_u_des_mod > neg_ref) then
            switch(1) <= '1'; -- T2 on
            switch(3) <= '0'; -- T4 off
        else
            switch(1) <= '0'; -- T2 off
            switch(3) <= '1'; -- T4 on
        end if;
    end if; -- rising edge
end process compensation;


--debug_PWM_Comparator_1 : debug_PWM_Comparator_3L
--  Port map( 
--    i_clk                       => i_clk_5_MHz,
--    i_u_des                     => i_u_des,
--    i_I_WR                      => i_iInv,
--    i_WR_threshold              => i_iInv_threshold,
--    i_delta_u_set_pos_sampled   => delta_u_set_pos_sampled,
--    i_delta_u_set_neg_sampled   => delta_u_set_neg_sampled,
--    i_u_des_mod                 => u_des_mod,
--    i_Schaltsignale             => switch
--    ); 

end Behavioral;
