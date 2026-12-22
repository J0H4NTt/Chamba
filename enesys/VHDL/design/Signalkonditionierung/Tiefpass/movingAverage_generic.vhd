----------------------------------------------------------------------------------
-- Company: Ruhr-Universitaet Bochum
-- Engineer: Lars Siepelmeyer 
-- 
-- Create Date: 22.10.2026 15:05:46
-- Design Name: 
-- Module Name: movingAverage_generic - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: Finite Response Filter (FIR) zur Filterung der druch EMV belasteten Spannungsmessungen. 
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
use IEEE.numeric_std.ALL; 
-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity movingAverage_generic is
generic (
    in_from     : integer := 10;
    in_downto   : integer := -13;
    out_from    : integer := 10;
    out_downto  : integer := -13;
    win_length  : integer := 128    -- MUSS eine Zweierpotenz sein (2, 4, 8, .... 128, ....)
);
Port ( 
    i_clk       : in STD_LOGIC;
    i_Reset     : in STD_LOGIC;
    i_Start     : in STD_LOGIC;
    i_sig       : in sfixed (in_from downto in_downto);
    o_filtered  : out sfixed (out_from downto out_downto)
);
end movingAverage_generic;


architecture Behavioral of movingAverage_generic is

    -- log2 fuer Zweierpotenzen (= Anzahl der Shift-Stellen)
    function log2ceil(n : positive) return natural is
        variable r : natural := 0;
        variable v : natural := 1;
    begin
        while v < n loop
            v := v * 2;
            r := r + 1;
        end loop;
        return r;
    end function;

    constant GROWTH   : natural := log2ceil(win_length);
    constant SUM_HIGH : integer := in_from + GROWTH;
    constant SUM_LOW  : integer := in_downto;

    subtype t_sample is sfixed(in_from downto in_downto);
    subtype t_sum    is sfixed(SUM_HIGH downto SUM_LOW);
    type    t_buffer is array (0 to win_length - 1) of t_sample;

    signal r_buf : t_buffer := (others => (others => '0'));
    signal r_sum : t_sum    := (others => '0');
    signal r_ptr : integer range 0 to win_length - 1 := 0;

begin

    -- Pruefung zur Elaborationszeit: win_length muss Zweierpotenz sein
    assert (2 ** GROWTH = win_length)
        report "movingAverage_generic: win_length muss eine Zweierpotenz sein!"
        severity failure;

    process(i_clk)
        variable v_oldest : t_sample;
        variable v_sum    : t_sum;
        -- Mittelwert = Summe / 2^GROWTH: gleiche Bits, Kommastelle wandert um GROWTH nach links
        variable v_avg    : sfixed(in_from downto in_downto - GROWTH);
    begin
        if rising_edge(i_clk) then
            if i_Reset = '1' then
                r_buf      <= (others => (others => '0'));
                r_sum      <= (others => '0');
                r_ptr      <= 0;
                o_filtered <= (others => '0');
            elsif i_Start = '1' then
                -- Nur wenn ein neuer Messwert vorliegt, wird das Fenster weitergeschoben.
                -- Zwischen zwei Start-Pulsen bleiben Puffer, Summe und Ausgang unveraendert.
                -- aeltesten Wert aus dem Ringpuffer holen
                v_oldest := r_buf(r_ptr);

                -- laufende Summe: + neuer Wert - aeltester Wert
                v_sum := resize(r_sum + i_sig - v_oldest,
                                SUM_HIGH, SUM_LOW,
                                fixed_wrap, fixed_truncate);
                r_sum <= v_sum;

                -- neuen Wert an die Stelle des aeltesten schreiben
                r_buf(r_ptr) <= i_sig;

                if r_ptr = win_length - 1 then
                    r_ptr <= 0;
                else
                    r_ptr <= r_ptr + 1;
                end if;

                -- Division durch win_length = reines Umindizieren der Bits (kostet keine Hardware)
                -- Zuweisung von Arrays gleicher Laenge erfolgt positionsweise (Bit fuer Bit),
                -- die Indizes (SUM_HIGH downto SUM_LOW) -> (in_from downto in_downto-GROWTH)
                -- spielen dabei keine Rolle.
                v_avg := v_sum;

                -- Auf Ausgangsformat bringen (Abschneiden der unteren Bits)
                o_filtered <= resize(v_avg,
                                     out_from, out_downto,
                                     fixed_wrap, fixed_truncate);
            end if;
        end if;
    end process;

end Behavioral;

