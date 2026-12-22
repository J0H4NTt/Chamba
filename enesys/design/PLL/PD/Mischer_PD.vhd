----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 21:01:06
-- Design Name: 
-- Module Name: Mischer_PD - Behavioral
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

entity Mischer_PD is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_epsilon : in  sfixed (11 downto -7);
    i_sin_d   : in  sfixed (2 downto -21);
    o_e_PD    : out sfixed (11 downto -7);
    o_Fertig  : out STD_LOGIC
  );
end Mischer_PD;

architecture Behavioral of Mischer_PD is

-- # COMPONENT #

COMPONENT mult_dsp_19_24_43
  PORT (
    CLK : IN STD_LOGIC;
    A : IN STD_LOGIC_VECTOR(18 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    CE : IN STD_LOGIC;
    P : OUT STD_LOGIC_VECTOR(42 DOWNTO 0)
  );
END COMPONENT;

-- # SIGNALE #

-- MULT
signal MULT_A : STD_LOGIC_VECTOR(18 DOWNTO 0) := ( others => '0' );  
signal MULT_B : STD_LOGIC_VECTOR(23 DOWNTO 0) := ( others => '0' ); 
signal MULT_CE : STD_LOGIC := '0';
signal MULT_P : STD_LOGIC_VECTOR(42 DOWNTO 0) := ( others => '0' );
signal MULT_P_sf : sfixed (14 downto -28) := ( others => '0' );

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_MULT,
                     S_WARTE, -- anscheinend i.d.F. überflüssig! Aber trotzdem als Puffer stehen lassen.
                     S_ERGEBNIS_SETZEN,
                     S_WARTE_INLINE_SFIXED_MULT,
                     S_FERTIG 
                    );
signal state      : state_type := S_WARTE_START;
signal next_state : state_type := S_WARTE_START;
signal Aktiviere_DSP : STD_LOGIC := '0';

-- Entity Signale
signal r_Eingang_Start, r_Fertig : STD_LOGIC := '0';

begin

-- # INSTANZEN #

MULT : mult_dsp_19_24_43
  PORT MAP (
    CLK => i_Clk,
    A   => MULT_A,
    B   => MULT_B,
    CE  => MULT_CE,
    P   => MULT_P
  );

--# KOMBINATORIK #

MULT_CE <= Aktiviere_DSP;
o_e_PD <= resize(2*MULT_P_sf,11,-7);
o_Fertig <= r_Fertig;

-- # PROZESSE #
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
      if r_Eingang_Start = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_MULT;
      
    when S_STARTE_MULT =>
      next_state <= S_WARTE;
      
    when S_WARTE =>
      next_state <= S_ERGEBNIS_SETZEN;
      
    when S_ERGEBNIS_SETZEN =>
      next_state <= S_WARTE_INLINE_SFIXED_MULT;
      
    when S_WARTE_INLINE_SFIXED_MULT =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Eingang_Start = '0' then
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
        MULT_A <= std_logic_vector(i_epsilon);
        MULT_B <= std_logic_vector(i_sin_d);
      
      when S_ERGEBNIS_SETZEN =>
        Aktiviere_DSP <= '0';
        MULT_P_sf <= to_sfixed(MULT_P,14,-28);
        
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;


ENTITY_FERTIG : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
