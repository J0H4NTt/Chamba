----------------------------------------------------------------------------------
-- Company: Ruhr-Universität Bochum 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 25.10.2025 09:25:33
-- Design Name: 
-- Module Name: switch_Vorsteuerung - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

entity switch_Vorsteuerung is
    Port (
        clk : in std_logic;         -- ClockSignal 
        rst : in std_logic;         -- Reset Signal
        i_Start   : in  STD_LOGIC;  -- Start Signal 
        sel : in STD_LOGIC;         -- Steuersignal
        in_alpha_intern : in sfixed(10 downto -7);         -- Interne Alpha Spannung
        in_beta_intern  : in sfixed(10 downto -7);         -- Interne Beta Spannung
        in_alpha_extern : in sfixed(10 downto -13);         -- Externe Alpha Spannung
        in_beta_extern  : in sfixed(10 downto -13);         -- Externe Beta Spannung 
        o_alpha         : out sfixed(10 downto -7);        -- Ausgangs Alpha Spannung
        o_beta          : out sfixed(10 downto -7);          -- Ausgangs Beta Spannung
        o_fertig_switch : out std_logic   
    );
end switch_Vorsteuerung;

architecture Behavioral of switch_Vorsteuerung is

type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_Drive_Ausgang,
                     S_FERTIG 
                    );
    signal state, next_state : state_type := S_WARTE_START;
    signal r_fertig_switch, r_start_switch : std_logic := '0'; 
    signal r_alpha_intern, r_beta_intern : sfixed(10 downto -7)  := to_sfixed(0,10,-7); 
    signal r_alpha_extern, r_beta_extern : sfixed(10 downto -13) := to_sfixed(0,10,-13);     
begin

SYNC_PROZESS : process (clk)
begin
  if rising_edge(clk) then
    if rst = '1' then
      state <= S_Warte_Start;
      r_start_switch <= '0';
    else
      state <= next_state;
      r_start_switch <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_start_switch)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Start_switch = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_Drive_Ausgang;
      
    when S_Drive_Ausgang =>
      next_state <= S_Fertig;
      

    when S_FERTIG =>
      if r_Start_switch = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG : process (clk)
begin
  if rising_edge(clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
                r_alpha_intern <= in_alpha_intern; 
                r_beta_intern <= in_beta_intern; 
                r_alpha_extern <= in_alpha_extern; 
                r_beta_extern <= in_beta_extern; 
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

BERECHNUNGEN : process (clk)
begin
  if rising_edge(clk) then
    case (state) is
      when S_Drive_Ausgang =>
            if sel = '0' then
                o_alpha <= r_alpha_intern;
                o_beta  <= r_beta_intern; 
            elsif sel = '1' then 
                o_alpha <= resize(r_alpha_extern,10,-7);
                o_beta  <= resize(r_beta_extern,10,-7);
            else 
                -- tue nichts 
            end if; 
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;
        
 
 
    
ENTITY_FERTIG : process (clk)
begin
  if rising_edge(clk) then
    case (state) is
      when S_Fertig => r_Fertig_switch <= '1';
      when others => r_Fertig_switch <= '0';
    end case;
  end if;
end process;
    
--##Kombinatorik##--
o_fertig_switch <= r_fertig_switch; 
end Behavioral;
