----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 06.12.2021 17:13:51
-- Design Name: 
-- Module Name: Zustandsautomat_EPLL - Behavioral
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

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zustandsautomat_EPLL is
  Port ( 
    i_Clk         : in  STD_LOGIC;
    i_Reset       : in  STD_LOGIC;
    i_Starte_PLL  : in  STD_LOGIC;
    o_Fertig_PLL  : out STD_LOGIC;
    -- Steuersignale
    o_Starte_ANF  : out STD_LOGIC;
    i_Fertig_ANF  : in  STD_LOGIC;
    i_Fertig_EPS  : in  STD_LOGIC;
    o_Starte_PD   : out STD_LOGIC;
    i_Fertig_PD   : in  STD_LOGIC;
    o_Starte_LF   : out STD_LOGIC;
    i_Fertig_LF   : in  STD_LOGIC;
    o_Starte_CO   : out STD_LOGIC;
    i_Fertig_CO   : in  STD_LOGIC
  );
end Zustandsautomat_EPLL;

architecture Behavioral of Zustandsautomat_EPLL is

--# Signale #
-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_STARTE_ANF,
                     S_WARTE_EPSILON_FERTIG, -- warte nicht auf ANF, sondern prüfe in seperaten Prozess
                     S_STARTE_PD,
                     S_WARTE_PD_FERTIG,
                     S_PD_FERTIG,
                     S_STARTE_LF,
                     S_WARTE_LF_FERTIG,
                     S_LF_FERTIG,
                     S_STARTE_CO,
                     S_WARTE_CO_FERTIG,
                     S_CO_FERTIG,
                     S_WARTE_ANF_FLAG, -- nur wenn Flag noch nicht gesetzt wurde
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;
signal Eingabe_Start, Fertig_PLL : STD_LOGIC := '0';
-- Flags:
signal Flag_ANF_fertig : STD_LOGIC := '0';

-- ANF:
signal Starte_ANF : STD_LOGIC := '0';
signal Fertig_ANF : STD_LOGIC := '0';
signal Fertig_EPS : STD_LOGIC := '0';

-- PD:
signal Starte_PD : STD_LOGIC := '0';
signal Fertig_PD : STD_LOGIC := '0';

-- LF:
signal Starte_LF : STD_LOGIC := '0';
signal Fertig_LF : STD_LOGIC := '0';

-- CO:
signal Starte_CO : STD_LOGIC := '0';
signal Fertig_CO : STD_LOGIC := '0';


begin

--# Kombinatorik #
o_Starte_ANF <=   Starte_ANF;
  Fertig_ANF <= i_Fertig_ANF;
  Fertig_EPS <= i_Fertig_EPS;
  
o_Starte_PD <=   Starte_PD;
  Fertig_PD <= i_Fertig_PD;
  
o_Starte_LF <=   Starte_LF;
  Fertig_LF <= i_Fertig_LF;
  
o_Starte_CO <=   Starte_CO;
  Fertig_CO <= i_Fertig_CO;

o_Fertig_PLL <= Fertig_PLL;

--# Prozesse #
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if (i_Reset = '1') then
      state <= S_WARTE_START;
      Eingabe_Start <= '0';
    else
      state <= next_state;
      Eingabe_Start <= i_Starte_PLL;
    end if;
  end if;
end process;


NEXT_STATE_DECODE : process(state, Eingabe_Start, Fertig_ANF, Fertig_EPS, Fertig_PD, Fertig_LF, Fertig_CO, Flag_ANF_Fertig)
begin
  case state is
    when S_WARTE_START =>
      if (Eingabe_Start = '1') then
        next_state <= S_STARTE_ANF;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_STARTE_ANF =>
      next_state <= S_WARTE_EPSILON_FERTIG;

    when S_WARTE_EPSILON_FERTIG =>
      if Fertig_EPS = '1' then
        next_state <= S_STARTE_PD;
      else
        next_state <= S_WARTE_EPSILON_FERTIG;
      end if;

    when S_STARTE_PD =>
      next_state <= S_WARTE_PD_FERTIG;

    when S_WARTE_PD_FERTIG =>
      if Fertig_PD = '1' then
        next_state <= S_PD_FERTIG;
      else
        next_state <= S_WARTE_PD_FERTIG;
      end if;

    when S_PD_FERTIG =>
      next_state <= S_STARTE_LF;

    when S_STARTE_LF =>
      next_state <= S_WARTE_LF_FERTIG;

    when S_WARTE_LF_FERTIG =>
      if Fertig_LF = '1' then
        next_state <= S_LF_FERTIG;
      else
        next_state <= S_WARTE_LF_FERTIG;
      end if;

    when S_LF_FERTIG =>
      next_state <= S_STARTE_CO;

    when S_STARTE_CO =>
      next_state <= S_WARTE_CO_FERTIG;

    when S_WARTE_CO_FERTIG =>
      if Fertig_CO = '1' then
        next_state <= S_CO_FERTIG;
      else
        next_state <= S_WARTE_CO_FERTIG;
      end if;

    when S_CO_FERTIG =>
      if Flag_ANF_Fertig = '1' then
        next_state <= S_FERTIG;
      else
        next_state <= S_WARTE_ANF_FLAG;
      end if;

    when S_WARTE_ANF_FLAG =>
      if Flag_ANF_Fertig = '1' then
        next_state <= S_FERTIG;
      else
        next_state <= S_WARTE_ANF_FLAG;
      end if;
      
    when S_FERTIG =>
      if Eingabe_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

STARTE_ANF_STRUKTUR : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_ANF => Starte_ANF <= '1';
      when others => Starte_ANF <= '0';
    end case;
  end if;
end process;

Check_ANF_Flag : process (i_Clk, Fertig_ANF, Starte_ANF)
begin
  if Fertig_ANF = '1' then
    Flag_ANF_fertig <= '1';
  elsif Starte_ANF = '1' then
    Flag_ANF_fertig <= '0';
  else
    -- nichts tuen
  end if;
end process;

STARTE_PD_STRUKTUR : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_PD => Starte_PD <= '1';
      when others => Starte_PD <= '0';
    end case;
  end if;
end process;

STARTE_LF_STRUKTUR : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_LF => Starte_LF <= '1';
      when others => Starte_LF <= '0';
    end case;
  end if;
end process;

STARTE_CO_STRUKTUR : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_CO => Starte_CO <= '1';
      when others => Starte_CO <= '0';
    end case;
  end if;
end process;

PLL_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => Fertig_PLL <= '1';
      when others => Fertig_PLL <= '0';
    end case;
  end if;
end process;


end Behavioral;
