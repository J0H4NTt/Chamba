 ----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 27.02.2022 18:43:38
-- Design Name: 
-- Module Name: PI_Regler - Structural
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Der PI-Regler ist folgendermaßen aufgebaut:
-- Zunächst wird die Regelabweichung e_AWU integriert mithilfe es DI_Trapez_24_24_48
-- Anschließend wird die Regelabweichung e mit kp und der Ausgang mit ki multipliziert
-- Diese beiden Signale werden anschließend Addiert
--
-- zu den Generics:
-- in_from, in_downto:
-- Die Ranges der Regelabweichung e bzw. e_AWU können der Anwendung nach angepasst werden
-- out_from, out_downto 
-- Die Ranges der Sollwerte (Reglerausgang) müssen der Anwenudung nach angepasst werden
-- kp_from, kP_downto, kI_from, kI_downto
-- Auch die Ranges der Parameter müssen der Anwendung nach angepasst werden.
--
-- DI_from und DI_downto
-- ... geben die Range der Ausgänge des integrators an. Um den Anwender die größtmögliche
-- Freiheit zu geben, muss diese Range auch der Anwendung nach angepasst werden.
-- zu beachten dabei: Aus dem DI kommt kann ein 48 bit breites Signal kommen.
-- Vorgeschlagene Möglichkeiten der Rangeangabe:
-- 1. -----
-- DI_from		auf (out_from - ki_from + 1) , da nach der multiplikation mit ki der Ausgang um ki_from vorkommastellen ansteigt.
--											 Wenn die Ranges richtig eingestellt sind dürfte das Signal nicht über diesen Wert steigen
--											 + 1 Bit sicherheit
-- DI_downto	auf (out_from - ki_from - 47), da der DI ein 48 bit großes Signal ausgeben kann.
-- 2. -----
-- der Wert des Ausgangs wird maximal so groß, wie es die Sollwertbeschränkung vorgibt. 
-- Anschließend wird ohnehin nicht mehr integriert aufgrund des AWUs.
-- Daher kann man die sollwertbeschränkung auch durch ki Teilen und erhält den Wert der maximal nach dem DI auftritt.
-- DI_from		Die Range dementsprechend anpassen mit möglicherweise 1 - 2 Sicherheitsbits 
-- DI_downto 	Der gewünschten Genauigkeit anpassen	
--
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


entity PI_Regler is
Generic(
	In_from		: integer	:= 10;		-- Range der Regelabweichung
	In_downto	: integer	:= -13;
	Out_from	: integer	:= 10;		-- Range des Ausgangs des PI-Reglers
	Out_downto	: integer	:= -13;
	kP_from		: integer	:= 10;		-- Range des P-Anteils
	kP_downto	: integer	:= -13;
	kI_from		: integer	:= 10;		-- Range des I-Anteils
	kI_downto	: integer	:= -13;
	DI_from		: integer	:= 5;		-- nach Integration mit DI
	DI_downto	: integer	:= -43
);
Port (
	i_clk			: in STD_LOGIC;								-- Clock
	i_Start			: in STD_LOGIC;								-- Start
	i_Reset			: in STD_LOGIC;								-- Reset des PI-Reglers -- zurücksetzen des Integratorzustands
    i_Ts			: in  sfixed (0 downto -23); 				-- 24 bit Breit, 119 ns Aufloesung
	i_kp			: in  sfixed (kP_from downto kP_downto);	-- P-Anteil
	i_ki			: in  sfixed (kI_from downto kI_downto);	-- I-Anteil
    i_e				: in  sfixed (In_from downto In_downto);	-- Regelabweichung
	i_e_AWU			: in  sfixed (In_from downto In_downto);	-- Regelabweichung nach AWU für I-Anteil
	o_u				: out sfixed (Out_from downto Out_downto);	-- Sollwert nach PI-Regler
	o_Fertig		: out STD_LOGIC								-- Fertig Signal 
);
end PI_Regler;

architecture Structural of PI_Regler is

