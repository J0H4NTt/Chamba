----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 04.09.2025 09:51:32
-- Design Name: 
-- Module Name: PWM_TriangleGenerator_2L_Generic - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Generates a to the DC-Voltage Scaled Carrier Signal based on a generic Switching Frequency, 
--              with integrated Floating Point Operations. 
--              Additionally a flag is given out at each direction Point in order to perform Asymetric Sampling. 
--              The Delay is based on the Pipelining of two Multiplications (4 Stages) and one Subtraction (2 Stages).
--
--              Minimum on-time: The carrier is clipped (plateau) at its peak and valley.
--              Plateau width W = 2 * G_T_MIN_NS, centered around the turning point.
--              Since the reference is sampled in the middle of the plateau, the guaranteed
--              minimum pulse width is W/2 = G_T_MIN_NS (pulse may be asymmetric around the peak).
--              Smallest stationary pulse: 2 * G_T_MIN_NS.
--              G_T_MIN_NS = 0 disables the clipping.
-- 
-- Dependencies: div_14_Multiplier, DC_Offset_Substractor (IP Cores)
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - Minimum on-time via carrier plateau (G_T_MIN_NS) added
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;
use ieee.numeric_std.all; 

entity PWM_TriangleGenerator_2L_Generic is
Generic (
 G_PWM_FREQ  : in integer := 5000;
 G_T_MIN_NS  : in integer := 2000   -- NEU: Mindesteinschaltdauer in ns (0 = deaktiviert)
);
Port ( 
    i_clk           : in STD_LOGIC;
    i_UDC           : in sfixed(10 downto -13); 
    o_edge_impuls   : out STD_LOGIC;
    o_sample_DC     : out STD_LOGIC; 
    o_ref_Scaled    : out sfixed(10 downto -13); 
    o_cntDir        : out std_logic
);
end PWM_TriangleGenerator_2L_Generic;

architecture Behavioral of PWM_TriangleGenerator_2L_Generic is
--# Component #
component div_14_Multiplier IS
  PORT (
    CLK : IN STD_LOGIC;
    A : IN STD_LOGIC_VECTOR(15 DOWNTO 0);
    B : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    P : OUT STD_LOGIC_VECTOR(39 DOWNTO 0)
  );
END component;

component  DC_Offset_Substractor IS
  PORT (
    A : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    CLK : IN STD_LOGIC;
    S : OUT STD_LOGIC_VECTOR(23 DOWNTO 0)
  );
END component;

-- ################################################################################################################
--# signals declaration#

signal r_edge_impuls            : std_logic := '0';
signal r_edge_impuls_delay      : std_logic := '0';
signal r_edge_DC_Sampling       : std_logic := '0'; 
signal r_countDir               : std_logic := '1';
signal reset                    : std_logic := '0'; 
signal delay                    : integer range 0 to 9 := 0; -- Verzögerung, wegen Zwei Multiplikation (8 Pipelinestages) und einer Subtraktion (2 Pipelinestages)
signal r_step_counter           : integer range 0 to 32767 := 0; -- 15 bit 

signal r_PWM_cycle_max_unsigned : std_logic_vector(23 downto 0);
signal r_step_counter_norm      : integer range 0 to 32767 := 0; -- 15 bit
signal r_step_counter_lim       : integer range 0 to 32767 := 0; -- NEU: begrenzter Zaehlerwert (Plateau) fuer die Normierung


