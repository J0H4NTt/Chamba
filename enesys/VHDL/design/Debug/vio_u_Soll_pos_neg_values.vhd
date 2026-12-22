----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 26.08.2021 11:22:02
-- Design Name: 
-- Module Name: resize_vio - Behavioral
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

entity vio_u_Soll_pos_neg_values is
Port (
clk : in std_logic;
--Positive values
i_u_Soll, i_v_Soll, i_w_Soll :  in sfixed (10 downto -13);
--Vorzeichen (1 = Negativ; 0 = Positiv)
i_u_Soll_Vz, i_v_Soll_Vz, i_w_Soll_Vz : in STD_LOGIC_VECTOR ( 0 downto 0 );
--Ausgabe Werte mit Vorzeichen
o_u_Soll_Fin, o_v_Soll_Fin, o_w_Soll_Fin : out sfixed (10 downto -13)
);
end vio_u_Soll_pos_neg_values;

architecture Behavioral of vio_u_Soll_pos_neg_values is

signal u_Soll, v_Soll, w_Soll :  sfixed (10 downto -13);
signal u_Soll_Vz, v_Soll_Vz, w_Soll_Vz : STD_LOGIC_VECTOR ( 0 downto 0 );
signal u_Soll_Fin, v_Soll_Fin, w_Soll_Fin : sfixed (10 downto -13);

begin

u_Soll <= i_u_Soll;
v_Soll <= i_v_Soll;
w_Soll <= i_w_Soll;
u_Soll_Vz <= i_u_Soll_Vz;
v_Soll_Vz <= i_v_Soll_Vz;
w_Soll_Vz <= i_w_Soll_Vz;
o_u_Soll_Fin <= u_Soll_Fin;
o_v_Soll_Fin <= v_Soll_Fin;
o_w_Soll_Fin <= w_Soll_Fin;



vio_Vz_process : process (clk)
begin
    if rising_edge (clk) then  
        if (u_Soll_Vz(0) = '1') then
            u_Soll_Fin <= resize(-u_soll,10,-13);
        else
            u_Soll_Fin <= resize(u_soll,10,-13);
        end if;
        if (v_Soll_Vz(0) = '1') then
            v_Soll_Fin <= resize(-v_soll,10,-13);
        else
            v_Soll_Fin <= resize(v_soll,10,-13);
        end if;
        if (w_Soll_Vz(0) = '1') then
            w_Soll_Fin <= resize(-w_soll,10,-13);
        else
            w_Soll_Fin <= resize(w_soll,10,-13);
        end if;
    end if;
end process vio_Vz_process;

end Behavioral;
