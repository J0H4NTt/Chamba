----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz
-- 
-- Create Date: 20.01.2022 17:31:03
-- Design Name: 
-- Module Name: Sample_Hold - Behavioral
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

entity Sample_Hold is
Port ( 
i_clk   : in std_logic;
i_Reset                         : in  STD_LOGIC;
i_Start                         : in  STD_LOGIC;

i_I_Netz_alpha, i_I_Netz_beta : in sfixed (10 downto -13);
i_U_ZK, i_U_ZK_Top, i_U_ZK_Bot : in sfixed (10 downto -13);
i_U_Netz_alpha, i_U_Netz_beta : in sfixed (10 downto -13);
i_I_C_1, i_I_C_2, i_I_C_3 : in sfixed (10 downto -13);
i_I_d_Soll, i_I_q_Soll : in sfixed (10 downto -13);
i_I_d_Limit : in sfixed (10 downto -13);
i_U_Netz_1 : in sfixed (10 downto -13);
i_u_a_Soll, i_u_b_Soll, i_u_c_Soll : in sfixed (10 downto -13);

o_I_Netz_alpha, o_I_Netz_beta : out sfixed (10 downto -13);
o_U_ZK, o_U_ZK_Top, o_U_ZK_Bot : out sfixed (10 downto -13);
o_U_Netz_alpha, o_U_Netz_beta : out sfixed (10 downto -13);
o_I_C_1, o_I_C_2, o_I_C_3 : out sfixed (10 downto -13);
o_I_d_Soll, o_I_q_Soll : out sfixed (10 downto -13);
o_I_d_Limit : out sfixed (10 downto -13);
o_U_Netz_1 : out sfixed (10 downto -13);
o_u_a_Soll, o_u_b_Soll, o_u_c_Soll : out sfixed (10 downto -13);

o_Fertig  : out STD_LOGIC
);
end Sample_Hold;

architecture Behavioral of Sample_Hold is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LESE_WERTE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;


signal r_Start  : STD_LOGIC := '0';
signal r_Fertig : STD_LOGIC := '0';
--signal quit  : std_logic;

signal I_C_1, I_C_2, I_C_3, r_U_ZK, r_U_ZK_Top, r_U_ZK_Bot, I_d_Soll, I_q_Soll, I_d_Limit : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- BS 20210910
signal r_I_Netz_alpha, r_I_Netz_beta : sfixed (10 downto -13) := to_sfixed(0,10,-13); -- Currents Grid (A)
signal r_U_Netz_alpha, r_U_Netz_beta: sfixed (10 downto -13) := to_sfixed(0,10,-13);  -- Voltages Grid (V)
signal r_U_Netz_1 : sfixed (10 downto -13) := to_sfixed(0,10,-13);
signal r_u_a_Soll, r_u_b_Soll, r_u_c_Soll : sfixed (10 downto -13) := to_sfixed(0,10,-13);

begin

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
        next_state <= S_LESE_WERTE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LESE_WERTE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LESE_WERTE : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LESE_WERTE =>
        r_I_Netz_alpha <= i_I_Netz_alpha;
        r_I_Netz_beta <= i_I_Netz_beta;
        r_U_Netz_alpha <= i_U_Netz_alpha;
        r_U_Netz_beta <= i_U_Netz_beta;
        r_U_ZK <= i_U_ZK;
		r_U_ZK_Top <= i_U_ZK_Top;
		r_U_ZK_Bot <= i_U_ZK_Bot;
        I_C_1 <= i_I_C_1;
        I_C_2 <= i_I_C_2;
        I_C_3 <= i_I_C_3;
        I_d_Soll <= i_I_d_Soll;
        I_q_Soll <= i_I_q_Soll;
        I_d_Limit <= i_I_d_Limit;
        r_U_Netz_1 <= i_U_Netz_1;
        r_u_a_Soll <= i_u_a_Soll;
        r_u_b_Soll <= i_u_b_Soll;
        r_u_c_Soll <= i_u_c_Soll;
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

o_I_Netz_alpha <= r_I_Netz_alpha;
o_I_Netz_beta <= r_I_Netz_beta;
o_U_Netz_alpha <= r_U_Netz_alpha;
o_U_Netz_beta <= r_U_Netz_beta;
o_U_ZK <= r_U_ZK;
o_U_ZK_Top <= r_U_ZK_Top;
o_U_ZK_Bot <= r_U_ZK_Bot;
o_I_C_1 <= I_C_1;
o_I_C_2 <= I_C_2;
o_I_C_3 <= I_C_3;
o_I_d_Soll <= I_d_Soll;
o_I_q_Soll <= I_q_Soll;
o_I_d_Limit <= I_d_Limit;
o_U_Netz_1 <= r_U_Netz_1;
o_u_a_Soll <= r_u_a_Soll;
o_u_b_Soll <= r_u_b_Soll;
o_u_c_Soll <= r_u_c_Soll;


o_Fertig <= r_Fertig;

end Behavioral;