-- # Integrator #
component DI_Trapez_24_24_48 is
  Generic(
    L_I, R_I, L_O, R_O : integer
  );
  Port ( 
    i_Clk       : in  STD_LOGIC;
    i_Reset     : in  STD_LOGIC;
    i_Start     : in  STD_LOGIC;
    i_Ts        : in  sfixed (0 downto -23); -- 24 bit Breit, 119 ns Aufloesung
    i_Argument  : in  sfixed (L_I downto R_I);
    o_Integral  : out sfixed (L_O downto R_O);
    o_Fertig    : out STD_LOGIC
  );
end component;

-- # Produkt zum multiplizieren mit k_p und k_I #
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

-- # Addierer zum Addieren des P- und I-Anteils #
component addierer_sf_generic is
Generic(
    in_from1	: integer :=  10;
    in_downto1	: integer := -13;
    in_from2	: integer :=  10;
    in_downto2	: integer := -13;
	out_from	: integer :=  10;
	out_downto	: integer := -13
);
    Port (
    i_Clk     	: in  STD_LOGIC;
    i_Reset   	: in  STD_LOGIC;
    i_Start   	: in  STD_LOGIC;
    o_Fertig  	: out STD_LOGIC;
    i_Summand_1 : in  sfixed (in_from1 downto in_downto1);
    i_Summand_2 : in  sfixed (in_from2 downto in_downto2);
    o_Summe   	: out sfixed (out_from downto out_downto)
     );
end component;

-- # SIGNALE #
-- Entity
signal r_u			: sfixed (Out_from downto Out_downto)				:= (others => '0');				-- Ausgang PI-Regler
-- Product
signal r_u_p		: sfixed (Out_from downto Out_downto)				:= (others => '0');				-- Proportionalanteil	k_p * e
signal r_e_i		: sfixed (DI_from downto DI_downto)					:= (others => '0');				-- Integralanteil		Integral(i_e_AWU)


-- DI
signal r_u_i		: sfixed (Out_from downto Out_downto)				:= (others => '0');			-- sampling Time

-- add_sfixed

-- Fertig Signale	nur I-Strecke entscheidend, da um DI langsamer
signal r_Fertig_product, r_Fertig_DI, r_Fertig							: STD_LOGIC := '0';

begin

-- # components instantiation #

DI: DI_Trapez_24_24_48
Generic map(
	L_I			=> in_from,	   
	R_I			=> in_downto,	
	L_O			=> DI_from,
	R_O			=> DI_downto		
)
Port map( 
	i_Clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> i_Start,
	i_Ts		=> i_Ts,	
	i_Argument	=> i_e_AWU,
	o_Integral	=> r_e_i,
	o_Fertig	=> r_Fertig_DI
);

Prod_P : multiplizierer_of2_sf_generic
Generic map(
	in_from1			=> In_from,
	in_downto1			=> In_downto,
	in_from2			=> kP_from,
	in_downto2			=> kP_downto,
	out_from			=> Out_from,
	out_downto			=> Out_downto
)
Port map(
	i_clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> i_Start,
	o_Fertig			=> open,
	i_Faktor1			=> i_e,
	i_Faktor2			=> i_kp,
	o_Produkt			=> r_u_p
);

Prod_I : multiplizierer_of2_sf_generic
Generic map(
	in_from1			=> DI_from,
	in_downto1			=> DI_downto,
	in_from2			=> kI_from,
	in_downto2			=> kI_downto,
	out_from			=> out_from,
	out_downto			=> out_downto
)
Port map(
	i_clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> r_Fertig_DI,
	o_Fertig			=> r_Fertig_product,
	i_Faktor1			=> r_e_i,
	i_Faktor2			=> i_ki,
	o_Produkt			=> r_u_i
);


ADD: addierer_sf_generic
Generic map(
    in_from1	=> out_from,
    in_downto1	=> out_downto,
    in_from2	=> out_from,
    in_downto2	=> out_downto,
	out_from	=> out_from,
	out_downto	=> out_downto
)
Port map(
	i_Clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> r_Fertig_product,
	o_Fertig			=> r_Fertig,
	i_Summand_1			=> r_u_p,
	i_Summand_2			=> r_u_i,
	o_Summe   			=> r_u
);


-- # KOMBINATORIK #
-- outputs
o_u			<=	r_u;
o_Fertig	<=	r_Fertig;
end Structural;
