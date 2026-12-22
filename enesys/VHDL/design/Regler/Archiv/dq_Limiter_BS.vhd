----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Ch, modified: Vile Kipke, modified Maurice Nachtigall, Benedikt Spichartz
-- 
-- Create Date: 26.05.2017 12:08:45
-- Design Name: Reference limiter
-- Module Name: dq_Limiter - Behavioral
-- Project Name: PI state control
-- Target Devices: 
-- Tool Versions: 
-- Description: perform square root calculation and limitation of d and q componentes
-- Mit Zustandautomat:
-- (0) Start
-- 1. Werte Einlesen
-- 2. Werte fr Wurelbildung des Cordics aufbereiten (nachkommastellen werden abgeschnitten)
--	  r_validin wird gesetzt um Cordic zu Starten
-- 3. Warten bis Cordic fertig ist (r_validout = '1') 
--	  Erfolgt in NEXT_STATE_DECODE, da hier der Zustand anschlieend gewechselt wird.
-- 4. Ergebnisse des Cordics in INTEGER umwandeln
-- 5. r_dq_abs invertieren
-- 6. Limit checken und output signale wenn ntig begrenzen, lim_flag setzten
-- (7) Fertig
--
-- Dependencies: 
-- 
-- Revision:
-- Revision 0.03 - File Created
-- Additional Comments:
-- Update, 22.07.2017, Chhor:
-- Based on VK's implementation of sfixed the whole component is optimized and bugs are cleared. Not verified yet.
-- Update 06.03.2022, Nachtigall:
-- Zustandsautomat fr Start-, Fertig-Signale eingefhrt. Berechnungen und Abfolge dementsprechend angepasst
-- Update 12.04.2022, B. Spichartz
-- Anpassung der LUT-Tabelle um unabhaengige Anpassung der Begrenzung zu ermoeglichen
----------------------------------------------------------------------------------


library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;

use IEEE.NUMERIC_STD.ALL;


entity dq_Limiter_BS is
Generic (
	dq_from		: integer	:=  11;
	dq_downto	: integer	:= -13;
	out_from	: integer 	:= 10;
	out_downto	: integer 	:= -13
);
Port ( 
	i_clk		: in STD_LOGIC;
	i_Reset		: in  STD_LOGIC;
	i_Start		: in  STD_LOGIC; -- Start-Impuls (!), kein enable (welches dauerhaft high sein msste)
	i_d			: in sfixed (dq_from downto dq_downto);
	i_q			: in sfixed (dq_from downto dq_downto);
	i_limVal	: in integer range 0 to 1023;
	o_d_lim		: out sfixed (out_from downto out_downto);
	o_q_lim		: out sfixed (out_from downto out_downto);
	o_lim_flag	: out STD_LOGIC;
	o_Fertig	: out STD_LOGIC
);
end dq_Limiter_BS;

architecture Behavioral of dq_Limiter_BS is

-- ################################################################################################
-- component declaration

component CORDIC_sqrt is
	Port (
		aclk : in STD_LOGIC;
		s_axis_cartesian_tvalid : in STD_LOGIC;
		s_axis_cartesian_tdata : in STD_LOGIC_VECTOR(23 DOWNTO 0);
		m_axis_dout_tvalid : out STD_LOGIC;
		m_axis_dout_tdata : out STD_LOGIC_VECTOR(15 DOWNTO 0)
	);
end component;

-- ################################################################################################
-- signal declaration
signal r_i_d_sample_sf, r_i_q_sample_sf			: sfixed (dq_from downto dq_downto)		:= (others => '0');	-- speichern des s_fixed dq Werts 

signal r_limVal									: integer range 0 to 1023;									-- limit Value

signal r_d_sf, r_q_sf							: sfixed (out_from downto out_downto)	:= (others => '0');	-- Signal fr Ausgang
signal r_d2										: sfixed (22 downto -1)					:= (others => '0');
signal r_q2										: sfixed (22 downto -1)					:= (others => '0');

signal r_lim_flag								: STD_LOGIC								:= '0';						-- lim Flag
--signal r_dq_abs									: integer range 0 to 8191				:= 0;	-- Absolutwert nach CORDIC in Integer
signal r_dq_abs_ZEG : unsigned(13 downto 0) := (others => '0');
signal r_dq_abs : integer range 0 to 8191;

constant c_Index_max : integer := 521;
constant inv_from		: integer := -3;
constant inv_downto		: integer := -14;
signal r_index			: integer range 0 to c_Index_max;
signal r_division_LUT : sfixed(inv_from downto inv_downto);

-- Input width is 27 bit, output according to input width automatically set to 14 bit.
signal r_validin			: STD_LOGIC			:= '0';
signal r_validout			: STD_LOGIC			:= '0';
signal r_datain				: STD_LOGIC_VECTOR (23 downto 0) 	:= (others => '0');
signal r_dataout			: STD_LOGIC_VECTOR (15 downto 0) 	:= (others => '0');

signal r_radicand			: integer range 0 to 8388607		:= 0; -- 23 bit, equals 0 to 2^23-1			-- Quadrat fr eingang des CORDICs

--Pipelining
signal r_Eingang_Start, r_Fertig                    : STD_LOGIC := '0';										-- Start, Fertig Signale der Entity
-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_BILDE_QUADRAT,
                     S_ADDIERE,
                     S_CALC_ABS,
                     S_WARTE,
                     S_CONVERTE,
                     S_CHECK_LIMIT,
                     S_TEILEN_16,
                     S_STARTE_LOOKUP_TABLE,
                     S_CALCULATE_OUTPUTS,
                     S_FERTIG 
                    );
signal r_state, r_next_state : state_type   := S_WARTE_START;

begin

-- ################################################################################################
-- component instantiation
-- CORDIC core
sqrt : CORDIC_sqrt 
Port map(
	aclk						=> i_Clk,
	s_axis_cartesian_tvalid		=> r_validin,
	s_axis_cartesian_tdata		=> r_datain,
	m_axis_dout_tvalid			=> r_validout,
	m_axis_dout_tdata			=> r_dataout
);

-- ################################################################################################
-- signal assignment

-- input signals
r_limVal		<= i_limVal;

-- output signal
o_d_lim		<= r_d_sf;
o_q_lim		<= r_q_sf;
o_lim_flag	<= r_lim_flag;
    
-- ################################################################################################
-- # KOMBINATORIK #
o_Fertig <= r_Fertig; -- fertig-Signal 
    
-- ################################################################################################
-- process

SYNC_PROZESS : process (i_clk)
begin
	if rising_edge(i_clk) then
		if i_Reset = '1' then
			r_state			<= S_WARTE_START; -- reset aktiv => in "Warte auf Start" versetzen
			r_Eingang_Start	<= '0';
		else
			r_state			<= r_next_state; -- nchsten Zustand setzen
			r_Eingang_Start	<= i_Start; -- Start-Signal weiterleiten
		end if;
	end if;
end process;

