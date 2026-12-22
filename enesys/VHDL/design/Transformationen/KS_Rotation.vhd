----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 04.02.2022 16:51:25
-- Design Name: 
-- Module Name: KS_Rotation - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
    -- Setzt eine Koordinatentransformation um.
    -- Lässt sich daher für DQ-Trafo und DQ-Inverse-Trafo verwenden oder später auch für die Maschinenregelung!!
    -- Aus der PLL folgt theta mit -pi bis pi. 
    -- Eingangskoordinatenachsen sind X, Y    z.B. d, q
    -- Ausgangskoordinatenachsen sind A, B    z.B. alpha, beta (geht aber auch andersherum)
    
-- Dependencies: 
    -- nutzt den bestehenden CORDIC: CORDIC_Rotation_DQ_Transformation mit einer Auflösung von 18 bits!
    -- 24 bits Umsetzung ist möglicht, verbaucht aber 4 mal so viele XtremeDSP Elemente!!
    
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
    -- Komischerweise funktioniert Trafo und Rücktrafo ohne Vorzeichenwechsel von theta?!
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

entity KS_Rotation is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X       : in  sfixed (10 downto -13);
    i_Y       : in  sfixed (10 downto -13);
    i_theta   : in  sfixed ( 2 downto -21); -- in [-pi,pi], Ableitung entscheidet über Rotationsrichtung ?? << pruefen!
    o_A       : out sfixed (10 downto -13);
    o_B       : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end KS_Rotation;

architecture Behavioral of KS_Rotation is

--# COMPONENT #
COMPONENT CORDIC_Rotation_DQ_Transformation
  PORT (
    aclk : IN STD_LOGIC;
    s_axis_phase_tvalid : IN STD_LOGIC;
    s_axis_phase_tready : OUT STD_LOGIC;
    s_axis_phase_tdata : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    s_axis_cartesian_tvalid : IN STD_LOGIC;
    s_axis_cartesian_tready : OUT STD_LOGIC;
    s_axis_cartesian_tdata : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
    m_axis_dout_tvalid : OUT STD_LOGIC;
    m_axis_dout_tdata : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
  );
END COMPONENT;

--# SIGNALE #

-- Zustandsautomat
-- Zustandsautomat:
-- Signale, die den Zustandsautomtaten beschreiben:
--   state: 		  Aktueller Zustand des Automaten
-- 	 next_state: 	Nachfolgezustand bei der naechsten Taktflanke; wird im
--			          kombinatorischen Prozess NEXT_STATE_DECODE ermittelt.
-- Eigene Typen deklarieren:
--   state_type:  Zustand des Automatens
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     --S_VORZEICHENKORREKTUR_PHASE,
                     S_WARTE_CORDIC_BEREIT,
                     S_STARTE_CORDIC,
                     S_WARTE_CORDIC_FERTIG,
                     S_SPEICHERE_AUSGABE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

-- Eingangssignale:
signal r_Eingabe_X     : sfixed(10 downto -7) := (others=>'0');
signal r_Eingabe_Y     : sfixed(10 downto -7) := (others=>'0');
signal r_Eingabe_Phase : sfixed(2 downto -15) := (others=>'0');

-- Signale, die den Ausgang dieses Moduls beschreiben:
-- Sie sind fest mit den Ausaengen verbunden.
signal r_Ausgabe_A : sfixed(10 downto -7) := (others=>'0');
signal r_Ausgabe_B : sfixed(10 downto -7) := (others=>'0');

---- Nachfolgendes auskommentiert, da nur für die DQ-Transformation relevant ist: alphabeta -> DQ
---- Signal, das die vorzeichenkorrigierte Phase enthaelt: 
--signal Phase_VZ_Korrigert : sfixed(2 downto -15); -- Der CORDIC Block fuert eine einfache Rotation durch. Fuer diese Transformation muessen wir aber zurueck drehen, weshalb die Phase negiert werden muss.

-- Signale fuer den CORDIC-Block:
signal CORDIC_phase_tvalid : STD_LOGIC;
signal CORDIC_phase_tready : STD_LOGIC;
signal CORDIC_phase_tdata : STD_LOGIC_VECTOR(23 DOWNTO 0);
signal CORDIC_cartesian_tvalid : STD_LOGIC;
signal CORDIC_cartesian_tready : STD_LOGIC;
signal CORDIC_cartesian_tdata : STD_LOGIC_VECTOR(47 DOWNTO 0);
signal CORDIC_dout_tvalid : STD_LOGIC;
signal CORDIC_dout_tdata : STD_LOGIC_VECTOR(47 DOWNTO 0);

