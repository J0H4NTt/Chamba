----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Nachtigall, B. Spichartz
-- 
-- Create Date: 02.09.2022
-- Design Name: 
-- Module Name: Entkopplung_Netz_Strom_in_Umrichter - Behavioral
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
-- Anmerkung zur Range: 
-- Die Range der Ströme ist großzügig mit 10 downto -13 gewählt.
-- Die Range für die Zwischensignale wurde in der Simulinksimulation ermittelt, um
-- die Range der Signale nicht viel zu groß werden zu lassen. Für Größen mit Flußgrößen (Strom*Induktivität) (Vs)
-- wurden Werte unter 2 erreicht. Um Abschneiden zu vermeiden wird die Range dieser Signale auf 4 downto 15 gesetzt.
--
-- To do: Wie weit macht es Sinn viele Nahkommastellen mitzunehmen, da die Parameter nur Schätzungen sind?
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

entity Entkopplung_Netz_Strom_in_Umrichter is
Port (
	--inputs Piplining
    i_clk   	: in STD_LOGIC;              -- Clock
    i_Reset		: in STD_LOGIC; 
    i_Start		: in STD_LOGIC;
	--Parameters
	i_L_Netz     : in sfixed (-2 downto -20); --Netzinduktivitaet
	-- inputs signale
	i_omega_Netz : in sfixed ( 9 downto -5 );	--Netzfrequenz (rad/s)
	--i_U_Regler_d, i_U_Regler_q : in sfixed (10 downto -13); --Netzströme d,q
	i_I_Netz_d, i_I_Netz_q : in sfixed (10 downto -13); --Netzströme d,q
	i_U_Netz_d, i_U_Netz_q : in sfixed (10 downto -13); --Netzspannungen d,q
	-- outputs
	o_u_entk_d	: out sfixed (10 downto -13);
	o_u_entk_q	: out sfixed (10 downto -13);
	o_fertig	: out STD_LOGIC
     );
end Entkopplung_Netz_Strom_in_Umrichter;

architecture Behavioral of Entkopplung_Netz_Strom_in_Umrichter is

--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_BERECHNUNG_REAKTANZ,
					 S_BERECHNUNG_SPANNUNGSABFALL,
					 S_ADDITION,
					 S_RESIZING,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig : STD_LOGIC := '0';
signal r_L_Netz     : sfixed (-2 downto -20) := (others=>'0');  --Erwarteter Wert: 1mH+0.75mH = 0.00175
signal r_omega_Netz : sfixed ( 9 downto -5 ) := (others=>'0');  --Erwarteter Wert 50Hz: 2*pi*50=314.1593
signal r_I_Netz_d, r_I_Netz_q : sfixed (10 downto -13) := (others=>'0');
signal r_U_Netz_d, r_U_Netz_q : sfixed (10 downto -13) := (others=>'0');
--signal r_U_Regler_d, r_U_Regler_q : sfixed (10 downto -13) := (others=>'0');

signal r_u_entk_d	: sfixed (10 downto -13)	:= (others=>'0');
signal r_u_entk_q	: sfixed (10 downto -13)	:= (others=>'0');

-- Schritt 1
signal r_X_Netz : sfixed (8 downto -25)		:= (others=>'0'); --Erwarteter Wert 50 Hz: 2*pi*50*(1e-3+0.75e-3)=0.5498 Ohm

--Schritt 2
signal r_u_L_entk_d : sfixed (19 downto -38)		:= (others=>'0'); --Max. Wert: 130A*0.5498 Ohm= 71.47 V
signal r_u_L_entk_q : sfixed (20 downto -38)		:= (others=>'0'); --Max. Wert: 130A*0.5498 Ohm= 71.47 V



--""--

-- Zwischenschritte Signale -- darf so lange dauern wie der PI - Regler inclusive AWU
-- Schritt 1
signal r_omega_r	: sfixed (9 downto -15)		:= (others=>'0');
signal r_Psi_d		: sfixed (4 downto -16)		:= (others=>'0');			-- muesste ausreichen von der range nach Simulink Simulation
signal r_Psi_q		: sfixed (4 downto -16)		:= (others=>'0');			-- muesste ausreichen von der range
signal r_Ird_Lr     : sfixed (4 downto -15)		:= (others=>'0');			-- Lr * r_I_RM_d
signal r_Irq_Lr     : sfixed (4 downto -15)		:= (others=>'0');			-- Lr * r_I_RM_q

-- Schritt 2
signal r_Psi_w_d	: sfixed (10 downto -13)	:= (others=>'0');			-- omega_r*Psi_d
signal r_Psi_w_q	: sfixed (10 downto -13)	:= (others=>'0');			-- omega_r*Psi_d
signal r_Psid_RLs	: sfixed ( 6 downto -15)	:= (others=>'0');			-- Rs/Ls*Psi_d
signal r_Psiq_RLs	: sfixed ( 6 downto -15)	:= (others=>'0');			-- Rs/Ls*Psi_q
signal r_wIrdLr     : sfixed (10 downto -13)	:= (others=>'0');			-- Lr * r_I_RM_d * omega_r
signal r_wIrqLr     : sfixed (10 downto -13)	:= (others=>'0');			-- Lr * r_I_RM_q * omega_r

