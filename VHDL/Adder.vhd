-----------------------------------------------------------------------
-- E80 8-bit Adder
-- Copyright (C) 2025 Panos Stokas <panos.stokas@hotmail.com>
-- Performs textbook ripple-carry addition or subtraction using eight
-- full adders in series.
-----------------------------------------------------------------------

-----------------------------------------------------------------------
-- Full adder component
-----------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
ENTITY FA IS PORT (
	A    : IN STD_LOGIC;
	B    : IN STD_LOGIC;
	Cin  : IN STD_LOGIC;
	S    : OUT STD_LOGIC;
	Cout : OUT STD_LOGIC
); END;
ARCHITECTURE a1 OF FA IS
	SIGNAL X : STD_LOGIC;
BEGIN
	X <= A XOR B;
	S <= X XOR Cin;
	Cout <= (A AND B) OR (X AND Cin);
END;
-----------------------------------------------------------------------
-- Ripple-carry adder / subtractor
-----------------------------------------------------------------------
LIBRARY ieee;
USE ieee.std_logic_1164.ALL, work.support.ALL;
ENTITY Adder IS PORT (
	A    : IN WORD;
	B    : IN WORD;
	Sub  : IN STD_LOGIC;   -- 0 = addition, 1 = subtraction
	Sum  : OUT WORD;
	Cout : OUT STD_LOGIC;
	V    : OUT STD_LOGIC   -- overflow
); END;
ARCHITECTURE a1 OF Adder IS
	SIGNAL C : WORD; -- C(i) = CarryIn for bit i
BEGIN
	-- Sum = A+(B XOR Sub)+C(0) = A + B + 0     = A+B (if Sub=0)
	--                            A + NOT B + 1 = A-B (if Sub=1)
	C(0) <= Sub;
	FA1: ENTITY work.FA PORT MAP (A(0), B(0) XOR Sub, C(0), Sum(0), C(1));
	FA2: ENTITY work.FA PORT MAP (A(1), B(1) XOR Sub, C(1), Sum(1), C(2));
	FA3: ENTITY work.FA PORT MAP (A(2), B(2) XOR Sub, C(2), Sum(2), C(3));
	FA4: ENTITY work.FA PORT MAP (A(3), B(3) XOR Sub, C(3), Sum(3), C(4));
	FA5: ENTITY work.FA PORT MAP (A(4), B(4) XOR Sub, C(4), Sum(4), C(5));
	FA6: ENTITY work.FA PORT MAP (A(5), B(5) XOR Sub, C(5), Sum(5), C(6));
	FA7: ENTITY work.FA PORT MAP (A(6), B(6) XOR Sub, C(6), Sum(6), C(7));
	FA8: ENTITY work.FA PORT MAP (A(7), B(7) XOR Sub, C(7), Sum(7), Cout);
	V <= Cout XOR C(7);
END;