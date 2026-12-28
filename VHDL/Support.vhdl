-----------------------------------------------------------------------
-- E80 Support Library
-- Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
-- Provides types and a few functions to allow for cleaner code.
-----------------------------------------------------------------------

LIBRARY ieee;
USE ieee.std_logic_1164.ALL;
PACKAGE support IS
	SUBTYPE WORD IS STD_LOGIC_VECTOR(7 DOWNTO 0);
	TYPE WORDx8 IS ARRAY (0 TO 7) OF WORD; -- 8 registers
	TYPE WORDx256 IS ARRAY (0 TO 255) OF WORD; -- RAM signals
	SUBTYPE REG_ADDR IS STD_LOGIC_VECTOR(2 DOWNTO 0);

	-- Equivalent of TO_INTEGER with a vector argument for indexing purposes.
	FUNCTION int(arg : STD_LOGIC_VECTOR) RETURN NATURAL;

	-- Reverses a given vector, useful for shift registers
	FUNCTION reverse_vector(arg : STD_LOGIC_VECTOR) RETURN STD_LOGIC_VECTOR;
END;
PACKAGE BODY support IS
	FUNCTION int(arg : STD_LOGIC_VECTOR) RETURN NATURAL IS
		VARIABLE result : NATURAL := 0;
	BEGIN
		FOR I IN arg'RANGE LOOP
			result := 2*result;
			IF arg(I) = '1' THEN
				result := result + 1;
			END IF;
		END LOOP;
		RETURN result;
	END;

	FUNCTION reverse_vector(arg : STD_LOGIC_VECTOR) RETURN STD_LOGIC_VECTOR IS
		VARIABLE result: STD_LOGIC_VECTOR(arg'REVERSE_RANGE);
	BEGIN
		FOR i IN arg'RANGE LOOP
			result(i) := arg(i);
		END LOOP;
		RETURN result;
	END;
END;