----------------------------------------------------------------------------------
-- Company: RUB
-- Engineer: Nachtigall
-- 
-- Create Date: 24.02.2022 11:14:25
-- Design Name: 
-- Module Name: dq_Transformation - Structural
-- Project Name: DFIG_WK1_M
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity dq_Transformation is
Port(
	-- inputs
    i_clk							: in  STD_LOGIC;
    i_Reset							: in  STD_LOGIC;
    i_Start							: in  STD_LOGIC;
	i_th_m							: in sfixed ( 2 downto -21);	-- in [-pi,pi]
	i_I_RM_alpha					: in sfixed (10 downto -13);	-- Rotor-/Wechselrichterstrom
	i_I_RM_beta						: in sfixed (10 downto -13);
	i_I_S_alpha						: in sfixed (10 downto -13);	-- Statorstrom
	i_I_S_beta						: in sfixed (10 downto -13);
	i_U_RM_alpha					: in sfixed (10 downto -13);	-- Rotor-/WechselrichterSpannung
	i_U_RM_beta						: in sfixed (10 downto -13);
	i_U_S_alpha						: in sfixed (10 downto -13);	-- Statorspannung
	i_U_S_beta						: in sfixed (10 downto -13);
	i_U_N_alpha						: in sfixed (10 downto -13);	-- Netzspannung
	i_U_N_beta						: in sfixed (10 downto -13);
	-- outputs
	o_th_PsiN						: out sfixed ( 2 downto -21);
	o_chi_r							: out sfixed ( 2 downto -21);
	o_I_RM_d						: out sfixed (10 downto -13);
	o_I_RM_q						: out sfixed (10 downto -13);
	o_I_S_d							: out sfixed (10 downto -13);
	o_I_S_q							: out sfixed (10 downto -13);
	o_U_RM_d						: out sfixed (10 downto -13);
	o_U_RM_q						: out sfixed (10 downto -13);
	o_U_S_d							: out sfixed (10 downto -13);
	o_U_S_q							: out sfixed (10 downto -13);
	o_U_N_d							: out sfixed (10 downto -13);
	o_U_N_q							: out sfixed (10 downto -13);
	
	o_Fertig  						: out STD_LOGIC
);
end dq_Transformation;

-- To do:
-- Reihenfolge eines Transformationszyklus
-- 1. resize der Netzspannungsgrößen, da PLL in als Eingang 10 downto !-7! statt -13
-- 2. PLL zur berechnung des Transformationswinkels th_PsiN -- Winkel des Wirtuellen Netzflusses
-- 3. chi_r berechnen
-- 4. signale Transformieren

architecture Structural of dq_Transformation is

-- # componets #

COMPONENT adjust_size is
generic (
	in_sig_digits_left		: integer;
	in_sig_digits_right		: integer;
	out_sig_digits_left		: integer;
	out_sig_digits_right	: integer
);
Port (
	i_clk		: in  STD_LOGIC;
	i_Reset		: in  STD_LOGIC;
	i_Start		: in  STD_LOGIC;
	i_X			: in  sfixed ( in_sig_digits_left downto in_sig_digits_right );
	i_Y			: in  sfixed ( in_sig_digits_left downto in_sig_digits_right );
	o_x			: out sfixed (out_sig_digits_left downto out_sig_digits_right);
	o_y			: out sfixed (out_sig_digits_left downto out_sig_digits_right);
	o_Fertig	: out STD_LOGIC
);
end COMPONENT;


COMPONENT SVEPLL is
Port ( 
	i_Clk		: in  STD_LOGIC;				-- 100 MHz, da Regelungszyklus mit 20 us festgelegt ist!
	i_Reset		: in  STD_LOGIC; 
	i_Start		: in  STD_LOGIC;
	i_w_alpha	: in  sfixed (10 downto -7);
	i_w_beta	: in  sfixed (10 downto -7);
	o_theta		: out sfixed (2 downto -21);
	o_Fertig	: out STD_LOGIC
);
end COMPONENT;

COMPONENT compute_chi_r is
generic (
	p			: sfixed (3 downto 0)			-- Polpaarzahl
);
Port (
    i_clk   : in STD_LOGIC;              -- Clock
    i_Reset	: in STD_LOGIC; 
    i_Start	: in STD_LOGIC;
	i_th_Psi: in  sfixed ( 2 downto -21); -- in [-pi,pi]
    i_th_m  : in  sfixed ( 2 downto -21); -- in [-pi,pi]
    o_chi_r : out sfixed ( 2 downto -21); -- in [-pi,pi]
    o_fertig: out STD_LOGIC
);
end COMPONENT;

COMPONENT KS_Rotation is
Port ( 
	i_Clk     : in  STD_LOGIC;
	i_Reset   : in  STD_LOGIC;
	i_Start   : in  STD_LOGIC;
	i_X       : in  sfixed (10 downto -13);
	i_Y       : in  sfixed (10 downto -13);
	i_theta   : in  sfixed ( 2 downto -21); -- in [-pi,pi], Ableitung entscheidet über Rotationsrichtung?? << pruefen!
	o_A       : out sfixed (10 downto -13);
	o_B       : out sfixed (10 downto -13);
	o_Fertig  : out STD_LOGIC
  );
end COMPONENT;