begin --# BEGIN #

--# INSTANZEN #
Rotation : CORDIC_Rotation_DQ_Transformation
  PORT MAP (
    aclk => i_Clk,
    s_axis_phase_tvalid => CORDIC_phase_tvalid,
    s_axis_phase_tready => CORDIC_phase_tready,
    s_axis_phase_tdata => CORDIC_phase_tdata,
    s_axis_cartesian_tvalid => CORDIC_cartesian_tvalid,
    s_axis_cartesian_tready => CORDIC_cartesian_tready,
    s_axis_cartesian_tdata => CORDIC_cartesian_tdata,
    m_axis_dout_tvalid => CORDIC_dout_tvalid,
    m_axis_dout_tdata => CORDIC_dout_tdata
  );

--# KOMBINATORIK #
CORDIC_phase_tdata     <= (23 downto 18 => '0') & to_stdlogicvector(r_Eingabe_Phase);
CORDIC_cartesian_tdata <= (47 downto 42 => '0') & to_stdlogicvector(r_Eingabe_Y) & (23 downto 18 => '0') & to_stdlogicvector(r_Eingabe_X);

o_A <= resize(r_Ausgabe_A,10,-13);
o_B <= resize(r_Ausgabe_B,10,-13);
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

NEXT_STATE_DECODE : process(state, r_Start, CORDIC_phase_tready, CORDIC_cartesian_tready, CORDIC_dout_tvalid)
begin
  case (state) is
    when S_WARTE_START =>
      if (r_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;

    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_WARTE_CORDIC_BEREIT; -- S_VORZEICHENKORREKTUR_PHASE;

--    when S_VORZEICHENKORREKTUR_PHASE =>
--      next_state <= S_WARTE_CORDIC_BEREIT;

    when S_WARTE_CORDIC_BEREIT =>
      if (CORDIC_phase_tready = '1' and CORDIC_cartesian_tready = '1') then
        next_state <= S_STARTE_CORDIC;
      else
        next_state <= S_WARTE_CORDIC_BEREIT;
      end if;

    when S_STARTE_CORDIC =>
      next_state <= S_WARTE_CORDIC_FERTIG;

    when S_WARTE_CORDIC_FERTIG =>
      if (CORDIC_dout_tvalid = '1') then
        next_state <= S_SPEICHERE_AUSGABE;
      else
        next_state <= S_WARTE_CORDIC_FERTIG;
      end if;

    when S_SPEICHERE_AUSGABE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG_EINGAENGE : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_Eingabe_X <= resize(i_X,r_Eingabe_X);
        r_Eingabe_Y <= resize(i_Y,r_Eingabe_Y);
        r_Eingabe_Phase <= resize(i_theta, r_Eingabe_Phase);
      when others =>
        -- Nichts zu tun.
    end case;
  end if;
end process;

--VZ_Korrektur : process(i_Clk)
--begin
--  if rising_edge(i_Clk) then
--    case (state) is
--      when S_VORZEICHENKORREKTUR_PHASE =>
--        Phase_VZ_Korrigert <= resize(-r_Eingabe_Phase, Phase_VZ_Korrigert);

--      when others =>
--        -- Nichts zu tun.

--    end case;
--  end if;
--end process;


CORDIC_Control : process(state)
begin
  case (state) is
    when S_STARTE_CORDIC =>
      CORDIC_cartesian_tvalid <= '1';
      CORDIC_phase_tvalid <= '1';
    when others =>
      CORDIC_cartesian_tvalid <= '0';
      CORDIC_phase_tvalid <= '0';
  end case;
end process;

SPEICHERE_ERGEBNIS : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_SPEICHERE_AUSGABE => 
        r_Ausgabe_A <= to_sfixed(CORDIC_dout_tdata(17 downto  0), r_Ausgabe_A);
        r_Ausgabe_B <= to_sfixed(CORDIC_dout_tdata(41 downto 24), r_Ausgabe_B);
      when others =>
        -- Nichts zu tun.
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
