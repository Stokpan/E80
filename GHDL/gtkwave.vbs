' E80 GTKWave calling vbscript
' Copyright (C) 2026 Panos Stokas <panos.stokas@hotmail.com>
' Runs GTKWave with a gtkw file (usually sim.gtkw) as an argument, through
' vbscript instead of a normal command line to solve the problem of locking the
' Sc1 editor until closed. The last argument on the Run cmd method hides the
' annoying GTKWave console window.

CreateObject("WScript.Shell").Run "cmd /c GTKwave\bin\gtkwave.exe " & WScript.Arguments(0), 0