NEXT_STATE_DECODE : process(r_state, r_Eingang_Start, r_validout) -- Zustandsautomaten steuern
begin
	case (r_state) is
		when S_WARTE_START => -- wenn auf Start wartend
			if r_Eingang_Start = '1' then -- wenn Start-Signal kommt
				r_next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE; -- Zustand S_LOKALE_SPEICHERUNG_EINGAENGE setzen
			else
				r_next_state <= S_WARTE_START; -- sonst in S_WARTE_START bleiben
			end if;
			
		when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				r_next_state	<= S_BILDE_QUADRAT;
		
		when S_BILDE_QUADRAT =>
				r_next_state	<= S_ADDIERE;
		
		when S_ADDIERE =>
				r_next_state	<= S_CALC_ABS;
			
		when S_CALC_ABS =>
				r_next_state	<= S_WARTE;
				
		when S_WARTE =>
			if (r_validout = '1') then
				r_next_state	<= S_CONVERTE; -- warten bis cordic fertig ist die Wurzel zu bilden
		    else
		        r_next_state	<= S_WARTE;
			end if;
			
		when S_CONVERTE =>
				r_next_state	<= S_TEILEN_16;
			
		when S_TEILEN_16 =>
		    r_next_state <= S_STARTE_LOOKUP_TABLE;
		    
		when S_STARTE_LOOKUP_TABLE =>
		    r_next_state <= S_CHECK_LIMIT;
		    
		when S_CHECK_LIMIT =>
		    r_next_state <= S_CALCULATE_OUTPUTS;
			
		when S_CALCULATE_OUTPUTS => 
			r_next_state <= S_FERTIG;

		when S_FERTIG =>
			if r_Eingang_Start = '0' then -- wenn Start-Signal mittlerweile auf 0 ist => S_WARTE_START
				r_next_state	<= S_WARTE_START; 
			else
				r_next_state	<= S_FERTIG; -- wenn Start-Signal noch HIGH ist => in S_FERTIG bleiben
			end if;
		
	end case;
end process;

tasks : process(i_clk) -- zustandsabhngige tasks
begin
if rising_edge(i_clk) then
	case (r_state) is
	   when S_LOKALE_SPEICHERUNG_EINGAENGE =>
				r_i_d_sample_sf <= i_d;
				r_i_q_sample_sf <= i_q;
				
	   when S_BILDE_QUADRAT =>	
				r_d2	<= resize(r_i_d_sample_sf * r_i_d_sample_sf,r_d2);
				r_q2	<= resize(r_i_q_sample_sf * r_i_q_sample_sf,r_q2);
				
		when S_ADDIERE =>
				r_radicand <= to_integer(r_d2 + r_q2);
		
		when S_CALC_ABS =>
				-- generate input data to sqrt CORDIC
				r_datain <= std_logic_vector("0" & to_unsigned(r_radicand,23)); -- needs to be 32 bit for some reason
				r_validin <= '1';	
															-- cordic_sqrt		
		when S_WARTE =>
				r_validin <= '0';												-- cordic_sqrt
				
		when S_CONVERTE =>
				r_dq_abs_ZEG<= unsigned(r_dataout(13 downto 0)); -- convert std_logic_vector to integer
		
		when S_TEILEN_16 =>
		      r_index <= to_integer(r_dq_abs_ZEG(13 downto 2)); --Teilen durch 4	
		      r_dq_abs <= to_integer(r_dq_abs_ZEG);
		
		when S_CHECK_LIMIT =>
	        if (r_dq_abs > r_limVal) then 	
				r_lim_flag <= '1';
			else
				r_lim_flag <= '0';
			end if;
		
		when S_CALCULATE_OUTPUTS =>
			if (r_lim_flag = '1') then 
				r_d_sf <= resize(r_i_d_sample_sf * to_sfixed(r_limVal,10,0) * r_division_LUT, r_d_sf);
				r_q_sf <= resize(r_i_q_sample_sf * to_sfixed(r_limVal,10,0) * r_division_LUT, r_q_sf);
			else -- not limiting
				r_d_sf <= resize(r_i_d_sample_sf,r_d_sf);
				r_q_sf <= resize(r_i_q_sample_sf,r_q_sf);
			end if;
				
		when S_FERTIG =>
			r_Fertig <= '1';
			
		when others =>
			r_Fertig <= '0';
		
	end case;
end if;
end process;

