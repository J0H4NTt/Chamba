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


entity dq_Limiter is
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
	i_limVal	: in sfixed (9 downto 0);
	o_d_lim		: out sfixed (out_from downto out_downto);
	o_q_lim		: out sfixed (out_from downto out_downto);
	o_lim_flag	: out STD_LOGIC;
	o_Fertig	: out STD_LOGIC
);
end dq_Limiter;

architecture Behavioral of dq_Limiter is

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

component multiplizierer_of3_sf_generic is
Generic(
    in_from1        : integer:=  10;
    in_downto1      : integer:= -13;
    in_from2        : integer:=  10;
    in_downto2      : integer:= -13;
	in_from3		: integer:=  10;
	in_downto3		: integer:= -13; 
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
	i_Faktor3 		: in  sfixed (in_from3 downto in_downto3); 
    o_Produkt       : out sfixed (out_from downto out_downto)
     );
end component;

-- ################################################################################################
-- signal declaration
signal r_i_d_sample_sf, r_i_q_sample_sf			: sfixed (dq_from downto dq_downto)		:= (others => '0');	-- speichern des s_fixed dq Werts 

signal r_limVal									: integer range 0 to 1023;									-- limit Value
signal r_limVal_sfixed                          : sfixed(9 downto 0); 
signal r_d_sf, r_q_sf							: sfixed (out_from downto out_downto)	:= (others => '0');	-- Signal fr Ausgang
-- Raw-Signals for Multiplikation befor Resizing 
signal r_d_Square_raw, r_q_Square_raw           : sfixed((dq_from+dq_from+ 1) downto (dq_downto + dq_downto))                   := (others => '0'); --  
signal r_d2										: sfixed (22 downto -1)					:= (others => '0');
signal r_q2										: sfixed (22 downto -1)					:= (others => '0');
-- Raw Signals for Addition 
signal r_Sum_raw                                :sfixed (23 downto -1)                    := (others => '0'); 
signal r_lim_flag								: STD_LOGIC								:= '0';						-- lim Flag
--signal r_dq_abs									: integer range 0 to 8191				:= 0;	-- Absolutwert nach CORDIC in Integer
signal r_dq_abs_ZEG : unsigned(13 downto 0) := (others => '0');
signal r_dq_abs : integer range 0 to 8191;
-- Signale für Steuerung der Multiplikation von 3 Werten 
signal r_d_Erg_Multi, r_q_Erg_Multi			: sfixed (out_from downto out_downto)		:= (others => '0');	-- Ergebnis der Multiplikation bei Begrenzung
signal r_Start_Multi_d                : std_logic := '0'; 
signal r_Start_Multi_q                : std_logic := '0';  
signal r_FERTIG_Multi_d               : std_logic := '0'; 
signal r_FERTIG_Multi_q               : std_logic := '0'; 
signal r_Reset_Multi_d                : std_logic := '1'; 
signal r_Reset_Multi_q                : std_logic := '1'; 

constant c_Index_max : integer := 521;
constant c_inv_from		: integer := 0;
constant c_inv_downto		: integer := -21;
signal r_index			: integer range 0 to c_Index_max;
signal r_division_LUT : sfixed(c_inv_from downto c_inv_downto);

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
                     S_RESIZE_QUADRAT,
                     S_ADDIERE,
                     S_TO_STD,
                     S_CALC_ABS,
                     S_WARTE,
                     S_CONVERTE,
                     S_CHECK_LIMIT,
                     S_TEILEN_16,
                     S_STARTE_LOOKUP_TABLE,
                     S_CALCULATE_OUTPUTS,
                     S_Warte_2, 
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

Multiplikator_For_d : multiplizierer_of3_sf_generic 
Generic map (
    in_from1        => dq_from,
    in_downto1      => dq_downto,
    in_from2        => 9,
    in_downto2      => 0,
	in_from3		=> c_inv_from, 
	in_downto3		=> c_inv_downto, 
    out_from        => out_from, 
    out_downto      => out_downto

)Port map (
i_clk => i_CLK, 
i_Reset => r_RESET_Multi_d, 
i_Start => r_Start_Multi_d, 
o_Fertig => r_FERTIG_Multi_d, 
i_Faktor1 => r_i_d_sample_sf, 
i_Faktor2 => r_limVal_sfixed, 
i_Faktor3 => r_division_LUT, 
o_Produkt => r_d_Erg_Multi
);

Multiplikator_For_q : multiplizierer_of3_sf_generic 
Generic map (
    in_from1        => dq_from,
    in_downto1      => dq_downto,
    in_from2        => 9,
    in_downto2      => 0,
	in_from3		=> c_inv_from, 
	in_downto3		=> c_inv_downto, 
    out_from        => out_from, 
    out_downto      => out_downto

)Port map (
i_clk => i_CLK, 
i_Reset => r_RESET_Multi_q, 
i_Start => r_Start_Multi_q, 
o_Fertig => r_FERTIG_Multi_q, 
i_Faktor1 => r_i_q_sample_sf, 
i_Faktor2 => r_limVal_sfixed, 
i_Faktor3 => r_division_LUT, 
o_Produkt => r_q_Erg_Multi
);


-- ################################################################################################
-- signal assignment

-- input signals
r_limVal_sfixed		<= i_limVal;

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

