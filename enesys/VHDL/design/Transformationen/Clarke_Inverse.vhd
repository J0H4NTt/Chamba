----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 04.02.2022 18:21:23
-- Design Name: 
-- Module Name: Clarke_Inverse - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: Geändertes Pipelining -> Lars Siepelmeyer 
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

entity Clarke_Inverse is
 Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X_alpha : in  sfixed (10 downto -13);
    i_X_beta  : in  sfixed (10 downto -13);
    o_X_A     : out sfixed (10 downto -13);
    o_X_B     : out sfixed (10 downto -13);
    o_X_C     : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end Clarke_Inverse;

architecture Behavioral of Clarke_Inverse is

--# COMPONENT #

--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_MULTIPLIKATION,
                     S_ADDITION,
                     S_RESIZING, 
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
signal r_X_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_X_beta  : sfixed (10 downto -13) := (others=>'0');
signal r_X_A     : sfixed (10 downto -13) := (others=>'0');
signal r_X_B     : sfixed (10 downto -13) := (others=>'0');
signal r_X_C     : sfixed (10 downto -13) := (others=>'0');

-- Zwischenberchnungen 
signal r_Gain    : sfixed (0 downto -20)  := to_sfixed(0.866025403784439,0,-20); 
signal r_Gain_Halb   : sfixed (0 downto -20)  := to_sfixed(0.5,0,-20);
signal r_X_alpha_halb : sfixed (11 downto -33) := (others => '0'); 
signal r_X_beta_adapt : sfixed (11 downto -33) := (others => '0'); 

signal r_X_B_raw  : sfixed (13 downto -33) := (others => '0'); 
signal r_X_C_raw  : sfixed (13 downto -33) := (others => '0'); 


begin --# BEGIN #

--# INSTANZEN #

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_X_A <= r_X_A;
o_X_B <= r_X_B;
o_X_C <= r_X_C;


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
      next_state <= S_MULTIPLIKATION;
      
    when S_MULTIPLIKATION =>
      next_state <= S_ADDITION;
      
    when S_ADDITION =>
      next_state <= S_RESIZING;
	  
	when S_RESIZING =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_X_alpha <= i_X_alpha;
        r_X_beta  <= i_X_beta ;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

Multiplikationen : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_MULTIPLIKATION =>
			r_X_alpha_halb <= r_X_alpha * r_Gain_halb; 
			r_X_beta_adapt <= r_X_beta * r_Gain; 
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

Addition : process (i_Clk)
begin 
  if rising_edge(i_Clk) then
    case (state) is
      when S_ADDITION =>
		r_X_B_raw <= -r_X_alpha_halb + r_X_beta_adapt; 
		r_X_C_raw <= -r_X_alpha_halb - r_X_beta_adapt; 
      when others =>
        -- tue nichts;
    end case;
  end if;
end process; 

Interne_Speicherung : process (i_Clk)
begin 
    if rising_edge(i_Clk) then 
        case (state) is 
            when S_RESIZING => 
				r_X_A <= r_X_alpha; 
				r_X_B <= resize(r_X_B_raw, 10, -13); 
				r_X_C <= resize(r_X_C_raw,10, -13);
            when others => 
        end case; 
    end if; 
end process; 

ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others => r_Fertig <= '0';
    end case;
  end if;
end process;

end Behavioral;
