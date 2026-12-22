----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 23.09.2021 17:31:03
-- Design Name: 
-- Module Name: Failure_Detection_AFE - Behavioral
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

entity Failure_Storage_AFE is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;
i_quit   : in std_logic;
i_failure : in std_logic_vector (13 downto 0);
o_failure : out std_logic_vector (13 downto 0);
o_failure_sum : out std_logic;
o_Fertig  : out STD_LOGIC
);
end Failure_Storage_AFE;

architecture Behavioral of Failure_Storage_AFE is

type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_AKTUALISIERE_FEHLER,
                     S_BILDE_SUMMENFEHLER,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

--type state_type is (Quitabfrage,
--                    Fehlerakt);
                    
--signal state, next_state : state_type := Quitabfrage;

signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
signal quit  : std_logic := '0';
--signal failure_Neu : std_logic_vector (10 downto 0);
signal failure_storage : std_logic_vector (13 downto 0) := (others=>'0');
signal failure : std_logic_vector (13 downto 0) := (others=>'0');
signal failure_input : std_logic_vector (13 downto 0) := (others=>'0');
signal failure_sum : std_logic := '0';
--signal failure_zr : std_logic_vector (10 downto 0);


begin
--Clock
--clk <= i_clk;

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Start <= '0';
    else
      state <= next_state;
      r_Start <= i_Start;
      --failure <= failure_storage;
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
      next_state <= S_AKTUALISIERE_FEHLER;
      
    when S_AKTUALISIERE_FEHLER =>
      next_state <= S_BILDE_SUMMENFEHLER;
      
    when S_BILDE_SUMMENFEHLER =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

TASKS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
            quit <= i_quit;
            failure_input <= i_failure;
            
      when S_AKTUALISIERE_FEHLER =>
            if (quit = '1') then
                failure_storage <= failure_input;
                failure <= failure_input;
            else
                failure_storage(0) <= failure(0) or failure_input(0);
                failure_storage(1) <= failure(1) or failure_input(1);
                failure_storage(2) <= failure(2) or failure_input(2);
                failure_storage(3) <= failure(3) or failure_input(3);
                failure_storage(4) <= failure(4) or failure_input(4);
                failure_storage(5) <= failure(5) or failure_input(5);
                failure_storage(6) <= failure(6) or failure_input(6);
                failure_storage(7) <= failure(7) or failure_input(7);
                failure_storage(8) <= failure(8) or failure_input(8);
                failure_storage(9) <= failure(9) or failure_input(9);
                failure_storage(10) <= failure(10) or failure_input(10);
                failure_storage(11) <= failure(11) or failure_input(11);
                failure_storage(12) <= failure(12) or failure_input(12);
                failure_storage(13) <= failure(13) or failure_input(13);
            end if;  
            
      when S_BILDE_SUMMENFEHLER =>
            --failure_sum <= failure_storage(0) or failure_storage(1) or failure_storage(2) or failure_storage(3) or failure_storage(4) or failure_storage(5) or failure_storage(6) or failure_storage(7) or failure_storage(8) or failure_storage(9) or failure_storage(10) or failure_storage(11) or failure_storage(12) or failure_storage(13);
            failure_sum <= failure_storage(0) or failure_storage(1) or failure_storage(2) or failure_storage(3) or failure_storage(4) or failure_storage(5) or failure_storage(7) or failure_storage(8) or failure_storage(9) or failure_storage(10) or failure_storage(11) or failure_storage(12);
            failure <= failure_storage;
      
      when S_FERTIG => r_Fertig <= '1';
      
      when others => r_Fertig <= '0';

    end case;
  end if;
end process;

o_failure <= failure;
o_failure_sum <= failure_sum;
o_Fertig <= r_Fertig;

end Behavioral;