-- # SIGNALE #
-- Entity Signale
signal r_Start			: STD_LOGIC := '0'; -- wird hier streng genommen nicht benoetigt
signal r_Fertig			: STD_LOGIC := '0';

-- # Winkel #
signal r_th_PsiN		: sfixed (2 downto -21) := (others => '0');
signal r_chi_r			: sfixed (2 downto -21) := (others => '0');

-- fertig Signale
signal r_fertig_PLL		: STD_LOGIC := '0';
signal r_fertig_cchi	: STD_LOGIC := '0';
signal r_fertig_rs  	: STD_LOGIC := '0';


signal r_U_N_alpha, r_U_N_beta	: sfixed (10 downto -7) := (others => '0');
-- KS_Rotation Signale
-- d-q
signal r_I_RM_d, r_I_RM_q 		: sfixed (10 downto -13) := (others => '0');
signal r_I_S_d , r_I_S_q 		: sfixed (10 downto -13) := (others => '0');
signal r_U_RM_d, r_U_RM_q 		: sfixed (10 downto -13) := (others => '0');
signal r_U_S_d , r_U_S_q 		: sfixed (10 downto -13) := (others => '0');
signal r_U_N_d , r_U_N_q 		: sfixed (10 downto -13) := (others => '0');

begin

-- # Instanzen #
adjSz: adjust_size
Generic map(
	in_sig_digits_left	=> 10,
	in_sig_digits_right	=> -13,
	out_sig_digits_left	=> 10,
	out_sig_digits_right=> -7
)
Port map(
	i_clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> i_Start,
	i_X			=> i_U_N_alpha,
	i_Y			=> i_U_N_beta,
	o_x			=> r_U_N_alpha,
	o_y			=> r_U_N_beta,
	o_Fertig	=> r_fertig_rs
);

PLL: SVEPLL
Port map(
    i_clk		=> i_clk,
    i_Reset		=> i_reset,
    i_Start		=> r_fertig_rs,
    i_w_alpha	=> r_U_N_alpha,
    i_w_beta	=> r_U_N_beta,
    o_theta		=> r_th_PsiN,
    o_Fertig	=> r_fertig_PLL
);

ChiR: compute_chi_r
Generic map ( p => to_sfixed(4,3,0)) -- p = 4
Port map(
	i_clk    	=> i_clk,
	i_Reset  	=> i_Reset,
	i_Start  	=> r_fertig_PLL,
	i_th_Psi 	=> r_th_PsiN,
	i_th_m   	=> i_th_m,
	o_chi_r  	=> r_chi_r,
	o_fertig 	=> r_fertig_cchi
 );
 
Rot_I_RM : KS_Rotation
Port map( 
	i_Clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> i_Start,
	i_X			=> i_I_RM_alpha,
	i_Y			=> i_I_RM_beta,
	i_theta		=> r_chi_r,
	o_A			=> r_I_RM_d,
	o_B			=> r_I_RM_q,
	o_Fertig	=> r_Fertig		-- beliebige andere Instanz moeglich, da zeitgleich fertig!
);

Rot_I_S : KS_Rotation
Port map( 
	i_Clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> i_Start,
	i_X			=> i_I_S_alpha,
	i_Y			=> i_I_S_beta,
	i_theta		=> r_th_PsiN,
	o_A			=> r_I_S_d,
	o_B			=> r_I_S_q,
	o_Fertig	=> open		-- beliebige andere Instanz moeglich, da zeitgleich fertig!
);

Rot_U_RM : KS_Rotation
Port map( 
	i_Clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> i_Start,
	i_X			=> i_U_RM_alpha,
	i_Y			=> i_U_RM_beta,
	i_theta		=> r_chi_r,
	o_A			=> r_U_RM_d,
	o_B			=> r_U_RM_q,
	o_Fertig	=> open		-- beliebige andere Instanz moeglich, da zeitgleich fertig!
);

Rot_U_S : KS_Rotation
Port map( 
	i_Clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> i_Start,
	i_X			=> i_U_S_alpha,
	i_Y			=> i_U_S_beta,
	i_theta		=> r_chi_r,
	o_A			=> r_U_S_d,
	o_B			=> r_U_S_q,
	o_Fertig	=> open		-- beliebige andere Instanz moeglich, da zeitgleich fertig!
);

Rot_U_N : KS_Rotation
Port map( 
	i_Clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> i_Start,
	i_X			=> i_U_N_alpha,
	i_Y			=> i_U_N_beta,
	i_theta		=> r_chi_r,
	o_A			=> r_U_N_d,
	o_B			=> r_U_N_q,
	o_Fertig	=> open		-- beliebige andere Instanz moeglich, da zeitgleich fertig!
);

-- # Kombinatorik #
o_Fertig	<= r_Fertig;
o_th_PsiN	<= r_th_PsiN;
o_chi_r		<= r_chi_r;
o_I_RM_d	<= r_I_RM_d;
o_I_RM_q	<= r_I_RM_q;
o_I_S_d		<= r_I_S_d;
o_I_S_q		<= r_I_S_q;
o_U_RM_d	<= r_U_RM_d;
o_U_RM_q	<= r_U_RM_q;
o_U_S_d		<= r_U_S_d;
o_U_S_q		<= r_U_S_q;
o_U_N_d		<= r_U_N_d;
o_U_N_q		<= r_U_N_q;

-- # Prozesse #

end Structural;