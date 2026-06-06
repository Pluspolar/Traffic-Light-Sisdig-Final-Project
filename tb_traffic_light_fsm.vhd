library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity traffic_light_fsm_tb is
end traffic_light_fsm_tb;

architecture Simulation of traffic_light_fsm_tb is

    component traffic_light_fsm
        Port (
            clk         : in  STD_LOGIC;
            reset       : in  STD_LOGIC;
            pedestrian  : in  STD_LOGIC;
            red         : out STD_LOGIC;
            yellow      : out STD_LOGIC;
            green       : out STD_LOGIC;
            walk        : out STD_LOGIC
        );
    end component;

    signal tb_clk        : STD_LOGIC := '0';
    signal tb_reset      : STD_LOGIC := '0';
    signal tb_pedestrian : STD_LOGIC := '0';
    signal tb_red        : STD_LOGIC;
    signal tb_yellow     : STD_LOGIC;
    signal tb_green      : STD_LOGIC;
    signal tb_walk       : STD_LOGIC;

    -- Clock period constant (10 ns = 100 MHz)
    constant CLK_PERIOD  : time := 10 ns;

begin

    UUT : traffic_light_fsm
        port map (
            clk        => tb_clk,
            reset      => tb_reset,
            pedestrian => tb_pedestrian,
            red        => tb_red,
            yellow     => tb_yellow,
            green      => tb_green,
            walk       => tb_walk
        );

    CLK_GEN : process
    begin
        tb_clk <= '0';
        wait for CLK_PERIOD / 2;
        tb_clk <= '1';
        wait for CLK_PERIOD / 2;
    end process CLK_GEN;

    STIMULUS : process
    begin

        --  TEST 1: Apply Reset
        --  Expected: FSM enters S_GREEN, all lights reset

        tb_reset      <= '1';
        tb_pedestrian <= '0';
        wait for 3 * CLK_PERIOD;

        tb_reset <= '0';
        wait for CLK_PERIOD;

        --  TEST 2: Normal cycle WITHOUT pedestrian
        --  Expected: GREEN -> YELLOW -> RED -> GREEN ...

        tb_pedestrian <= '0';

        wait for 15 * CLK_PERIOD;

        --  TEST 3: Pedestrian button pressed DURING RED state
        --  Expected: RED -> WALK -> GREEN

        wait for 10 * CLK_PERIOD;

        tb_pedestrian <= '1';
        wait for 6 * CLK_PERIOD;

        tb_pedestrian <= '0';
        wait for 10 * CLK_PERIOD;

        --  TEST 4: Mid-simulation Reset
        --  Expected: FSM returns to S_GREEN immediately

        tb_reset <= '1';
        wait for 2 * CLK_PERIOD;
        tb_reset <= '0';
        wait for 5 * CLK_PERIOD;

        --  TEST 5: Multiple pedestrian cycles

        wait for 20 * CLK_PERIOD; 
        tb_pedestrian <= '1';
        wait for 8 * CLK_PERIOD;
        tb_pedestrian <= '0';
        wait for 20 * CLK_PERIOD;

    	wait;

    end process STIMULUS;

end Simulation;
