----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 
-- Design Name: Reference limiter
-- Module Name: Reset_Trigger_logic_V2 - Behavioral
-- Project Name: Reset_Trigger_logic_V2
-- Target Devices: 
-- Tool Versions: 
-- Description: perform square root calculation and limitation of d and q componentes
-- Ablauf des Zuschaltens
-- 0. Ausloeser: i_Freigabe = 1
-- 1. i_Start: o_Reset = 1, o_Freigabe_Regler = 0, o_Freigabe_Discon = 0 (Regler resettet und Start-Fertig Kette wird unterbrochen)
-- 2. i_Start: o_Reset = 0, o_Freigabe_Regler = 0, o_Freigabe_Discon = 0 (Regler wird aktiv, Falls Start frühzeitig detektiert Berechnung der neuen Werte)
-- 3. i_Start: o_Reset = 0, o_Freigabe_Regler = 0, o_Freigabe_Discon = 0 (Regler ist aktiv, Falls Start erst jetzt wieder detektiert Berechnung der neuen Werte)
-- 4. i_Start: o_Reset = 0, o_Freigabe_Regler = 1, o_Freigabe_Discon = 0 (Berechnung in Takt 3 hat Zeitverz Delta_t, Daher warte noch einen Takt bis PWM aktiviert)
-- 5. i_Start: o_Reset = 0, o_Freigabe_Regler = 1, o_Freigabe_Discon = 1 (Freigabe Discon nach Aktivierung der PWM)

--
-- Dependencies: 

----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

use IEEE.NUMERIC_STD.ALL;


entity Reset_Trigger_logic_V2 is
Port ( 
	i_clk		: in STD_LOGIC;
	i_Start     : in STD_LOGIC;
	i_Freigabe	: in STD_LOGIC;
	o_Reset		: out STD_LOGIC;
	o_Freigabe_Regler  : out STD_LOGIC;
	o_Freigabe_Discon  : out STD_LOGIC;
	o_Fertig	: out STD_LOGIC
);
end Reset_Trigger_logic_V2;

architecture Behavioral of Reset_Trigger_logic_V2 is

-- ################################################################################################
-- component declaration


-- Zustandsautomat
type state_type is ( S_WARTE_FREIGABE,
                     S_LESE_EINGAENGE,
                     S_ENTSCHEIDUNGSLOGIK,
                     S_FERTIG
                    );
signal r_state, r_next_state : state_type   := S_WARTE_FREIGABE;

--Inputs
signal r_Start : STD_LOGIC := '0';
signal r_Freigabe_Neu : STD_LOGIC := '0';
signal r_Freigabe_Alt : STD_LOGIC := '0';
--Outputs
signal r_Reset : STD_LOGIC := '0';
signal r_Freigabe_Regler : STD_LOGIC := '0';
signal r_Freigabe_Discon : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

signal Zuschaltreihenfolge : integer range 0 to 1 := 0;
signal Next_Zuschaltreihenfolge : integer range 0 to 1 := 0;
signal Wartetakte_nach_Reset : integer range 0 to 2 := 0;
signal Next_Wartetakte_nach_Reset : integer range 0 to 2 := 0;
signal c_Anzahl_Wartetakte : integer range 0 to 2 := 2;

begin
    
-- ################################################################################################
-- # KOMBINATORIK #
o_Reset <= r_Reset;
o_Fertig <= r_Fertig; -- fertig-Signal 
    
-- ################################################################################################
-- process

SYNC_PROZESS : process (i_clk)
begin
	if rising_edge(i_clk) then
        r_state	<= r_next_state; -- nchsten Zustand setzen
        r_Start	<= i_Start; -- Start-Signal weiterleiten
        Wartetakte_nach_Reset <= Next_Wartetakte_nach_Reset;
        Zuschaltreihenfolge <= Next_Zuschaltreihenfolge;
	end if;
end process;