-- Funktion für r_PWM_cycle_count_max
  function f_cycle_count_max(freq : integer) return integer is
  begin
    case freq is
      when 50000 => return 1000; -- 50 kHz 
      when 15000 => return 3333; -- 15 kHz 
      when 5000 => return 10000; -- 5kHz 
      when 4000 => return 12500; -- 4kHz
      when 3000 => return 16667; -- 3kHz
      when others =>
        assert false report "Ungültiger G_PWM_FREQ-Wert!" severity failure;
        return 12500; -- Dummy, wird wegen assert nie sinnvoll genutzt
    end case;
  end function;

  -- Funktion für INV_Count 
  -- Festkomma-Kehrwert für inverse des Counter mit 24 Bit Nachkommastellen
  -- Berechnungsvorschrift: Wenn C_PWM_CYCLE_COUNT_MAX erreicht ist muss die Division durch die Inverse 1 erreicht haben. SO wird das Signal 0 bis 1 erzeugt.  
  function f_inv_count(freq : integer) return integer is
  begin
    case freq is
      when 50000 => return 16777; -- 0.001 * 2^24
      when 15000 => return 5033; -- 0.0003 * 2^24
      when 5000 => return 1678;-- 0.0001 * 2^24
      when 4000 => return 1342;-- 0.00008 * 2^24
      when 3000 => return 1007;-- 0.00006 * 2^24 
      when others =>
        assert false report "Ungültiger G_PWM_FREQ-Wert!" severity failure;
        return 1342;
    end case;
  end function;

  constant C_PWM_CYCLE_COUNT_MAX : integer := f_cycle_count_max(G_PWM_FREQ);
  constant INV_Count             : integer := f_inv_count(G_PWM_FREQ);

  -- NEU: Mindesteinschaltdauer
  constant C_CLK_PERIOD_NS : integer := 10;                          -- 100 MHz Takt
  constant C_CLIP          : integer := G_T_MIN_NS / C_CLK_PERIOD_NS; -- Clip-Grenze in Zaehlschritten (= N_min)
                                                                      -- Plateaubreite W = 2*N_min => garantierte Mindestdauer N_min

signal r_PWM_cycle_count_max : integer range 0 to 32767 := C_PWM_CYCLE_COUNT_MAX;
  
signal r_PWM_sync_offset        : integer range 0 to 15 := 0; -- zum Einstellen der Synchronität zwischen PWM/Dreieckreferenz und Regelungszyklus. Zahlenwert * 10 ns = Zeit-Offset; Vorsicht bei Aenderung, fuehrt zu verschieben der Weite von o_cnt_dir!

signal r_ref_Scaled         : sfixed (10 downto -13):= to_sfixed(0,10,-13); -- Ausgangsgroesse Dreiecksgenerator mit DC-Skalierung
signal cnt_dir_out : std_logic := '0';



-- Signale für Division mit IPCore zur Normierung der 
signal mult_a : std_logic_vector(15 downto 0):= (others => '0');
signal mult_b : std_logic_vector(23 downto 0):= (others => '0');
signal mult_p : std_logic_vector(39 downto 0):= (others => '0');
-- Zwischenergebnisse 
signal result_16 : std_logic_vector(15 downto 0):= (others => '0'); 
signal result_24 : std_logic_vector(23 downto 0):= (others => '0'); --> Offsetfreihes Referenzsignal 
-- Signale zur Multiplikation Mit Zwischenkreisspannung und Versetzung um den Nullpunkt 
signal r_UDC_24 : std_logic_vector(23 downto 0):= (others => '0'); 
-- Signale für den Offset von 0.5 
signal r_Ref_offset : std_logic_vector (23 downto 0):= (others => '0'); 
-- Signale nach Skalierung durch Zwischenkreissspannung
signal res_Scaling : std_logic_vector(39 downto 0):= (others => '0'); 
signal res_Scaling_24 : std_logic_vector(23 downto 0):= (others => '0'); 


begin
-- NEU: Plausibilitaetspruefung der Clip-Grenze (Plateau darf sich nicht ueberlappen)
assert (2 * C_CLIP) < C_PWM_CYCLE_COUNT_MAX
    report "G_T_MIN_NS zu gross fuer die gewaehlte PWM-Frequenz!" severity failure;

-- #Kombinatorik# 

