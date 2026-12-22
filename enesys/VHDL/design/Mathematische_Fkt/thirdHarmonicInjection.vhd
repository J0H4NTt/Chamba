----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Vile Kipke
-- 
-- Create Date: 11.09.2017 00:08:36
-- Design Name: 
-- Module Name: thirdHarmonicInjection - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Performs addition of third harmonic ("symmetrierte Sinusmodulation")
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

--library ieee_proposed;
--use ieee_proposed.fixed_pkg.all;


-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity thirdHarmonicInjection is
Port ( 
    i_clk               : in STD_LOGIC;
    i_Reset             : in  STD_LOGIC;
    i_Start                : in STD_LOGIC; --i_en
    i_ua, i_ub, i_uc    : in sfixed (10 downto -13);
    o_ua, o_ub, o_uc    : out sfixed (10 downto -13);
    o_Fertig  : out STD_LOGIC
);
end thirdHarmonicInjection;

architecture Behavioral of thirdHarmonicInjection is

-- ################################################################################################
-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_ABS_BERECHNUNGEN,
                     S_STARTE_KLEINST_WERT_BERECHNUNGEN,
                     --S_WARTE_1,
                     S_STARTE_SYMMETRIERUNG_1_BERECHNUNGEN,
                     S_STARTE_SYMMETRIERUNG_2_BERECHNUNGEN,
                     S_STARTE_SYMMETRIERUNG_3_BERECHNUNGEN,
                     --S_WARTE_2,
                     --S_WARTE_3,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- signal declaration
signal ua_sf, ub_sf, uc_sf : sfixed (10 downto -13);
signal ua_abs_sf, ub_abs_sf, uc_abs_sf : sfixed (10 downto -13);
signal delta_u_sf : sfixed (10 downto -13);
signal smallest_abs_int : integer range 0 to 2;
signal valueOfSignalWithSmallesAbs_sf : sfixed (10 downto -13);
signal r_ua, r_ub, r_uc    : sfixed (10 downto -13);

signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';

-- ################################################################################################
-- debug




begin

-- ################################################################################################
-- process

--# KOMBINATORIK #
o_Fertig <= r_Fertig;
o_ua <= r_ua;
o_ub <= r_ub;
o_uc <= r_uc;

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
      next_state <= S_STARTE_ABS_BERECHNUNGEN;
      
    when S_STARTE_ABS_BERECHNUNGEN =>
      next_state <= S_STARTE_KLEINST_WERT_BERECHNUNGEN;
      
    when S_STARTE_KLEINST_WERT_BERECHNUNGEN =>
      next_state <= S_STARTE_SYMMETRIERUNG_1_BERECHNUNGEN;
      
--    when S_WARTE_1 =>
--      next_state <= S_STARTE_SYMMETRIERUNG_BERECHNUNGEN;
      
    when S_STARTE_SYMMETRIERUNG_1_BERECHNUNGEN =>
      next_state <= S_STARTE_SYMMETRIERUNG_2_BERECHNUNGEN;
      
    when S_STARTE_SYMMETRIERUNG_2_BERECHNUNGEN =>
      next_state <= S_STARTE_SYMMETRIERUNG_3_BERECHNUNGEN;
      
    when S_STARTE_SYMMETRIERUNG_3_BERECHNUNGEN =>
      next_state <= S_FERTIG;
      
    --when S_WARTE_3 =>
    --  next_state <= S_FERTIG;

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
        ua_sf <= i_ua;
        ub_sf <= i_ub;
        uc_sf <= i_uc;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;


ABS_BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_ABS_BERECHNUNGEN =>
            -- absolute values
            -- a
            if ua_sf >= 0 then
                ua_abs_sf <= ua_sf;
            else
                ua_abs_sf <= resize(-ua_sf, 10, -13);
            end if;
            -- b
            if ub_sf >= 0 then
                ub_abs_sf <= ub_sf;
            else
                ub_abs_sf <= resize(-ub_sf, 10, -13);
            end if;
            -- c
            if uc_sf >= 0 then
                uc_abs_sf <= uc_sf;
            else
                uc_abs_sf <= resize(-uc_sf, 10, -13);
            end if;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

KLEINST_WERT_BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_KLEINST_WERT_BERECHNUNGEN =>
            -- smalles abs val?
            -- 0:a 1:b 2:c
            if ua_abs_sf < ub_abs_sf then
                -- a is smaller than b
                if ua_abs_sf < uc_abs_sf then
                    -- a is smaller than c => a is smallest
                    smallest_abs_int <= 0;
                else -- c is smaller than a => c is smallest
                    smallest_abs_int <= 2;
                end if;
            else -- b is smaller than a
                if ub_abs_sf < uc_abs_sf then
                    -- b is smaller than c => b is smallest
                    smallest_abs_int <= 1;
                else -- c is smaller than b => c is smallest
                    smallest_abs_int <= 2;
                end if;
            end if;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

SYMMETRIERUNG_1_BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_SYMMETRIERUNG_1_BERECHNUNGEN =>
            -- half of value which has smalles absolute value
            case smallest_abs_int is
                when 0 => valueOfSignalWithSmallesAbs_sf <= ua_sf;
                when 1 => valueOfSignalWithSmallesAbs_sf <= ub_sf;
                when 2 => valueOfSignalWithSmallesAbs_sf <= uc_sf;
            end case;
            
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

SYMMETRIERUNG_2_BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_SYMMETRIERUNG_2_BERECHNUNGEN =>
      
            delta_u_sf <= resize(0.5*valueOfSignalWithSmallesAbs_sf, 10, -13);
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

SYMMETRIERUNG_3_BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_SYMMETRIERUNG_3_BERECHNUNGEN =>
            r_ua <= resize(ua_sf + delta_u_sf,10,-13);
            r_ub <= resize(ub_sf + delta_u_sf,10,-13);
            r_uc <= resize(uc_sf + delta_u_sf,10,-13);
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
      when others => r_Fertig <= '0';
    end case;
  end if;
end process;

end Behavioral;