NEXT_STATE_DECODE : process(r_state, r_Start) -- Zustandsautomaten steuern
begin
	case (r_state) is
		when S_WARTE_FREIGABE => -- wenn auf Start wartend
			if r_Start = '1' then -- wenn Start-Signal kommt und Freigabe erteilt starte Logik mit Reset
				r_next_state <= S_LESE_EINGAENGE;
		    else
				r_next_state <= S_WARTE_FREIGABE; -- sonst in S_WARTE_START bleiben	
			end if;
			
		when S_LESE_EINGAENGE =>
		  	r_next_state <= S_ENTSCHEIDUNGSLOGIK;
		  	
		when S_ENTSCHEIDUNGSLOGIK =>
		    r_next_state <= S_FERTIG;
				
		when S_FERTIG =>			
			if r_Start = '0' then --Durchgriff wenn Freigabe nicht erteilt
			    r_next_state <= S_WARTE_FREIGABE;
		    else
				r_next_state <= S_FERTIG; -- sonst in S_FERTIG bleiben	
			end if;
			
	end case;
end process;


Logik_Reset_Freigabe_getacktet : process(i_clk) -- zustandsabhngige tasks
begin
if rising_edge(i_clk) then
	case (r_state) is
	
	   when S_WARTE_FREIGABE =>
	       r_Fertig <= '0';	
	       
	   when S_LESE_EINGAENGE =>
           r_Freigabe_Neu <= i_Freigabe;
	       
	   when S_ENTSCHEIDUNGSLOGIK =>
	       if r_Freigabe_Neu = '1' and r_Freigabe_Alt = '0' then --Freigabe neu erteilt -> Reglerreset
	           r_Reset <= '1';
	           r_Freigabe_Regler <= '0';
	           r_Freigabe_Discon <= '0';
	           Next_Zuschaltreihenfolge <= 0;
	           Next_Wartetakte_nach_Reset <= 0;
	       elsif r_Freigabe_Neu = '1' and r_Freigabe_Alt = '1' then --Freigabemodus
	           if Zuschaltreihenfolge = 0 and Wartetakte_nach_Reset < c_Anzahl_Wartetakte then --Freigabe PWM
	               r_Reset <= '0';
	               r_Freigabe_Regler <= '0';
	               r_Freigabe_Discon <= '0';
	               Next_Zuschaltreihenfolge <= 0;
	               Next_Wartetakte_nach_Reset <= Wartetakte_nach_Reset+1;
	               
	           elsif Zuschaltreihenfolge = 0 and Wartetakte_nach_Reset = c_Anzahl_Wartetakte then --Freigabe PWM
	               r_Reset <= '0';
	               r_Freigabe_Regler <= '1';
	               r_Freigabe_Discon <= '0';
	               Next_Zuschaltreihenfolge <= 1;
	           
	           else                            --Freigabe PWM und DISCON
	               r_Reset <= '0';
	               r_Freigabe_Regler <= '1';
	               r_Freigabe_Discon <= '1';
	           end if;  
	       else --Freigabe entzogen
	           r_Reset <= '0';
	           r_Freigabe_Regler <= '0';
	           r_Freigabe_Discon <= '0';
	           Next_Zuschaltreihenfolge <= 0;
	           Next_Wartetakte_nach_Reset <= 0;
	       end if;
	       
	   when S_FERTIG =>
	       r_Fertig <= '1';	
	       r_Freigabe_Alt <= r_Freigabe_Neu;
	       		
	   end case;
end if;
end process;

Logik_Durchgriff_neg_Freig : process(i_clk)
begin
if rising_edge(i_clk) then
    o_Freigabe_Regler <= r_Freigabe_Regler and i_Freigabe; --Wenn i_Freigabe auf Null springt Durchgriff auf PWM-Sperre
    o_Freigabe_Discon <= r_Freigabe_Discon and i_Freigabe;
end if;
end process;


end Behavioral;