NEXT_STATE_DECODE : process(r_state, r_Eingang_Start, r_validout, r_Fertig_Multi_d) -- Zustandsautomaten steuern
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
				r_next_state	<= S_RESIZE_QUADRAT;
				
        when S_RESIZE_QUADRAT =>            -- Add Pipeline Stage in order to reduce Timing Problem 
				r_next_state	<= S_ADDIERE;
		
		when S_ADDIERE =>
				r_next_state	<= S_TO_STD;
				
        when S_TO_STD =>                    -- Add Pipeline Stage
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
			r_next_state <= S_WARTE_2;
        
        when S_WARTE_2 =>
			if (r_FERTIG_Multi_d = '1' or r_lim_Flag = '0') then
				r_next_state	<= S_FERTIG; -- warten bis Multiplikation Fertig
		    else
		        r_next_state	<= S_WARTE_2;
			end if;
			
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
				r_limVal        <= to_integer(r_limVal_sfixed); 
				
	   when S_BILDE_QUADRAT =>	
				r_d_Square_raw	<= r_i_d_sample_sf * r_i_d_sample_sf;
				r_q_Square_raw	<= r_i_q_sample_sf * r_i_q_sample_sf;
				
        when S_RESIZE_Quadrat => 
                r_d2 <= resize(r_d_Square_raw, r_d2); 
                r_q2 <= resize(r_q_Square_raw, r_q2);
				
		when S_ADDIERE =>
				r_SUM_raw <= r_d2 + r_q2;
				
		when S_TO_STD => 
		        r_datain <= std_logic_vector(to_unsigned(to_integer(r_SUM_raw),24)); 
		
		when S_CALC_ABS =>
				-- generate input data to sqrt CORDIC
				--r_datain <= std_logic_vector("0" & to_unsigned(r_radicand,23)); -- needs to be 32 bit for some reason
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

			   r_Start_Multi_d <= '1';          
               r_Start_Multi_q <= '1'; 
               r_Reset_Multi_d <= '0'; 
               r_Reset_Multi_q <= '0';                
				--r_d_sf <= resize(r_i_d_sample_sf * to_sfixed(r_limVal,10,0) * r_division_LUT, r_d_sf);
				--r_q_sf <= resize(r_i_q_sample_sf * to_sfixed(r_limVal,10,0) * r_division_LUT, r_q_sf);
			else -- not limiting

			end if;
			
	    when S_WARTE_2 =>    
	           if (r_lim_flag = '1') then 
                    r_d_sf <= r_d_Erg_Multi; 
                    r_q_sf <= r_q_Erg_Multi; 
               else
                    r_d_sf <= resize(r_i_d_sample_sf,r_d_sf);
				    r_q_sf <= resize(r_i_q_sample_sf,r_q_sf);
              end if; 	
              
		when S_FERTIG =>
			r_Fertig <= '1';
			r_Reset_Multi_d <= '1'; 
            r_Reset_Multi_q <= '1';
            r_Start_Multi_d <= '0';          
            r_Start_Multi_q <= '0';	 
 
			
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
            when 0  =>  r_division_LUT <= to_sfixed(0.00000000, c_inv_from, c_inv_downto);
            when 1  =>  r_division_LUT <= to_sfixed(0.25000000, c_inv_from, c_inv_downto);
            when 2  =>  r_division_LUT <= to_sfixed(0.12500000, c_inv_from, c_inv_downto);
            when 3  =>  r_division_LUT <= to_sfixed(0.08333333, c_inv_from, c_inv_downto);
            when 4  =>  r_division_LUT <= to_sfixed(0.06250000, c_inv_from, c_inv_downto);
            when 5  =>  r_division_LUT <= to_sfixed(0.05000000, c_inv_from, c_inv_downto);
            when 6  =>  r_division_LUT <= to_sfixed(0.04166667, c_inv_from, c_inv_downto);
            when 7  =>  r_division_LUT <= to_sfixed(0.03571429, c_inv_from, c_inv_downto);
            when 8  =>  r_division_LUT <= to_sfixed(0.03125000, c_inv_from, c_inv_downto);
            when 9  =>  r_division_LUT <= to_sfixed(0.02777778, c_inv_from, c_inv_downto);
            when 10  =>  r_division_LUT <= to_sfixed(0.02500000, c_inv_from, c_inv_downto);
            when 11  =>  r_division_LUT <= to_sfixed(0.02272727, c_inv_from, c_inv_downto);
            when 12  =>  r_division_LUT <= to_sfixed(0.02083333, c_inv_from, c_inv_downto);
            when 13  =>  r_division_LUT <= to_sfixed(0.01923077, c_inv_from, c_inv_downto);
            when 14  =>  r_division_LUT <= to_sfixed(0.01785714, c_inv_from, c_inv_downto);
            when 15  =>  r_division_LUT <= to_sfixed(0.01666667, c_inv_from, c_inv_downto);
            when 16  =>  r_division_LUT <= to_sfixed(0.01562500, c_inv_from, c_inv_downto);
            when 17  =>  r_division_LUT <= to_sfixed(0.01470588, c_inv_from, c_inv_downto);
            when 18  =>  r_division_LUT <= to_sfixed(0.01388889, c_inv_from, c_inv_downto);
            when 19  =>  r_division_LUT <= to_sfixed(0.01315789, c_inv_from, c_inv_downto);
            when 20  =>  r_division_LUT <= to_sfixed(0.01250000, c_inv_from, c_inv_downto);
            when 21  =>  r_division_LUT <= to_sfixed(0.01190476, c_inv_from, c_inv_downto);
            when 22  =>  r_division_LUT <= to_sfixed(0.01136364, c_inv_from, c_inv_downto);
            when 23  =>  r_division_LUT <= to_sfixed(0.01086957, c_inv_from, c_inv_downto);
            when 24  =>  r_division_LUT <= to_sfixed(0.01041667, c_inv_from, c_inv_downto);
            when 25  =>  r_division_LUT <= to_sfixed(0.01000000, c_inv_from, c_inv_downto);
            when 26  =>  r_division_LUT <= to_sfixed(0.00961538, c_inv_from, c_inv_downto);
            when 27  =>  r_division_LUT <= to_sfixed(0.00925926, c_inv_from, c_inv_downto);
            when 28  =>  r_division_LUT <= to_sfixed(0.00892857, c_inv_from, c_inv_downto);
            when 29  =>  r_division_LUT <= to_sfixed(0.00862069, c_inv_from, c_inv_downto);
            when 30  =>  r_division_LUT <= to_sfixed(0.00833333, c_inv_from, c_inv_downto);
            when 31  =>  r_division_LUT <= to_sfixed(0.00806452, c_inv_from, c_inv_downto);
            when 32  =>  r_division_LUT <= to_sfixed(0.00781250, c_inv_from, c_inv_downto);
            when 33  =>  r_division_LUT <= to_sfixed(0.00757576, c_inv_from, c_inv_downto);
            when 34  =>  r_division_LUT <= to_sfixed(0.00735294, c_inv_from, c_inv_downto);
            when 35  =>  r_division_LUT <= to_sfixed(0.00714286, c_inv_from, c_inv_downto);
            when 36  =>  r_division_LUT <= to_sfixed(0.00694444, c_inv_from, c_inv_downto);
            when 37  =>  r_division_LUT <= to_sfixed(0.00675676, c_inv_from, c_inv_downto);
            when 38  =>  r_division_LUT <= to_sfixed(0.00657895, c_inv_from, c_inv_downto);
            when 39  =>  r_division_LUT <= to_sfixed(0.00641026, c_inv_from, c_inv_downto);
            when 40  =>  r_division_LUT <= to_sfixed(0.00625000, c_inv_from, c_inv_downto);
            when 41  =>  r_division_LUT <= to_sfixed(0.00609756, c_inv_from, c_inv_downto);
            when 42  =>  r_division_LUT <= to_sfixed(0.00595238, c_inv_from, c_inv_downto);
            when 43  =>  r_division_LUT <= to_sfixed(0.00581395, c_inv_from, c_inv_downto);
            when 44  =>  r_division_LUT <= to_sfixed(0.00568182, c_inv_from, c_inv_downto);
            when 45  =>  r_division_LUT <= to_sfixed(0.00555556, c_inv_from, c_inv_downto);
            when 46  =>  r_division_LUT <= to_sfixed(0.00543478, c_inv_from, c_inv_downto);
            when 47  =>  r_division_LUT <= to_sfixed(0.00531915, c_inv_from, c_inv_downto);
            when 48  =>  r_division_LUT <= to_sfixed(0.00520833, c_inv_from, c_inv_downto);
            when 49  =>  r_division_LUT <= to_sfixed(0.00510204, c_inv_from, c_inv_downto);
            when 50  =>  r_division_LUT <= to_sfixed(0.00500000, c_inv_from, c_inv_downto);
            when 51  =>  r_division_LUT <= to_sfixed(0.00490196, c_inv_from, c_inv_downto);
            when 52  =>  r_division_LUT <= to_sfixed(0.00480769, c_inv_from, c_inv_downto);
            when 53  =>  r_division_LUT <= to_sfixed(0.00471698, c_inv_from, c_inv_downto);
            when 54  =>  r_division_LUT <= to_sfixed(0.00462963, c_inv_from, c_inv_downto);
            when 55  =>  r_division_LUT <= to_sfixed(0.00454545, c_inv_from, c_inv_downto);
            when 56  =>  r_division_LUT <= to_sfixed(0.00446429, c_inv_from, c_inv_downto);
            when 57  =>  r_division_LUT <= to_sfixed(0.00438596, c_inv_from, c_inv_downto);
            when 58  =>  r_division_LUT <= to_sfixed(0.00431034, c_inv_from, c_inv_downto);
            when 59  =>  r_division_LUT <= to_sfixed(0.00423729, c_inv_from, c_inv_downto);
            when 60  =>  r_division_LUT <= to_sfixed(0.00416667, c_inv_from, c_inv_downto);
            when 61  =>  r_division_LUT <= to_sfixed(0.00409836, c_inv_from, c_inv_downto);
            when 62  =>  r_division_LUT <= to_sfixed(0.00403226, c_inv_from, c_inv_downto);
            when 63  =>  r_division_LUT <= to_sfixed(0.00396825, c_inv_from, c_inv_downto);
            when 64  =>  r_division_LUT <= to_sfixed(0.00390625, c_inv_from, c_inv_downto);
            when 65  =>  r_division_LUT <= to_sfixed(0.00384615, c_inv_from, c_inv_downto);
            when 66  =>  r_division_LUT <= to_sfixed(0.00378788, c_inv_from, c_inv_downto);
            when 67  =>  r_division_LUT <= to_sfixed(0.00373134, c_inv_from, c_inv_downto);
            when 68  =>  r_division_LUT <= to_sfixed(0.00367647, c_inv_from, c_inv_downto);
            when 69  =>  r_division_LUT <= to_sfixed(0.00362319, c_inv_from, c_inv_downto);
            when 70  =>  r_division_LUT <= to_sfixed(0.00357143, c_inv_from, c_inv_downto);
            when 71  =>  r_division_LUT <= to_sfixed(0.00352113, c_inv_from, c_inv_downto);
            when 72  =>  r_division_LUT <= to_sfixed(0.00347222, c_inv_from, c_inv_downto);
            when 73  =>  r_division_LUT <= to_sfixed(0.00342466, c_inv_from, c_inv_downto);
            when 74  =>  r_division_LUT <= to_sfixed(0.00337838, c_inv_from, c_inv_downto);
            when 75  =>  r_division_LUT <= to_sfixed(0.00333333, c_inv_from, c_inv_downto);
            when 76  =>  r_division_LUT <= to_sfixed(0.00328947, c_inv_from, c_inv_downto);
            when 77  =>  r_division_LUT <= to_sfixed(0.00324675, c_inv_from, c_inv_downto);
            when 78  =>  r_division_LUT <= to_sfixed(0.00320513, c_inv_from, c_inv_downto);
            when 79  =>  r_division_LUT <= to_sfixed(0.00316456, c_inv_from, c_inv_downto);
            when 80  =>  r_division_LUT <= to_sfixed(0.00312500, c_inv_from, c_inv_downto);
            when 81  =>  r_division_LUT <= to_sfixed(0.00308642, c_inv_from, c_inv_downto);
            when 82  =>  r_division_LUT <= to_sfixed(0.00304878, c_inv_from, c_inv_downto);
            when 83  =>  r_division_LUT <= to_sfixed(0.00301205, c_inv_from, c_inv_downto);
            when 84  =>  r_division_LUT <= to_sfixed(0.00297619, c_inv_from, c_inv_downto);
            when 85  =>  r_division_LUT <= to_sfixed(0.00294118, c_inv_from, c_inv_downto);
            when 86  =>  r_division_LUT <= to_sfixed(0.00290698, c_inv_from, c_inv_downto);
            when 87  =>  r_division_LUT <= to_sfixed(0.00287356, c_inv_from, c_inv_downto);
            when 88  =>  r_division_LUT <= to_sfixed(0.00284091, c_inv_from, c_inv_downto);
            when 89  =>  r_division_LUT <= to_sfixed(0.00280899, c_inv_from, c_inv_downto);
            when 90  =>  r_division_LUT <= to_sfixed(0.00277778, c_inv_from, c_inv_downto);
            when 91  =>  r_division_LUT <= to_sfixed(0.00274725, c_inv_from, c_inv_downto);
            when 92  =>  r_division_LUT <= to_sfixed(0.00271739, c_inv_from, c_inv_downto);
            when 93  =>  r_division_LUT <= to_sfixed(0.00268817, c_inv_from, c_inv_downto);
            when 94  =>  r_division_LUT <= to_sfixed(0.00265957, c_inv_from, c_inv_downto);
            when 95  =>  r_division_LUT <= to_sfixed(0.00263158, c_inv_from, c_inv_downto);
            when 96  =>  r_division_LUT <= to_sfixed(0.00260417, c_inv_from, c_inv_downto);
            when 97  =>  r_division_LUT <= to_sfixed(0.00257732, c_inv_from, c_inv_downto);
            when 98  =>  r_division_LUT <= to_sfixed(0.00255102, c_inv_from, c_inv_downto);
            when 99  =>  r_division_LUT <= to_sfixed(0.00252525, c_inv_from, c_inv_downto);
            when 100  =>  r_division_LUT <= to_sfixed(0.00250000, c_inv_from, c_inv_downto);
            when 101  =>  r_division_LUT <= to_sfixed(0.00247525, c_inv_from, c_inv_downto);
            when 102  =>  r_division_LUT <= to_sfixed(0.00245098, c_inv_from, c_inv_downto);
            when 103  =>  r_division_LUT <= to_sfixed(0.00242718, c_inv_from, c_inv_downto);
            when 104  =>  r_division_LUT <= to_sfixed(0.00240385, c_inv_from, c_inv_downto);
            when 105  =>  r_division_LUT <= to_sfixed(0.00238095, c_inv_from, c_inv_downto);
            when 106  =>  r_division_LUT <= to_sfixed(0.00235849, c_inv_from, c_inv_downto);
            when 107  =>  r_division_LUT <= to_sfixed(0.00233645, c_inv_from, c_inv_downto);
            when 108  =>  r_division_LUT <= to_sfixed(0.00231481, c_inv_from, c_inv_downto);
            when 109  =>  r_division_LUT <= to_sfixed(0.00229358, c_inv_from, c_inv_downto);
            when 110  =>  r_division_LUT <= to_sfixed(0.00227273, c_inv_from, c_inv_downto);
            when 111  =>  r_division_LUT <= to_sfixed(0.00225225, c_inv_from, c_inv_downto);
            when 112  =>  r_division_LUT <= to_sfixed(0.00223214, c_inv_from, c_inv_downto);
            when 113  =>  r_division_LUT <= to_sfixed(0.00221239, c_inv_from, c_inv_downto);
            when 114  =>  r_division_LUT <= to_sfixed(0.00219298, c_inv_from, c_inv_downto);
            when 115  =>  r_division_LUT <= to_sfixed(0.00217391, c_inv_from, c_inv_downto);
            when 116  =>  r_division_LUT <= to_sfixed(0.00215517, c_inv_from, c_inv_downto);
            when 117  =>  r_division_LUT <= to_sfixed(0.00213675, c_inv_from, c_inv_downto);
            when 118  =>  r_division_LUT <= to_sfixed(0.00211864, c_inv_from, c_inv_downto);
            when 119  =>  r_division_LUT <= to_sfixed(0.00210084, c_inv_from, c_inv_downto);
            when 120  =>  r_division_LUT <= to_sfixed(0.00208333, c_inv_from, c_inv_downto);
            when 121  =>  r_division_LUT <= to_sfixed(0.00206612, c_inv_from, c_inv_downto);
            when 122  =>  r_division_LUT <= to_sfixed(0.00204918, c_inv_from, c_inv_downto);
            when 123  =>  r_division_LUT <= to_sfixed(0.00203252, c_inv_from, c_inv_downto);
            when 124  =>  r_division_LUT <= to_sfixed(0.00201613, c_inv_from, c_inv_downto);
            when 125  =>  r_division_LUT <= to_sfixed(0.00200000, c_inv_from, c_inv_downto);
            when 126  =>  r_division_LUT <= to_sfixed(0.00198413, c_inv_from, c_inv_downto);
            when 127  =>  r_division_LUT <= to_sfixed(0.00196850, c_inv_from, c_inv_downto);
            when 128  =>  r_division_LUT <= to_sfixed(0.00195313, c_inv_from, c_inv_downto);
            when 129  =>  r_division_LUT <= to_sfixed(0.00193798, c_inv_from, c_inv_downto);
            when 130  =>  r_division_LUT <= to_sfixed(0.00192308, c_inv_from, c_inv_downto);
            when 131  =>  r_division_LUT <= to_sfixed(0.00190840, c_inv_from, c_inv_downto);
            when 132  =>  r_division_LUT <= to_sfixed(0.00189394, c_inv_from, c_inv_downto);
            when 133  =>  r_division_LUT <= to_sfixed(0.00187970, c_inv_from, c_inv_downto);
            when 134  =>  r_division_LUT <= to_sfixed(0.00186567, c_inv_from, c_inv_downto);
            when 135  =>  r_division_LUT <= to_sfixed(0.00185185, c_inv_from, c_inv_downto);
            when 136  =>  r_division_LUT <= to_sfixed(0.00183824, c_inv_from, c_inv_downto);
            when 137  =>  r_division_LUT <= to_sfixed(0.00182482, c_inv_from, c_inv_downto);
            when 138  =>  r_division_LUT <= to_sfixed(0.00181159, c_inv_from, c_inv_downto);
            when 139  =>  r_division_LUT <= to_sfixed(0.00179856, c_inv_from, c_inv_downto);
            when 140  =>  r_division_LUT <= to_sfixed(0.00178571, c_inv_from, c_inv_downto);
            when 141  =>  r_division_LUT <= to_sfixed(0.00177305, c_inv_from, c_inv_downto);
            when 142  =>  r_division_LUT <= to_sfixed(0.00176056, c_inv_from, c_inv_downto);
            when 143  =>  r_division_LUT <= to_sfixed(0.00174825, c_inv_from, c_inv_downto);
            when 144  =>  r_division_LUT <= to_sfixed(0.00173611, c_inv_from, c_inv_downto);
            when 145  =>  r_division_LUT <= to_sfixed(0.00172414, c_inv_from, c_inv_downto);
            when 146  =>  r_division_LUT <= to_sfixed(0.00171233, c_inv_from, c_inv_downto);
            when 147  =>  r_division_LUT <= to_sfixed(0.00170068, c_inv_from, c_inv_downto);
            when 148  =>  r_division_LUT <= to_sfixed(0.00168919, c_inv_from, c_inv_downto);
            when 149  =>  r_division_LUT <= to_sfixed(0.00167785, c_inv_from, c_inv_downto);
            when 150  =>  r_division_LUT <= to_sfixed(0.00166667, c_inv_from, c_inv_downto);
            when 151  =>  r_division_LUT <= to_sfixed(0.00165563, c_inv_from, c_inv_downto);
            when 152  =>  r_division_LUT <= to_sfixed(0.00164474, c_inv_from, c_inv_downto);
            when 153  =>  r_division_LUT <= to_sfixed(0.00163399, c_inv_from, c_inv_downto);
            when 154  =>  r_division_LUT <= to_sfixed(0.00162338, c_inv_from, c_inv_downto);
            when 155  =>  r_division_LUT <= to_sfixed(0.00161290, c_inv_from, c_inv_downto);
            when 156  =>  r_division_LUT <= to_sfixed(0.00160256, c_inv_from, c_inv_downto);
            when 157  =>  r_division_LUT <= to_sfixed(0.00159236, c_inv_from, c_inv_downto);
            when 158  =>  r_division_LUT <= to_sfixed(0.00158228, c_inv_from, c_inv_downto);
            when 159  =>  r_division_LUT <= to_sfixed(0.00157233, c_inv_from, c_inv_downto);
            when 160  =>  r_division_LUT <= to_sfixed(0.00156250, c_inv_from, c_inv_downto);
            when 161  =>  r_division_LUT <= to_sfixed(0.00155280, c_inv_from, c_inv_downto);
            when 162  =>  r_division_LUT <= to_sfixed(0.00154321, c_inv_from, c_inv_downto);
            when 163  =>  r_division_LUT <= to_sfixed(0.00153374, c_inv_from, c_inv_downto);
            when 164  =>  r_division_LUT <= to_sfixed(0.00152439, c_inv_from, c_inv_downto);
            when 165  =>  r_division_LUT <= to_sfixed(0.00151515, c_inv_from, c_inv_downto);
            when 166  =>  r_division_LUT <= to_sfixed(0.00150602, c_inv_from, c_inv_downto);
            when 167  =>  r_division_LUT <= to_sfixed(0.00149701, c_inv_from, c_inv_downto);
            when 168  =>  r_division_LUT <= to_sfixed(0.00148810, c_inv_from, c_inv_downto);
            when 169  =>  r_division_LUT <= to_sfixed(0.00147929, c_inv_from, c_inv_downto);
            when 170  =>  r_division_LUT <= to_sfixed(0.00147059, c_inv_from, c_inv_downto);
            when 171  =>  r_division_LUT <= to_sfixed(0.00146199, c_inv_from, c_inv_downto);
            when 172  =>  r_division_LUT <= to_sfixed(0.00145349, c_inv_from, c_inv_downto);
            when 173  =>  r_division_LUT <= to_sfixed(0.00144509, c_inv_from, c_inv_downto);
            when 174  =>  r_division_LUT <= to_sfixed(0.00143678, c_inv_from, c_inv_downto);
            when 175  =>  r_division_LUT <= to_sfixed(0.00142857, c_inv_from, c_inv_downto);
            when 176  =>  r_division_LUT <= to_sfixed(0.00142045, c_inv_from, c_inv_downto);
            when 177  =>  r_division_LUT <= to_sfixed(0.00141243, c_inv_from, c_inv_downto);
            when 178  =>  r_division_LUT <= to_sfixed(0.00140449, c_inv_from, c_inv_downto);
            when 179  =>  r_division_LUT <= to_sfixed(0.00139665, c_inv_from, c_inv_downto);
            when 180  =>  r_division_LUT <= to_sfixed(0.00138889, c_inv_from, c_inv_downto);
            when 181  =>  r_division_LUT <= to_sfixed(0.00138122, c_inv_from, c_inv_downto);
            when 182  =>  r_division_LUT <= to_sfixed(0.00137363, c_inv_from, c_inv_downto);
            when 183  =>  r_division_LUT <= to_sfixed(0.00136612, c_inv_from, c_inv_downto);
            when 184  =>  r_division_LUT <= to_sfixed(0.00135870, c_inv_from, c_inv_downto);
            when 185  =>  r_division_LUT <= to_sfixed(0.00135135, c_inv_from, c_inv_downto);
            when 186  =>  r_division_LUT <= to_sfixed(0.00134409, c_inv_from, c_inv_downto);
            when 187  =>  r_division_LUT <= to_sfixed(0.00133690, c_inv_from, c_inv_downto);
            when 188  =>  r_division_LUT <= to_sfixed(0.00132979, c_inv_from, c_inv_downto);
            when 189  =>  r_division_LUT <= to_sfixed(0.00132275, c_inv_from, c_inv_downto);
            when 190  =>  r_division_LUT <= to_sfixed(0.00131579, c_inv_from, c_inv_downto);
            when 191  =>  r_division_LUT <= to_sfixed(0.00130890, c_inv_from, c_inv_downto);
            when 192  =>  r_division_LUT <= to_sfixed(0.00130208, c_inv_from, c_inv_downto);
            when 193  =>  r_division_LUT <= to_sfixed(0.00129534, c_inv_from, c_inv_downto);
            when 194  =>  r_division_LUT <= to_sfixed(0.00128866, c_inv_from, c_inv_downto);
            when 195  =>  r_division_LUT <= to_sfixed(0.00128205, c_inv_from, c_inv_downto);
            when 196  =>  r_division_LUT <= to_sfixed(0.00127551, c_inv_from, c_inv_downto);
            when 197  =>  r_division_LUT <= to_sfixed(0.00126904, c_inv_from, c_inv_downto);
            when 198  =>  r_division_LUT <= to_sfixed(0.00126263, c_inv_from, c_inv_downto);
            when 199  =>  r_division_LUT <= to_sfixed(0.00125628, c_inv_from, c_inv_downto);
            when 200  =>  r_division_LUT <= to_sfixed(0.00125000, c_inv_from, c_inv_downto);
            when 201  =>  r_division_LUT <= to_sfixed(0.00124378, c_inv_from, c_inv_downto);
            when 202  =>  r_division_LUT <= to_sfixed(0.00123762, c_inv_from, c_inv_downto);
            when 203  =>  r_division_LUT <= to_sfixed(0.00123153, c_inv_from, c_inv_downto);
            when 204  =>  r_division_LUT <= to_sfixed(0.00122549, c_inv_from, c_inv_downto);
            when 205  =>  r_division_LUT <= to_sfixed(0.00121951, c_inv_from, c_inv_downto);
            when 206  =>  r_division_LUT <= to_sfixed(0.00121359, c_inv_from, c_inv_downto);
            when 207  =>  r_division_LUT <= to_sfixed(0.00120773, c_inv_from, c_inv_downto);
            when 208  =>  r_division_LUT <= to_sfixed(0.00120192, c_inv_from, c_inv_downto);
            when 209  =>  r_division_LUT <= to_sfixed(0.00119617, c_inv_from, c_inv_downto);
            when 210  =>  r_division_LUT <= to_sfixed(0.00119048, c_inv_from, c_inv_downto);
            when 211  =>  r_division_LUT <= to_sfixed(0.00118483, c_inv_from, c_inv_downto);
            when 212  =>  r_division_LUT <= to_sfixed(0.00117925, c_inv_from, c_inv_downto);
            when 213  =>  r_division_LUT <= to_sfixed(0.00117371, c_inv_from, c_inv_downto);
            when 214  =>  r_division_LUT <= to_sfixed(0.00116822, c_inv_from, c_inv_downto);
            when 215  =>  r_division_LUT <= to_sfixed(0.00116279, c_inv_from, c_inv_downto);
            when 216  =>  r_division_LUT <= to_sfixed(0.00115741, c_inv_from, c_inv_downto);
            when 217  =>  r_division_LUT <= to_sfixed(0.00115207, c_inv_from, c_inv_downto);
            when 218  =>  r_division_LUT <= to_sfixed(0.00114679, c_inv_from, c_inv_downto);
            when 219  =>  r_division_LUT <= to_sfixed(0.00114155, c_inv_from, c_inv_downto);
            when 220  =>  r_division_LUT <= to_sfixed(0.00113636, c_inv_from, c_inv_downto);
            when 221  =>  r_division_LUT <= to_sfixed(0.00113122, c_inv_from, c_inv_downto);
            when 222  =>  r_division_LUT <= to_sfixed(0.00112613, c_inv_from, c_inv_downto);
            when 223  =>  r_division_LUT <= to_sfixed(0.00112108, c_inv_from, c_inv_downto);
            when 224  =>  r_division_LUT <= to_sfixed(0.00111607, c_inv_from, c_inv_downto);
            when 225  =>  r_division_LUT <= to_sfixed(0.00111111, c_inv_from, c_inv_downto);
            when 226  =>  r_division_LUT <= to_sfixed(0.00110619, c_inv_from, c_inv_downto);
            when 227  =>  r_division_LUT <= to_sfixed(0.00110132, c_inv_from, c_inv_downto);
            when 228  =>  r_division_LUT <= to_sfixed(0.00109649, c_inv_from, c_inv_downto);
            when 229  =>  r_division_LUT <= to_sfixed(0.00109170, c_inv_from, c_inv_downto);
            when 230  =>  r_division_LUT <= to_sfixed(0.00108696, c_inv_from, c_inv_downto);
            when 231  =>  r_division_LUT <= to_sfixed(0.00108225, c_inv_from, c_inv_downto);
            when 232  =>  r_division_LUT <= to_sfixed(0.00107759, c_inv_from, c_inv_downto);
            when 233  =>  r_division_LUT <= to_sfixed(0.00107296, c_inv_from, c_inv_downto);
            when 234  =>  r_division_LUT <= to_sfixed(0.00106838, c_inv_from, c_inv_downto);
            when 235  =>  r_division_LUT <= to_sfixed(0.00106383, c_inv_from, c_inv_downto);
            when 236  =>  r_division_LUT <= to_sfixed(0.00105932, c_inv_from, c_inv_downto);
            when 237  =>  r_division_LUT <= to_sfixed(0.00105485, c_inv_from, c_inv_downto);
            when 238  =>  r_division_LUT <= to_sfixed(0.00105042, c_inv_from, c_inv_downto);
            when 239  =>  r_division_LUT <= to_sfixed(0.00104603, c_inv_from, c_inv_downto);
            when 240  =>  r_division_LUT <= to_sfixed(0.00104167, c_inv_from, c_inv_downto);
            when 241  =>  r_division_LUT <= to_sfixed(0.00103734, c_inv_from, c_inv_downto);
            when 242  =>  r_division_LUT <= to_sfixed(0.00103306, c_inv_from, c_inv_downto);
            when 243  =>  r_division_LUT <= to_sfixed(0.00102881, c_inv_from, c_inv_downto);
            when 244  =>  r_division_LUT <= to_sfixed(0.00102459, c_inv_from, c_inv_downto);
            when 245  =>  r_division_LUT <= to_sfixed(0.00102041, c_inv_from, c_inv_downto);
            when 246  =>  r_division_LUT <= to_sfixed(0.00101626, c_inv_from, c_inv_downto);
            when 247  =>  r_division_LUT <= to_sfixed(0.00101215, c_inv_from, c_inv_downto);
            when 248  =>  r_division_LUT <= to_sfixed(0.00100806, c_inv_from, c_inv_downto);
            when 249  =>  r_division_LUT <= to_sfixed(0.00100402, c_inv_from, c_inv_downto);
            when 250  =>  r_division_LUT <= to_sfixed(0.00100000, c_inv_from, c_inv_downto);
            when 251  =>  r_division_LUT <= to_sfixed(0.00099602, c_inv_from, c_inv_downto);
            when 252  =>  r_division_LUT <= to_sfixed(0.00099206, c_inv_from, c_inv_downto);
            when 253  =>  r_division_LUT <= to_sfixed(0.00098814, c_inv_from, c_inv_downto);
            when 254  =>  r_division_LUT <= to_sfixed(0.00098425, c_inv_from, c_inv_downto);
            when 255  =>  r_division_LUT <= to_sfixed(0.00098039, c_inv_from, c_inv_downto);
            when 256  =>  r_division_LUT <= to_sfixed(0.00097656, c_inv_from, c_inv_downto);
            when 257  =>  r_division_LUT <= to_sfixed(0.00097276, c_inv_from, c_inv_downto);
            when 258  =>  r_division_LUT <= to_sfixed(0.00096899, c_inv_from, c_inv_downto);
            when 259  =>  r_division_LUT <= to_sfixed(0.00096525, c_inv_from, c_inv_downto);
            when 260  =>  r_division_LUT <= to_sfixed(0.00096154, c_inv_from, c_inv_downto);
            when 261  =>  r_division_LUT <= to_sfixed(0.00095785, c_inv_from, c_inv_downto);
            when 262  =>  r_division_LUT <= to_sfixed(0.00095420, c_inv_from, c_inv_downto);
            when 263  =>  r_division_LUT <= to_sfixed(0.00095057, c_inv_from, c_inv_downto);
            when 264  =>  r_division_LUT <= to_sfixed(0.00094697, c_inv_from, c_inv_downto);
            when 265  =>  r_division_LUT <= to_sfixed(0.00094340, c_inv_from, c_inv_downto);
            when 266  =>  r_division_LUT <= to_sfixed(0.00093985, c_inv_from, c_inv_downto);
            when 267  =>  r_division_LUT <= to_sfixed(0.00093633, c_inv_from, c_inv_downto);
            when 268  =>  r_division_LUT <= to_sfixed(0.00093284, c_inv_from, c_inv_downto);
            when 269  =>  r_division_LUT <= to_sfixed(0.00092937, c_inv_from, c_inv_downto);
            when 270  =>  r_division_LUT <= to_sfixed(0.00092593, c_inv_from, c_inv_downto);
            when 271  =>  r_division_LUT <= to_sfixed(0.00092251, c_inv_from, c_inv_downto);
            when 272  =>  r_division_LUT <= to_sfixed(0.00091912, c_inv_from, c_inv_downto);
            when 273  =>  r_division_LUT <= to_sfixed(0.00091575, c_inv_from, c_inv_downto);
            when 274  =>  r_division_LUT <= to_sfixed(0.00091241, c_inv_from, c_inv_downto);
            when 275  =>  r_division_LUT <= to_sfixed(0.00090909, c_inv_from, c_inv_downto);
            when 276  =>  r_division_LUT <= to_sfixed(0.00090580, c_inv_from, c_inv_downto);
            when 277  =>  r_division_LUT <= to_sfixed(0.00090253, c_inv_from, c_inv_downto);
            when 278  =>  r_division_LUT <= to_sfixed(0.00089928, c_inv_from, c_inv_downto);
            when 279  =>  r_division_LUT <= to_sfixed(0.00089606, c_inv_from, c_inv_downto);
            when 280  =>  r_division_LUT <= to_sfixed(0.00089286, c_inv_from, c_inv_downto);
            when 281  =>  r_division_LUT <= to_sfixed(0.00088968, c_inv_from, c_inv_downto);
            when 282  =>  r_division_LUT <= to_sfixed(0.00088652, c_inv_from, c_inv_downto);
            when 283  =>  r_division_LUT <= to_sfixed(0.00088339, c_inv_from, c_inv_downto);
            when 284  =>  r_division_LUT <= to_sfixed(0.00088028, c_inv_from, c_inv_downto);
            when 285  =>  r_division_LUT <= to_sfixed(0.00087719, c_inv_from, c_inv_downto);
            when 286  =>  r_division_LUT <= to_sfixed(0.00087413, c_inv_from, c_inv_downto);
            when 287  =>  r_division_LUT <= to_sfixed(0.00087108, c_inv_from, c_inv_downto);
            when 288  =>  r_division_LUT <= to_sfixed(0.00086806, c_inv_from, c_inv_downto);
            when 289  =>  r_division_LUT <= to_sfixed(0.00086505, c_inv_from, c_inv_downto);
            when 290  =>  r_division_LUT <= to_sfixed(0.00086207, c_inv_from, c_inv_downto);
            when 291  =>  r_division_LUT <= to_sfixed(0.00085911, c_inv_from, c_inv_downto);
            when 292  =>  r_division_LUT <= to_sfixed(0.00085616, c_inv_from, c_inv_downto);
            when 293  =>  r_division_LUT <= to_sfixed(0.00085324, c_inv_from, c_inv_downto);
            when 294  =>  r_division_LUT <= to_sfixed(0.00085034, c_inv_from, c_inv_downto);
            when 295  =>  r_division_LUT <= to_sfixed(0.00084746, c_inv_from, c_inv_downto);
            when 296  =>  r_division_LUT <= to_sfixed(0.00084459, c_inv_from, c_inv_downto);
            when 297  =>  r_division_LUT <= to_sfixed(0.00084175, c_inv_from, c_inv_downto);
            when 298  =>  r_division_LUT <= to_sfixed(0.00083893, c_inv_from, c_inv_downto);
            when 299  =>  r_division_LUT <= to_sfixed(0.00083612, c_inv_from, c_inv_downto);
            when 300  =>  r_division_LUT <= to_sfixed(0.00083333, c_inv_from, c_inv_downto);
            when 301  =>  r_division_LUT <= to_sfixed(0.00083056, c_inv_from, c_inv_downto);
            when 302  =>  r_division_LUT <= to_sfixed(0.00082781, c_inv_from, c_inv_downto);
            when 303  =>  r_division_LUT <= to_sfixed(0.00082508, c_inv_from, c_inv_downto);
            when 304  =>  r_division_LUT <= to_sfixed(0.00082237, c_inv_from, c_inv_downto);
            when 305  =>  r_division_LUT <= to_sfixed(0.00081967, c_inv_from, c_inv_downto);
            when 306  =>  r_division_LUT <= to_sfixed(0.00081699, c_inv_from, c_inv_downto);
            when 307  =>  r_division_LUT <= to_sfixed(0.00081433, c_inv_from, c_inv_downto);
            when 308  =>  r_division_LUT <= to_sfixed(0.00081169, c_inv_from, c_inv_downto);
            when 309  =>  r_division_LUT <= to_sfixed(0.00080906, c_inv_from, c_inv_downto);
            when 310  =>  r_division_LUT <= to_sfixed(0.00080645, c_inv_from, c_inv_downto);
            when 311  =>  r_division_LUT <= to_sfixed(0.00080386, c_inv_from, c_inv_downto);
            when 312  =>  r_division_LUT <= to_sfixed(0.00080128, c_inv_from, c_inv_downto);
            when 313  =>  r_division_LUT <= to_sfixed(0.00079872, c_inv_from, c_inv_downto);
            when 314  =>  r_division_LUT <= to_sfixed(0.00079618, c_inv_from, c_inv_downto);
            when 315  =>  r_division_LUT <= to_sfixed(0.00079365, c_inv_from, c_inv_downto);
            when 316  =>  r_division_LUT <= to_sfixed(0.00079114, c_inv_from, c_inv_downto);
            when 317  =>  r_division_LUT <= to_sfixed(0.00078864, c_inv_from, c_inv_downto);
            when 318  =>  r_division_LUT <= to_sfixed(0.00078616, c_inv_from, c_inv_downto);
            when 319  =>  r_division_LUT <= to_sfixed(0.00078370, c_inv_from, c_inv_downto);
            when 320  =>  r_division_LUT <= to_sfixed(0.00078125, c_inv_from, c_inv_downto);
            when 321  =>  r_division_LUT <= to_sfixed(0.00077882, c_inv_from, c_inv_downto);
            when 322  =>  r_division_LUT <= to_sfixed(0.00077640, c_inv_from, c_inv_downto);
            when 323  =>  r_division_LUT <= to_sfixed(0.00077399, c_inv_from, c_inv_downto);
            when 324  =>  r_division_LUT <= to_sfixed(0.00077160, c_inv_from, c_inv_downto);
            when 325  =>  r_division_LUT <= to_sfixed(0.00076923, c_inv_from, c_inv_downto);
            when 326  =>  r_division_LUT <= to_sfixed(0.00076687, c_inv_from, c_inv_downto);
            when 327  =>  r_division_LUT <= to_sfixed(0.00076453, c_inv_from, c_inv_downto);
            when 328  =>  r_division_LUT <= to_sfixed(0.00076220, c_inv_from, c_inv_downto);
            when 329  =>  r_division_LUT <= to_sfixed(0.00075988, c_inv_from, c_inv_downto);
            when 330  =>  r_division_LUT <= to_sfixed(0.00075758, c_inv_from, c_inv_downto);
            when 331  =>  r_division_LUT <= to_sfixed(0.00075529, c_inv_from, c_inv_downto);
            when 332  =>  r_division_LUT <= to_sfixed(0.00075301, c_inv_from, c_inv_downto);
            when 333  =>  r_division_LUT <= to_sfixed(0.00075075, c_inv_from, c_inv_downto);
            when 334  =>  r_division_LUT <= to_sfixed(0.00074850, c_inv_from, c_inv_downto);
            when 335  =>  r_division_LUT <= to_sfixed(0.00074627, c_inv_from, c_inv_downto);
            when 336  =>  r_division_LUT <= to_sfixed(0.00074405, c_inv_from, c_inv_downto);
            when 337  =>  r_division_LUT <= to_sfixed(0.00074184, c_inv_from, c_inv_downto);
            when 338  =>  r_division_LUT <= to_sfixed(0.00073964, c_inv_from, c_inv_downto);
            when 339  =>  r_division_LUT <= to_sfixed(0.00073746, c_inv_from, c_inv_downto);
            when 340  =>  r_division_LUT <= to_sfixed(0.00073529, c_inv_from, c_inv_downto);
            when 341  =>  r_division_LUT <= to_sfixed(0.00073314, c_inv_from, c_inv_downto);
            when 342  =>  r_division_LUT <= to_sfixed(0.00073099, c_inv_from, c_inv_downto);
            when 343  =>  r_division_LUT <= to_sfixed(0.00072886, c_inv_from, c_inv_downto);
            when 344  =>  r_division_LUT <= to_sfixed(0.00072674, c_inv_from, c_inv_downto);
            when 345  =>  r_division_LUT <= to_sfixed(0.00072464, c_inv_from, c_inv_downto);
            when 346  =>  r_division_LUT <= to_sfixed(0.00072254, c_inv_from, c_inv_downto);
            when 347  =>  r_division_LUT <= to_sfixed(0.00072046, c_inv_from, c_inv_downto);
            when 348  =>  r_division_LUT <= to_sfixed(0.00071839, c_inv_from, c_inv_downto);
            when 349  =>  r_division_LUT <= to_sfixed(0.00071633, c_inv_from, c_inv_downto);
            when 350  =>  r_division_LUT <= to_sfixed(0.00071429, c_inv_from, c_inv_downto);
            when 351  =>  r_division_LUT <= to_sfixed(0.00071225, c_inv_from, c_inv_downto);
            when 352  =>  r_division_LUT <= to_sfixed(0.00071023, c_inv_from, c_inv_downto);
            when 353  =>  r_division_LUT <= to_sfixed(0.00070822, c_inv_from, c_inv_downto);
            when 354  =>  r_division_LUT <= to_sfixed(0.00070621, c_inv_from, c_inv_downto);
            when 355  =>  r_division_LUT <= to_sfixed(0.00070423, c_inv_from, c_inv_downto);
            when 356  =>  r_division_LUT <= to_sfixed(0.00070225, c_inv_from, c_inv_downto);
            when 357  =>  r_division_LUT <= to_sfixed(0.00070028, c_inv_from, c_inv_downto);
            when 358  =>  r_division_LUT <= to_sfixed(0.00069832, c_inv_from, c_inv_downto);
            when 359  =>  r_division_LUT <= to_sfixed(0.00069638, c_inv_from, c_inv_downto);
            when 360  =>  r_division_LUT <= to_sfixed(0.00069444, c_inv_from, c_inv_downto);
            when 361  =>  r_division_LUT <= to_sfixed(0.00069252, c_inv_from, c_inv_downto);
            when 362  =>  r_division_LUT <= to_sfixed(0.00069061, c_inv_from, c_inv_downto);
            when 363  =>  r_division_LUT <= to_sfixed(0.00068871, c_inv_from, c_inv_downto);
            when 364  =>  r_division_LUT <= to_sfixed(0.00068681, c_inv_from, c_inv_downto);
            when 365  =>  r_division_LUT <= to_sfixed(0.00068493, c_inv_from, c_inv_downto);
            when 366  =>  r_division_LUT <= to_sfixed(0.00068306, c_inv_from, c_inv_downto);
            when 367  =>  r_division_LUT <= to_sfixed(0.00068120, c_inv_from, c_inv_downto);
            when 368  =>  r_division_LUT <= to_sfixed(0.00067935, c_inv_from, c_inv_downto);
            when 369  =>  r_division_LUT <= to_sfixed(0.00067751, c_inv_from, c_inv_downto);
            when 370  =>  r_division_LUT <= to_sfixed(0.00067568, c_inv_from, c_inv_downto);
            when 371  =>  r_division_LUT <= to_sfixed(0.00067385, c_inv_from, c_inv_downto);
            when 372  =>  r_division_LUT <= to_sfixed(0.00067204, c_inv_from, c_inv_downto);
            when 373  =>  r_division_LUT <= to_sfixed(0.00067024, c_inv_from, c_inv_downto);
            when 374  =>  r_division_LUT <= to_sfixed(0.00066845, c_inv_from, c_inv_downto);
            when 375  =>  r_division_LUT <= to_sfixed(0.00066667, c_inv_from, c_inv_downto);
            when 376  =>  r_division_LUT <= to_sfixed(0.00066489, c_inv_from, c_inv_downto);
            when 377  =>  r_division_LUT <= to_sfixed(0.00066313, c_inv_from, c_inv_downto);
            when 378  =>  r_division_LUT <= to_sfixed(0.00066138, c_inv_from, c_inv_downto);
            when 379  =>  r_division_LUT <= to_sfixed(0.00065963, c_inv_from, c_inv_downto);
            when 380  =>  r_division_LUT <= to_sfixed(0.00065789, c_inv_from, c_inv_downto);
            when 381  =>  r_division_LUT <= to_sfixed(0.00065617, c_inv_from, c_inv_downto);
            when 382  =>  r_division_LUT <= to_sfixed(0.00065445, c_inv_from, c_inv_downto);
            when 383  =>  r_division_LUT <= to_sfixed(0.00065274, c_inv_from, c_inv_downto);
            when 384  =>  r_division_LUT <= to_sfixed(0.00065104, c_inv_from, c_inv_downto);
            when 385  =>  r_division_LUT <= to_sfixed(0.00064935, c_inv_from, c_inv_downto);
            when 386  =>  r_division_LUT <= to_sfixed(0.00064767, c_inv_from, c_inv_downto);
            when 387  =>  r_division_LUT <= to_sfixed(0.00064599, c_inv_from, c_inv_downto);
            when 388  =>  r_division_LUT <= to_sfixed(0.00064433, c_inv_from, c_inv_downto);
            when 389  =>  r_division_LUT <= to_sfixed(0.00064267, c_inv_from, c_inv_downto);
            when 390  =>  r_division_LUT <= to_sfixed(0.00064103, c_inv_from, c_inv_downto);
            when 391  =>  r_division_LUT <= to_sfixed(0.00063939, c_inv_from, c_inv_downto);
            when 392  =>  r_division_LUT <= to_sfixed(0.00063776, c_inv_from, c_inv_downto);
            when 393  =>  r_division_LUT <= to_sfixed(0.00063613, c_inv_from, c_inv_downto);
            when 394  =>  r_division_LUT <= to_sfixed(0.00063452, c_inv_from, c_inv_downto);
            when 395  =>  r_division_LUT <= to_sfixed(0.00063291, c_inv_from, c_inv_downto);
            when 396  =>  r_division_LUT <= to_sfixed(0.00063131, c_inv_from, c_inv_downto);
            when 397  =>  r_division_LUT <= to_sfixed(0.00062972, c_inv_from, c_inv_downto);
            when 398  =>  r_division_LUT <= to_sfixed(0.00062814, c_inv_from, c_inv_downto);
            when 399  =>  r_division_LUT <= to_sfixed(0.00062657, c_inv_from, c_inv_downto);
            when 400  =>  r_division_LUT <= to_sfixed(0.00062500, c_inv_from, c_inv_downto);
            when 401  =>  r_division_LUT <= to_sfixed(0.00062344, c_inv_from, c_inv_downto);
            when 402  =>  r_division_LUT <= to_sfixed(0.00062189, c_inv_from, c_inv_downto);
            when 403  =>  r_division_LUT <= to_sfixed(0.00062035, c_inv_from, c_inv_downto);
            when 404  =>  r_division_LUT <= to_sfixed(0.00061881, c_inv_from, c_inv_downto);
            when 405  =>  r_division_LUT <= to_sfixed(0.00061728, c_inv_from, c_inv_downto);
            when 406  =>  r_division_LUT <= to_sfixed(0.00061576, c_inv_from, c_inv_downto);
            when 407  =>  r_division_LUT <= to_sfixed(0.00061425, c_inv_from, c_inv_downto);
            when 408  =>  r_division_LUT <= to_sfixed(0.00061275, c_inv_from, c_inv_downto);
            when 409  =>  r_division_LUT <= to_sfixed(0.00061125, c_inv_from, c_inv_downto);
            when 410  =>  r_division_LUT <= to_sfixed(0.00060976, c_inv_from, c_inv_downto);
            when 411  =>  r_division_LUT <= to_sfixed(0.00060827, c_inv_from, c_inv_downto);
            when 412  =>  r_division_LUT <= to_sfixed(0.00060680, c_inv_from, c_inv_downto);
            when 413  =>  r_division_LUT <= to_sfixed(0.00060533, c_inv_from, c_inv_downto);
            when 414  =>  r_division_LUT <= to_sfixed(0.00060386, c_inv_from, c_inv_downto);
            when 415  =>  r_division_LUT <= to_sfixed(0.00060241, c_inv_from, c_inv_downto);
            when 416  =>  r_division_LUT <= to_sfixed(0.00060096, c_inv_from, c_inv_downto);
            when 417  =>  r_division_LUT <= to_sfixed(0.00059952, c_inv_from, c_inv_downto);
            when 418  =>  r_division_LUT <= to_sfixed(0.00059809, c_inv_from, c_inv_downto);
            when 419  =>  r_division_LUT <= to_sfixed(0.00059666, c_inv_from, c_inv_downto);
            when 420  =>  r_division_LUT <= to_sfixed(0.00059524, c_inv_from, c_inv_downto);
            when 421  =>  r_division_LUT <= to_sfixed(0.00059382, c_inv_from, c_inv_downto);
            when 422  =>  r_division_LUT <= to_sfixed(0.00059242, c_inv_from, c_inv_downto);
            when 423  =>  r_division_LUT <= to_sfixed(0.00059102, c_inv_from, c_inv_downto);
            when 424  =>  r_division_LUT <= to_sfixed(0.00058962, c_inv_from, c_inv_downto);
            when 425  =>  r_division_LUT <= to_sfixed(0.00058824, c_inv_from, c_inv_downto);
            when 426  =>  r_division_LUT <= to_sfixed(0.00058685, c_inv_from, c_inv_downto);
            when 427  =>  r_division_LUT <= to_sfixed(0.00058548, c_inv_from, c_inv_downto);
            when 428  =>  r_division_LUT <= to_sfixed(0.00058411, c_inv_from, c_inv_downto);
            when 429  =>  r_division_LUT <= to_sfixed(0.00058275, c_inv_from, c_inv_downto);
            when 430  =>  r_division_LUT <= to_sfixed(0.00058140, c_inv_from, c_inv_downto);
            when 431  =>  r_division_LUT <= to_sfixed(0.00058005, c_inv_from, c_inv_downto);
            when 432  =>  r_division_LUT <= to_sfixed(0.00057870, c_inv_from, c_inv_downto);
            when 433  =>  r_division_LUT <= to_sfixed(0.00057737, c_inv_from, c_inv_downto);
            when 434  =>  r_division_LUT <= to_sfixed(0.00057604, c_inv_from, c_inv_downto);
            when 435  =>  r_division_LUT <= to_sfixed(0.00057471, c_inv_from, c_inv_downto);
            when 436  =>  r_division_LUT <= to_sfixed(0.00057339, c_inv_from, c_inv_downto);
            when 437  =>  r_division_LUT <= to_sfixed(0.00057208, c_inv_from, c_inv_downto);
            when 438  =>  r_division_LUT <= to_sfixed(0.00057078, c_inv_from, c_inv_downto);
            when 439  =>  r_division_LUT <= to_sfixed(0.00056948, c_inv_from, c_inv_downto);
            when 440  =>  r_division_LUT <= to_sfixed(0.00056818, c_inv_from, c_inv_downto);
            when 441  =>  r_division_LUT <= to_sfixed(0.00056689, c_inv_from, c_inv_downto);
            when 442  =>  r_division_LUT <= to_sfixed(0.00056561, c_inv_from, c_inv_downto);
            when 443  =>  r_division_LUT <= to_sfixed(0.00056433, c_inv_from, c_inv_downto);
            when 444  =>  r_division_LUT <= to_sfixed(0.00056306, c_inv_from, c_inv_downto);
            when 445  =>  r_division_LUT <= to_sfixed(0.00056180, c_inv_from, c_inv_downto);
            when 446  =>  r_division_LUT <= to_sfixed(0.00056054, c_inv_from, c_inv_downto);
            when 447  =>  r_division_LUT <= to_sfixed(0.00055928, c_inv_from, c_inv_downto);
            when 448  =>  r_division_LUT <= to_sfixed(0.00055804, c_inv_from, c_inv_downto);
            when 449  =>  r_division_LUT <= to_sfixed(0.00055679, c_inv_from, c_inv_downto);
            when 450  =>  r_division_LUT <= to_sfixed(0.00055556, c_inv_from, c_inv_downto);
            when 451  =>  r_division_LUT <= to_sfixed(0.00055432, c_inv_from, c_inv_downto);
            when 452  =>  r_division_LUT <= to_sfixed(0.00055310, c_inv_from, c_inv_downto);
            when 453  =>  r_division_LUT <= to_sfixed(0.00055188, c_inv_from, c_inv_downto);
            when 454  =>  r_division_LUT <= to_sfixed(0.00055066, c_inv_from, c_inv_downto);
            when 455  =>  r_division_LUT <= to_sfixed(0.00054945, c_inv_from, c_inv_downto);
            when 456  =>  r_division_LUT <= to_sfixed(0.00054825, c_inv_from, c_inv_downto);
            when 457  =>  r_division_LUT <= to_sfixed(0.00054705, c_inv_from, c_inv_downto);
            when 458  =>  r_division_LUT <= to_sfixed(0.00054585, c_inv_from, c_inv_downto);
            when 459  =>  r_division_LUT <= to_sfixed(0.00054466, c_inv_from, c_inv_downto);
            when 460  =>  r_division_LUT <= to_sfixed(0.00054348, c_inv_from, c_inv_downto);
            when 461  =>  r_division_LUT <= to_sfixed(0.00054230, c_inv_from, c_inv_downto);
            when 462  =>  r_division_LUT <= to_sfixed(0.00054113, c_inv_from, c_inv_downto);
            when 463  =>  r_division_LUT <= to_sfixed(0.00053996, c_inv_from, c_inv_downto);
            when 464  =>  r_division_LUT <= to_sfixed(0.00053879, c_inv_from, c_inv_downto);
            when 465  =>  r_division_LUT <= to_sfixed(0.00053763, c_inv_from, c_inv_downto);
            when 466  =>  r_division_LUT <= to_sfixed(0.00053648, c_inv_from, c_inv_downto);
            when 467  =>  r_division_LUT <= to_sfixed(0.00053533, c_inv_from, c_inv_downto);
            when 468  =>  r_division_LUT <= to_sfixed(0.00053419, c_inv_from, c_inv_downto);
            when 469  =>  r_division_LUT <= to_sfixed(0.00053305, c_inv_from, c_inv_downto);
            when 470  =>  r_division_LUT <= to_sfixed(0.00053191, c_inv_from, c_inv_downto);
            when 471  =>  r_division_LUT <= to_sfixed(0.00053079, c_inv_from, c_inv_downto);
            when 472  =>  r_division_LUT <= to_sfixed(0.00052966, c_inv_from, c_inv_downto);
            when 473  =>  r_division_LUT <= to_sfixed(0.00052854, c_inv_from, c_inv_downto);
            when 474  =>  r_division_LUT <= to_sfixed(0.00052743, c_inv_from, c_inv_downto);
            when 475  =>  r_division_LUT <= to_sfixed(0.00052632, c_inv_from, c_inv_downto);
            when 476  =>  r_division_LUT <= to_sfixed(0.00052521, c_inv_from, c_inv_downto);
            when 477  =>  r_division_LUT <= to_sfixed(0.00052411, c_inv_from, c_inv_downto);
            when 478  =>  r_division_LUT <= to_sfixed(0.00052301, c_inv_from, c_inv_downto);
            when 479  =>  r_division_LUT <= to_sfixed(0.00052192, c_inv_from, c_inv_downto);
            when 480  =>  r_division_LUT <= to_sfixed(0.00052083, c_inv_from, c_inv_downto);
            when 481  =>  r_division_LUT <= to_sfixed(0.00051975, c_inv_from, c_inv_downto);
            when 482  =>  r_division_LUT <= to_sfixed(0.00051867, c_inv_from, c_inv_downto);
            when 483  =>  r_division_LUT <= to_sfixed(0.00051760, c_inv_from, c_inv_downto);
            when 484  =>  r_division_LUT <= to_sfixed(0.00051653, c_inv_from, c_inv_downto);
            when 485  =>  r_division_LUT <= to_sfixed(0.00051546, c_inv_from, c_inv_downto);
            when 486  =>  r_division_LUT <= to_sfixed(0.00051440, c_inv_from, c_inv_downto);
            when 487  =>  r_division_LUT <= to_sfixed(0.00051335, c_inv_from, c_inv_downto);
            when 488  =>  r_division_LUT <= to_sfixed(0.00051230, c_inv_from, c_inv_downto);
            when 489  =>  r_division_LUT <= to_sfixed(0.00051125, c_inv_from, c_inv_downto);
            when 490  =>  r_division_LUT <= to_sfixed(0.00051020, c_inv_from, c_inv_downto);
            when 491  =>  r_division_LUT <= to_sfixed(0.00050916, c_inv_from, c_inv_downto);
            when 492  =>  r_division_LUT <= to_sfixed(0.00050813, c_inv_from, c_inv_downto);
            when 493  =>  r_division_LUT <= to_sfixed(0.00050710, c_inv_from, c_inv_downto);
            when 494  =>  r_division_LUT <= to_sfixed(0.00050607, c_inv_from, c_inv_downto);
            when 495  =>  r_division_LUT <= to_sfixed(0.00050505, c_inv_from, c_inv_downto);
            when 496  =>  r_division_LUT <= to_sfixed(0.00050403, c_inv_from, c_inv_downto);
            when 497  =>  r_division_LUT <= to_sfixed(0.00050302, c_inv_from, c_inv_downto);
            when 498  =>  r_division_LUT <= to_sfixed(0.00050201, c_inv_from, c_inv_downto);
            when 499  =>  r_division_LUT <= to_sfixed(0.00050100, c_inv_from, c_inv_downto);
            when 500  =>  r_division_LUT <= to_sfixed(0.00050000, c_inv_from, c_inv_downto);
            when 501  =>  r_division_LUT <= to_sfixed(0.00049900, c_inv_from, c_inv_downto);
            when 502  =>  r_division_LUT <= to_sfixed(0.00049801, c_inv_from, c_inv_downto);
            when 503  =>  r_division_LUT <= to_sfixed(0.00049702, c_inv_from, c_inv_downto);
            when 504  =>  r_division_LUT <= to_sfixed(0.00049603, c_inv_from, c_inv_downto);
            when 505  =>  r_division_LUT <= to_sfixed(0.00049505, c_inv_from, c_inv_downto);
            when 506  =>  r_division_LUT <= to_sfixed(0.00049407, c_inv_from, c_inv_downto);
            when 507  =>  r_division_LUT <= to_sfixed(0.00049310, c_inv_from, c_inv_downto);
            when 508  =>  r_division_LUT <= to_sfixed(0.00049213, c_inv_from, c_inv_downto);
            when 509  =>  r_division_LUT <= to_sfixed(0.00049116, c_inv_from, c_inv_downto);
            when 510  =>  r_division_LUT <= to_sfixed(0.00049020, c_inv_from, c_inv_downto);
            when 511  =>  r_division_LUT <= to_sfixed(0.00048924, c_inv_from, c_inv_downto);
            when 512  =>  r_division_LUT <= to_sfixed(0.00048828, c_inv_from, c_inv_downto);
            when 513  =>  r_division_LUT <= to_sfixed(0.00048733, c_inv_from, c_inv_downto);
            when 514  =>  r_division_LUT <= to_sfixed(0.00048638, c_inv_from, c_inv_downto);
            when 515  =>  r_division_LUT <= to_sfixed(0.00048544, c_inv_from, c_inv_downto);
            when 516  =>  r_division_LUT <= to_sfixed(0.00048450, c_inv_from, c_inv_downto);
            when 517  =>  r_division_LUT <= to_sfixed(0.00048356, c_inv_from, c_inv_downto);
            when 518  =>  r_division_LUT <= to_sfixed(0.00048263, c_inv_from, c_inv_downto);
            when 519  =>  r_division_LUT <= to_sfixed(0.00048170, c_inv_from, c_inv_downto);
            when 520  =>  r_division_LUT <= to_sfixed(0.00048077, c_inv_from, c_inv_downto);
            when others => r_division_LUT <= to_sfixed(0.00048077, c_inv_from, c_inv_downto);
        end case;

    else
    --Do nothing
    end if;
end if;
end process;




end Behavioral;
