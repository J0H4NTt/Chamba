----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 04.09.2025 09:51:32
-- Design Name: 
-- Module Name: PWM_Triangle_Generator_3L_Scaled - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Generates a to the DC-Voltage Scaled Carrier Signale based on a 5 kHZ Switching Frequency, with integrated Floating Point Operations. 
--              Additionally a flag is given out at each direction Point in order to perform Asymetric Sampling. The Delay is based on the Pipelinig of 
--              two Multiplications (4 Stages)
                  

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
use ieee.numeric_std.all; 

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity PWM_TriangleGenerator_3L_Scaled is
Port ( 
    i_clk           : in STD_LOGIC;
    i_UDC_TOP       : in sfixed(10 downto -13); 
	i_UDC_BOT       : in sfixed(10 downto -13); 
    o_edge_impuls   : out STD_LOGIC;
    o_ref_Scaled_pos: out sfixed(10 downto -13); 
	o_ref_Scaled_neg: out sfixed(10 downto -13); 
    o_cntDir        : out std_logic
);
end PWM_TriangleGenerator_3L_Scaled;

architecture Behavioral of PWM_TriangleGenerator_3L_Scaled is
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
signal r_countDir               : std_logic := '1';
signal reset                    : std_logic := '0'; 
signal delay                    : integer range 0 to 7 := 0; -- Verzögerung, wegen Zwei Multiplikation (8 Pipelinestages)
signal r_step_counter           : integer range 0 to 16383 := 0; -- 14 bit
signal r_PWM_cycle_count_max    : integer range 0 to 16383 := 10000;
 

signal r_PWM_cycle_max_unsigned : std_logic_vector(23 downto 0);
signal r_step_counter_norm      : integer range 0 to 16383 := 0; -- 14 bit
-- Festkomma-Kehrwert für 1/10000 mit 24 Bit Nachkommastellen
constant INV_10000 : integer := 1678; -- 0.0001 * 2^24

signal r_PWM_sync_offset        : integer range 0 to 15 := 0; -- zum Einstellen der Synchronität zwischen PWM/Dreieckreferenz und Regelungszyklus. Zahlenwert * 10 ns = Zeit-Offset; Vorsicht bei Aenderung, fuehrt zu verschieben der Weite von o_cnt_dir!

signal r_ref_Scaled_TOP         : sfixed (10 downto -13):= to_sfixed(0,10,-13); -- Ausgangsgroesse Dreiecksgenerator mit DC-Skalierung
signal r_ref_Scaled_BOT         : sfixed (10 downto -13):= to_sfixed(0,10,-13); -- Ausgangsgroesse Dreiecksgenerator mit DC-Skalierung

signal cnt_dir_out : std_logic := '0';

-- Signale für Division mit IPCore zur Normierung der 
signal step_Counter_STD : std_logic_vector(15 downto 0):= (others => '0');
signal INV_10000_STD : std_logic_vector(23 downto 0):= (others => '0');
signal norm_Counter : std_logic_vector(39 downto 0):= (others => '0');


-- Zwischenergebnisse 
signal norm_Counter_16 : std_logic_vector(15 downto 0):= (others => '0'); 
signal norm_Counter_16_neg : std_logic_vector(15 downto 0):= (others => '0'); 
-- Signale zur Multiplikation Mit Zwischenkreisspannung und Versetzung um den Nullpunkt 
signal r_UDC_24_TOP : std_logic_vector(23 downto 0):= (others => '0'); 
signal r_UDC_24_BOT : std_logic_vector(23 downto 0):= (others => '0'); 
-- Signale nach Skalierung durch Zwischenkreissspannung
signal res_Scaling_TOP : std_logic_vector(39 downto 0):= (others => '0');
signal res_Scaling_BOT : std_logic_vector(39 downto 0):= (others => '0'); 
signal res_Scaling_24_TOP : std_logic_vector(23 downto 0):= (others => '0'); 
signal res_Scaling_24_BOT : std_logic_vector(23 downto 0):= (others => '0'); 


begin
-- #Kombinatorik# 
-- Normierung des Integer Counters: 
-- Wandlung von Integer in Signed Floating Point von 0 - 1 durch Normierung 
step_Counter_STD <= std_logic_vector(to_signed(r_step_counter, 16)); 
INV_10000_STD <= std_logic_vector(to_signed(INV_10000, 24)); -- 1/1000 als signed 24 Bit Zahl 

-- Multiplikation mit Zwischenkreissspannung
norm_Counter_16 <= norm_Counter(25 downto 10); -- (16) Zuschneidung zur Verwendung in der zweiten Multiplikation (Referenz mit DC_Zwischenkreissapnnung)
norm_Counter_16_neg <= not norm_Counter_16;  
r_UDC_24_TOP <= std_logic_vector(i_UDC_TOP); -- Geglaettete Zwischenkreisspannung in 24 Bit Format
r_UDC_24_BOT <= std_logic_vector(i_UDC_BOT); -- Geglaettete Zwischenkreisspannung in 24 Bit Format
-- Verarbeitung zum Ausgang 
res_Scaling_24_TOP <= res_Scaling_TOP(37 downto 14); -- Zuschneiden auf Groesse zur Wandlung in fixed Point 
res_Scaling_24_BOT <= res_Scaling_BOT(37 downto 14); -- Zuschneiden auf Groesse zur Wandlung in fixed Point 

r_ref_Scaled_TOP <= to_sfixed(res_Scaling_24_TOP, 10 , -13); -- Wandlung in sFixed 
r_ref_Scaled_BOT <= to_sfixed(res_Scaling_24_BOT, 10 , -13); -- Wandlung in sFixed 


-- Ausgangssignale zuteilen 
o_edge_impuls   <= r_edge_impuls_delay;
o_cntDir <= cnt_dir_out;
o_ref_scaled_pos <= r_ref_Scaled_TOP;
o_ref_scaled_neg <= r_ref_Scaled_BOT; 
-- ################################################################################################################
--# processes

gen : process (i_clk)
begin
    if rising_edge(i_clk) then  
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
            if delay = 7 then -- Delay von 8 Pipelinestages zur Synchronisierung von PWM Peak und Ausgangssignal des Dreieckreferenzsignales
                delay <= 0; 
                cnt_dir_out <= not cnt_dir_out;
                r_edge_impuls_delay <= '1';   
            else
                delay <= delay + 1;       
            end if; 
        else 
            r_edge_impuls_delay <= '0'; 
        end if; 
    end if;
end process gen;

normierung : div_14_Multiplier
Port map (
    CLK => i_clk,
    A => step_Counter_STD,
    B => INV_10000_STD,
    P => norm_Counter
); 

Skalierung_TOP : div_14_Multiplier 
Port map (
    CLK => i_clk,
    A => norm_Counter_16,
    B => r_UDC_24_TOP,
    P => res_Scaling_TOP
); 

Skalierung_BOT : div_14_Multiplier 
Port map (
    CLK => i_clk,
    A => norm_Counter_16_neg,
    B => r_UDC_24_BOT,
    P => res_Scaling_BOT
); 

end Behavioral;