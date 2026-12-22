----------------------------------------------------------------------------------
-- Company: 
-- Engineer: B. Spichartz
-- 
-- Create Date: 30.03.2022
-- Design Name: 
-- Module Name: Strombegrenzung_Pythagoras - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- - Vorgabe von i_x_Soll_Komp_1 und Maximalwert i_x_max und Ausgabe von o_x_max_Komp_2=sqrt(i_x_max^2-i_x_Soll_Komp_1)
-- - Wenn i_x_Soll_Komp_1>i_x_max wird o_x_max_Komp_2=0 gesetzt
-- Dependencies: 
-- 
-- Revision:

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

entity Strombegrenzung_Pythagoras is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_i_Soll_Komp_1  : in sfixed(10 downto -13); --A
    i_i_max     : in sfixed(10 downto -13); --A und nur positive Werte erlaubt
    o_i_max_Komp_2     : out sfixed (10 downto -13);
    o_Fertig    : out STD_LOGIC
  );
end Strombegrenzung_Pythagoras;

architecture Behavioral of Strombegrenzung_Pythagoras is

--# COMPONENT #

component CORDIC_sqrt is
	Port (
		aclk : in STD_LOGIC;
		s_axis_cartesian_tvalid : in STD_LOGIC;
		s_axis_cartesian_tdata : in STD_LOGIC_VECTOR(23 DOWNTO 0);
		m_axis_dout_tvalid : out STD_LOGIC;
		m_axis_dout_tdata : out STD_LOGIC_VECTOR(15 DOWNTO 0)
	);
end component;
signal r_validin			: STD_LOGIC			:= '0';
signal r_validout			: STD_LOGIC			:= '0';
signal r_datain				: STD_LOGIC_VECTOR (23 downto 0) 	:= (others => '0');
signal r_dataout			: STD_LOGIC_VECTOR (15 downto 0) 	:= (others => '0');


COMPONENT mult_dsp_24_24_48
  PORT (
    CLK : IN STD_LOGIC;
    A : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    CE : IN STD_LOGIC;
    SCLR : IN STD_LOGIC;
    P : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
  );
END COMPONENT;

signal MULT_1_A  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_1_B  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_1_P  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal MULT_CE : STD_LOGIC := '0';
signal MULT_2_A  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_2_B  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_2_P  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');

component sub_dsp48_24_24_24 is
  Port ( 
    A : in STD_LOGIC_VECTOR ( 23 downto 0 );
    B : in STD_LOGIC_VECTOR ( 23 downto 0 );
    CLK : in STD_LOGIC;
    CE : in STD_LOGIC;
    S : out STD_LOGIC_VECTOR ( 23 downto 0 )
  );
 end component;

signal SUB_1_A  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal SUB_1_B  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal SUB_1_S  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal SUB_CE : STD_LOGIC := '0';
  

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


--# SIGNALE #
signal r_i_max : sfixed(10 downto -13) := (others => '0');
signal r_i_Soll_Komp_1  : sfixed(10 downto -13) := (others => '0');
signal r_i_Soll_Komp_1_Betr  : sfixed(10 downto -13) := (others => '0');
signal r_i_max_Komp_2 : sfixed (10 downto -13) := (others => '0');
signal r_lim_flag : STD_LOGIC;

-- Entity Signale
signal r_Eingabe_Start, r_Fertig : STD_LOGIC := '0';

-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_BILDE_BETRAEGE,
                     S_PRUEFE_BEGRENZUNG_I_Komp_1,
                     S_AUSWAHL_WEITERE_BERECHNUNGEN,
                     S_QUADR_MULT_START,
                     S_QUADR_MULT_WARTE,
                     S_QUADR_MULT_FERTIG,
                     S_QUADR_SUBTR_START,
                     S_QUADR_SUBTR_WARTE_1,
                     S_QUADR_SUBTR_WARTE_2,
                     S_QUADR_SUBTR_FERTIG,
                     S_QUADR_SQRT_START,
                     S_QUADR_SQRT_WARTE,
                     S_QUADR_SQRT_FERTIG,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

begin

--# INSTANZEN #

--# KOMBINATORIK #

o_i_max_Komp_2 <= r_i_max_Komp_2;
o_Fertig <= r_Fertig;


--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Eingabe_Start <= '0';
    else
      state <= next_state;
      r_Eingabe_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingabe_Start, r_validout, r_lim_flag)
