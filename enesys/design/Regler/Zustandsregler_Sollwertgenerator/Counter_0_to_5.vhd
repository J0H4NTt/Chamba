----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 02.12.2025 11:43:47
-- Design Name: 
-- Module Name: Counter_0_5 - Behavioral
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
use IEEE.NUMERIC_STD.ALL;

entity Counter_0_to_5 is
    Port (
        clk     : in  std_logic;         -- 100 MHz Clock
        reset   : in  std_logic;         -- Asynchroner Reset
        enable  : in  std_logic;         -- Freigabe Signal
        count   : out std_logic_vector(2 downto 0) -- Zählerwert (0 bis 5)
    );
end Counter_0_to_5;

architecture Behavioral of Counter_0_to_5 is
    constant ONE_SECOND : unsigned(26 downto 0) := to_unsigned(100_000_000 - 1, 27); -- 100 Mio Takte
    signal sec_counter  : unsigned(26 downto 0) := (others => '0');
    signal zaehler      : unsigned(2 downto 0) := (others => '0');
    signal enable_last  : std_logic := '0';
begin

    process(clk, reset)
    begin
        if reset = '1' then
            sec_counter <= (others => '0');
            zaehler    <= (others => '0');
            enable_last <= '0';
        elsif rising_edge(clk) then
            enable_last <= enable;
            -- Reset, wenn enable von 1 auf 0 wechselt
            if (enable_last = '1' and enable = '0') then
                sec_counter <= (others => '0');
                zaehler    <= (others => '0');
            elsif enable = '1' then
                if sec_counter = ONE_SECOND then
                    sec_counter <= (others => '0');
                    if zaehler < 7 then
                        zaehler <= zaehler + 1;
                    end if;
                else
                    sec_counter <= sec_counter + 1;
                end if;
            end if;
        end if;
    end process;

    count <= std_logic_vector(zaehler);

end Behavioral;
