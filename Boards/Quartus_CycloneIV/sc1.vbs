' E80 Sc1 calling vbscript
' Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
' This is used by the Quartus pre-flow script to open Sc1 without preventing
' compilation from finishing until Sc1 is closed.

CreateObject("WScript.Shell").Run "..\..\Sc1.exe ghdl.log -extender:ShowGHDLLog"