library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity traffic_light_fsm is
    Port (
        clk         : in  STD_LOGIC; -- System clock
        reset       : in  STD_LOGIC; -- Synchronous reset (active HIGH)
        pedestrian  : in  STD_LOGIC; -- Pedestrian button press
        red         : out STD_LOGIC; -- Red light output
        yellow      : out STD_LOGIC; -- Yellow light output
        green       : out STD_LOGIC; -- Green light output
        walk        : out STD_LOGIC  -- Walk signal output
    );
end traffic_light_fsm;

architecture Behavioral of traffic_light_fsm is

    type state_type is (
        S_GREEN,    -- State 0: Green  light active
        S_YELLOW,   -- State 1: Yellow light active
        S_RED,      -- State 2: Red    light active
        S_WALK      -- State 3: Walk   signal active
    );

    signal current_state : state_type;
    signal next_state    : state_type; 

    signal timer         : UNSIGNED(3 downto 0);

    constant GREEN_TIME  : UNSIGNED(3 downto 0) := "0101";
    constant YELLOW_TIME : UNSIGNED(3 downto 0) := "0010";
    constant RED_TIME    : UNSIGNED(3 downto 0) := "0100";
    constant WALK_TIME   : UNSIGNED(3 downto 0) := "0011";

begin

    STATE_REG : process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                current_state <= S_GREEN;   
                timer         <= (others => '0');
            else
                current_state <= next_state;

                if current_state /= next_state then
                    timer <= (others => '0');
                else
                    timer <= timer + 1;
                end if;
            end if;
        end if;
    end process STATE_REG;


    NEXT_STATE_LOGIC : process(current_state, timer, pedestrian)
    begin
        next_state <= current_state;

        case current_state is

            when S_GREEN =>
                if timer >= GREEN_TIME then
                    next_state <= S_YELLOW;
                end if;

            when S_YELLOW =>
                if timer >= YELLOW_TIME then
                    next_state <= S_RED;
                end if;

            when S_RED =>
                if timer >= RED_TIME then
                    if pedestrian = '1' then
                        next_state <= S_WALK;
                    else
                        next_state <= S_GREEN;
                    end if;
                end if;

            when S_WALK =>
                if timer >= WALK_TIME then
                    next_state <= S_GREEN;
                end if;

            when others =>
                next_state <= S_GREEN;

        end case;
    end process NEXT_STATE_LOGIC;


    OUTPUT_LOGIC : process(current_state)
    begin
        red    <= '0';
        yellow <= '0';
        green  <= '0';
        walk   <= '0';

        case current_state is
            when S_GREEN  => green  <= '1';
            when S_YELLOW => yellow <= '1';
            when S_RED    => red    <= '1';
            when S_WALK   => red    <= '1';
                             walk   <= '1';
            when others   => null;
        end case;
    end process OUTPUT_LOGIC;

end Behavioral;
