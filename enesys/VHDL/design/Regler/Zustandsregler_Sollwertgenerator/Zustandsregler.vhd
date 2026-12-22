----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 02.09.2025 11:42:03
-- Design Name: 
-- Module Name: Zustandsregler - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.02 - File Created
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

-- Uncomment the following library declaration if using
-- arithmetic functions with Signed or Unsigned values
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Zustandsregler is
Generic(
			Reglerconst_from		: integer:=  10;
			Reglerconst_downto      : integer:= -21
);
  Port  (
        -- Steuersignale 
            i_Clk                   : in STD_LOGIC;
            i_Start                 : in STD_LOGIC;
            i_Reset                 : in STD_LOGIC;
            o_Fertig_Zustandsregler : out STD_LOGIC;
            
            -- Datensignale ein 
            i_I_WR_ref_UN_alpha     : in sfixed (10 downto -13);
            i_I_WR_ref_UN_beta      : in sfixed (10 downto -13);
            i_I_WR_UN_alpha         : in sfixed (10 downto -13); --Strom Wechselrichter
            i_I_WR_UN_beta          : in sfixed (10 downto -13);  --Strom Wechselrichter
			i_k_Reglerkonstante		: in sfixed (Reglerconst_from downto Reglerconst_downto);
            
            -- Debugsignale 
            --o_
            -- Datensignale aus
            o_U_WR_UN_alpha         : out sfixed (10 downto -13);
            o_U_WR_UN_beta          : out sfixed (10 downto -13)
            

        );
end Zustandsregler;

architecture Behavioral of Zustandsregler is
-- ################################################################################################
-- component declaration

component subtrahierer_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Minuend       : in  sfixed (in_from1 downto in_downto1);
    i_Subtrahend    : in  sfixed (in_from2 downto in_downto2);
    o_Differenz     : out sfixed (out_from downto out_downto)
     );
end component;

component multiplizierer_of2_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Faktor1		: in  sfixed (in_from1 downto in_downto1);
    i_Faktor2	  	: in  sfixed (in_from2 downto in_downto2);
    o_Produkt       : out sfixed (out_from downto out_downto)
     );
end component;

component addierer_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
    out_from        : integer:=  10;
    out_downto      : integer:= -13
);
    Port (
    i_Clk           : in  STD_LOGIC;
    i_Reset         : in  STD_LOGIC;
    i_Start         : in  STD_LOGIC;
    o_Fertig        : out STD_LOGIC;
    i_Summand_1     : in  sfixed (in_from1 downto in_downto1);
    i_Summand_2     : in  sfixed (in_from2 downto in_downto2);
    o_Summe         : out sfixed (out_from downto out_downto)
     );
end component;

component SR_latch_sum_2 is
  Port ( 
  i_clk : in std_logic;
  i_S1  : in std_logic;
  i_S2  : in std_logic;
  o_Q   : out std_logic
  );
end component;
-- ##################################################################################################################################
-- signal declaration

-- Steuersignale 
signal r_fertig_sub_alpha           : STD_LOGIC; 
signal r_fertig_sub_beta            : STD_LOGIC; 
signal r_fertig_mult_alpha          : STD_LOGIC; 
signal r_fertig_mult_beta           : STD_LOGIC; 
signal r_fertig_multiplakationen    : STD_LOGIC; 

-- Signale der Subtraktion
signal r_I_ref_sub_I_WR_UN_alpha    : sfixed (10 downto -13); 
signal r_I_ref_sub_I_WR_UN_beta     : sfixed (10 downto -13); 


-- Signale der Multiplizierer 
signal r_Reglerkonstante          	: sfixed (Reglerconst_from downto Reglerconst_downto):= to_sfixed(11.1811479428440 ,Reglerconst_from,Reglerconst_downto);     --lqr 11.1811479428440
signal r_U_WR_UN_alpha              : sfixed (10 downto -13); 
signal r_U_WR_UN_beta               : sfixed (10 downto -13); 


begin
-- ################################################################################################
-- component instantiation
I_ref_minus_I_WR_alpha : subtrahierer_sf_generic 
Generic map(
    in_from1        =>  10, 
    in_downto1      => -13, 
    in_from2        =>  10, 
    in_downto2      => -13, 
    out_from        =>  10, 
    out_downto      => -13
)
    Port map (
    i_Clk           => i_Clk, 
    i_Reset         => i_Reset, 
    i_Start         => i_Start, 
    o_Fertig        => r_fertig_sub_alpha, 
    i_Minuend       => i_I_WR_ref_UN_alpha, 
    i_Subtrahend    => i_I_WR_UN_alpha, 
    o_Differenz     => r_I_ref_sub_I_WR_UN_alpha 
);

