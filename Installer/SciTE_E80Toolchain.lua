-- E80 Sc1 Script
-- Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
-- Runs the toolchain from Sc1 with hotkeys and buttons (assembler,
-- GHDL/GTKWave, ModelSim), and shows GHDL errors at their VHDL lines, from
-- the simulation and the board builds.

local homedir = props['SciteDefaultHome']
local asmdir = homedir .. '\\Assembler'
local program_vhd = homedir .. '\\VHDL\\Program.vhd'
local write_error = 'Error: Cannot write file '

function OnOpen(file)
	if props['FileExt'] == 'log' then
		-- move to the last line of logfiles to quickly find the error
		editor:DocumentEnd()
		editor:VerticalCentreCaret()
	end
end

-- Print string without leading/trailing new lines
function log(line)
	local str = tostring(line):gsub("^[\n\r]+", ""):gsub("[\n\r]+$", "")
	print(str)
end

-- Print GHDL's output in the log pane, and open the file of the first error at
-- its line. GHDL reports errors as file:line:column:error: message, with the
-- file relative to the dir it ran in
function ShowGHDL(output, dir)
	log(output:gsub("[%.\\]*VHDL\\", "")) -- report names only
	for line in output:gmatch("[^\r\n]+") do
		local file, row = line:match("^(.-%.vhdl?):(%d+):%d+:error:")
		if file then
			scite.Open(dir .. '\\' .. file)
			editor:GotoLine(tonumber(row) - 1)
			editor:VerticalCentreCaret()
			return
		end
	end
end

-- Called on a GHDL error by synth.bat and Quartus's preflow.tcl, when they
-- open ghdl.log in the Sc1 editor; the log is then moved to the log pane,
-- through ShowGHDL which also handles opening the first offending VHDL file
function ShowGHDLLog()
	scite.MenuCommand(IDM_REVERT) -- reload, in case the log was already open
	local text = editor:GetText()
	local dir = props['FileDir'] -- GHDL ran in the log's folder
	scite.MenuCommand(IDM_CLOSE) -- the log pane shows it instead
	-- open the log pane before printing, otherwise it won't scroll to the
	-- last line of the log
	if output.LinesOnScreen == 0 then scite.MenuCommand(IDM_TOGGLEOUTPUT) end
	scite.MenuCommand(IDM_CLEAROUTPUT) -- clear log pane
	ShowGHDL(text, dir)
end

-- Assemble with E80asm and save VHDL output to Program.vhd
function Assemble()
	-- Copy the source from the editor to a temp_src file
	local temp_src = asmdir .. '\\e80asm.' .. os.time() .. '.tmp'
	local vhdl_end = '\nOTHERS => "UUUUUUUU");END;'
	local e80_error = 'Error in line (%d+)'
	local f = io.open(temp_src, "w")
	if not f then log(write_error .. temp_src) return end
	f:write((editor:GetText())) -- double parentheses to keep text without size
	f:close()

	-- Run the assembler and capture its output
	-- E80asm outputs VHDL code to stdout and logs to stderr. Lua does not read
	-- stderr, so we redirect stderr to stdout (via 2>&1) and split them by the
	-- ending string of the VHDL output. E80ASM requires the presence of
	-- template.vhd in the current folder, so we must first change to asmdir.
	local handle = io.popen('cd "' .. asmdir .. '" && '
		.. '.\\E80ASM.exe /Q < "' .. temp_src .. '" 2>&1')
	local assembler_out = handle:read("*a")
	handle:close()
	assembler_out = assembler_out:gsub("%s+$", "") -- chomp output
	os.remove(temp_src) -- clean temp_src

	-- Find the index between VHDL and logs in the assembler output.
	-- VHDL comes first because the assembler flushes it before its final message
	local discard, end_idx = string.find(assembler_out, vhdl_end, 1, true)
	if not end_idx then
		-- no VHDL code was generated, output contains an error message
		log(assembler_out)
		-- find the error line number
		local error_line = string.match(assembler_out, e80_error)
		-- a few messages (eg. template not found) have no error lines
		if error_line then
			-- focus on the error line number in the editor
			editor:GotoLine(tonumber(error_line) - 1)
			editor:VerticalCentreCaret()
		end
		return
	end
	
	-- No error, split VHDL output and informal logs
	local vhdl = string.sub(assembler_out, 1, end_idx)
	local logs = string.sub(assembler_out, end_idx+1)
	log(logs)

	-- Write VHDL output to Program.vhd
	f = io.open(program_vhd, "w")
	if not f then log(write_error .. program_vhd) return end
	f:write(vhdl)
	f:close()
	return 1
