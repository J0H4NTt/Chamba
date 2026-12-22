----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 06.12.2021 22:01:03
-- Design Name: 
-- Module Name: LF_Produkte - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
    -- Optimierungspotential: (Revision 1.00)
    -- Die Addition der beiden Produkte erfolgt in dieser Entity direkt ohne 
    -- Hardwareaddierer / DSP-Elementen, sondern direkt in einem Zeilenbefehl,
    -- d.h. es wird ein relativ großes LUT Netzwerk aufgezogen.
    -- DESHALB auch der zusaetzliche Zustand S_WARTE_INLINE_SFIXED_ADD!!
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 1.00 - Auslagerung in synchronisierte Prozesse (05.03.2022)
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

entity LF_Produkte is
  Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_DI_out    : in  sfixed (2 downto -21);
    i_e_PD      : in  sfixed (11 downto -7);
    i_k_over_T  : in  sfixed (16 downto -7);
    i_k_LF      : in  sfixed (8 downto -15);
    o_u_LF      : out sfixed (20 downto -27);
    o_Fertig    : out STD_LOGIC
  );
end LF_Produkte;

architecture Behavioral of LF_Produkte is

--# COMPONENT #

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
signal MULT_2_A  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_2_B  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_2_P  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal MULT_CE : STD_LOGIC := '0';
signal Ergebnis_1_sf : sfixed (19 downto -28) := (others => '0'); -- exakte Aufloesung 
signal Ergebnis_2_sf : sfixed (20 downto -27) := (others => '0'); -- exakte Aufloesung 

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
signal ADD_A  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others=>'0');
signal ADD_B  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others=>'0');
signal ADD_CE : STD_LOGIC := '0';
signal ADD_S  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others=>'0');
signal Ergebnis_LF : sfixed (20 downto -27) := (others => '0'); -- exakte Aufloesung 


--# SIGNALE #

-- Entity Signale
signal r_Eingabe_Start, r_Fertig : STD_LOGIC := '0';

-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_STARTE_MULT,
                     S_WARTE_MULT,
                     S_MULT_FERTIG,
                     S_VORBEREITE_ADD,
                     S_STARTE_ADD,
                     S_WARTE_ADD,
                     S_ADD_ERGEBNIS_SETZEN,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

begin

--# INSTANZEN #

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

ADD : add_dsp_48_48_48
  PORT MAP (
    A     => ADD_A,
    B     => ADD_B,
    CLK   => i_Clk,
    CE    => ADD_CE,
    SCLR  => i_Reset,
    S     => ADD_S
  );

--# KOMBINATORIK #

o_u_LF <= Ergebnis_LF; -- Hardware-Addierer add_dsp_48_48_48 koennte man hierfuer verwenden!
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

NEXT_STATE_DECODE : process(state, r_Eingabe_Start)
begin
  case (state) is
    when S_WARTE_START =>
      if (r_Eingabe_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_MULT;
      
    when S_STARTE_MULT =>
      next_state <= S_WARTE_MULT;
      
    when S_WARTE_MULT =>
      next_state <= S_MULT_FERTIG;
      
    when S_MULT_FERTIG =>
      next_state <= S_VORBEREITE_ADD;
      
    when S_VORBEREITE_ADD =>
      next_state <= S_STARTE_ADD;
      
    when S_STARTE_ADD =>
      next_state <= S_WARTE_ADD;
      
    when S_WARTE_ADD =>
      next_state <= S_ADD_ERGEBNIS_SETZEN;
      
    when S_ADD_ERGEBNIS_SETZEN =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingabe_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STEUERUNG_MULT_A_UND_B : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        MULT_1_A <= std_logic_vector(i_DI_out);
        MULT_1_B <= std_logic_vector(i_k_over_T);
        MULT_2_A <= std_logic_vector(resize(i_e_PD,11,-12));
        MULT_2_B <= std_logic_vector(i_k_LF);
        
      when S_STARTE_MULT =>
        MULT_CE <= '1';
      
      when S_MULT_FERTIG =>
        MULT_CE <= '0';
        Ergebnis_1_sf <= resize(to_sfixed(MULT_1_P,Ergebnis_1_sf),Ergebnis_1_sf);
        Ergebnis_2_sf <= resize(to_sfixed(MULT_2_P,Ergebnis_2_sf),Ergebnis_2_sf);
        
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;

STEUERUNG_ADDIERER : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
        
      when S_VORBEREITE_ADD =>
        ADD_CE <= '1';
        ADD_A <= std_logic_vector( Ergebnis_1_sf );
        ADD_B <= std_logic_vector( Ergebnis_2_sf );
        
      when S_ADD_ERGEBNIS_SETZEN =>
        Ergebnis_LF <= to_sfixed( ADD_S , Ergebnis_LF );
        
      when S_FERTIG =>
        ADD_CE <= '0';
      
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
