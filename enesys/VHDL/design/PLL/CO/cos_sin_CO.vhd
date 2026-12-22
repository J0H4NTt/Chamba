----------------------------------------------------------------------------------
-- Company: 
-- Engineer: Chhor
-- 
-- Create Date: 07.12.2021 11:50:42
-- Design Name: 
-- Module Name: cos_sin_CO - Behavioral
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

entity cos_sin_CO is
  Port ( 
    i_Clk     : in  STD_LOGIC;
    i_Reset   : in  STD_LOGIC;
    i_Start   : in  STD_LOGIC;
    i_theta   : in  sfixed (2 downto -21);
    o_cos_phi : out sfixed (2 downto -21);
    o_sin_phi : out sfixed (2 downto -21);
    o_Fertig  : out STD_LOGIC
  );
end cos_sin_CO;

architecture Behavioral of cos_sin_CO is

--# COMPONENT #

COMPONENT CORDIC_sin_cos
  PORT (
    aclk : IN STD_LOGIC;
    -- aclken : IN STD_LOGIC;
    -- aresetn : IN STD_LOGIC;
    s_axis_phase_tvalid : IN STD_LOGIC;
    s_axis_phase_tready : OUT STD_LOGIC;
    s_axis_phase_tdata : IN STD_LOGIC_VECTOR(23 DOWNTO 0);
    m_axis_dout_tvalid : OUT STD_LOGIC;
    m_axis_dout_tdata : OUT STD_LOGIC_VECTOR(47 DOWNTO 0)
  );
END COMPONENT;

--# SIGNALE #

-- Signale fuer den CORDIC-Block:
signal CORDIC_phase_tvalid : STD_LOGIC;
signal CORDIC_phase_tready : STD_LOGIC;
signal CORDIC_phase_tdata  : STD_LOGIC_VECTOR(23 DOWNTO 0);
signal CORDIC_dout_tvalid  : STD_LOGIC;
signal CORDIC_dout_tdata   : STD_LOGIC_VECTOR(47 DOWNTO 0);

-- Zustandsautomat
type state_type is ( S_WARTE_START,
                     S_LOKALE_SPEICHERUNG_EINGAENGE, -- Puffer
                     S_WARTE_CORDIC_BEREIT,
                     S_STARTE_CORDIC,
                     S_WARTE_CORDIC_FERTIG,
                     S_SPEICHERE_AUSGABE,
                     S_FERTIG 
                    );
signal state, next_state : state_type := S_WARTE_START;

-- Entity Signale
signal r_Eingang_Start, r_Fertig : STD_LOGIC := '0';

-- Eingangssignale
signal r_Eingabe_Phase : sfixed (2 downto -21) := (others => '0');

-- Ausgangssignale
signal r_Ausgabe_COS : sfixed (1 downto -22) := (others => '0');
signal r_Ausgabe_SIN : sfixed (1 downto -22) := (others => '0');


begin

--# INSTANZEN #

CORDIC : CORDIC_sin_cos
  PORT MAP (
    aclk                => i_Clk,
    -- aclken              => '1',
    -- aresetn             => '0',--i_Reset,
    s_axis_phase_tvalid => CORDIC_phase_tvalid,
    s_axis_phase_tready => CORDIC_phase_tready,
    s_axis_phase_tdata  => CORDIC_phase_tdata,
    m_axis_dout_tvalid  => CORDIC_dout_tvalid,
    m_axis_dout_tdata   => CORDIC_dout_tdata
  );

--# KOMBINATORIK #

CORDIC_phase_tdata <= to_stdlogicvector(r_Eingabe_Phase);

o_Fertig <= r_Fertig;

o_cos_phi <= resize(r_Ausgabe_COS,2,-21);
o_sin_phi <= resize(r_Ausgabe_SIN,2,-21);


--# PROZESSE #

SYNC_PROZESS : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    if i_Reset = '1' then
      state <= S_WARTE_START;
      r_Eingang_Start <= '0';
    else
      state <= next_state;
      r_Eingang_Start <= i_Start;
    end if;
  end if;
end process;

NEXT_STATE_DECODE : process(state, r_Eingang_Start, CORDIC_phase_tready, CORDIC_dout_tvalid)
begin
  case (state) is
    when S_WARTE_START =>
      if r_Eingang_Start = '1' then
        next_state <= S_LOKALE_SPEICHERUNG_EINGAENGE;
      else
        next_state <= S_WARTE_START;
      end if;

    when S_LOKALE_SPEICHERUNG_EINGAENGE =>
      next_state <= S_WARTE_CORDIC_BEREIT;

    when S_WARTE_CORDIC_BEREIT =>
      if CORDIC_phase_tready = '1' then
        next_state <= S_STARTE_CORDIC;
      else
        next_state <= S_WARTE_CORDIC_BEREIT;
      end if;

    when S_STARTE_CORDIC =>
      next_state <= S_WARTE_CORDIC_FERTIG;

    when S_WARTE_CORDIC_FERTIG =>
      if (CORDIC_dout_tvalid = '1') then
        next_state <= S_SPEICHERE_AUSGABE;
      else
        next_state <= S_WARTE_CORDIC_FERTIG;
      end if;

    when S_SPEICHERE_AUSGABE =>
      next_state <= S_FERTIG;

    when S_FERTIG =>
      if (r_Eingang_Start = '0') then
        next_state <= S_WARTE_START; 
      else
        next_state <= S_FERTIG;
      end if;
      
  end case;
end process;

CORDIC_CONTROL : process(state)
begin
  case (state) is
    when S_STARTE_CORDIC =>
      CORDIC_phase_tvalid <= '1';

    when others =>
      CORDIC_phase_tvalid <= '0';

  end case;
end process;

LOKALE_SPEICHERUNG_EINGAENGE : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_LOKALE_SPEICHERUNG_EINGAENGE =>
        r_Eingabe_Phase <= resize(i_theta,r_Eingabe_Phase); -- Passe Format in 3.x (also 2 downto -X) an (CORDIC PHASEIN Anforderung)

      when others =>
        -- Nichts zu tun.

    end case;
  end if;
end process;

SPEICHERE_ERGEBNIS : process(i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_SPEICHERE_AUSGABE => 
        r_Ausgabe_COS <= to_sfixed(CORDIC_dout_tdata(23 downto  0), r_Ausgabe_COS);
        r_Ausgabe_SIN <= to_sfixed(CORDIC_dout_tdata(47 downto 24), r_Ausgabe_SIN);

      when others =>
        -- Nichts zu tun.
        
    end case;
  end if;
end process;

ENTITY_FERTIG : process (i_Clk)
begin
  if rising_edge(i_Clk) then
    case (state) is
      when S_FERTIG => r_Fertig <= '1';
      when others   => r_Fertig <= '0';
    end case;
  end if;
end process;


end Behavioral;
