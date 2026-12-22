----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 31.03.2022 09:52:29
-- Design Name: 
-- Module Name: Quadrierer_Generic - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
	-- Der Wert i_x_Wert wird eingelesen und quadriert als o_x_Wert_Quadr ausgegeben.
	-- Wertebereich sfixed von Eingang und Ausgang frei einstellbar mit folgenden Einschränkungen
	-- 1. Eingabe: in_from+in_downto=24
	-- 2. Ausgabe: Normalerweise out_from=2*in_from bzw. be Bedarf maximal out_from=2*in_from+1
	-- 3. Ausgabe: Maximaler neg. Wert out_downto=2*in_downto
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

entity Quadrierer_Generic is
Generic(
    in_from        : integer:=  10; -- in_from+in_downto=24
    in_downto      : integer:= -13;
    out_from        : integer:=  20; --out_from=2*in_from und Maximal out_from=2*in_from+1
    out_downto      : integer:= -3   --Maximal neg. Wert: out_downto=2*in_downto
);
Port ( 
    i_Clk : in STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_x_Wert  : in sfixed(in_from downto in_downto);
    o_x_Wert_Quadr     : out sfixed(out_from downto out_downto);
    o_Fertig    : out STD_LOGIC
);
end Quadrierer_Generic;


architecture Behavioral of Quadrierer_Generic is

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


signal r_Eingabe_Start, r_Fertig : STD_LOGIC := '0';
--signal r_x_Wert_Quadr : sfixed(out_from downto out_downto);
signal r_x_Wert_Quadr : STD_LOGIC_VECTOR(47 DOWNTO 0);

-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_QUADR_MULT_START,
                     S_QUADR_MULT_WARTE,
                     S_QUADR_MULT_FERTIG,

                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

begin

--o_x_Wert_Quadr <= r_x_Wert_Quadr;
o_x_Wert_Quadr <= resize(to_sfixed(r_x_Wert_Quadr, in_from*2+1,(in_from+1-24)*2), out_from, out_downto);
o_Fertig <= r_Fertig;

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
      next_state <= S_QUADR_MULT_START;

      
    when S_QUADR_MULT_START =>
      next_state <= S_QUADR_MULT_WARTE;
      
    when S_QUADR_MULT_WARTE =>
      next_state <= S_QUADR_MULT_FERTIG;
      
    when S_QUADR_MULT_FERTIG =>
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
 
QUADRIERE : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
    
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        MULT_1_A <= std_logic_vector(resize(i_x_Wert,in_from,(in_from+1-24)));
        MULT_1_B <= std_logic_vector(resize(i_x_Wert,in_from,(in_from+1-24)));
        
      when S_QUADR_MULT_START =>
        MULT_CE <= '1';
      
      when S_QUADR_MULT_FERTIG =>
        MULT_CE <= '0';
        --r_x_Wert_Quadr <= to_sfixed( MULT_1_P( ((-in_from-1+24)*2)+out_from downto ((-in_from-1+24)*2)+out_downto ), out_from, out_downto);
        r_x_Wert_Quadr <= MULT_1_P;

      when S_FERTIG =>
        r_Fertig <= '1';
            
      when others =>
        r_Fertig <= '0';
        
    end case;
  end if;
end process;

end Behavioral;
