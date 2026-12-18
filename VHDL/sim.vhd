-----------------------------------------------------------------------
-- E80 Computer Simulation Top Unit
-- Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
-- Runs the E80 Computer on a simulated clock after a short reset.
-- Gates the clock to low on Halt, or on an undefined instruction after
-- reset, to end simulation on GHDL.
-- Shows the instruction being executed from the RAM, in addition to the
-- PC and Registers provided by the Computer.
-- Generates .MONITOR as 64 bit vector to show in an ASCII row and as
-- an 8x8 bit array to show in 8 binary rows.
-- Stops the simulation if the PC reaches 255 (Instr2 is at PC+1)
-----------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL, work.support.ALL, work.program.ALL;
ENTITY sim IS END;
ARCHITECTURE a1 OF sim IS
	SIGNAL CLK           : STD_LOGIC := '1';
	SIGNAL Reset         : STD_LOGIC := '1';
	SIGNAL DIPinput      : WORD := SIMDIP_directive;
	SIGNAL PC            : WORD;
	SIGNAL Instr1        : WORD;
	SIGNAL Instr2        : WORD;
	SIGNAL R             : WORDx8;
	SIGNAL RAM           : WORDx256;
	SIGNAL Halt          : STD_LOGIC;
	SIGNAL MonitorVector : STD_LOGIC_VECTOR(0 TO 63);
	SIGNAL MonitorArray  : WORDx8;
BEGIN
	Halt <= '1' WHEN IS_X(Instr1) AND Reset = '0' ELSE R(6)(0);
	CLK <= '0' AFTER 50 ps WHEN CLK OR Halt ELSE '1' AFTER 50 ps;
	Reset <= '0' AFTER 120 ps;
	PROCESS (ALL) BEGIN
		IF PC = x"FF" THEN
			REPORT "Program Counter out of bounds" SEVERITY warning;
			std.env.stop;
		ELSE
			Instr1 <= RAM(int(PC));
			Instr2 <= RAM(int(PC)+1);
		END IF;
	END PROCESS;
	Computer: ENTITY work.Computer PORT MAP (
		CLK,
		Reset,
		DIPinput,
		PC,
		R,
		RAM);
	MonitorBlock: FOR i IN 0 TO 7 GENERATE
		MonitorVector(8*i TO 8*i+7) <= RAM(MONITOR_directive + i);
		MonitorArray(i) <= RAM(MONITOR_directive + i);
	END GENERATE;
END;