Lookup_Table : process(i_clk) -- r_Faktor = 1/(U_ZK'/2) wobei U_ZK'=U_ZK/16 eingesetzt wird
begin
if rising_edge(i_clk) then
    if (r_state = S_STARTE_LOOKUP_TABLE) then
        case(r_index) is
            when 0  =>  r_division_LUT <= to_sfixed(0, inv_from, inv_downto);
            when 1  =>  r_division_LUT <= to_sfixed(0.25000000, -3, -14);
            when 2  =>  r_division_LUT <= to_sfixed(0.12500000, -3, -14);
            when 3  =>  r_division_LUT <= to_sfixed(0.08333333, -3, -14);
            when 4  =>  r_division_LUT <= to_sfixed(0.06250000, -3, -14);
            when 5  =>  r_division_LUT <= to_sfixed(0.05000000, -3, -14);
            when 6  =>  r_division_LUT <= to_sfixed(0.04166667, -3, -14);
            when 7  =>  r_division_LUT <= to_sfixed(0.03571429, -3, -14);
            when 8  =>  r_division_LUT <= to_sfixed(0.03125000, -3, -14);
            when 9  =>  r_division_LUT <= to_sfixed(0.02777778, -3, -14);
            when 10  =>  r_division_LUT <= to_sfixed(0.02500000, -3, -14);
            when 11  =>  r_division_LUT <= to_sfixed(0.02272727, -3, -14);
            when 12  =>  r_division_LUT <= to_sfixed(0.02083333, -3, -14);
            when 13  =>  r_division_LUT <= to_sfixed(0.01923077, -3, -14);
            when 14  =>  r_division_LUT <= to_sfixed(0.01785714, -3, -14);
            when 15  =>  r_division_LUT <= to_sfixed(0.01666667, -3, -14);
            when 16  =>  r_division_LUT <= to_sfixed(0.01562500, -3, -14);
            when 17  =>  r_division_LUT <= to_sfixed(0.01470588, -3, -14);
            when 18  =>  r_division_LUT <= to_sfixed(0.01388889, -3, -14);
            when 19  =>  r_division_LUT <= to_sfixed(0.01315789, -3, -14);
            when 20  =>  r_division_LUT <= to_sfixed(0.01250000, -3, -14);
            when 21  =>  r_division_LUT <= to_sfixed(0.01190476, -3, -14);
            when 22  =>  r_division_LUT <= to_sfixed(0.01136364, -3, -14);
            when 23  =>  r_division_LUT <= to_sfixed(0.01086957, -3, -14);
            when 24  =>  r_division_LUT <= to_sfixed(0.01041667, -3, -14);
            when 25  =>  r_division_LUT <= to_sfixed(0.01000000, -3, -14);
            when 26  =>  r_division_LUT <= to_sfixed(0.00961538, -3, -14);
            when 27  =>  r_division_LUT <= to_sfixed(0.00925926, -3, -14);
            when 28  =>  r_division_LUT <= to_sfixed(0.00892857, -3, -14);
            when 29  =>  r_division_LUT <= to_sfixed(0.00862069, -3, -14);
            when 30  =>  r_division_LUT <= to_sfixed(0.00833333, -3, -14);
            when 31  =>  r_division_LUT <= to_sfixed(0.00806452, -3, -14);
            when 32  =>  r_division_LUT <= to_sfixed(0.00781250, -3, -14);
            when 33  =>  r_division_LUT <= to_sfixed(0.00757576, -3, -14);
            when 34  =>  r_division_LUT <= to_sfixed(0.00735294, -3, -14);
            when 35  =>  r_division_LUT <= to_sfixed(0.00714286, -3, -14);
            when 36  =>  r_division_LUT <= to_sfixed(0.00694444, -3, -14);
            when 37  =>  r_division_LUT <= to_sfixed(0.00675676, -3, -14);
            when 38  =>  r_division_LUT <= to_sfixed(0.00657895, -3, -14);
            when 39  =>  r_division_LUT <= to_sfixed(0.00641026, -3, -14);
            when 40  =>  r_division_LUT <= to_sfixed(0.00625000, -3, -14);
            when 41  =>  r_division_LUT <= to_sfixed(0.00609756, -3, -14);
            when 42  =>  r_division_LUT <= to_sfixed(0.00595238, -3, -14);
            when 43  =>  r_division_LUT <= to_sfixed(0.00581395, -3, -14);
            when 44  =>  r_division_LUT <= to_sfixed(0.00568182, -3, -14);
            when 45  =>  r_division_LUT <= to_sfixed(0.00555556, -3, -14);
            when 46  =>  r_division_LUT <= to_sfixed(0.00543478, -3, -14);
            when 47  =>  r_division_LUT <= to_sfixed(0.00531915, -3, -14);
            when 48  =>  r_division_LUT <= to_sfixed(0.00520833, -3, -14);
            when 49  =>  r_division_LUT <= to_sfixed(0.00510204, -3, -14);
            when 50  =>  r_division_LUT <= to_sfixed(0.00500000, -3, -14);
            when 51  =>  r_division_LUT <= to_sfixed(0.00490196, -3, -14);
            when 52  =>  r_division_LUT <= to_sfixed(0.00480769, -3, -14);
            when 53  =>  r_division_LUT <= to_sfixed(0.00471698, -3, -14);
            when 54  =>  r_division_LUT <= to_sfixed(0.00462963, -3, -14);
            when 55  =>  r_division_LUT <= to_sfixed(0.00454545, -3, -14);
            when 56  =>  r_division_LUT <= to_sfixed(0.00446429, -3, -14);
            when 57  =>  r_division_LUT <= to_sfixed(0.00438596, -3, -14);
            when 58  =>  r_division_LUT <= to_sfixed(0.00431034, -3, -14);
            when 59  =>  r_division_LUT <= to_sfixed(0.00423729, -3, -14);
            when 60  =>  r_division_LUT <= to_sfixed(0.00416667, -3, -14);
            when 61  =>  r_division_LUT <= to_sfixed(0.00409836, -3, -14);
            when 62  =>  r_division_LUT <= to_sfixed(0.00403226, -3, -14);
            when 63  =>  r_division_LUT <= to_sfixed(0.00396825, -3, -14);
            when 64  =>  r_division_LUT <= to_sfixed(0.00390625, -3, -14);
            when 65  =>  r_division_LUT <= to_sfixed(0.00384615, -3, -14);
            when 66  =>  r_division_LUT <= to_sfixed(0.00378788, -3, -14);
            when 67  =>  r_division_LUT <= to_sfixed(0.00373134, -3, -14);
            when 68  =>  r_division_LUT <= to_sfixed(0.00367647, -3, -14);
            when 69  =>  r_division_LUT <= to_sfixed(0.00362319, -3, -14);
            when 70  =>  r_division_LUT <= to_sfixed(0.00357143, -3, -14);
            when 71  =>  r_division_LUT <= to_sfixed(0.00352113, -3, -14);
            when 72  =>  r_division_LUT <= to_sfixed(0.00347222, -3, -14);
            when 73  =>  r_division_LUT <= to_sfixed(0.00342466, -3, -14);
            when 74  =>  r_division_LUT <= to_sfixed(0.00337838, -3, -14);
            when 75  =>  r_division_LUT <= to_sfixed(0.00333333, -3, -14);
            when 76  =>  r_division_LUT <= to_sfixed(0.00328947, -3, -14);
            when 77  =>  r_division_LUT <= to_sfixed(0.00324675, -3, -14);
            when 78  =>  r_division_LUT <= to_sfixed(0.00320513, -3, -14);
            when 79  =>  r_division_LUT <= to_sfixed(0.00316456, -3, -14);
            when 80  =>  r_division_LUT <= to_sfixed(0.00312500, -3, -14);
            when 81  =>  r_division_LUT <= to_sfixed(0.00308642, -3, -14);
            when 82  =>  r_division_LUT <= to_sfixed(0.00304878, -3, -14);
            when 83  =>  r_division_LUT <= to_sfixed(0.00301205, -3, -14);
            when 84  =>  r_division_LUT <= to_sfixed(0.00297619, -3, -14);
            when 85  =>  r_division_LUT <= to_sfixed(0.00294118, -3, -14);
            when 86  =>  r_division_LUT <= to_sfixed(0.00290698, -3, -14);
            when 87  =>  r_division_LUT <= to_sfixed(0.00287356, -3, -14);
            when 88  =>  r_division_LUT <= to_sfixed(0.00284091, -3, -14);
            when 89  =>  r_division_LUT <= to_sfixed(0.00280899, -3, -14);
            when 90  =>  r_division_LUT <= to_sfixed(0.00277778, -3, -14);
            when 91  =>  r_division_LUT <= to_sfixed(0.00274725, -3, -14);
            when 92  =>  r_division_LUT <= to_sfixed(0.00271739, -3, -14);
            when 93  =>  r_division_LUT <= to_sfixed(0.00268817, -3, -14);
            when 94  =>  r_division_LUT <= to_sfixed(0.00265957, -3, -14);
            when 95  =>  r_division_LUT <= to_sfixed(0.00263158, -3, -14);
            when 96  =>  r_division_LUT <= to_sfixed(0.00260417, -3, -14);
            when 97  =>  r_division_LUT <= to_sfixed(0.00257732, -3, -14);
            when 98  =>  r_division_LUT <= to_sfixed(0.00255102, -3, -14);
            when 99  =>  r_division_LUT <= to_sfixed(0.00252525, -3, -14);
            when 100  =>  r_division_LUT <= to_sfixed(0.00250000, -3, -14);
            when 101  =>  r_division_LUT <= to_sfixed(0.00247525, -3, -14);
            when 102  =>  r_division_LUT <= to_sfixed(0.00245098, -3, -14);
            when 103  =>  r_division_LUT <= to_sfixed(0.00242718, -3, -14);
            when 104  =>  r_division_LUT <= to_sfixed(0.00240385, -3, -14);
            when 105  =>  r_division_LUT <= to_sfixed(0.00238095, -3, -14);
            when 106  =>  r_division_LUT <= to_sfixed(0.00235849, -3, -14);
            when 107  =>  r_division_LUT <= to_sfixed(0.00233645, -3, -14);
            when 108  =>  r_division_LUT <= to_sfixed(0.00231481, -3, -14);
            when 109  =>  r_division_LUT <= to_sfixed(0.00229358, -3, -14);
            when 110  =>  r_division_LUT <= to_sfixed(0.00227273, -3, -14);
            when 111  =>  r_division_LUT <= to_sfixed(0.00225225, -3, -14);
            when 112  =>  r_division_LUT <= to_sfixed(0.00223214, -3, -14);
            when 113  =>  r_division_LUT <= to_sfixed(0.00221239, -3, -14);
            when 114  =>  r_division_LUT <= to_sfixed(0.00219298, -3, -14);
            when 115  =>  r_division_LUT <= to_sfixed(0.00217391, -3, -14);
            when 116  =>  r_division_LUT <= to_sfixed(0.00215517, -3, -14);
            when 117  =>  r_division_LUT <= to_sfixed(0.00213675, -3, -14);
            when 118  =>  r_division_LUT <= to_sfixed(0.00211864, -3, -14);
            when 119  =>  r_division_LUT <= to_sfixed(0.00210084, -3, -14);
            when 120  =>  r_division_LUT <= to_sfixed(0.00208333, -3, -14);
            when 121  =>  r_division_LUT <= to_sfixed(0.00206612, -3, -14);
            when 122  =>  r_division_LUT <= to_sfixed(0.00204918, -3, -14);
            when 123  =>  r_division_LUT <= to_sfixed(0.00203252, -3, -14);
            when 124  =>  r_division_LUT <= to_sfixed(0.00201613, -3, -14);
            when 125  =>  r_division_LUT <= to_sfixed(0.00200000, -3, -14);
            when 126  =>  r_division_LUT <= to_sfixed(0.00198413, -3, -14);
            when 127  =>  r_division_LUT <= to_sfixed(0.00196850, -3, -14);
            when 128  =>  r_division_LUT <= to_sfixed(0.00195313, -3, -14);
            when 129  =>  r_division_LUT <= to_sfixed(0.00193798, -3, -14);
            when 130  =>  r_division_LUT <= to_sfixed(0.00192308, -3, -14);
            when 131  =>  r_division_LUT <= to_sfixed(0.00190840, -3, -14);
            when 132  =>  r_division_LUT <= to_sfixed(0.00189394, -3, -14);
            when 133  =>  r_division_LUT <= to_sfixed(0.00187970, -3, -14);
            when 134  =>  r_division_LUT <= to_sfixed(0.00186567, -3, -14);
            when 135  =>  r_division_LUT <= to_sfixed(0.00185185, -3, -14);
            when 136  =>  r_division_LUT <= to_sfixed(0.00183824, -3, -14);
            when 137  =>  r_division_LUT <= to_sfixed(0.00182482, -3, -14);
            when 138  =>  r_division_LUT <= to_sfixed(0.00181159, -3, -14);
            when 139  =>  r_division_LUT <= to_sfixed(0.00179856, -3, -14);
            when 140  =>  r_division_LUT <= to_sfixed(0.00178571, -3, -14);
            when 141  =>  r_division_LUT <= to_sfixed(0.00177305, -3, -14);
            when 142  =>  r_division_LUT <= to_sfixed(0.00176056, -3, -14);
            when 143  =>  r_division_LUT <= to_sfixed(0.00174825, -3, -14);
            when 144  =>  r_division_LUT <= to_sfixed(0.00173611, -3, -14);
            when 145  =>  r_division_LUT <= to_sfixed(0.00172414, -3, -14);
            when 146  =>  r_division_LUT <= to_sfixed(0.00171233, -3, -14);
            when 147  =>  r_division_LUT <= to_sfixed(0.00170068, -3, -14);
            when 148  =>  r_division_LUT <= to_sfixed(0.00168919, -3, -14);
            when 149  =>  r_division_LUT <= to_sfixed(0.00167785, -3, -14);
            when 150  =>  r_division_LUT <= to_sfixed(0.00166667, -3, -14);
            when 151  =>  r_division_LUT <= to_sfixed(0.00165563, -3, -14);
            when 152  =>  r_division_LUT <= to_sfixed(0.00164474, -3, -14);
            when 153  =>  r_division_LUT <= to_sfixed(0.00163399, -3, -14);
            when 154  =>  r_division_LUT <= to_sfixed(0.00162338, -3, -14);
            when 155  =>  r_division_LUT <= to_sfixed(0.00161290, -3, -14);
            when 156  =>  r_division_LUT <= to_sfixed(0.00160256, -3, -14);
            when 157  =>  r_division_LUT <= to_sfixed(0.00159236, -3, -14);
            when 158  =>  r_division_LUT <= to_sfixed(0.00158228, -3, -14);
            when 159  =>  r_division_LUT <= to_sfixed(0.00157233, -3, -14);
            when 160  =>  r_division_LUT <= to_sfixed(0.00156250, -3, -14);
            when 161  =>  r_division_LUT <= to_sfixed(0.00155280, -3, -14);
            when 162  =>  r_division_LUT <= to_sfixed(0.00154321, -3, -14);
            when 163  =>  r_division_LUT <= to_sfixed(0.00153374, -3, -14);
            when 164  =>  r_division_LUT <= to_sfixed(0.00152439, -3, -14);
            when 165  =>  r_division_LUT <= to_sfixed(0.00151515, -3, -14);
            when 166  =>  r_division_LUT <= to_sfixed(0.00150602, -3, -14);
            when 167  =>  r_division_LUT <= to_sfixed(0.00149701, -3, -14);
            when 168  =>  r_division_LUT <= to_sfixed(0.00148810, -3, -14);
            when 169  =>  r_division_LUT <= to_sfixed(0.00147929, -3, -14);
            when 170  =>  r_division_LUT <= to_sfixed(0.00147059, -3, -14);
            when 171  =>  r_division_LUT <= to_sfixed(0.00146199, -3, -14);
            when 172  =>  r_division_LUT <= to_sfixed(0.00145349, -3, -14);
            when 173  =>  r_division_LUT <= to_sfixed(0.00144509, -3, -14);
            when 174  =>  r_division_LUT <= to_sfixed(0.00143678, -3, -14);
            when 175  =>  r_division_LUT <= to_sfixed(0.00142857, -3, -14);
            when 176  =>  r_division_LUT <= to_sfixed(0.00142045, -3, -14);
            when 177  =>  r_division_LUT <= to_sfixed(0.00141243, -3, -14);
            when 178  =>  r_division_LUT <= to_sfixed(0.00140449, -3, -14);
            when 179  =>  r_division_LUT <= to_sfixed(0.00139665, -3, -14);
            when 180  =>  r_division_LUT <= to_sfixed(0.00138889, -3, -14);
            when 181  =>  r_division_LUT <= to_sfixed(0.00138122, -3, -14);
            when 182  =>  r_division_LUT <= to_sfixed(0.00137363, -3, -14);
            when 183  =>  r_division_LUT <= to_sfixed(0.00136612, -3, -14);
            when 184  =>  r_division_LUT <= to_sfixed(0.00135870, -3, -14);
            when 185  =>  r_division_LUT <= to_sfixed(0.00135135, -3, -14);
            when 186  =>  r_division_LUT <= to_sfixed(0.00134409, -3, -14);
            when 187  =>  r_division_LUT <= to_sfixed(0.00133690, -3, -14);
            when 188  =>  r_division_LUT <= to_sfixed(0.00132979, -3, -14);
            when 189  =>  r_division_LUT <= to_sfixed(0.00132275, -3, -14);
            when 190  =>  r_division_LUT <= to_sfixed(0.00131579, -3, -14);
            when 191  =>  r_division_LUT <= to_sfixed(0.00130890, -3, -14);
            when 192  =>  r_division_LUT <= to_sfixed(0.00130208, -3, -14);
            when 193  =>  r_division_LUT <= to_sfixed(0.00129534, -3, -14);
            when 194  =>  r_division_LUT <= to_sfixed(0.00128866, -3, -14);
            when 195  =>  r_division_LUT <= to_sfixed(0.00128205, -3, -14);
            when 196  =>  r_division_LUT <= to_sfixed(0.00127551, -3, -14);
            when 197  =>  r_division_LUT <= to_sfixed(0.00126904, -3, -14);
            when 198  =>  r_division_LUT <= to_sfixed(0.00126263, -3, -14);
            when 199  =>  r_division_LUT <= to_sfixed(0.00125628, -3, -14);
            when 200  =>  r_division_LUT <= to_sfixed(0.00125000, -3, -14);
            when 201  =>  r_division_LUT <= to_sfixed(0.00124378, -3, -14);
            when 202  =>  r_division_LUT <= to_sfixed(0.00123762, -3, -14);
            when 203  =>  r_division_LUT <= to_sfixed(0.00123153, -3, -14);
            when 204  =>  r_division_LUT <= to_sfixed(0.00122549, -3, -14);
            when 205  =>  r_division_LUT <= to_sfixed(0.00121951, -3, -14);
            when 206  =>  r_division_LUT <= to_sfixed(0.00121359, -3, -14);
            when 207  =>  r_division_LUT <= to_sfixed(0.00120773, -3, -14);
            when 208  =>  r_division_LUT <= to_sfixed(0.00120192, -3, -14);
            when 209  =>  r_division_LUT <= to_sfixed(0.00119617, -3, -14);
            when 210  =>  r_division_LUT <= to_sfixed(0.00119048, -3, -14);
            when 211  =>  r_division_LUT <= to_sfixed(0.00118483, -3, -14);
            when 212  =>  r_division_LUT <= to_sfixed(0.00117925, -3, -14);
            when 213  =>  r_division_LUT <= to_sfixed(0.00117371, -3, -14);
            when 214  =>  r_division_LUT <= to_sfixed(0.00116822, -3, -14);
            when 215  =>  r_division_LUT <= to_sfixed(0.00116279, -3, -14);
            when 216  =>  r_division_LUT <= to_sfixed(0.00115741, -3, -14);
            when 217  =>  r_division_LUT <= to_sfixed(0.00115207, -3, -14);
            when 218  =>  r_division_LUT <= to_sfixed(0.00114679, -3, -14);
            when 219  =>  r_division_LUT <= to_sfixed(0.00114155, -3, -14);
            when 220  =>  r_division_LUT <= to_sfixed(0.00113636, -3, -14);
            when 221  =>  r_division_LUT <= to_sfixed(0.00113122, -3, -14);
            when 222  =>  r_division_LUT <= to_sfixed(0.00112613, -3, -14);
            when 223  =>  r_division_LUT <= to_sfixed(0.00112108, -3, -14);
            when 224  =>  r_division_LUT <= to_sfixed(0.00111607, -3, -14);
            when 225  =>  r_division_LUT <= to_sfixed(0.00111111, -3, -14);
            when 226  =>  r_division_LUT <= to_sfixed(0.00110619, -3, -14);
            when 227  =>  r_division_LUT <= to_sfixed(0.00110132, -3, -14);
            when 228  =>  r_division_LUT <= to_sfixed(0.00109649, -3, -14);
            when 229  =>  r_division_LUT <= to_sfixed(0.00109170, -3, -14);
            when 230  =>  r_division_LUT <= to_sfixed(0.00108696, -3, -14);
            when 231  =>  r_division_LUT <= to_sfixed(0.00108225, -3, -14);
            when 232  =>  r_division_LUT <= to_sfixed(0.00107759, -3, -14);
            when 233  =>  r_division_LUT <= to_sfixed(0.00107296, -3, -14);
            when 234  =>  r_division_LUT <= to_sfixed(0.00106838, -3, -14);
            when 235  =>  r_division_LUT <= to_sfixed(0.00106383, -3, -14);
            when 236  =>  r_division_LUT <= to_sfixed(0.00105932, -3, -14);
            when 237  =>  r_division_LUT <= to_sfixed(0.00105485, -3, -14);
            when 238  =>  r_division_LUT <= to_sfixed(0.00105042, -3, -14);
            when 239  =>  r_division_LUT <= to_sfixed(0.00104603, -3, -14);
            when 240  =>  r_division_LUT <= to_sfixed(0.00104167, -3, -14);
            when 241  =>  r_division_LUT <= to_sfixed(0.00103734, -3, -14);
            when 242  =>  r_division_LUT <= to_sfixed(0.00103306, -3, -14);
            when 243  =>  r_division_LUT <= to_sfixed(0.00102881, -3, -14);
            when 244  =>  r_division_LUT <= to_sfixed(0.00102459, -3, -14);
            when 245  =>  r_division_LUT <= to_sfixed(0.00102041, -3, -14);
            when 246  =>  r_division_LUT <= to_sfixed(0.00101626, -3, -14);
            when 247  =>  r_division_LUT <= to_sfixed(0.00101215, -3, -14);
            when 248  =>  r_division_LUT <= to_sfixed(0.00100806, -3, -14);
            when 249  =>  r_division_LUT <= to_sfixed(0.00100402, -3, -14);
            when 250  =>  r_division_LUT <= to_sfixed(0.00100000, -3, -14);
            when 251  =>  r_division_LUT <= to_sfixed(0.00099602, -3, -14);
            when 252  =>  r_division_LUT <= to_sfixed(0.00099206, -3, -14);
            when 253  =>  r_division_LUT <= to_sfixed(0.00098814, -3, -14);
            when 254  =>  r_division_LUT <= to_sfixed(0.00098425, -3, -14);
            when 255  =>  r_division_LUT <= to_sfixed(0.00098039, -3, -14);
            when 256  =>  r_division_LUT <= to_sfixed(0.00097656, -3, -14);
            when 257  =>  r_division_LUT <= to_sfixed(0.00097276, -3, -14);
            when 258  =>  r_division_LUT <= to_sfixed(0.00096899, -3, -14);
            when 259  =>  r_division_LUT <= to_sfixed(0.00096525, -3, -14);
            when 260  =>  r_division_LUT <= to_sfixed(0.00096154, -3, -14);
            when 261  =>  r_division_LUT <= to_sfixed(0.00095785, -3, -14);
            when 262  =>  r_division_LUT <= to_sfixed(0.00095420, -3, -14);
            when 263  =>  r_division_LUT <= to_sfixed(0.00095057, -3, -14);
            when 264  =>  r_division_LUT <= to_sfixed(0.00094697, -3, -14);
            when 265  =>  r_division_LUT <= to_sfixed(0.00094340, -3, -14);
            when 266  =>  r_division_LUT <= to_sfixed(0.00093985, -3, -14);
            when 267  =>  r_division_LUT <= to_sfixed(0.00093633, -3, -14);
            when 268  =>  r_division_LUT <= to_sfixed(0.00093284, -3, -14);
            when 269  =>  r_division_LUT <= to_sfixed(0.00092937, -3, -14);
            when 270  =>  r_division_LUT <= to_sfixed(0.00092593, -3, -14);
            when 271  =>  r_division_LUT <= to_sfixed(0.00092251, -3, -14);
            when 272  =>  r_division_LUT <= to_sfixed(0.00091912, -3, -14);
            when 273  =>  r_division_LUT <= to_sfixed(0.00091575, -3, -14);
            when 274  =>  r_division_LUT <= to_sfixed(0.00091241, -3, -14);
            when 275  =>  r_division_LUT <= to_sfixed(0.00090909, -3, -14);
            when 276  =>  r_division_LUT <= to_sfixed(0.00090580, -3, -14);
            when 277  =>  r_division_LUT <= to_sfixed(0.00090253, -3, -14);
            when 278  =>  r_division_LUT <= to_sfixed(0.00089928, -3, -14);
            when 279  =>  r_division_LUT <= to_sfixed(0.00089606, -3, -14);
            when 280  =>  r_division_LUT <= to_sfixed(0.00089286, -3, -14);
            when 281  =>  r_division_LUT <= to_sfixed(0.00088968, -3, -14);
            when 282  =>  r_division_LUT <= to_sfixed(0.00088652, -3, -14);
            when 283  =>  r_division_LUT <= to_sfixed(0.00088339, -3, -14);
            when 284  =>  r_division_LUT <= to_sfixed(0.00088028, -3, -14);
            when 285  =>  r_division_LUT <= to_sfixed(0.00087719, -3, -14);
            when 286  =>  r_division_LUT <= to_sfixed(0.00087413, -3, -14);
            when 287  =>  r_division_LUT <= to_sfixed(0.00087108, -3, -14);
            when 288  =>  r_division_LUT <= to_sfixed(0.00086806, -3, -14);
            when 289  =>  r_division_LUT <= to_sfixed(0.00086505, -3, -14);
            when 290  =>  r_division_LUT <= to_sfixed(0.00086207, -3, -14);
            when 291  =>  r_division_LUT <= to_sfixed(0.00085911, -3, -14);
            when 292  =>  r_division_LUT <= to_sfixed(0.00085616, -3, -14);
            when 293  =>  r_division_LUT <= to_sfixed(0.00085324, -3, -14);
            when 294  =>  r_division_LUT <= to_sfixed(0.00085034, -3, -14);
            when 295  =>  r_division_LUT <= to_sfixed(0.00084746, -3, -14);
            when 296  =>  r_division_LUT <= to_sfixed(0.00084459, -3, -14);
            when 297  =>  r_division_LUT <= to_sfixed(0.00084175, -3, -14);
            when 298  =>  r_division_LUT <= to_sfixed(0.00083893, -3, -14);
            when 299  =>  r_division_LUT <= to_sfixed(0.00083612, -3, -14);
            when 300  =>  r_division_LUT <= to_sfixed(0.00083333, -3, -14);
            when 301  =>  r_division_LUT <= to_sfixed(0.00083056, -3, -14);
            when 302  =>  r_division_LUT <= to_sfixed(0.00082781, -3, -14);
            when 303  =>  r_division_LUT <= to_sfixed(0.00082508, -3, -14);
            when 304  =>  r_division_LUT <= to_sfixed(0.00082237, -3, -14);
            when 305  =>  r_division_LUT <= to_sfixed(0.00081967, -3, -14);
            when 306  =>  r_division_LUT <= to_sfixed(0.00081699, -3, -14);
            when 307  =>  r_division_LUT <= to_sfixed(0.00081433, -3, -14);
            when 308  =>  r_division_LUT <= to_sfixed(0.00081169, -3, -14);
            when 309  =>  r_division_LUT <= to_sfixed(0.00080906, -3, -14);
            when 310  =>  r_division_LUT <= to_sfixed(0.00080645, -3, -14);
            when 311  =>  r_division_LUT <= to_sfixed(0.00080386, -3, -14);
            when 312  =>  r_division_LUT <= to_sfixed(0.00080128, -3, -14);
            when 313  =>  r_division_LUT <= to_sfixed(0.00079872, -3, -14);
            when 314  =>  r_division_LUT <= to_sfixed(0.00079618, -3, -14);
            when 315  =>  r_division_LUT <= to_sfixed(0.00079365, -3, -14);
            when 316  =>  r_division_LUT <= to_sfixed(0.00079114, -3, -14);
            when 317  =>  r_division_LUT <= to_sfixed(0.00078864, -3, -14);
            when 318  =>  r_division_LUT <= to_sfixed(0.00078616, -3, -14);
            when 319  =>  r_division_LUT <= to_sfixed(0.00078370, -3, -14);
            when 320  =>  r_division_LUT <= to_sfixed(0.00078125, -3, -14);
            when 321  =>  r_division_LUT <= to_sfixed(0.00077882, -3, -14);
            when 322  =>  r_division_LUT <= to_sfixed(0.00077640, -3, -14);
            when 323  =>  r_division_LUT <= to_sfixed(0.00077399, -3, -14);
            when 324  =>  r_division_LUT <= to_sfixed(0.00077160, -3, -14);
            when 325  =>  r_division_LUT <= to_sfixed(0.00076923, -3, -14);
            when 326  =>  r_division_LUT <= to_sfixed(0.00076687, -3, -14);
            when 327  =>  r_division_LUT <= to_sfixed(0.00076453, -3, -14);
            when 328  =>  r_division_LUT <= to_sfixed(0.00076220, -3, -14);
            when 329  =>  r_division_LUT <= to_sfixed(0.00075988, -3, -14);
            when 330  =>  r_division_LUT <= to_sfixed(0.00075758, -3, -14);
            when 331  =>  r_division_LUT <= to_sfixed(0.00075529, -3, -14);
            when 332  =>  r_division_LUT <= to_sfixed(0.00075301, -3, -14);
            when 333  =>  r_division_LUT <= to_sfixed(0.00075075, -3, -14);
            when 334  =>  r_division_LUT <= to_sfixed(0.00074850, -3, -14);
            when 335  =>  r_division_LUT <= to_sfixed(0.00074627, -3, -14);
            when 336  =>  r_division_LUT <= to_sfixed(0.00074405, -3, -14);
            when 337  =>  r_division_LUT <= to_sfixed(0.00074184, -3, -14);
            when 338  =>  r_division_LUT <= to_sfixed(0.00073964, -3, -14);
            when 339  =>  r_division_LUT <= to_sfixed(0.00073746, -3, -14);
            when 340  =>  r_division_LUT <= to_sfixed(0.00073529, -3, -14);
            when 341  =>  r_division_LUT <= to_sfixed(0.00073314, -3, -14);
            when 342  =>  r_division_LUT <= to_sfixed(0.00073099, -3, -14);
            when 343  =>  r_division_LUT <= to_sfixed(0.00072886, -3, -14);
            when 344  =>  r_division_LUT <= to_sfixed(0.00072674, -3, -14);
            when 345  =>  r_division_LUT <= to_sfixed(0.00072464, -3, -14);
            when 346  =>  r_division_LUT <= to_sfixed(0.00072254, -3, -14);
            when 347  =>  r_division_LUT <= to_sfixed(0.00072046, -3, -14);
            when 348  =>  r_division_LUT <= to_sfixed(0.00071839, -3, -14);
            when 349  =>  r_division_LUT <= to_sfixed(0.00071633, -3, -14);
            when 350  =>  r_division_LUT <= to_sfixed(0.00071429, -3, -14);
            when 351  =>  r_division_LUT <= to_sfixed(0.00071225, -3, -14);
            when 352  =>  r_division_LUT <= to_sfixed(0.00071023, -3, -14);
            when 353  =>  r_division_LUT <= to_sfixed(0.00070822, -3, -14);
            when 354  =>  r_division_LUT <= to_sfixed(0.00070621, -3, -14);
            when 355  =>  r_division_LUT <= to_sfixed(0.00070423, -3, -14);
            when 356  =>  r_division_LUT <= to_sfixed(0.00070225, -3, -14);
            when 357  =>  r_division_LUT <= to_sfixed(0.00070028, -3, -14);
            when 358  =>  r_division_LUT <= to_sfixed(0.00069832, -3, -14);
            when 359  =>  r_division_LUT <= to_sfixed(0.00069638, -3, -14);
            when 360  =>  r_division_LUT <= to_sfixed(0.00069444, -3, -14);
            when 361  =>  r_division_LUT <= to_sfixed(0.00069252, -3, -14);
            when 362  =>  r_division_LUT <= to_sfixed(0.00069061, -3, -14);
            when 363  =>  r_division_LUT <= to_sfixed(0.00068871, -3, -14);
            when 364  =>  r_division_LUT <= to_sfixed(0.00068681, -3, -14);
            when 365  =>  r_division_LUT <= to_sfixed(0.00068493, -3, -14);
            when 366  =>  r_division_LUT <= to_sfixed(0.00068306, -3, -14);
            when 367  =>  r_division_LUT <= to_sfixed(0.00068120, -3, -14);
            when 368  =>  r_division_LUT <= to_sfixed(0.00067935, -3, -14);
            when 369  =>  r_division_LUT <= to_sfixed(0.00067751, -3, -14);
            when 370  =>  r_division_LUT <= to_sfixed(0.00067568, -3, -14);
            when 371  =>  r_division_LUT <= to_sfixed(0.00067385, -3, -14);
            when 372  =>  r_division_LUT <= to_sfixed(0.00067204, -3, -14);
            when 373  =>  r_division_LUT <= to_sfixed(0.00067024, -3, -14);
            when 374  =>  r_division_LUT <= to_sfixed(0.00066845, -3, -14);
            when 375  =>  r_division_LUT <= to_sfixed(0.00066667, -3, -14);
            when 376  =>  r_division_LUT <= to_sfixed(0.00066489, -3, -14);
            when 377  =>  r_division_LUT <= to_sfixed(0.00066313, -3, -14);
            when 378  =>  r_division_LUT <= to_sfixed(0.00066138, -3, -14);
            when 379  =>  r_division_LUT <= to_sfixed(0.00065963, -3, -14);
            when 380  =>  r_division_LUT <= to_sfixed(0.00065789, -3, -14);
            when 381  =>  r_division_LUT <= to_sfixed(0.00065617, -3, -14);
            when 382  =>  r_division_LUT <= to_sfixed(0.00065445, -3, -14);
            when 383  =>  r_division_LUT <= to_sfixed(0.00065274, -3, -14);
            when 384  =>  r_division_LUT <= to_sfixed(0.00065104, -3, -14);
            when 385  =>  r_division_LUT <= to_sfixed(0.00064935, -3, -14);
            when 386  =>  r_division_LUT <= to_sfixed(0.00064767, -3, -14);
            when 387  =>  r_division_LUT <= to_sfixed(0.00064599, -3, -14);
            when 388  =>  r_division_LUT <= to_sfixed(0.00064433, -3, -14);
            when 389  =>  r_division_LUT <= to_sfixed(0.00064267, -3, -14);
            when 390  =>  r_division_LUT <= to_sfixed(0.00064103, -3, -14);
            when 391  =>  r_division_LUT <= to_sfixed(0.00063939, -3, -14);
            when 392  =>  r_division_LUT <= to_sfixed(0.00063776, -3, -14);
            when 393  =>  r_division_LUT <= to_sfixed(0.00063613, -3, -14);
            when 394  =>  r_division_LUT <= to_sfixed(0.00063452, -3, -14);
            when 395  =>  r_division_LUT <= to_sfixed(0.00063291, -3, -14);
            when 396  =>  r_division_LUT <= to_sfixed(0.00063131, -3, -14);
            when 397  =>  r_division_LUT <= to_sfixed(0.00062972, -3, -14);
            when 398  =>  r_division_LUT <= to_sfixed(0.00062814, -3, -14);
            when 399  =>  r_division_LUT <= to_sfixed(0.00062657, -3, -14);
            when 400  =>  r_division_LUT <= to_sfixed(0.00062500, -3, -14);
            when 401  =>  r_division_LUT <= to_sfixed(0.00062344, -3, -14);
            when 402  =>  r_division_LUT <= to_sfixed(0.00062189, -3, -14);
            when 403  =>  r_division_LUT <= to_sfixed(0.00062035, -3, -14);
            when 404  =>  r_division_LUT <= to_sfixed(0.00061881, -3, -14);
            when 405  =>  r_division_LUT <= to_sfixed(0.00061728, -3, -14);
            when 406  =>  r_division_LUT <= to_sfixed(0.00061576, -3, -14);
            when 407  =>  r_division_LUT <= to_sfixed(0.00061425, -3, -14);
            when 408  =>  r_division_LUT <= to_sfixed(0.00061275, -3, -14);
            when 409  =>  r_division_LUT <= to_sfixed(0.00061125, -3, -14);
            when 410  =>  r_division_LUT <= to_sfixed(0.00060976, -3, -14);
            when 411  =>  r_division_LUT <= to_sfixed(0.00060827, -3, -14);
            when 412  =>  r_division_LUT <= to_sfixed(0.00060680, -3, -14);
            when 413  =>  r_division_LUT <= to_sfixed(0.00060533, -3, -14);
            when 414  =>  r_division_LUT <= to_sfixed(0.00060386, -3, -14);
            when 415  =>  r_division_LUT <= to_sfixed(0.00060241, -3, -14);
            when 416  =>  r_division_LUT <= to_sfixed(0.00060096, -3, -14);
            when 417  =>  r_division_LUT <= to_sfixed(0.00059952, -3, -14);
            when 418  =>  r_division_LUT <= to_sfixed(0.00059809, -3, -14);
            when 419  =>  r_division_LUT <= to_sfixed(0.00059666, -3, -14);
            when 420  =>  r_division_LUT <= to_sfixed(0.00059524, -3, -14);
            when 421  =>  r_division_LUT <= to_sfixed(0.00059382, -3, -14);
            when 422  =>  r_division_LUT <= to_sfixed(0.00059242, -3, -14);
            when 423  =>  r_division_LUT <= to_sfixed(0.00059102, -3, -14);
            when 424  =>  r_division_LUT <= to_sfixed(0.00058962, -3, -14);
            when 425  =>  r_division_LUT <= to_sfixed(0.00058824, -3, -14);
            when 426  =>  r_division_LUT <= to_sfixed(0.00058685, -3, -14);
            when 427  =>  r_division_LUT <= to_sfixed(0.00058548, -3, -14);
            when 428  =>  r_division_LUT <= to_sfixed(0.00058411, -3, -14);
            when 429  =>  r_division_LUT <= to_sfixed(0.00058275, -3, -14);
            when 430  =>  r_division_LUT <= to_sfixed(0.00058140, -3, -14);
            when 431  =>  r_division_LUT <= to_sfixed(0.00058005, -3, -14);
            when 432  =>  r_division_LUT <= to_sfixed(0.00057870, -3, -14);
            when 433  =>  r_division_LUT <= to_sfixed(0.00057737, -3, -14);
            when 434  =>  r_division_LUT <= to_sfixed(0.00057604, -3, -14);
            when 435  =>  r_division_LUT <= to_sfixed(0.00057471, -3, -14);
            when 436  =>  r_division_LUT <= to_sfixed(0.00057339, -3, -14);
            when 437  =>  r_division_LUT <= to_sfixed(0.00057208, -3, -14);
            when 438  =>  r_division_LUT <= to_sfixed(0.00057078, -3, -14);
            when 439  =>  r_division_LUT <= to_sfixed(0.00056948, -3, -14);
            when 440  =>  r_division_LUT <= to_sfixed(0.00056818, -3, -14);
            when 441  =>  r_division_LUT <= to_sfixed(0.00056689, -3, -14);
            when 442  =>  r_division_LUT <= to_sfixed(0.00056561, -3, -14);
            when 443  =>  r_division_LUT <= to_sfixed(0.00056433, -3, -14);
            when 444  =>  r_division_LUT <= to_sfixed(0.00056306, -3, -14);
            when 445  =>  r_division_LUT <= to_sfixed(0.00056180, -3, -14);
            when 446  =>  r_division_LUT <= to_sfixed(0.00056054, -3, -14);
            when 447  =>  r_division_LUT <= to_sfixed(0.00055928, -3, -14);
            when 448  =>  r_division_LUT <= to_sfixed(0.00055804, -3, -14);
            when 449  =>  r_division_LUT <= to_sfixed(0.00055679, -3, -14);
            when 450  =>  r_division_LUT <= to_sfixed(0.00055556, -3, -14);
            when 451  =>  r_division_LUT <= to_sfixed(0.00055432, -3, -14);
            when 452  =>  r_division_LUT <= to_sfixed(0.00055310, -3, -14);
            when 453  =>  r_division_LUT <= to_sfixed(0.00055188, -3, -14);
            when 454  =>  r_division_LUT <= to_sfixed(0.00055066, -3, -14);
            when 455  =>  r_division_LUT <= to_sfixed(0.00054945, -3, -14);
            when 456  =>  r_division_LUT <= to_sfixed(0.00054825, -3, -14);
            when 457  =>  r_division_LUT <= to_sfixed(0.00054705, -3, -14);
            when 458  =>  r_division_LUT <= to_sfixed(0.00054585, -3, -14);
            when 459  =>  r_division_LUT <= to_sfixed(0.00054466, -3, -14);
            when 460  =>  r_division_LUT <= to_sfixed(0.00054348, -3, -14);
            when 461  =>  r_division_LUT <= to_sfixed(0.00054230, -3, -14);
            when 462  =>  r_division_LUT <= to_sfixed(0.00054113, -3, -14);
            when 463  =>  r_division_LUT <= to_sfixed(0.00053996, -3, -14);
            when 464  =>  r_division_LUT <= to_sfixed(0.00053879, -3, -14);
            when 465  =>  r_division_LUT <= to_sfixed(0.00053763, -3, -14);
            when 466  =>  r_division_LUT <= to_sfixed(0.00053648, -3, -14);
            when 467  =>  r_division_LUT <= to_sfixed(0.00053533, -3, -14);
            when 468  =>  r_division_LUT <= to_sfixed(0.00053419, -3, -14);
            when 469  =>  r_division_LUT <= to_sfixed(0.00053305, -3, -14);
            when 470  =>  r_division_LUT <= to_sfixed(0.00053191, -3, -14);
            when 471  =>  r_division_LUT <= to_sfixed(0.00053079, -3, -14);
            when 472  =>  r_division_LUT <= to_sfixed(0.00052966, -3, -14);
            when 473  =>  r_division_LUT <= to_sfixed(0.00052854, -3, -14);
            when 474  =>  r_division_LUT <= to_sfixed(0.00052743, -3, -14);
            when 475  =>  r_division_LUT <= to_sfixed(0.00052632, -3, -14);
            when 476  =>  r_division_LUT <= to_sfixed(0.00052521, -3, -14);
            when 477  =>  r_division_LUT <= to_sfixed(0.00052411, -3, -14);
            when 478  =>  r_division_LUT <= to_sfixed(0.00052301, -3, -14);
            when 479  =>  r_division_LUT <= to_sfixed(0.00052192, -3, -14);
            when 480  =>  r_division_LUT <= to_sfixed(0.00052083, -3, -14);
            when 481  =>  r_division_LUT <= to_sfixed(0.00051975, -3, -14);
            when 482  =>  r_division_LUT <= to_sfixed(0.00051867, -3, -14);
            when 483  =>  r_division_LUT <= to_sfixed(0.00051760, -3, -14);
            when 484  =>  r_division_LUT <= to_sfixed(0.00051653, -3, -14);
            when 485  =>  r_division_LUT <= to_sfixed(0.00051546, -3, -14);
            when 486  =>  r_division_LUT <= to_sfixed(0.00051440, -3, -14);
            when 487  =>  r_division_LUT <= to_sfixed(0.00051335, -3, -14);
            when 488  =>  r_division_LUT <= to_sfixed(0.00051230, -3, -14);
            when 489  =>  r_division_LUT <= to_sfixed(0.00051125, -3, -14);
            when 490  =>  r_division_LUT <= to_sfixed(0.00051020, -3, -14);
            when 491  =>  r_division_LUT <= to_sfixed(0.00050916, -3, -14);
            when 492  =>  r_division_LUT <= to_sfixed(0.00050813, -3, -14);
            when 493  =>  r_division_LUT <= to_sfixed(0.00050710, -3, -14);
            when 494  =>  r_division_LUT <= to_sfixed(0.00050607, -3, -14);
            when 495  =>  r_division_LUT <= to_sfixed(0.00050505, -3, -14);
            when 496  =>  r_division_LUT <= to_sfixed(0.00050403, -3, -14);
            when 497  =>  r_division_LUT <= to_sfixed(0.00050302, -3, -14);
            when 498  =>  r_division_LUT <= to_sfixed(0.00050201, -3, -14);
            when 499  =>  r_division_LUT <= to_sfixed(0.00050100, -3, -14);
            when 500  =>  r_division_LUT <= to_sfixed(0.00050000, -3, -14);
            when 501  =>  r_division_LUT <= to_sfixed(0.00049900, -3, -14);
            when 502  =>  r_division_LUT <= to_sfixed(0.00049801, -3, -14);
            when 503  =>  r_division_LUT <= to_sfixed(0.00049702, -3, -14);
            when 504  =>  r_division_LUT <= to_sfixed(0.00049603, -3, -14);
            when 505  =>  r_division_LUT <= to_sfixed(0.00049505, -3, -14);
            when 506  =>  r_division_LUT <= to_sfixed(0.00049407, -3, -14);
            when 507  =>  r_division_LUT <= to_sfixed(0.00049310, -3, -14);
            when 508  =>  r_division_LUT <= to_sfixed(0.00049213, -3, -14);
            when 509  =>  r_division_LUT <= to_sfixed(0.00049116, -3, -14);
            when 510  =>  r_division_LUT <= to_sfixed(0.00049020, -3, -14);
            when 511  =>  r_division_LUT <= to_sfixed(0.00048924, -3, -14);
            when 512  =>  r_division_LUT <= to_sfixed(0.00048828, -3, -14);
            when 513  =>  r_division_LUT <= to_sfixed(0.00048733, -3, -14);
            when 514  =>  r_division_LUT <= to_sfixed(0.00048638, -3, -14);
            when 515  =>  r_division_LUT <= to_sfixed(0.00048544, -3, -14);
            when 516  =>  r_division_LUT <= to_sfixed(0.00048450, -3, -14);
            when 517  =>  r_division_LUT <= to_sfixed(0.00048356, -3, -14);
            when 518  =>  r_division_LUT <= to_sfixed(0.00048263, -3, -14);
            when 519  =>  r_division_LUT <= to_sfixed(0.00048170, -3, -14);
            when 520  =>  r_division_LUT <= to_sfixed(0.00048077, -3, -14);
            when others => r_division_LUT <= to_sfixed(0.00048077, inv_from, inv_downto);
        end case;

    else
    --Do nothing
    end if;
end if;
end process;


end Behavioral;
