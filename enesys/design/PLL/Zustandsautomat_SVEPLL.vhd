----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 08.12.2021 20:18:47
-- Design Name: 
-- Module Name: Zustandsautomat_SVEPLL - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Kosmetik
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
--  use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zustandsautomat_SVEPLL is
  Port ( 
    i_Clk           : in  STD_LOGIC; -- 100 MHz
    i_Reset         : in  STD_LOGIC;
    i_Starte_TOP    : in  STD_LOGIC;
    -- Steuersignale für Komponenten der SVEPLL:
    o_Starte_S1     : out STD_LOGIC;
    i_Fertig_S1_a   : in  STD_LOGIC;
    i_Fertig_S1_b   : in  STD_LOGIC;
    o_Starte_S2     : out STD_LOGIC; -- sowohl PSE, als auch alle nachgelagerten Komponenten
    i_Fertig_S2     : in  STD_LOGIC;
    -- Fertig-Signal für SVEPLL (TOP-Modul)
    o_Fertig_TOP    : out STD_LOGIC
  );
end Zustandsautomat_SVEPLL;

architecture Behavioral of Zustandsautomat_SVEPLL is

--# COMPONENT #


--# SIGNALE #

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_RESET_FLAGS,
                     S_STARTE_STUFE_I,
                     S_WARTE_STUFE_I_FERTIG,
                     S_STUFE_I_FERTIG,
                     S_STARTE_STUFE_II,
                     S_WARTE_STUFE_II_FERTIG,
                     S_FERTIG,
                     -- optional
                     S_EXTERNAL_RESET
                    );
signal state, next_state : state_type := S_WARTE_START;
-- Steuersignale (Eingänge dieser Entity)
signal r_Fertig_S1_a : STD_LOGIC := '0';
signal r_Fertig_S1_b : STD_LOGIC := '0';
--signal Fertig_S2   : STD_LOGIC := '0';
-- Steuersignale (Ausgänge dieser Entity)
signal r_Starte_S1 : STD_LOGIC := '0';
signal r_Starte_S2 : STD_LOGIC := '0';

-- Entity Signale
signal r_Eingang_Start : STD_LOGIC := '0';
signal r_Fertig        : STD_LOGIC := '0';

-- Flags
-- bewusst kein Präfix r_, da diese Fertigsignale 
-- als Flags gesetzt und resettet werden und keine
-- Impulssignale sind.
signal Flag_Fertig_S1_a : STD_LOGIC := '0'; 
signal Flag_Fertig_S1_b : STD_LOGIC := '0';  
signal Flag_Fertig_TOP  : STD_LOGIC := '0'; 


--attribute mark_debug : string;
--attribute mark_debug of  i_Reset         : signal is "true";
--attribute mark_debug of  i_Starte_TOP    : signal is "true";
--attribute mark_debug of  o_Starte_S1     : signal is "true";
--attribute mark_debug of  i_Fertig_S1_a   : signal is "true";
--attribute mark_debug of  i_Fertig_S1_b   : signal is "true";
--attribute mark_debug of  o_Starte_S2     : signal is "true";
--attribute mark_debug of  i_Fertig_S2     : signal is "true";
--attribute mark_debug of  o_Fertig_TOP    : signal is "true";

begin

--# INSTANZEN #

-- keine


--# KOMBINATORIK #

o_Starte_S1  <= r_Starte_S1;
o_Starte_S2  <= r_Starte_S2;
o_Fertig_TOP <= r_Fertig;

r_Fertig_S1_a <= i_Fertig_S1_a;
r_Fertig_S1_b <= i_Fertig_S1_b;

--Fertig_S2   <= i_Fertig_S2;

--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_EXTERNAL_RESET;
      r_Eingang_Start <= '0';
    else
      state <= next_state;
      r_Eingang_Start <= i_Starte_TOP;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingang_Start, i_Fertig_S2, Flag_Fertig_S1_a, Flag_Fertig_S1_b, i_clk)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Eingang_Start = '1' then
        next_state <= S_RESET_FLAGS;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_RESET_FLAGS =>
      next_state <= S_STARTE_STUFE_I;
      
    when S_STARTE_STUFE_I =>
      -- siehe eigener Prozess
      next_state <= S_WARTE_STUFE_I_FERTIG;
      
    when S_WARTE_STUFE_I_FERTIG =>
      if (Flag_Fertig_S1_a = '1' or i_Fertig_S1_a = '1') and
         (Flag_Fertig_S1_b = '1' or i_Fertig_S1_b = '1') then
        next_state <= S_STUFE_I_FERTIG;
      end if;
      
    when S_STUFE_I_FERTIG =>
      next_state <= S_STARTE_STUFE_II;
      
    when S_STARTE_STUFE_II =>
      -- siehe eigener Prozess
      next_state <= S_WARTE_STUFE_II_FERTIG;
      
    when S_WARTE_STUFE_II_FERTIG =>
      if i_Fertig_S2 = '1' then
        next_state <= S_FERTIG;
      else
        next_state <= S_WARTE_STUFE_II_FERTIG;
      end if;

    when S_FERTIG =>
      if r_Eingang_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when S_EXTERNAL_RESET =>
        next_state <= S_WARTE_START; 
      
  end case;
end process;

STARTE_STUFE_I_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      -- Das Startsignal ist quasi eine Taktbreite lang
      -- da state sich mit i_Clk ändert
      when S_STARTE_STUFE_I => r_Starte_S1 <= '1';
      when others           => r_Starte_S1 <= '0';
    end case;
  end if;
end process;

STARTE_STUFE_II_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      -- Das Startsignal ist quasi eine Taktbreite lang
      -- da state sich mit i_Clk ändert
      when S_STARTE_STUFE_II => r_Starte_S2 <= '1';
      when others            => r_Starte_S2 <= '0';
    end case;
  end if;
end process;

--FLAGS_SETZEN : process (i_Clk, r_Fertig_S1_a, r_Fertig_S1_b, r_Starte_S1)
---- Sensitivitätsliste: Getriggert wird der Prozess auf den Steuersignale um die Flags zu setzen!
---- Muss eigentlich i_Clk drin bleiben?
--begin
--  if rising_edge(i_Clk) then
--    case state is
--      when S_RESET_FLAGS =>
--        Flag_Fertig_S1_a <= '0';
--        Flag_Fertig_S1_b <= '0';
--        Flag_Fertig_TOP  <= '0';
        
--      when S_EXTERNAL_RESET =>
--        Flag_Fertig_S1_a <= '0';
--        Flag_Fertig_S1_b <= '0';
--        Flag_Fertig_TOP  <= '0';
        
--      when S_WARTE_STUFE_I_FERTIG =>
--        if r_Fertig_S1_a = '1' then
--          Flag_Fertig_S1_a <= '1';
--        end if;
--        if r_Fertig_S1_b = '1' then
--          Flag_Fertig_S1_b <= '1';
--        end if;
        
--      when S_FERTIG =>
--        Flag_Fertig_TOP <= '1';
        
--      when others => 
--        -- tue nichts
        
--    end case;
--  end if;
--end process;

FLAGS_SETZEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if state = S_RESET_FLAGS or state = S_EXTERNAL_RESET then
      Flag_Fertig_S1_a <= '0';
      Flag_Fertig_S1_b <= '0';
    else
      if i_Fertig_S1_a = '1' then Flag_Fertig_S1_a <= '1'; end if;
      if i_Fertig_S1_b = '1' then Flag_Fertig_S1_b <= '1'; end if;
    end if;
  end if;
end process;

TOP_ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;

end Behavioral;
