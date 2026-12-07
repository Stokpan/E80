-----------------------------------------------------------------------
-- E80 Arithmetic Logic Unit
-- Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
-- Performs addition, subtraction, rotation, and logical operations.
-- The calculated result and/or flags are discarded in some operations.
-----------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL, work.support.ALL;
ENTITY ALU IS PORT (
	ALUop    : IN STD_LOGIC_VECTOR(3 DOWNTO 0);
	ALUinA   : IN WORD;
	ALUinB   : IN WORD;
	FlagsIn  : IN WORD; -- Carry, Zero, Sign, Overflow, ---, Halt
	ALUout   : OUT WORD;
	FlagsOut : OUT WORD
); END;
ARCHITECTURE a1 OF ALU IS
	ALIAS A IS ALUinA;
	ALIAS B IS ALUinB;
	-- ALU Decoder output
	SIGNAL isADD, isSUB, isROR, isAND, isOR, isXOR, isRSHIFT, isCMP, isLSHIFT,
	       isBIT, isDCR, isINR, updCV, updZS : STD_LOGIC;
	-- Adder input / output
	SIGNAL AdderB : WORD; -- B input or 1 for INR/DCR
	SIGNAL Sum : WORD;
	SIGNAL Sum_C, Sum_V : STD_LOGIC;
	-- Barrel shifter output
	SIGNAL Rotated : WORD;
	-- Result signals (assigned to ALUout/FlagsOut or ignored)
	SIGNAL Result : WORD;
	SIGNAL C, Z, S, V : STD_LOGIC;
BEGIN
	-----------------------------------+------------------------------+------+
	-- ALUop Decoder                   | ALUout                       | CZSV |
	-----------------------------------+------------------------------+------+
	isADD    <= ALUop ?= "0010";     --| A + B                        | **** |
	isSUB    <= ALUop ?= "-011";     --| A - B (includes CMP)         | **** |
	isAND    <= ALUop ?= "-100";     --| A AND B (includes BIT)       |  **  |
	isOR     <= ALUop ?= "0101";     --| A OR B                       |  **  |
	isXOR    <= ALUop ?= "0110";     --| A XOR B                      |  **  |
	isROR    <= ALUop ?= "0111";     --| A rotated by B mod 8 bits    |  **  |
	isLSHIFT <= ALUop ?= "1010";     --| A << 1, C ← A(7), V ← S flip | **** |
	isCMP    <= ALUop ?= "1011";     --| SUB, discard result          | **** |
	isBIT    <= ALUop ?= "1100";     --| AND, discard result          |  **  |
	isRSHIFT <= ALUop ?= "1101";     --| A >> 1, C ← A(0), V ← S flip | **** |
	isDCR    <= ALUop ?= "1110";     --| A - 1 (PUSH, CALL)           |      |
	isINR    <= ALUop ?= "1111";     --| A + 1 (POP, RETURN)          |      |
	updCV    <= isADD OR isSUB OR isRSHIFT OR isLSHIFT; -- update C & V flags
	updZS    <= isINR NOR isDCR;                        -- update Z & S flags
	-------------------------------------------------------------------
	-- Adder / Subtractor
	-------------------------------------------------------------------
	AdderB <= B WHEN isDCR NOR isINR ELSE x"01";
	AddSub : ENTITY work.Adder PORT MAP (
		A,
		AdderB,
		isSUB OR isDCR, -- 1 = subtraction (includes CMP)
		Sum,
		Sum_C,
		Sum_V);
	-------------------------------------------------------------------
	-- Barrel shifter
	-------------------------------------------------------------------
	-- Rotation is determined by the 3 LSBs of operand B.
	Rotated <= A ROR int(B(2 DOWNTO 0));
	-------------------------------------------------------------------
	-- Result & Flags
	-------------------------------------------------------------------
	-- Result needs to be calculated, even if discarded later, for flags-only
	-- operations. For shift operations, the carry bit holds the shifted
	-- bit while the overflow bit is set if the sign bit was flipped.
	Result <=
		Rotated             WHEN isROR    ELSE
		A AND B             WHEN isAND    ELSE
		A OR B              WHEN isOR     ELSE
		A XOR B             WHEN isXOR    ELSE
		"0" & A(7 DOWNTO 1) WHEN isRSHIFT ELSE
		A(6 DOWNTO 0) & "0" WHEN isLSHIFT ELSE
		Sum;
	C <= A(0) WHEN isRSHIFT ELSE A(7) WHEN isLSHIFT ELSE Sum_C;
	Z <= NOR Result;
	S <= Result(7);
	V <= A(7) XOR S WHEN isRSHIFT OR isLSHIFT ELSE Sum_V;
	-------------------------------------------------------------------
	-- Final output
	-------------------------------------------------------------------
	FlagsOut(7) <= C WHEN updCV ELSE FlagsIn(7);
	FlagsOut(6) <= Z WHEN updZS ELSE FlagsIn(6);
	FlagsOut(5) <= S WHEN updZS ELSE FlagsIn(5);
	FlagsOut(4) <= V WHEN updCV ELSE FlagsIn(4);
	FlagsOut(3 DOWNTO 0) <= FlagsIn(3 DOWNTO 0);
	ALUout <= Result WHEN isCMP NOR isBIT ELSE A;
END;