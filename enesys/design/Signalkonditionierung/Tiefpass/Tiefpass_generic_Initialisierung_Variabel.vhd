----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke, Benedikt Spichartz
-- 
-- Create Date: 25.07.2017 23:09:03
-- Design Name: 
-- Module Name: lowpass - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Implements lowpass filter for DC link voltages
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

entity Tiefpass_generic_Initialisierung_Variabel is
generic (
    in_from     : integer;
    in_downto   : integer;
    out_from    : integer;
    out_downto  : integer;
    i_T         : sfixed (0 downto -32); -- Zeitkonstante T = 1/(2*pi*f_eck). f= 200 Hz ==> 0.00079577472    
    i_T_sampling  : sfixed (0 downto -32) -- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    i_init_value : in sfixed (in_from downto in_downto);
    o_filtered  : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
);
end Tiefpass_generic_Initialisierung_Variabel;

architecture Behavioral of Tiefpass_generic_Initialisierung_Variabel is

--signal r_sig : sfixed (out_from downto -32) := (others=>'0');
signal T_star           : sfixed (0 downto -32) := resize( 1 / ( i_T / i_T_sampling + 1 ), 0, -32);

--type lowpass_stage_type is array(0 to 1) of  sfixed (10 downto -32); -- Array von sfixed mit 2 Einträgen

signal r_clk, r_Eingang_Start, r_Fertig            : STD_LOGIC := '0';


-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_BERECHNUNGEN,
                     S_STARTE_BERECHNUNGEN_2,
                     S_STARTE_BERECHNUNGEN_3,
                     S_AKTUALISERE_AUSGABE,
                     S_FERTIG,
                     S_RESET 
                    );
signal r_state, r_next_state : state_type   := S_WARTE_START;

signal r_zwischenerg_subtr, r_zwischenerg_mult : sfixed (out_from downto -32)  := (others => '0');
signal r_out_lowpass, r_out_lowpass_alt, r_sig_res : sfixed (out_from downto -32)  := (others => '0');
--signal r_lowpass_stage : lowpass_stage_type;

-- Signale für Pipelining 

signal r_Substraction_Raw   : sfixed((out_from+1) downto -32) := (others => '0'); 
signal r_Mutliplikation_Raw : sfixed((out_from+1+1) downto -64):= (others=> '0'); -- Bitbreite Bestimmt durch Summe Ganzzahlige Bits und Summe Fraktionaler Bits  
signal r_Addition_Raw       : sfixed((out_from+1+1+1) downto -64) := (others=> '0'); -- Bitbreite Bestimmt durch den größeren und +1 bei den Ganzzahligen, um einen Überlauf zu verhindern. 


begin

o_Fertig <= r_Fertig;



-- ################################################################################################################
--# PROZESSE #

SYNC_PROZESS : process (i_clk)
begin
  if rising_edge(i_clk) then
    if i_Reset = '1' then
      r_state <= S_RESET; -- reset
      r_Eingang_Start <= '0';
    else
      r_state <= r_next_state; -- nächsten Zustand setzen
      r_Eingang_Start <= i_Start; -- Start-Signal weiterleiten
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(r_state, r_Eingang_Start) -- Zustandsautomaten steuern
begin
  case (r_state) is
    when S_RESET =>     
      r_next_state <= S_WARTE_START;
  
    when S_WARTE_START => -- wenn auf Start wartend
      if r_Eingang_Start = '1' then -- wenn Start-Signal kommt
        r_next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE; -- Zustand S_LOKALE_SPEICHERUNG_EINGAENGE 
      else
        r_next_state <= S_WARTE_START; -- sonst in S_WARTE_START bleiben
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      r_next_state <= S_STARTE_BERECHNUNGEN;
      
    when S_STARTE_BERECHNUNGEN =>   
      r_next_state <= S_STARTE_BERECHNUNGEN_2; -- immer einen Schritt warten, bis Komponenten fertig sind mit ihren Berechnungen
    
    when S_STARTE_BERECHNUNGEN_2 =>   
      r_next_state <= S_STARTE_BERECHNUNGEN_3; -- immer einen Schritt warten, bis Komponenten fertig sind mit ihren Berechnungen
      
    when S_STARTE_BERECHNUNGEN_3 =>   
      r_next_state <= S_AKTUALISERE_AUSGABE; -- immer einen Schritt warten, bis Komponenten fertig sind mit ihren Berechnungen
      
    when S_AKTUALISERE_AUSGABE =>
      r_next_state <= S_FERTIG; -- nun sind alle Berechnungen abgeschlossen

    when S_FERTIG =>
      if r_Eingang_Start = '0' then -- wenn Start-Signal mittlerweile auf 0 ist => S_WARTE_START
        r_next_state <= S_WARTE_START; 
      else
        r_next_state <= S_FERTIG; -- wenn Start-Signal noch HIGH ist => in S_FERTIG bleiben
      end if;
      
  end case;
end process;


tasks : process(i_clk) -- zustandsabhängige tasks
begin
    if rising_edge(i_clk) then
      case (r_state) is
        when S_RESET => 
            --init_flag <='1'; -- in init-Zustand zurück versetzen
            r_out_lowpass  <= resize(i_init_value, r_out_lowpass);         
            r_out_lowpass_alt  <= resize(i_init_value, r_out_lowpass_alt);
            o_filtered <= resize(i_init_value, out_from, out_downto);  
            
        when S_LOKALE_SPEICHERUNG_EINGAENGE =>
            r_sig_res <= resize(i_sig, out_from, -32);
            
        when S_STARTE_BERECHNUNGEN =>
                -- lowpass function
                --r_zwischenerg_subtr <= resize ( r_sig_res - r_out_lowpass_alt, out_from, -32); -- Anpassung hier tätigen
                r_Substraction_Raw <= r_sig_res - r_out_lowpass_alt; 
        when S_STARTE_BERECHNUNGEN_2 =>
                -- lowpass function
                --r_zwischenerg_mult <= resize ( T_star * r_zwischenerg_subtr, out_from, -32);
			    r_Mutliplikation_Raw <= T_star * r_Substraction_Raw;												 
                
       when S_STARTE_BERECHNUNGEN_3 =>
                -- lowpass function
                --r_out_lowpass <= resize ( r_zwischenerg_mult + r_out_lowpass_alt, out_from, -32);
				r_Addition_Raw <= r_Mutliplikation_Raw + r_out_lowpass_alt;															
       
        when S_AKTUALISERE_AUSGABE =>       
                o_filtered <= resize(r_Addition_Raw, out_from, out_downto);
				-- r_out_lowpass_alt <= r_out_lowpass; 
                r_out_lowpass_alt <= resize(r_Addition_Raw, out_from, -32);  

        when S_FERTIG =>
            r_Fertig <= '1';
            
        when others =>
            r_Fertig <= '0';
         
      end case;
    end if;
end process;


end Behavioral;
