----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 08.12.2021 21:37:00
-- Design Name: 
-- Module Name: Pos_Seq_Extraction - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 1.00 - Kosmetik und Auslagerung in synchronisierte Prozesse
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

entity Pos_Seq_Extraction is
  Port ( 
    i_Clk           : in STD_LOGIC; -- 100 MHz
    i_Clk_Regelung  : in STD_LOGIC; -- 20us = 50kHz !!
    i_Reset         : in STD_LOGIC;
    i_Start         : in STD_LOGIC;
    i_U_alpha       : in sfixed (10 downto -7);
    i_jU_beta       : in sfixed (10 downto -7);
    o_U_PSE         : out sfixed (10 downto -7);
    o_Fertig        : out STD_LOGIC
  );
end Pos_Seq_Extraction;

architecture Behavioral of Pos_Seq_Extraction is

--# COMPONENT #

COMPONENT add_dsp_48_48_48
  PORT (
    A : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
    CLK : IN STD_LOGIC;
    CE : IN STD_LOGIC;
    SCLR : IN STD_LOGIC;
    S : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
  );
END COMPONENT;
signal ADD_A : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal ADD_B : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0'); 
signal ADD_S : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0'); 
signal ADD_CE, Aktiviere_ADD : STD_LOGIC := '0';


--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_ADD,
                     S_WARTE,
                     S_SETZE_ERGEBNIS,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
signal r_U_PSE : sfixed (10 downto -7) := (others => '0');


begin

--# INSTANZEN #

ADD : add_dsp_48_48_48
  PORT MAP (
    A    => ADD_A,
    B    => ADD_B,
    CLK  => i_Clk,
    CE   => ADD_CE,
    SCLR => i_Reset,
    S    => ADD_S
  );


--# KOMBINATORIK #

ADD_CE   <= Aktiviere_ADD;
o_U_PSE  <= r_U_PSE;
o_Fertig <= r_Fertig;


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
      next_state <= S_STARTE_ADD;
      
    when S_STARTE_ADD =>
      next_state <= S_WARTE;
      
    when S_WARTE =>
      next_state <= S_SETZE_ERGEBNIS;
      
    when S_SETZE_ERGEBNIS =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STEUERUNG_ADDIERER : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        ADD_A <= (47 downto 18 => i_U_alpha(i_U_alpha'LEFT)) & to_stdlogicvector(i_U_alpha);
        ADD_B <= (47 downto 18 => i_jU_beta(i_jU_beta'LEFT)) & to_stdlogicvector(i_jU_beta);
        -- Achtung, hier wird das MSB (Vorzeichen) von 47 bis 18 gesetzt (!!)
        -- d.h. 17 bis 0 (18 bit) entspricht dem Eingangsgroessen
        Aktiviere_ADD <= '1';
    
      when S_SETZE_ERGEBNIS =>
        Aktiviere_ADD <= '0';
        -- Achtung, hier bewusst 18 nach 1 (18 bits), nicht 17 bis 0 (!!)
        -- Halbierung durch Shiften nach links
        r_U_PSE <= resize(to_sfixed( ADD_S(18 downto 1),r_U_PSE),r_U_PSE);
    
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
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
