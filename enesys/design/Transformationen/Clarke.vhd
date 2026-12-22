----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 04.02.2022 12:20:16
-- Design Name: 
-- Module Name: Clarke - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments: Geandertes Pipelining -> Lars Siepelmeyer 15.09.2025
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

entity Clarke is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_X_A     : in  sfixed (10 downto -13);
    i_X_B     : in  sfixed (10 downto -13);
    i_X_C     : in  sfixed (10 downto -13);
    o_X_alpha : out sfixed (10 downto -13);
    o_X_beta  : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
  );
end Clarke;

architecture Behavioral of Clarke is

--# COMPONENT #


--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
					 S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_MULTIPLIKATION,
                     S_ADDITION,
					 S_SKALIERUNG, 
                     S_RESIZING, 
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Start, r_Fertig : STD_LOGIC := '0';
signal r_X_alpha_ZEG : sfixed (10 downto -13) := (others=>'0');
signal r_X_beta_ZEG  : sfixed (10 downto -13) := (others=>'0');
signal r_X_alpha : sfixed (10 downto -13) := (others=>'0');
signal r_X_beta  : sfixed (10 downto -13) := (others=>'0');
signal r_X_A     : sfixed (10 downto -13) := (others=>'0');
signal r_X_B     : sfixed (10 downto -13) := (others=>'0');
signal r_X_C     : sfixed (10 downto -13) := (others=>'0');

-- Zwischenberchnungen 
signal r_Gain    : sfixed (0 downto -20)  := to_sfixed(0.866025403784439,0,-20); 
signal r_Gain_Halb   : sfixed (0 downto -20)  := to_sfixed(0.5,0,-20);
signal r_Scale 		: sfixed (0 downto -20) := to_sfixed(0.66666666,0,-20); 

signal r_X_B_halb : sfixed (11 downto -33) := (others => '0'); 
signal r_X_B_adapt : sfixed (11 downto -33) := (others => '0'); 
signal r_X_C_halb : sfixed (11 downto -33) := (others => '0'); 
signal r_X_C_adapt : sfixed (11 downto -33) := (others => '0'); 
signal r_X_alpha_raw  : sfixed (13 downto -33) := (others => '0'); 
signal r_X_beta_raw  : sfixed (12 downto -33) := (others => '0'); 	

signal r_X_alpha_scaled : sfixed (14 downto -53):= (others => '0'); 		
signal r_X_beta_scaled : sfixed (13 downto -53):= (others => '0'); 			   

begin --# BEGIN #

--# INSTANZEN #


--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_X_alpha <= r_X_alpha;
o_X_beta  <= r_X_beta ;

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
      next_state <= S_SKALIERUNG;
      
   when S_SKALIERUNG =>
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
        r_X_A <= i_X_A;
        r_X_B <= i_X_B;
        r_X_C <= i_X_C;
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
			r_X_B_halb <= r_X_B * r_Gain_halb; 
			r_X_B_adapt <= r_X_B * r_Gain; 
			r_X_C_halb <= r_X_C * r_Gain_halb; 
			r_X_C_adapt <= r_X_C * r_Gain; 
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
		r_X_alpha_raw <= r_X_A - r_X_B_halb - r_X_C_halb; 
		r_X_beta_raw <= r_X_B_adapt - r_X_C_adapt; 
      when others =>
        -- tue nichts;
    end case;
  end if;
end process; 

Scaling : process(i_CLK)
begin 
  if rising_edge(i_Clk) then
    case (state) is
      when S_SKALIERUNG =>
		r_X_alpha_scaled <= r_X_alpha_raw * r_Scale; 
		r_X_beta_scaled <= r_X_beta_raw * r_Scale; 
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
				r_X_alpha <= resize(r_X_alpha_scaled, 10, -13); 
				r_X_beta <= resize(r_X_beta_scaled,10, -13);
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