--Test_I_WR_alpha : addierer_sf_generic 
--Generic map(
--    in_from1        =>  10, 
--    in_downto1      => -13, 
--    in_from2        =>  10, 
--    in_downto2      => -13, 
--    out_from        =>  10, 
--    out_downto      => -13
--)
--    Port map (
--    i_Clk           => i_Clk, 
--    i_Reset         => i_Reset, 
--    i_Start         => i_Start, 
--    o_Fertig        => r_fertig_sub_alpha, 
--    i_Summand_1       => i_I_WR_ref_UN_alpha, 
--    i_Summand_2    => i_I_WR_UN_alpha, 
--    o_Summe     => r_I_ref_sub_I_WR_UN_alpha 
--);


I_ref_minus_I_WR_beta : subtrahierer_sf_generic 
Generic map(
    in_from1        =>  10, 
    in_downto1      => -13, 
    in_from2        =>  10, 
    in_downto2      => -13, 
    out_from        =>  10, 
    out_downto      => -13
)
    Port map (
    i_Clk           => i_Clk, 
    i_Reset         => i_Reset, 
    i_Start         => i_Start, 
    o_Fertig        => r_fertig_sub_beta, 
    i_Minuend       => i_I_WR_ref_UN_beta, 
    i_Subtrahend    => i_I_WR_UN_beta, 
    o_Differenz     => r_I_ref_sub_I_WR_UN_beta 
);

--Test_I_WR_beta : addierer_sf_generic 
--Generic map(
--    in_from1        =>  10, 
--    in_downto1      => -13, 
--    in_from2        =>  10, 
--    in_downto2      => -13, 
--    out_from        =>  10, 
--    out_downto      => -13
--)
--    Port map (
--    i_Clk           => i_Clk, 
--    i_Reset         => i_Reset, 
--    i_Start         => i_Start, 
--    o_Fertig        => r_fertig_sub_beta, 
--    i_Summand_1       => i_I_WR_ref_UN_beta, 
--    i_Summand_2    => i_I_WR_UN_beta, 
--    o_Summe     => r_I_ref_sub_I_WR_UN_beta 
--);



Multiplizierer_alpha : multiplizierer_of2_sf_generic 
Generic map(
    in_from1        =>  10, 
    in_downto1      => -13, 
    in_from2        => Reglerconst_from, 
    in_downto2      => Reglerconst_downto, 
    out_from        =>  10, 
    out_downto      => -13
)
    Port map (
    i_Clk           => i_Clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_sub_alpha, 
    o_Fertig        => r_fertig_mult_alpha, 
    i_Faktor1       => r_I_ref_sub_I_WR_UN_alpha, 
    i_Faktor2       => r_Reglerkonstante, 
    o_Produkt       => r_U_WR_UN_alpha 
);




Multiplizierer_beta : multiplizierer_of2_sf_generic 
Generic map(
    in_from1        =>  10, 
    in_downto1      => -13, 
    in_from2        =>  Reglerconst_from, 
    in_downto2      => Reglerconst_downto, 
    out_from        =>  10, 
    out_downto      => -13
)
    Port map (
    i_Clk           => i_Clk, 
    i_Reset         => i_Reset, 
    i_Start         => r_fertig_sub_beta, 
    o_Fertig        => r_fertig_mult_beta, 
    i_Faktor1       => r_I_ref_sub_I_WR_UN_beta, 
    i_Faktor2       => r_Reglerkonstante, 
    o_Produkt       => r_U_WR_UN_beta 
);

Fertig_sammlung : SR_latch_sum_2 
  Port map ( 
    i_clk     => i_Clk, 
    i_S1      => r_fertig_mult_alpha, 
    i_S2      => r_fertig_mult_beta, 
    o_Q       => r_fertig_multiplakationen 
  );

--# combinational assignments

r_Reglerkonstante <= i_k_Reglerkonstante; 

o_Fertig_Zustandsregler <= r_fertig_multiplakationen;
o_U_WR_UN_alpha     <= r_U_WR_UN_alpha; 
o_U_WR_UN_beta      <= r_U_WR_UN_beta; 

end Behavioral;
