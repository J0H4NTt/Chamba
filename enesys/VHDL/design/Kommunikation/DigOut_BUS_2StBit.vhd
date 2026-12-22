----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 30.09.2021 15:09:59
-- Design Name: 
-- Module Name: DigOut_BUS - Behavioral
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

entity DigOut_BUS_2StBit is --Implementierung für ein Steuerbit (Mehrere Steuerbits durch weitere case-Anweisungen definierbar)
Generic (
    L_BusBits : integer; -- Breite des Busses in Bits
    L_dataAnz : integer -- Erzielte Anzahl Signalbit-Werte am Ausgang:    (2^L_steuerBits)*(L_BusBits-L_steuerBits) mit L_steuerBits = Anzahl Steuerbits (hier 2)
);
Port (
    i_clk  : in std_logic;
    i_data_in : in std_logic_vector (L_dataAnz - 1 downto 0);
    
    o_steuerBits : out std_logic_vector (1 downto 0); -- Zwei Steuerbit
    o_dataBits : out std_logic_vector (L_BusBits - 2 - 1 downto 0) -- Zwei Steuerbit fällt für die Daten weg
);
end DigOut_BUS_2StBit;

architecture Behavioral of DigOut_BUS_2StBit is

signal clk : std_logic;
signal data_in : std_logic_vector (L_dataAnz - 1 downto 0);
signal steuerBits : std_logic_vector (1 downto 0); -- Zwei Steuerbit verwendet
signal data_out : std_logic_vector (L_BusBits - 2 - 1 downto 0); -- Zwei Steuerbit fällt für die Daten weg


begin

clk <= i_clk;
data_in <= i_data_in;

main_process : process (clk)
variable counterSteuer : integer range 0 to 3 := 0; --(2^L_steuerBits) mit L_steuerBits = Anzahl Steuerbits (hier 2)

begin

if rising_edge (clk) then 
    case counterSteuer is
        when 0 => data_out <= data_in( L_BusBits-2-1  downto 0); steuerBits <= "00";
        when 1 => data_out <= data_in( 2*(L_BusBits-2)-1  downto L_BusBits-2); steuerBits <= "01";
        when 2 => data_out <= data_in( 3*(L_BusBits-2)-1  downto 2*(L_BusBits-2)); steuerBits <= "10";
        when 3 => data_out <= data_in( 4*(L_BusBits-2)-1  downto 3*(L_BusBits-2)); steuerBits <= "11";
    end case;
    counterSteuer := counterSteuer+1;
    
    
    
--    if counterSteuer < 2 then
--        if counterSteuer = 0 then
--            data_out <= data_in( L_BusBits-2-1  downto 0); -- Zwei Steuerbit fällt für die Daten weg
--            steuerBits <= "00";
--            counterSteuer := 1;
--        else
--            data_out <= data_in( 2*(L_BusBits-2)-1  downto L_BusBits-2); -- Zwei Steuerbit fällt für die Daten weg
--            steuerBits <= "01";
--            counterSteuer := 2;
--        end if;
--    else
--        if counterSteuer = 2 then
--            data_out <= data_in( 3*(L_BusBits-2)-1  downto 2*(L_BusBits-2)); -- Zwei Steuerbit fällt für die Daten weg
--            steuerBits <= "10";
--            counterSteuer := 3;
--        else
--            data_out <= data_in( 4*(L_BusBits-2)-1  downto 3*(L_BusBits-2)); -- Zwei Steuerbit fällt für die Daten weg
--            steuerBits <= "11";
--            counterSteuer := 0;
--        end if;
--     end if;
        
end if;

end process main_process;

o_dataBits <= data_out;
o_steuerBits <= steuerBits;

end Behavioral;
