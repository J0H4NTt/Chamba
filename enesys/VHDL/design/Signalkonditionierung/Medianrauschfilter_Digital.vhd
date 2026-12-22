----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz & Niklas John
-- 
-- Create Date: 11.07.2022
-- Design Name: 
-- Module Name: Medianrauschfilter_Digital - Behavioral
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
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Medianrauschfilter_Digital is
Generic(
    anzahl_zaehlende_Bits : integer := 5 --Ungerade Zahl benoetigt
);
Port ( 
    i_clk   : in std_logic;
    i_Start : in std_logic;
    i_Reset : in std_logic;
    
    i_dig_signal   : in std_logic;
    o_dig_signal : out std_logic;
    
    o_Fertig : out std_logic
);
end Medianrauschfilter_Digital;

architecture Behavioral of Medianrauschfilter_Digital is
    signal r_ring     : std_logic_vector(anzahl_zaehlende_Bits-1 downto 0) := (others => '0');
    signal r_pos      : integer range 0 to anzahl_zaehlende_Bits-1 := 0;
    signal r_out      : std_logic := '0';
    signal r_fertig   : std_logic := '0';

    -- Synchronisierer
    signal r_in_s1, r_in_s2       : std_logic := '0';
    signal r_start_s1, r_start_s2 : std_logic := '0';
begin
    o_dig_signal <= r_out;
    o_Fertig     <= r_fertig;

    process (i_clk)
        variable v_ring : std_logic_vector(anzahl_zaehlende_Bits-1 downto 0);
        variable v_cnt  : integer range 0 to anzahl_zaehlende_Bits;
    begin
        if rising_edge(i_clk) then
            -- Eingaenge synchronisieren
            r_in_s1    <= i_dig_signal;  r_in_s2    <= r_in_s1;
            r_start_s1 <= i_Start;       r_start_s2 <= r_start_s1;

            if i_Reset = '1' then
                r_ring   <= (others => '0');
                r_pos    <= 0;
                r_out    <= '0';
                r_fertig <= '0';
            else
                if r_start_s2 = '1' and r_fertig = '0' then
                    -- genau ein Sample pro Start
                    v_ring := r_ring;
                    v_ring(r_pos) := r_in_s2;
                    r_ring <= v_ring;

                    v_cnt := 0;
                    for i in v_ring'range loop
                        if v_ring(i) = '1' then
                            v_cnt := v_cnt + 1;
                        end if;
                    end loop;

                    if v_cnt > anzahl_zaehlende_Bits/2 then
                        r_out <= '1';
                    else
                        r_out <= '0';
                    end if;

                    if r_pos = anzahl_zaehlende_Bits-1 then
                        r_pos <= 0;
                    else
                        r_pos <= r_pos + 1;
                    end if;

                    r_fertig <= '1';
                elsif r_start_s2 = '0' then
                    r_fertig <= '0';
                end if;
            end if;
        end if;
    end process;
end Behavioral;
