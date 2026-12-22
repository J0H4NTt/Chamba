----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Lars Siepelmeyer
-- 
-- Create Date: 01.12.2026 13:58:23
-- Design Name: 
-- Module Name: pwm_switch_ctrl - Behavioral
-- Project Name: Siemens 3L-PWM
-- Target Devices: 
-- Tool Versions: 
-- Description: Verhinderung der Überschreitung der maximalen Schaltfrequenz, sodass nur einmal pro Halblfanke der Ausgangszustand wechseln kann
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------
-- Schaltlogik: begrenzt die Komparator-Ausgaenge auf EINE Aenderung pro Dreiecksflanke
-- und ordnet die Transistoren T1..T4 je Strang zu.
--
-- Die Ausgaenge o_Sa/o_Sb/o_Sc sind rein kombinatorisch von i_pos/i_neg (und der
-- Sperre) abhaengig und aendern sich damit im selben Takt wie i_pos/i_neg:
--   o_Sa <- i_pos(1), i_neg(1)
--   o_Sb <- i_pos(2), i_neg(2)
--   o_Sc <- i_pos(3), i_neg(3)
--
-- Begrenzung: Jedes der Signale pos(j) und neg(j) darf zwischen zwei edge_impulsen
--             hoechstens einmal wechseln (0->1 oder 1->0). Danach wird der Wert
--             gehalten, bis der edge_impuls die Sperre zuruecksetzt. Im edge-Takt
--             selbst folgt der Ausgang dem Eingang wieder (Gleichlauf); dieser Wechsel
--             zaehlt nicht als Wechsel der Flanke.
--
-- Transistoren (von oben nach unten, NPC):
--   T1 : oberer Zwischenkreis -> Ausgang
--   T2 : Mittelpunkt von oben -> Ausgang
--   T3 : Ausgang <- Mittelpunkt von unten
--   T4 : unteres Ende des unteren Zwischenkreises -> Ausgang
--   Zustand +: T1 T2 an | Zustand 0: T2 T3 an | Zustand -: T3 T4 an
--
-- Zuordnung:  T1 = pos      T3 = not pos
--             T4 = neg      T2 = not neg
-- Bitreihenfolge der Ausgaenge: Bit 3 = T1, Bit 2 = T2, Bit 1 = T3, Bit 0 = T4
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity pwm_switch_ctrl is
    Generic (
        G_LAT_CMP : positive := 2     -- Latenz fp_cmp_s (edge_impuls wird darum verzoegert)
    );
    Port (
        i_clk         : in  std_logic;
        i_edge_impuls : in  std_logic;                 -- s_car_edge (am Traegertakt)
        i_pos         : in  std_logic_vector(1 to 3);  -- aus pwm_comparator
        i_neg         : in  std_logic_vector(1 to 3);  -- aus pwm_comparator

        o_Sa          : out std_logic_vector(3 downto 0);   -- T1 T2 T3 T4, Strang a
        o_Sb          : out std_logic_vector(3 downto 0);   -- Strang b
        o_Sc          : out std_logic_vector(3 downto 0)    -- Strang c
    );
end pwm_switch_ctrl;

architecture rtl of pwm_switch_ctrl is

    -- edge_impuls an die Komparator-Ausgaenge anpassen
    signal s_e    : std_logic_vector(1 to G_LAT_CMP) := (others => '0');
    signal s_edge : std_logic;

    -- zuletzt ausgegebener Wert und Merker "in dieser Flanke schon gewechselt"
    signal s_q_pos   : std_logic_vector(1 to 3) := (others => '0');
    signal s_q_neg   : std_logic_vector(1 to 3) := (others => '0');
    signal s_chg_pos : std_logic_vector(1 to 3) := (others => '0');
    signal s_chg_neg : std_logic_vector(1 to 3) := (others => '0');

    -- Sperre aktiv (kombinatorisch, im edge-Takt aufgehoben)
    signal s_lock_pos : std_logic_vector(1 to 3);
    signal s_lock_neg : std_logic_vector(1 to 3);

    -- wirksame Werte: Eingang, solange nicht gesperrt, sonst der gehaltene Wert
    signal s_pos_eff : std_logic_vector(1 to 3);
    signal s_neg_eff : std_logic_vector(1 to 3);

    function f_t(p, n : std_logic) return std_logic_vector is
    begin
        -- T1 = p, T2 = not n, T3 = not p, T4 = n
        return p & (not n) & (not p) & n;
    end function;

begin

    p_e : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_e(1) <= i_edge_impuls;
            for k in 2 to G_LAT_CMP loop
                s_e(k) <= s_e(k - 1);
            end loop;
        end if;
    end process;

    s_edge <= s_e(G_LAT_CMP);

    gen_eff : for j in 1 to 3 generate
        s_lock_pos(j) <= s_chg_pos(j) and (not s_edge);
        s_lock_neg(j) <= s_chg_neg(j) and (not s_edge);

        s_pos_eff(j)  <= s_q_pos(j) when s_lock_pos(j) = '1' else i_pos(j);
        s_neg_eff(j)  <= s_q_neg(j) when s_lock_neg(j) = '1' else i_neg(j);
    end generate;

    -- Register: gehaltener Wert und Wechsel-Merker
    p_reg : process (i_clk)
    begin
        if rising_edge(i_clk) then
            s_q_pos   <= s_pos_eff;
            s_q_neg   <= s_neg_eff;
            -- Ein Wechsel im edge-Takt (Nachholen / Gleichlauf) zaehlt NICHT als Flankenwechsel,
            -- sonst blockiert er den echten Schnittpunkt der Flanke und das System rutscht
            -- dauerhaft auf ein Schalten an den edge_impulsen (feste Aussteuerung 50 %).
            for j in 1 to 3 loop
                s_chg_pos(j) <= s_lock_pos(j) or ((s_pos_eff(j) xor s_q_pos(j)) and (not s_edge));
                s_chg_neg(j) <= s_lock_neg(j) or ((s_neg_eff(j) xor s_q_neg(j)) and (not s_edge));
            end loop;
        end if;
    end process;

    -- Ausgaenge: im selben Takt wie i_pos/i_neg
    o_Sa <= f_t(s_pos_eff(1), s_neg_eff(1));
    o_Sb <= f_t(s_pos_eff(2), s_neg_eff(2));
    o_Sc <= f_t(s_pos_eff(3), s_neg_eff(3));

end rtl;