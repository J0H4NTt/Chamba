----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 28.08.2025 13:17:43
-- Design Name: 
-- Module Name: Bilde_Betrag_Complex - Behavioral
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
--use IEEE.NUMERIC_STD.ALL;

-- Uncomment the following library declaration if instantiating
-- any Xilinx leaf cells in this code.
--library UNISIM;
--use UNISIM.VComponents.all;

entity Bilde_Betrag_Complex is
    Port (
            i_Clk                   : in STD_LOGIC; 
            i_Reset                 : in  STD_LOGIC; 
            i_Start                 : in  STD_LOGIC; 
            i_U_PLL_UN_alpha        : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz fuer Vorsteuerung
            i_jU_PLL_UN_beta        : in sfixed (10 downto -7);       -- Spannungsvorgabe Netz fuer Vorsteuerung
            o_U_PLL_UN_ample        : out sfixed (10 downto -13); 
            o_Fertig                : out STD_LOGIC 
    );
end Bilde_Betrag_Complex;

architecture Behavioral of Bilde_Betrag_Complex is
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


COMPONENT mult_dsp_24_24_48
    PORT (
        CLK : IN STD_LOGIC;
        A : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
        B : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
        CE : IN STD_LOGIC;
        SCLR : IN STD_LOGIC;
        P : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
    );
end component;


COMPONENT add_dsp_48_48_48
    PORT (
        A : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
        B : IN STD_LOGIC_VECTOR(47 DOWNTO 0);
        CLK : IN STD_LOGIC;
        CE : IN STD_LOGIC;
        SCLR : IN STD_LOGIC;
        S : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
    );
end component;

component resize_sfixed is
    Generic
(
    a : integer;        -- Eingangswert im Q-Format Qa.b
    b : integer;
    c : integer;        -- Ausgangswert im Q-Format Qc.d
    d : integer
);
Port (
    i_ab  : in sfixed (a downto b);     --Eingangswert
    o_cd  : out sfixed (c downto d)    --Ausgangswert
);
end component;






-- ##################################################################################################################################
-- signal declaration
--Signale der Wurzel
signal r_validin_fuersqrt		    : STD_LOGIC			:= '0';
signal r_validout_sqrt			    : STD_LOGIC			:= '0';
signal r_datain_sqrt				: STD_LOGIC_VECTOR (23 downto 0) 	:= (others => '0');
signal r_dataout_sqrt			    : STD_LOGIC_VECTOR (15 downto 0) 	:= (others => '0');

-- Signale der Addition
signal r_Add_alpha  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal r_Add_beta   : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal r_Add_Summe  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal r_ADD_CE   : STD_LOGIC := '0';

-- Signale der Multiplikation
signal MULT_alpha_A  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_alpha_B  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_alpha_Ergebnis  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');
signal MULT_CE : STD_LOGIC := '0';
signal MULT_beta_A  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_beta_B  : STD_LOGIC_VECTOR(23 DOWNTO 0) := (others => '0');
signal MULT_beta_Ergebnis  : STD_LOGIC_VECTOR(47 DOWNTO 0) := (others => '0');

--

-- Entitysignale 
signal Clk                     : STD_LOGIC; 
signal r_Reset                 : STD_LOGIC; 
signal r_Start                 : STD_LOGIC; 
signal r_U_PLL_UN_alpha        : sfixed (10 downto -7);       -- Spannungsvorgabe Netz fuer Vorsteuerung
signal r_jU_PLL_UN_beta        : sfixed (10 downto -7);       -- Spannungsvorgabe Netz fuer Vorsteuerung
signal r_U_PLL_UN_ample        : sfixed (10 downto -13):=(others =>'0'); 
signal r_Fertig                : STD_LOGIC; 
-- Signale Resize
signal r_U_PLL_UN_alpha_re        : sfixed (10 downto -13);       -- Spannungsvorgabe Netz fuer Vorsteuerung
signal r_jU_PLL_UN_beta_re        : sfixed (10 downto -13);       -- Spannungsvorgabe Netz fuer Vorsteuerung

-- Entity Signale
signal r_Eingabe_Start : STD_LOGIC := '0';

-- Zustandsautomat:
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE,
                     S_UMWANDELNINSTD,
                     S_QUADR_MULT_START,
                     S_QUADR_MULT_WARTE,
                     S_QUADR_MULT_FERTIG,
                     S_QUADR_ADD_START,
                     S_QUADR_ADD_WARTE_1,
                     S_QUADR_ADD_WARTE_2,
                     S_QUADR_ADD_FERTIG,
                     S_QUADR_SQRT_START,
                     S_QUADR_SQRT_WARTE,
                     S_QUADR_SQRT_FERTIG,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;








begin
-- ################################################################################################
-- component instantiation

MULT_1 : mult_dsp_24_24_48
  PORT MAP (
    CLK  => i_Clk,
    A    => MULT_alpha_A,
    B    => MULT_alpha_B,
    CE   => MULT_CE,
    SCLR => i_Reset,
    P    => MULT_alpha_Ergebnis
);


MULT_2 : mult_dsp_24_24_48
  PORT MAP (
    CLK  => i_Clk,
    A    => MULT_beta_A,
    B    => MULT_beta_B,
    CE   => MULT_CE,
    SCLR => i_Reset,
    P    => MULT_beta_Ergebnis
);