end

-- Assemble and simulate with GHDL\GTKWave (F5 on .e80asm)
function Assembler_GHDL_GTKWave()
	scite.MenuCommand(IDM_CLEAROUTPUT) -- clear log pane
	if not Assemble() then return end
	local handle = io.popen('cmd /c GHDL\\g 2>&1')
	local g_bat_output = handle:read("*a")
	handle:close()
	ShowGHDL(g_bat_output, homedir .. '\\GHDL')
end

-- Simulate with GHDL\GTKWave (F5 on VHDL)
function GHDL_GTKWave()
	scite.MenuCommand(IDM_CLEAROUTPUT) -- clear log pane
	scite.MenuCommand(106) -- save first, the VHDL file could have been modified
	local handle = io.popen('cmd /c GHDL\\g 2>&1')
	local g_bat_output = handle:read("*a")
	handle:close()
	ShowGHDL(g_bat_output, homedir .. '\\GHDL')
end

-- Assemble and inspect VHDL output (F7 on .e80asm)
function Show_VHDL()
	scite.MenuCommand(IDM_CLEAROUTPUT) -- clear log pane
	if not Assemble() then return end
	scite.Open(program_vhd)
	scite.MenuCommand(IDM_REVERT) -- reload in case it was already opened
end

-- Assemble and simulate with ModelSim (F8 on .e80asm)
function Assembler_ModelSim()
	scite.MenuCommand(IDM_CLEAROUTPUT) -- clear log pane
	if not Assemble() then return end
	local handle = io.popen('cmd /c ModelSim\\m 2>&1')
	local m_bat_output = handle:read("*a")
	handle:close()
	log(m_bat_output)
end

-- Simulate with ModelSim (F8 on VHDL)
function ModelSim()
	scite.MenuCommand(IDM_CLEAROUTPUT) -- clear log pane
	scite.MenuCommand(106) -- as in GHDL\GTKWave
	local handle = io.popen('cmd /c ModelSim\\m 2>&1')
	local m_bat_output = handle:read("*a")
	handle:close()
	log(m_bat_output)
end

-- Standard button strip (without ModelSim)
local strip_functions = {} -- hotkey functions for button strip
local strip_functions_VHDL = {GHDL_GTKWave}
local strip_buttons_VHDL = "(F5: GHDL → GTKWave)"
local strip_functions_Assembly = {Assembler_GHDL_GTKWave, Show_VHDL}
local strip_buttons_Assembly = "(F5: Assembler → GHDL → GTKWave)(F7: Assembler → open Program.vhd)"

-- Additional buttons if ModelSim is installed; ModelSim (or Questa) is
-- considered installed if vsim -version reports "vsim" followed by a space
local handle = io.popen('vsim -version 2>&1')
local modelsim_installed = handle:read("*a"):find("vsim ", 1, true) ~= nil
handle:close()
if modelsim_installed then
	table.insert(strip_functions_VHDL, ModelSim)
	strip_buttons_VHDL = strip_buttons_VHDL .. "(F8: ModelSim)"
	table.insert(strip_functions_Assembly, Assembler_ModelSim)
	strip_buttons_Assembly = strip_buttons_Assembly .. "(F8: Assembler → ModelSim)"
else
	-- Remove ModelSim hotkeys and Tool menu entries
	props["command.name.3.*"] = ""
	props["command.3.*"] = ""
end

-- Show/update the button strip whenever the editor shows a different file
function OnClear()
	local ext = props['FileExt']
	if ext == 'vhd' or ext == 'vhdl' then
		strip_functions = strip_functions_VHDL
		scite.StripShow(strip_buttons_VHDL)
	elseif ext == 'txt' or ext == 'log' or ext == 'properties' or ext == 'lua' then
		scite.StripShow("")
		strip_functions = {}
	else -- E80 assembly, the default for any other file (as in SciTEGlobal.properties)
		strip_functions = strip_functions_Assembly
		scite.StripShow(strip_buttons_Assembly)
	end
	editor:GrabFocus() -- StripShow steals keyboard focus, so give it back to the editor
end

-- Run a hotkey function depending on which button is being clicked on the strip
function OnStrip(control, change)
	if change == 1 then -- change = 1 when a button is clicked
		strip_functions[control + 1]() -- control = button index
	end
end