-- Schritt 3: Multiplizieren mit Lm/Ls (gleiche Range wie U_S) bzw sigma: min ein kleiner möglich
signal r_Usd_Lms	: sfixed (10 downto -13)	:= (others=>'0');			-- Us_d*Lm/Ls
signal r_Usq_Lms	: sfixed (10 downto -13)	:= (others=>'0');			-- Us_q*Lm/Ls
signal r_Psid_w_Lms : sfixed (10 downto -13)	:= (others=>'0');			-- omega_r*Psi_d*Lm/Ls
signal r_Psiq_w_Lms : sfixed (10 downto -13)	:= (others=>'0');			-- omega_r*Psi_d*Lm/Ls
signal r_Psid_RLs_Lms : sfixed ( 6 downto -15)	:= (others=>'0');			-- Rs/Ls*Psi_d*Lm/Ls
signal r_Psiq_RLs_Lms : sfixed ( 6 downto -15)	:= (others=>'0');			-- Rs/Ls*Psi_q*Lm/Ls
signal r_wIrdLr_sig	: sfixed (10 downto -13)	:= (others=>'0');			-- Lr * r_I_RM_d * omega_r
signal r_wIrqLr_sig	: sfixed (10 downto -13)	:= (others=>'0');			-- Lr * r_I_RM_q * omega_r

-- Schritt 4: Alles addieren, unterscheiden ob K4 geschlossen, geöffnet
signal r_Sum_d_raw 	: sfixed (20 downto -38)    :=(others=>'0');            -- Zur Allgemeinen Addition 
signal r_Sum_q_raw 	: sfixed (21 downto -38)    :=(others=>'0');            -- Zur Allgemeinen Addition 
signal r_u_entk_d1	: sfixed (10 downto -13)	:= (others=>'0');			-- 
signal r_u_entk_q1	: sfixed (10 downto -13)	:= (others=>'0');			-- 

-- Schritt 5 : alles mit 1/-u^2 multiplizieren

begin

-- # KOMBINATORIK #
o_Fertig <= r_Fertig;
o_u_entk_d <= r_u_entk_d;
o_u_entk_q <= r_u_entk_q;

--# PROZESSE #
SYNC_PROZESS : process (i_Clk)
begin
	if rising_edge(i_Clk) then
		if i_Reset = '1' then
			state <= S_WARTE_START;
			r_Start <= '0';
		else
			state <= next_state;
			r_Start <= i_Start;
		end if;
	end if;
end process;

NEXT_STATE_DECODE : process(state, r_Start)
begin
	case (state) is
		when S_WARTE_START =>
			if r_Start = '1' then
				next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
			else
				next_state <= S_WARTE_START;
			end if;
 
		when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				next_state <= S_BERECHNUNG_REAKTANZ;
      
		when S_BERECHNUNG_REAKTANZ =>
				next_state <= S_BERECHNUNG_SPANNUNGSABFALL;
				
		when S_BERECHNUNG_SPANNUNGSABFALL =>
				next_state <= S_ADDITION;
				
		when S_ADDITION =>
				next_state <= S_RESIZING;
				
		when S_RESIZING =>
				next_state <= S_FERTIG;

		when S_FERTIG =>
			if r_Start = '0' then
				next_state <= S_WARTE_START; 
			else
				next_state <= S_FERTIG;
			end if;
	end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				r_L_Netz	<= i_L_Netz;
				r_omega_Netz <= i_omega_Netz;
				r_I_Netz_d <= i_I_Netz_d;
				r_I_Netz_q <= i_I_Netz_q;
				r_U_Netz_d <= i_U_Netz_d;
				r_U_Netz_q <= i_U_Netz_q;
			when others =>
			-- tue nichts;
		end case;
	end if;
end process;

BERECHNUNGEN : process (i_Clk)

begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_BERECHNUNG_REAKTANZ =>
					r_X_Netz			<=	r_L_Netz * r_omega_Netz;
					
			when S_BERECHNUNG_SPANNUNGSABFALL	=>
					r_u_L_entk_d		<=	i_I_Netz_q * r_X_Netz;
					r_u_L_entk_q		<=	-i_I_Netz_d * r_X_Netz;
					
			when S_ADDITION	=>
					r_Sum_d_raw		<= r_U_Netz_d+r_u_L_entk_d;
					r_Sum_q_raw		<= r_U_Netz_q+r_u_L_entk_q;
					
			when S_RESIZING => 
					r_u_entk_d 		<= resize (r_Sum_d_raw, 10, -13); 
					r_u_entk_q 		<= resize (r_Sum_q_raw, 10, -13); 
			when others =>
				-- tue nichts;
		end case;
	end if;
end process;

ENTITY_FERTIG : process (i_Clk)
begin
	if rising_edge(i_Clk) then
		case (state) is
			when S_FERTIG => r_Fertig <= '1';
			when others => r_Fertig <= '0';
		end case;
	end if;
end process;

end Behavioral;