-- NEU: Begrenzung des Zaehlerwerts (Plateau an Spitze und Tal).
-- Nur der Wert fuer die Normierung wird begrenzt, der Zaehler selbst laeuft unveraendert weiter,
-- damit die Richtungsumkehr und der Edge-Impuls unveraendert bleiben.
r_step_counter_lim <= C_CLIP when (r_step_counter < C_CLIP) else
                      (r_PWM_cycle_count_max - C_CLIP) when (r_step_counter > (r_PWM_cycle_count_max - C_CLIP)) else
                      r_step_counter;

-- Wandlung von Integer in Signed Floating Point von 0 - 1 durch Normierung 
mult_a <= std_logic_vector(to_signed(r_step_counter_lim, 16));  -- GEAENDERT: begrenzter Zaehlerwert
mult_b <= std_logic_vector(to_signed(INV_Count, 24)); -- 1/10000 als signed 24 Bit Zahl 
-- Subtraktion von 0.5 
result_24 <= mult_p(25 downto 2); -- (24) Bit -> Als Referenzwert für die Addition mit -0.5 
-- Multiplikation mit Zwischenkreissspannung
result_16 <= r_Ref_offset(23 downto 8); -- (16) Zuschneidung zur Verwendung in der zweiten Multiplikation (Referenz mit DC_Zwischenkreissapnnung )
r_UDC_24 <= std_logic_vector(i_UDC); -- Geglättete Zwischenkreisspannung in 24 Bit Format
-- Verarbeitung zum Ausgang 
res_Scaling_24 <= res_Scaling(37 downto 14); -- Zuschneiden auf Groesse zur Wandlung in fixed Point 
r_ref_Scaled <= to_sfixed(res_Scaling_24, 10 , -13); -- Wandlung in sFixed 

-- Ausgangssignale zuteilen 
o_edge_impuls   <= r_edge_impuls_delay;
o_sample_DC <= r_edge_DC_Sampling; 
o_cntDir <= cnt_dir_out;
o_ref_scaled <= r_ref_Scaled; 

-- ################################################################################################################
--# processes

gen : process (i_clk)
begin
    if rising_edge(i_clk) then  
    
        r_edge_impuls_delay <= '0'; -- Default
        r_edge_DC_Sampling <= '0'; -- Default
        
        if r_countDir = '1' then -- positive Richtung => hochzählen
            r_step_counter <= r_step_counter + 1;
        elsif r_countDir = '0' then -- negative Richtung => herunterzählen
            r_step_counter <= r_step_counter - 1;
        end if;
        
        if (r_step_counter >= r_PWM_cycle_count_max-1+r_PWM_sync_offset) then
            r_countDir <= '0'; -- Richtungsumkehr
            r_edge_impuls <= '1'; -- sync-Impuls setzen
        elsif (r_step_counter <= 1+r_PWM_sync_offset) then
            r_countDir <= '1';  -- Richtungsumkehr        
            r_edge_impuls <= '1'; -- sync-Impuls setzen
        else
            r_edge_impuls <= '0'; -- sonst keinen sync-Impuls setzen
        end if;    
        
        if (delay /= 0) or (r_edge_impuls = '1') then -- 
            case delay is 
                when 3 => 
                    r_edge_DC_Sampling <= '1';
                    delay <= delay +1;
                when 9 => 
                    delay <= 0; 
                    cnt_dir_out <= not cnt_dir_out;
                    r_edge_impuls_delay <= '1';
                when others => 
                    delay <= delay + 1;
            end case;
        else 

        end if; 
    end if;
end process gen;

normierung : div_14_Multiplier
Port map (
    CLK => i_clk,
    A => mult_a,
    B => mult_b,
    P => mult_p
); 

Skalierung : div_14_Multiplier 
Port map (
    CLK => i_clk,
    A => result_16,
    B => r_UDC_24,
    P => res_Scaling
); 

DC_Offset : DC_Offset_substractor -- Die Subtraktion erfolgt mit Festem Wert, welcher im IP_Core eingestellt wurde (0.5 als HxDezimal: 200000)
Port map (
    A => result_24,  
    CLK => i_clk,
    S => r_Ref_offset

);

end Behavioral;