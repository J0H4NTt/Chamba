----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 15:12:31
-- Design Name: 
-- Module Name: Bestimme_ANF_Ausgang - Behavioral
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

entity Bestimme_ANF_Ausgang is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_U_ANF     : in  sfixed (11 downto -7);
    i_cos_d     : in  sfixed (2 downto -21);
    i_sin_d     : in  sfixed (2 downto -21);
    o_U         : out sfixed (10 downto -7);
    o_jU        : out sfixed (10 downto -7);
    o_Fertig    : out STD_LOGIC
  );
end Bestimme_ANF_Ausgang;

architecture Behavioral of Bestimme_ANF_Ausgang is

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
signal MULT_A_COS  : STD_LOGIC_VECTOR(18 DOWNTO 0) := (others => '0');
signal MULT_B_COS  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_P_COS  : STD_LOGIC_VECTOR(42 DOWNTO 0) := (others => '0');
signal MULT_A_SIN  : STD_LOGIC_VECTOR(18 DOWNTO 0) := (others => '0');
signal MULT_B_SIN  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_P_SIN  : STD_LOGIC_VECTOR(42 DOWNTO 0) := (others => '0');
signal MULT_CE : STD_LOGIC := '0';

--# SIGNALS #

-- Entity Signale
signal Eingabe_Start, Fertig : STD_LOGIC := '0';
signal Ergebnis_U  : sfixed(10 downto -7):= (others => '0');
signal Ergebnis_jU : sfixed(10 downto -7):= (others => '0');

-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_MULT,
                     S_WARTE_MULT_1,
                     S_MULT_FERTIG,
                     S_FERTIG,
                     S_RESET
                    );
signal state, next_state : state_type := S_WARTE_START;

begin

-- # INSTANZEN #

MULT_COS : mult_dsp_19_24_43
  PORT MAP (
    CLK => i_Clk,
    A   => MULT_A_COS,
    B   => MULT_B_COS,
    CE  => MULT_CE,
    P   => MULT_P_COS
  );

MULT_SIN : mult_dsp_19_24_43
  PORT MAP (
    CLK => i_Clk,
    A   => MULT_A_SIN,
    B   => MULT_B_SIN,
    CE  => MULT_CE,
    P   => MULT_P_SIN
  );

--# KOMINATORIK #

o_U      <= Ergebnis_U ;
o_jU     <= Ergebnis_jU;
o_Fertig <= Fertig;

--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_RESET;
      Eingabe_Start <= '0';
    else
      state <= next_state;
      Eingabe_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, Eingabe_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if (Eingabe_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_MULT;
      
    when S_STARTE_MULT =>
      next_state <= S_MULT_FERTIG;
      
    when S_WARTE_MULT_1 =>
      next_state <= S_MULT_FERTIG;
      
    when S_MULT_FERTIG =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (Eingabe_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when S_RESET =>
      next_state <= S_WARTE_START;
      
  end case;
end process;

STEUERUNG_MULT_A_UND_B : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        -- Multiplizierer fuer Cosinus
        MULT_A_COS <= std_logic_vector(i_U_ANF);
        MULT_B_COS <= std_logic_vector(resize(-i_cos_d,2,-21));
        -- Multiplizierer fuer Sinus
        MULT_A_SIN <= std_logic_vector(i_U_ANF);
        MULT_B_SIN <= std_logic_vector(i_sin_d);
        
      when S_STARTE_MULT =>
        MULT_CE <= '1';
        
      when S_MULT_FERTIG =>
        MULT_CE <= '0';
        Ergebnis_U  <= resize(to_sfixed(MULT_P_COS,14,-28),Ergebnis_U );
        Ergebnis_jU <= resize(to_sfixed(MULT_P_SIN,14,-28),Ergebnis_jU);
      
      when S_RESET =>
        MULT_CE <= '0';
        Ergebnis_U  <= to_sfixed(0,Ergebnis_U );
        Ergebnis_jU <= to_sfixed(0,Ergebnis_jU);
        
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;

ENTITY_FERTIG : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case(state) is
      when S_FERTIG => Fertig <= '1';
      when others   => Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
