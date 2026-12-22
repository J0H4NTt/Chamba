 ----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Benedikt Spichartz 
-- 
-- Create Date: 01.04.2022 14:27:38
-- Design Name: 
-- Module Name: PI_Regler_Kleine_Reglerpar - Structural
-- Based on: PI_Regler - Structural
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
-- Description: 
-- 
-- Der PI-Regler ist folgendermaen aufgebaut:
-- Zunchst wird die Regelabweichung e_AWU integriert mithilfe es DI_Trapez_24_24_48
-- Anschlieend wird die Regelabweichung e mit kp und der Ausgang mit ki multipliziert
-- Diese beiden Signale werden anschlieend Addiert
--
-- zu den Generics:
-- in_from, in_downto:
-- Die Ranges der Regelabweichung e bzw. e_AWU knnen der Anwendung nach angepasst werden
-- out_from, out_downto 
-- Die Ranges der Sollwerte (Reglerausgang) mssen der Anwenudung nach angepasst werden
-- kp_from, kP_downto, kI_from, kI_downto
-- Auch die Ranges der Parameter mssen der Anwendung nach angepasst werden.
--
-- DI_from und DI_downto
-- ... geben die Range der Ausgnge des integrators an. Um den Anwender die grtmgliche
-- Freiheit zu geben, muss diese Range auch der Anwendung nach angepasst werden.
-- zu beachten dabei: Aus dem DI kommt kann ein 48 bit breites Signal kommen.
-- Vorgeschlagene Mglichkeiten der Rangeangabe:
-- 1. -----
-- DI_from		auf (out_from - ki_from + 1) , da nach der multiplikation mit ki der Ausgang um ki_from vorkommastellen ansteigt.
--											 Wenn die Ranges richtig eingestellt sind drfte das Signal nicht ber diesen Wert steigen
--											 + 1 Bit sicherheit
-- DI_downto	auf (out_from - ki_from - 47), da der DI ein 48 bit groes Signal ausgeben kann.
-- 2. -----
-- der Wert des Ausgangs wird maximal so gro, wie es die Sollwertbeschrnkung vorgibt. 
-- Anschlieend wird ohnehin nicht mehr integriert aufgrund des AWUs.
-- Daher kann man die sollwertbeschrnkung auch durch ki Teilen und erhlt den Wert der maximal nach dem DI auftritt.
-- DI_from		Die Range dementsprechend anpassen mit mglicherweise 1 - 2 Sicherheitsbits 
-- DI_downto 	Der gewnschten Genauigkeit anpassen	
--
--
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.01 - File Created
-- Revision 0.02 - B.Spichartz: Tausch zuerst Anwendung des Faktor k_I und dann der DI um Wertebereich des DI bei groen Eingngen e und kleinen Eingngen k_p und k_I optimal zu nutzen
-- Additional Comments:
-- 
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;


entity PI_Regler_Kleine_Reglerpar is
Generic(
	In_from		: integer	:= 20;		-- Range der Regelabweichung
	In_downto	: integer	:= -3;
	Vor_I_Reg_from : integer	:= 18;		-- Range vor I_Regler
	Vor_I_Reg_downto : integer	:= -5;		
	Out_from	: integer	:= 10;		-- Range des Ausgangs des PI-Reglers
	Out_downto	: integer	:= -13;
	kP_from		: integer	:= -9;		-- Range des P-Anteils
	kP_downto	: integer	:= -19;
	kI_from		: integer	:= -3;		-- Range des I-Anteils
	kI_downto	: integer	:= -13
	--DI_from		: integer	:= 5;		-- nach Integration mit DI
	--DI_downto	: integer	:= -43
);
Port (
	i_clk			: in STD_LOGIC;								-- Clock
	i_Start			: in STD_LOGIC;								-- Start
	i_Reset			: in STD_LOGIC;								-- Reset des PI-Reglers -- zurcksetzen des Integratorzustands
    i_Ts			: in  sfixed (0 downto -23); 				-- 24 bit Breit, 119 ns Aufloesung
	i_kp			: in  sfixed (kP_from downto kP_downto);	-- P-Anteil
	i_ki			: in  sfixed (kI_from downto kI_downto);	-- I-Anteil
    i_e				: in  sfixed (In_from downto In_downto);	-- Regelabweichung
	i_e_AWU			: in  sfixed (In_from downto In_downto);	-- Regelabweichung nach AWU fr I-Anteil
	o_u				: out sfixed (Out_from downto Out_downto);	-- Sollwert nach PI-Regler
	o_Fertig		: out STD_LOGIC								-- Fertig Signal 
);
end PI_Regler_Kleine_Reglerpar;

architecture Structural of PI_Regler_Kleine_Reglerpar is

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
signal r_e_i		: sfixed (Vor_I_Reg_from downto Vor_I_Reg_downto)			:= (others => '0');				-- Integralanteil		Integral(i_e_AWU)


-- DI
signal r_u_i		: sfixed (Out_from downto Out_downto)				:= (others => '0');			-- sampling Time

-- add_sfixed

-- Fertig Signale	nur I-Strecke entscheidend, da um DI langsamer
signal r_Fertig_product, r_Fertig_DI, r_Fertig							: STD_LOGIC := '0';

begin

-- # components instantiation #

DI: DI_Trapez_24_24_48
Generic map(
	L_I			=> Vor_I_Reg_from,	   
	R_I			=> Vor_I_Reg_downto,	
	L_O			=> Out_from,
	R_O			=> Out_downto		
)
Port map( 
	i_Clk		=> i_clk,
	i_Reset		=> i_Reset,
	i_Start		=> r_Fertig_product,
	i_Ts		=> i_Ts,	
	i_Argument	=> r_e_i,
	o_Integral	=> r_u_i,
	o_Fertig	=> r_Fertig_DI
);

Prod_I : multiplizierer_of2_sf_generic
Generic map(
	in_from1			=> In_from,
	in_downto1			=> In_downto,
	in_from2			=> kI_from,
	in_downto2			=> kI_downto,
	out_from			=> Vor_I_Reg_from,
	out_downto			=> Vor_I_Reg_downto
)
Port map(
	i_clk				=> i_clk,
	i_Reset				=> i_Reset,
	i_Start				=> i_Start,
	o_Fertig			=> r_Fertig_product,
	i_Faktor1			=> i_e_AWU,
	i_Faktor2			=> i_ki,
	o_Produkt			=> r_e_i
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
	i_Start				=> r_Fertig_DI,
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

