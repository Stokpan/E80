-----------------------------------------------------------------------
-- E80 256x8bit multiport RAM
-- Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
-- Stores 255 words in 8-bit flip flops.
-- Loads the code from Program.vhdl to the RAM on synchronous reset.
-- Reads instruction words [PC] and [PC+1] using wiring for the latter.
-- Reads or writes a data word at MemAddr.
-- Outputs the entire RAM array for LED display per the .MONITOR directive.
-----------------------------------------------------------------------

LIBRARY ieee;
USE ieee.std_logic_1164.ALL, work.support.ALL, work.program.ALL;
ENTITY RAM IS PORT (
	CLK        : IN STD_LOGIC;
	Reset      : IN STD_LOGIC; -- resets the Program data
	PC         : IN WORD;      -- program counter pointing to Instr1
	MemAddr    : IN WORD;      -- address for Mem and MemNext
	MemWriteEn : IN STD_LOGIC; -- MemAddr write enable
	MemNext    : IN WORD;      -- if MemWriteEn, MemNext → [MemAddr]
	Instr1     : OUT WORD;     -- [PC]
	Instr2     : OUT WORD;     -- [PC+1]
	Mem        : OUT WORD;     -- [MemAddr]
	RAM        : OUT WORDx256  -- RAM storage (+ LED display)
); END;
ARCHITECTURE a1 OF RAM IS
    SIGNAL intAddr, intPC : NATURAL RANGE 0 TO 255;
    SIGNAL RAMshift : WORDx256; -- +1 shifted view of RAM
BEGIN
	-------------------------------------------------------------------
	-- Input
	-------------------------------------------------------------------
    intAddr <= int(MemAddr);
    DFF_Array: FOR i IN 0 TO 254 GENERATE
        SIGNAL D : WORD;
    BEGIN
		DFF_inst : ENTITY work.BasicDFF PORT MAP(CLK, D, RAM(i));
		D <=
			Program(i) WHEN Reset = '1'                      ELSE
			MemNext    WHEN MemWriteEn = '1' AND i = intAddr ELSE
			RAM(i);
    END GENERATE;
    RAM(255) <= x"UU"; -- DIP input address
	-------------------------------------------------------------------
	-- Output
	-------------------------------------------------------------------
    Mem <= RAM(intAddr);
    intPC <= int(PC);
    Instr1 <= RAM(intPC); -- [PC]
	RAMshift <= RAM(1 TO 255) & x"UU"; -- RAMshift(i) = RAM(i+1)
    Instr2 <= RAMshift(intPC); -- [PC+1]
END;