Resise_U_PLL_alpha : resize_sfixed 
    Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -7,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -13
)
Port map (
        i_ab  => r_U_PLL_UN_alpha,    --Eingangswert
        o_cd  => r_U_PLL_UN_alpha_re   --Ausgangswert
);


Resise_U_PLL_beta : resize_sfixed 
    Generic map (
    a => 10,        -- Eingangswert im Q-Format Qa.b
    b => -7,
    c => 10,        -- Ausgangswert im Q-Format Qc.d
    d => -13
)
Port map (
        i_ab  => r_jU_PLL_UN_beta,   --Eingangswert
        o_cd  => r_jU_PLL_UN_beta_re   --Ausgangswert
);


Addition : add_dsp_48_48_48
    PORT map (
        A    => r_Add_alpha,
        B    => r_Add_beta,
        CLK  => i_Clk,
        CE   => r_ADD_CE,
        SCLR => i_Reset,
        S    => r_Add_Summe
);

Bilde_Wurzel : CORDIC_sqrt 
	Port map (
		aclk                    => i_Clk,
		s_axis_cartesian_tvalid => r_validin_fuersqrt,
		s_axis_cartesian_tdata  => r_datain_sqrt,
		m_axis_dout_tvalid      => r_validout_sqrt,
		m_axis_dout_tdata       => r_dataout_sqrt
	);








-- ################################################################################################
-- Prozesse
SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Eingabe_Start <= '0';
    else
      state <= next_state;
      r_Eingabe_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingabe_Start, r_validout_sqrt)
begin
  case (state) is
    when S_WARTE_START =>
      if (r_Eingabe_Start = '1') then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_UMWANDELNINSTD;
      
   when S_UMWANDELNINSTD =>
      next_state <= S_QUADR_MULT_START;
      
    when S_QUADR_MULT_START =>
      next_state <= S_QUADR_MULT_WARTE;
      
    when S_QUADR_MULT_WARTE =>
      next_state <= S_QUADR_MULT_FERTIG;
      
    when S_QUADR_MULT_FERTIG =>
      next_state <= S_QUADR_ADD_START;
      
    when S_QUADR_ADD_START =>
      next_state <= S_QUADR_ADD_WARTE_1;
      
--    when S_QUADR_ADD_WARTE_1 =>
--      next_state <= S_QUADR_ADD_FERTIG;
        
    when S_QUADR_ADD_WARTE_1 =>
      next_state <= S_QUADR_ADD_WARTE_2;
--      
    when S_QUADR_ADD_WARTE_2 =>
      next_state <= S_QUADR_ADD_FERTIG;
      
    when S_QUADR_ADD_FERTIG =>
      next_state <= S_QUADR_SQRT_START;
     
    when S_QUADR_SQRT_START =>
      next_state <= S_QUADR_SQRT_WARTE;
      
    when S_QUADR_SQRT_WARTE =>
        if (r_validout_sqrt = '1') then
            next_state	<= S_QUADR_SQRT_FERTIG; -- warten bis cordic fertig ist die Wurzel zu bilden
        else
            next_state	<= S_QUADR_SQRT_WARTE;
        end if;
    
    when S_QUADR_SQRT_FERTIG =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingabe_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
    when others =>
    --Do nothing  
     
  end case;
end process;

BRECHNE_Betrag_Complex : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
    
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_U_PLL_UN_alpha <= i_U_PLL_UN_alpha;
        r_jU_PLL_UN_beta <= i_jU_PLL_UN_beta; 
     when S_UMWANDELNINSTD =>
        MULT_alpha_A <= STD_LOGIC_VECTOR(r_U_PLL_UN_alpha_re);--sf 10,-13 -> std 23, 0
        MULT_alpha_B <= STD_LOGIC_VECTOR(r_U_PLL_UN_alpha_re);
        MULT_beta_A <= STD_LOGIC_VECTOR(r_jU_PLL_UN_beta_re);
        MULT_beta_B <= STD_LOGIC_VECTOR(r_jU_PLL_UN_beta_re);
        
      when S_QUADR_MULT_START =>
        MULT_CE <= '1';
      
      when S_QUADR_MULT_FERTIG =>
        MULT_CE <= '0';
        r_Add_alpha <= MULT_alpha_Ergebnis(47 downto 0); 
        r_Add_beta <= MULT_beta_Ergebnis(47 downto 0);
        
      when S_QUADR_ADD_START =>
        r_ADD_CE <= '1';
       
      when S_QUADR_ADD_FERTIG =>
        r_ADD_CE <= '0';
        r_datain_sqrt <= r_Add_Summe(47 downto 24); --std 23,0 (sf 21,-2)
        
      when S_QUADR_SQRT_START =>
        r_validin_fuersqrt <= '1';
      
      when S_QUADR_SQRT_FERTIG =>
        r_U_PLL_UN_ample <= resize(to_sfixed(r_dataout_sqrt,14,-1),10,-13); --Erg Wurzel: std 15,0 (sf 14,-1) -> Wert_Strombegr: sf 10,-13
        r_validin_fuersqrt <= '0';
      
      when others =>
        -- tue nichts;
        
    end case;
  end if;
end process;

ENTITY_FERTIG : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;



-- ################################################################################################
--# combinational assignments
o_U_PLL_UN_ample <= r_U_PLL_UN_ample;
o_Fertig <= r_Fertig;
END Behavioral;