begin
  case (state) is
    when S_WARTE_START =>
      if (r_Eingabe_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_BILDE_BETRAEGE;
      
   when S_BILDE_BETRAEGE =>
      next_state <= S_PRUEFE_BEGRENZUNG_I_Komp_1;
      
    when S_PRUEFE_BEGRENZUNG_I_Komp_1 =>
      next_state <= S_AUSWAHL_WEITERE_BERECHNUNGEN;
    
    when S_AUSWAHL_WEITERE_BERECHNUNGEN =>
      if (r_lim_flag = '1') then --Begrenzung d-Anteil erfolgt, q-Anteil Null
        next_state <= S_FERTIG;
      else --Begrenzung q-Anteil moeglich, q-Anteil Null
        next_state <= S_QUADR_MULT_START;
      end if;
      
    when S_QUADR_MULT_START =>
      next_state <= S_QUADR_MULT_WARTE;
      
    when S_QUADR_MULT_WARTE =>
      next_state <= S_QUADR_MULT_FERTIG;
      
    when S_QUADR_MULT_FERTIG =>
      next_state <= S_QUADR_SUBTR_START;
      
    when S_QUADR_SUBTR_START =>
      next_state <= S_QUADR_SUBTR_WARTE_1;
      
    when S_QUADR_SUBTR_WARTE_1 =>
      next_state <= S_QUADR_SUBTR_WARTE_2;
      
    when S_QUADR_SUBTR_WARTE_2 =>
      next_state <= S_QUADR_SUBTR_FERTIG;
      
    when S_QUADR_SUBTR_FERTIG =>
      next_state <= S_QUADR_SQRT_START;
     
    when S_QUADR_SQRT_START =>
      next_state <= S_QUADR_SQRT_WARTE;
      
    when S_QUADR_SQRT_WARTE =>
        if (r_validout = '1') then
            next_state	<= S_QUADR_SQRT_FERTIG; -- warten bis cordic fertig ist die Wurzel zu bilden
        else
            next_state	<= S_QUADR_SQRT_WARTE;
        end if;
    
    when S_QUADR_SQRT_FERTIG =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingabe_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when others =>
    --Do nothing  
     
  end case;
end process;

MULT_1 : mult_dsp_24_24_48
  PORT MAP (
    CLK  => i_Clk,
    A    => MULT_1_A,
    B    => MULT_1_B,
    CE   => MULT_CE,
    SCLR => i_Reset,
    P    => MULT_1_P
  );
  
MULT_2 : mult_dsp_24_24_48
  PORT MAP (
    CLK  => i_Clk,
    A    => MULT_2_A,
    B    => MULT_2_B,
    CE   => MULT_CE,
    SCLR => i_Reset,
    P    => MULT_2_P
  );
  
SUB_2 : sub_dsp48_24_24_24
  PORT MAP (
    A => SUB_1_A,
    B => SUB_1_B,
    CLK  => i_Clk,
    CE => SUB_CE,
    S => SUB_1_S
  );
  
  sqrt : CORDIC_sqrt 
Port map(
	aclk						=> i_Clk,
	s_axis_cartesian_tvalid		=> r_validin,
	s_axis_cartesian_tdata		=> r_datain,
	m_axis_dout_tvalid			=> r_validout,
	m_axis_dout_tdata			=> r_dataout
);


BRECHNE_I_MAX : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
    
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        MULT_1_A <= std_logic_vector(i_i_max); --sf 10,-13 -> std 23, 0
        MULT_1_B <= std_logic_vector(i_i_max);
        MULT_2_A <= std_logic_vector(i_i_Soll_Komp_1);
        MULT_2_B <= std_logic_vector(i_i_Soll_Komp_1);
        r_i_max <= i_i_max;
        r_i_Soll_Komp_1 <= i_i_Soll_Komp_1;
        
     when S_BILDE_BETRAEGE =>
        if (r_i_Soll_Komp_1 > to_sfixed(0,10,-13)) then
            r_i_Soll_Komp_1_Betr <= r_i_Soll_Komp_1;
        else
            r_i_Soll_Komp_1_Betr <= resize(-r_i_Soll_Komp_1, 10,-13);
        end if;
        
      when S_PRUEFE_BEGRENZUNG_I_Komp_1 =>
        if (r_i_Soll_Komp_1_Betr > r_i_max) then --Begrenzung fuer d-Anteil erreicht
            r_i_max_Komp_2 <= (others => '0');
            r_lim_flag <= '1';
        else
            r_lim_flag <= '0';
        end if;
        
      when S_QUADR_MULT_START =>
        MULT_CE <= '1';
      
      when S_QUADR_MULT_FERTIG =>
        MULT_CE <= '0';
        SUB_1_A <= MULT_1_P(47 downto 24); --MULT_1_P: std 47, 0 (sf 21,-26) -> std 23,0 (sf 21,-2)
        SUB_1_B <= MULT_2_P(47 downto 24);
        
      when S_QUADR_SUBTR_START =>
        SUB_CE <= '1';
       
      when S_QUADR_SUBTR_FERTIG =>
        SUB_CE <= '0';
        r_datain <= SUB_1_S; --std 23,0 (sf 21,-2)
        
      when S_QUADR_SQRT_START =>
        r_validin <= '1';
      
      when S_QUADR_SQRT_FERTIG =>
        r_i_max_Komp_2 <= resize(to_sfixed(r_dataout,14,-1),10,-13); --Erg Wurzel: std 15,0 (sf 14,-1) -> Wert_Strombegr: sf 10,-13
        r_validin <= '0';
      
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
