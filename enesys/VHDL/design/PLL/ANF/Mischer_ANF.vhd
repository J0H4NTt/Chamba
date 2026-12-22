----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 05.12.2021 20:21:38
-- Design Name: 
-- Module Name: Mischer_ANF - Behavioral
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

entity Mischer_ANF is
  Port ( 
    i_Clk     : in STD_LOGIC;
    i_Reset   : in STD_LOGIC;
    i_Start   : in STD_LOGIC;
    i_e_ANF   : in sfixed (11 downto -7);
    i_cos_d   : in sfixed (2 downto -21);
    i_k_ANF   : in sfixed (11 downto 0);
    o_Mischer : out sfixed (22 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end Mischer_ANF;

architecture Behavioral of Mischer_ANF is

--# COMPONENT #

COMPONENT mult_dsp_19_24_43
  PORT (
    CLK : IN STD_LOGIC;
    A : IN STD_LOGIC_VECTOR(18 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    CE : IN STD_LOGIC;
    P : OUT STD_LOGIC_VECTOR(42 DOWNTO 0)
  );
END COMPONENT;

--# Signale #

-- DSP48 Signale
signal A, MUX_A_slv : STD_LOGIC_VECTOR(18 DOWNTO 0) := (others => '0');
signal B, MUX_B_slv : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal CE, Aktiviere_DSP : STD_LOGIC := '0';
signal P : STD_LOGIC_VECTOR(42 DOWNTO 0) := (others => '0');

-- Entity Signale
signal r_Eingang_Start : STD_LOGIC := '0';
signal r_Fertig        : STD_LOGIC := '0';
signal Ausgang_P1 : sfixed (14 downto -28) := to_sfixed(0,14,-28);
signal Ausgang_P2 : sfixed (23 downto -19) := to_sfixed(0,23,-19);

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_MULT_1,
                     S_WARTE_1, -- anscheinend i.d.F. überflüssig! Aber trotzdem als Puffer stehen lassen.
                     S_ERGEBNIS_SETZEN_1,
                     S_VORBEREITE_MULT_2,
                     S_STARTE_MULT_2,
                     S_WARTE_2, -- anscheinend i.d.F. überflüssig! Aber trotzdem als Puffer stehen lassen.
                     S_ERGEBNIS_SETZEN_2,
                     S_FERTIG 
                    );
signal state      : state_type := S_WARTE_START;
signal next_state : state_type := S_WARTE_START;


begin

--# Instanzen #

Multiplikation : mult_dsp_19_24_43
  PORT MAP (
    CLK => i_Clk,
    A => A,
    B => B,
    CE => CE,
    P => P
  );
  
--# Kombinatorik #

A <= MUX_A_slv;
B <= MUX_B_slv;
CE <= Aktiviere_DSP;
o_Mischer <= resize(Ausgang_P2,22,-7);
o_Fertig <= r_Fertig;

--# Prozesse #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Eingang_Start <= '0';
    else
      state <= next_state;
      r_Eingang_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingang_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if (r_Eingang_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_MULT_1;
      
    when S_STARTE_MULT_1 =>
      next_state <= S_WARTE_1;
      
    when S_WARTE_1 =>
      next_state <= S_ERGEBNIS_SETZEN_1;
      
    when S_ERGEBNIS_SETZEN_1 =>
      next_state <= S_VORBEREITE_MULT_2;
      
    when S_VORBEREITE_MULT_2 =>
      next_state <= S_STARTE_MULT_2;
      
    when S_STARTE_MULT_2 =>
      next_state <= S_WARTE_2;
      
    when S_WARTE_2 =>
      next_state <= S_ERGEBNIS_SETZEN_2;
      
    when S_ERGEBNIS_SETZEN_2 =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingang_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STEUERUNG_MULTIPLIZIERER : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        Aktiviere_DSP <= '1';
        MUX_A_slv <= std_logic_vector(i_e_ANF);
        MUX_B_slv <= std_logic_vector(resize(-i_cos_d,2,-21));
        
      when S_ERGEBNIS_SETZEN_1 =>
        Aktiviere_DSP <= '0';
        Ausgang_P1 <= to_sfixed(P,14,-28);
        
      when S_VORBEREITE_MULT_2 =>
        Aktiviere_DSP <= '1';
        MUX_A_slv <= std_logic_vector(resize(Ausgang_P1,11,-7));
        MUX_B_slv <= std_logic_vector(resize(i_k_ANF,11,-12));
        
      when S_ERGEBNIS_SETZEN_2 =>
        Aktiviere_DSP <= '0';
        Ausgang_P2 <= to_sfixed(P,Ausgang_P2);
        
      when S_FERTIG =>
        Aktiviere_DSP <= '0'; -- d.h. deaktiviere
      
      when others => 
        -- tue nichts;
    end case;
  end if;
end process;

OUTPUT_FERTIG : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
