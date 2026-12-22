----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 18.09.2025 17:06:15
-- Design Name: 
-- Module Name: rate_Limiter_initialised - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity rate_Limiter_initialised is 
generic (
    in_from     : integer:=  10;
    in_downto   : integer:= -13;
    out_from    : integer:=  10;
    out_downto  : integer:= -13;
    i_Normierung: sfixed (20 downto 0)  := to_sfixed(490000, 20, 0);
    i_T         : sfixed (0 downto -32) := to_sfixed(0.00079577472, 0, -32); -- Zeitkonstante T = 1/(2*pi*f_eck). f= 200 Hz ==> 0.00079577472    
    i_T_sampling  : sfixed (0 downto -32) := to_sfixed(0.0001, 0, -32)-- Periodendauer der Samplingrate. 10 kHz ==> 100us = 0.0001; 5 us = 0.000005 => 200 kHz
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    i_init_value : in sfixed (in_from downto in_downto);
    o_limited    : out sfixed (out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
);
end rate_Limiter_initialised;

architecture Behavioral of rate_Limiter_initialised is
--# FUNKTIONEN #
function max(
    a : integer; b : integer
) return 
    integer 
is
    begin
        if a > b then
            return a;
        else
            return b;
        end if;
end function;

constant MAX_FROM : integer :=max(in_from, out_from);
constant MAX_DWNTO : integer :=max(-in_downto, -out_downto);  
-- Begrenzung des Rate-Limiters
constant rising_Slew      : sfixed (30 downto 0) := resize( (i_Normierung/i_T), 30, 0);
constant falling_Slew     : sfixed (30 downto 0) := resize( -(i_Normierung/i_T), 30, 0);
constant T_star           : sfixed (20 downto 0)  := resize( (1/i_T_sampling), 20, 0); -- Kehrwert der diskreten Schrittweite -> wird für die Division gebraucht bei der Bildung der Änderungsrate
constant adapt_High       : sfixed (10 downto out_downto)  := resize(i_T_sampling * rising_Slew, 10, out_downto); 
constant adapt_Low        : sfixed (10 downto out_downto)  := resize(i_T_sampling * falling_Slew, 10, out_downto); 

-- Output Signal 
signal r_out_rateLimiter, r_out_rateLimiter_alt, r_sig_res : sfixed (out_from downto out_downto)  := (others => '0');
-- Steuerungssignale 
signal r_Eingang_Start, r_Fertig            : STD_LOGIC := '0';
-- Signale für Pipelining 
signal r_Subtraktion_raw        : sfixed (MAX_FROM+1 downto -MAX_DWNTO) := (others => '0'); 
signal r_Multiplikation_raw     : sfixed ((MAX_FROM+22) downto -MAX_DWNTO) := (others => '0'); 
signal r_Adapt_High             : sfixed (out_from+1 downto out_downto) := (others => '0'); -- Alternativ Signal für zu hohe Rate
signal r_Adapt_Low             : sfixed (out_from+1 downto out_downto) := (others => '0'); -- Alternativ Signal für zu niedrige Rate 
signal rate                     : sfixed (30 downto 0):=(others => '0'); 
-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_SUBTRAKTION,
                     S_MULTIPLIKATION,
                     S_RESIZING,
                     S_AKTUALISERE_AUSGABE,
                     S_FERTIG,
                     S_RESET 
                    );
signal r_state, r_next_state : state_type   := S_WARTE_START;

begin
--#Kombinatorik#
o_Fertig <= r_Fertig;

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
      r_next_state <= S_SUBTRAKTION;
      
    when S_SUBTRAKTION =>   
      r_next_state <= S_MULTIPLIKATION;  -- immer einen Schritt warten, bis Komponenten fertig sind mit ihren Berechnungen
    
    when S_MULTIPLIKATION =>   
      r_next_state <= S_RESIZING; -- immer einen Schritt warten, bis Komponenten fertig sind mit ihren Berechnungen
      
    when S_RESIZING =>   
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
            r_out_rateLimiter  <= resize(i_init_value, r_out_rateLimiter);        
            r_out_rateLimiter_alt  <= resize(i_init_value, r_out_rateLimiter_alt);
            o_limited <= resize(i_init_value, out_from, out_downto); 
            
        when S_LOKALE_SPEICHERUNG_EINGAENGE =>
            r_sig_res <= resize(i_sig, out_from, out_downto);
        
        when S_SUBTRAKTION =>
                r_Subtraktion_raw <= r_sig_res - r_out_rateLimiter_alt;  -- Subtraktion von Signal u(i) und y(i-1)
                r_Adapt_High <= adapt_High + r_out_rateLimiter_alt;
                r_Adapt_Low <= adapt_Low + r_out_rateLimiter_alt; 
                
        when S_MULTIPLIKATION =>
                r_Multiplikation_raw <= T_star * r_Subtraktion_raw; -- Division mit der Schrittweite, sodass die Aenderungsrate berechnet wird
 
       when S_RESIZING =>
                rate <= resize(r_Multiplikation_raw,30, 0);
           
        when S_AKTUALISERE_AUSGABE =>       
                if (rate > rising_Slew) then 
                    o_limited <= resize(r_Adapt_High, out_from, out_downto); 
                    r_out_rateLimiter_alt <= resize(r_Adapt_High, out_from, out_downto); 
                elsif (rate < falling_Slew) then 
                    o_limited <= resize(r_Adapt_Low, out_from, out_downto); 
                    r_out_rateLimiter_alt <= resize(r_Adapt_Low, out_from, out_downto); 
                else 
                    o_limited <= r_sig_res; 
                    r_out_rateLimiter_alt <= r_sig_res; 
                end if; 
               
        when S_FERTIG =>
            r_Fertig <= '1';
            
        when others =>
            r_Fertig <= '0';
         
      end case;
    end if;
end process;

end Behavioral;