library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use ieee.fixed_pkg.all;
use IEEE.NUMERIC_STD.ALL;


entity sync_sollwert is
Port (
	--Inputs
		i_clk                           : in std_logic;
		i_Start                         : in  STD_LOGIC;
		i_Reset                         : in std_logic;
		i_theta_UN 						: in sfixed (2 downto -21);
		i_i_d_soll_UN					: in sfixed (10 downto -13);
		i_freigabe_opal 				: in std_logic;
	--Outputs
		o_sollwert 						: out sfixed (10 downto -13);
		o_trigger_sprung 				: out std_logic;
		o_Fertig  : out STD_LOGIC
);
end sync_sollwert;

architecture Behavioral of sync_sollwert is

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_STARTE_BERECHNUNGEN,
--                     S_WARTE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
--inbound
signal r_Start  : STD_LOGIC := '0';
signal r_theta_UN 						:sfixed (2 downto -21):= (others=>'0');
signal r_i_d_soll_UN						:sfixed (10 downto -13):= (others=>'0');
signal r_freigabe_opal  : STD_LOGIC := '0';
--outbound
signal r_Fertig : STD_LOGIC := '0';
signal r_sollwert         : sfixed (10 downto -13):= (others=>'0');
signal r_trigger_sprung : STD_LOGIC := '0';
--internal signals
signal r_pll_is_null    : STD_LOGIC := '0';
constant lower_limit   : sfixed (2 downto -21) := to_sfixed( -0.1, 2, -21);
constant upper_limit   : sfixed (2 downto -21) := to_sfixed( 0.1, 2, -21);
signal r_sollwert_tmp         : sfixed (10 downto -13):= (others=>'0');

begin

--# KOMBINATORIK #
--outbound
o_Fertig <= r_Fertig;
o_sollwert <= r_sollwert;
o_trigger_sprung <= r_trigger_sprung;

-- ############################ ABLAUF Zustandsautomat #############################################

--# PROZESSE #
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
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;
      
    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_STARTE_BERECHNUNGEN;
      
    when S_STARTE_BERECHNUNGEN =>
      next_state <= S_Fertig;--S_WARTE;
      
--    when S_WARTE =>
--      next_state <= S_FERTIG;

    when S_FERTIG =>
      if r_Start = '0' then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

LOKALE_SPEICHERUNG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
		r_theta_UN <= i_theta_UN;
		r_i_d_soll_UN <= i_i_d_soll_UN;
		r_freigabe_opal <= i_freigabe_opal;
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;

BERECHNUNGEN : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_STARTE_BERECHNUNGEN =>
	if ( ( (r_theta_UN >= lower_limit) AND (r_theta_UN <= upper_limit) ) ) then
            r_pll_is_null <= '1';
        else
            r_pll_is_null <= '0';
        end if;
		
	if (r_pll_is_null =  '1') then
	r_sollwert <= r_i_d_soll_UN;
		else
		--tue nichts
		end if;	
		
	if (  (r_pll_is_null = '1') AND (r_freigabe_opal = '1') ) then
	r_trigger_sprung <= '1';
	else
	r_trigger_sprung <= '0';
	end if;	
		
      when others =>
        -- tue nichts;
    end case;
  end if;
end process;


end Behavioral;