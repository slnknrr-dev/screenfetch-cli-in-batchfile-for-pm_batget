@rem screenfetch([-n] [-N] [-L] [-E] [-V] [-h]): N in env:ERRORLEVEL
@rem   printSystemSummaryBesideLogo(options)
:screenfetch
@set ".argp.code=1"&@set ".sf.nologo="&@set ".sf.nocolor="&@set ".sf.logoonly="
@goto .argp.parse

@rem arg: -n
:arg[-n][--no-logo]
@set ".sf.nologo=1"&@goto .argp.next

@rem arg: -N
:arg[-N][--no-color]
@set ".sf.nocolor=1"&@goto .argp.next

@rem arg: -L
:arg[-L][--logo-only]
@set ".sf.logoonly=1"&@goto .argp.next

@rem arg: -E -v
:arg[-E][-v]
@goto .argp.next

@rem arg: -V --version
:arg[-V][--version]
@echo %~n0 - banix 0.1, an own take on the screenFetch idea for cmd.exe
@set ".sf.nologo="&@set ".sf.nocolor="&@set ".sf.logoonly="&@goto .argp.stop

@rem arg: -h --help
:arg[-h][--help]
@echo Usage: %~n0 [OPTIONAL FLAGS]
@echo(
@echo Show system information beside a Windows-flag logo.
@echo(
@echo   -n   Do not display the logo, only the information.
@echo   -N   Strip all color from the output.
@echo   -L   Display only the logo.
@echo   -E   Suppress errors (accepted; nothing here prints errors).
@echo   -v   Verbose (accepted, no effect).
@echo   -V   Display the version and exit.
@echo   -h   Display this help and exit.
@echo(
@echo Colors need Windows 10 1511 or later; older systems get plain text.
@set ".sf.nologo="&@set ".sf.nocolor="&@set ".sf.logoonly="&@goto .argp.stop

@rem main(): N in env:ERRORLEVEL
@rem   collectFactsAndPrintRows()
:main
  @if NOT "%argc%" == "0" (@goto main.extra)
@call :sf.version
@call :sf.colors
@call :sf.logo
  @if NOT defined .sf.logoonly (@call :sf.collect)
@call :sf.rows
@for /f "tokens=1* delims==" %%A in ('@set .sf.row. 2^>NUL') do @echo(%%B
@call :sf.clean&@set "ERRORLEVEL=0"&@goto .std.err.out
  :main.extra
@for /f "tokens=1* delims==" %%A in ('@set argv[1] 2^>NUL') do @if "%%A" == "argv[1]" @echo(%~n0: unknown argument '%%B'>&2
@call :sf.clean&@set "ERRORLEVEL=1"&@goto .std.err.out

@rem sf.version(): S in env:.sf.ver .sf.build
@rem   windowsVersionFromVer()
:sf.version
@set ".sf.ver="&@set ".sf.build=0"
@for /f "tokens=2 delims=[]" %%V in ('ver') do @set ".sf.ver=%%V"
@for %%V in (%.sf.ver%) do @set ".sf.ver=%%V"
@for /f "tokens=3 delims=." %%B in ("%.sf.ver%") do @set ".sf.build=%%B"
@goto :eof

@rem sf.colors(): S in env:.sf.c1 .sf.c2 .sf.c3 .sf.c4 .sf.lc .sf.r
@rem   ansiColorsIfConsoleUnderstandsThem()
:sf.colors
@for %%V in (c1 c2 c3 c4 lc r e) do @set ".sf.%%V="
  @if defined .sf.nocolor (@goto :eof)
  @if %.sf.build% LSS 10586 (@goto :eof)
@for /f "delims=#" %%E in ('"prompt #$E# & for %%E in (1) do rem"') do @set ".sf.e=%%E"
  @if NOT defined .sf.e (@goto :eof)
@set ".sf.r=%.sf.e%[0m"&@set ".sf.lc=%.sf.e%[1;34m"
  @if %.sf.build% GEQ 10240 (@set ".sf.c1=%.sf.e%[1;34m"&@set ".sf.c2=%.sf.e%[1;34m"&@set ".sf.c3=%.sf.e%[1;34m"&@set ".sf.c4=%.sf.e%[1;34m"&@goto :eof)
@set ".sf.c1=%.sf.e%[1;31m"&@set ".sf.c2=%.sf.e%[1;32m"&@set ".sf.c3=%.sf.e%[1;34m"&@set ".sf.c4=%.sf.e%[1;33m"
@goto :eof

@rem sf.logo(): S in env:.sf.g.01 .. .sf.g.13
@rem   fourPaneFlagRows()
:sf.logo
@set ".sf.blank=                            "
@set ".sf.top=  %.sf.c1%############  %.sf.c2%############%.sf.r%"
@set ".sf.bot=  %.sf.c3%############  %.sf.c4%############%.sf.r%"
@for %%N in (01 07 13) do @set ".sf.g.%%N=%.sf.blank%"
@for %%N in (02 03 04 05 06) do @set ".sf.g.%%N=%.sf.top%"
@for %%N in (08 09 10 11 12) do @set ".sf.g.%%N=%.sf.bot%"
@set ".sf.sep=  "
  @if defined .sf.nologo (@for %%N in (01 02 03 04 05 06 07 08 09 10 11 12 13) do @set ".sf.g.%%N=")
  @if defined .sf.nologo (@set ".sf.sep=")
@goto :eof

@rem sf.collect(): S in env:.sf.<fact>
@rem   gatherSystemFacts()
:sf.collect
@for %%F in (os kernel up pkg shell res de wm cpu gpu ram disk) do @set ".sf.%%F=Unknown"
@call :sf.os
@call :sf.pkg
@set ".sf.shell=cmd %.sf.ver%"
@call :sf.cpu
@call :sf.desk
@call "%~dp0..\..\.balib\cim\cim.cmd" :.cim.get Win32_OperatingSystem "TotalVisibleMemorySize,FreePhysicalMemory,LastBootUpTime,LocalDateTime" ""
  @if "%.cim.n%" == "1" (@call :sf.memup)
@call "%~dp0..\..\.balib\cim\cim.cmd" :.cim.get Win32_VideoController "Name,CurrentHorizontalResolution,CurrentVerticalResolution" ""
@set ".sf.gpu="&@set ".sf.res="
@for /l %%K in (1,1,%.cim.n%) do @call :sf.video %%K
  @if NOT defined .sf.gpu (@set ".sf.gpu=Unknown")
  @if NOT defined .sf.res (@set ".sf.res=Unknown")
  @if defined .sf.res (@set ".sf.res=%.sf.res:~2%")
@call "%~dp0..\..\.balib\cim\cim.cmd" :.cim.get Win32_LogicalDisk "Size,FreeSpace" "DriveType=3"
@set ".sf.dt=0"&@set ".sf.df=0"
@for /l %%K in (1,1,%.cim.n%) do @call :sf.disk %%K
  @if NOT "%.sf.dt%" == "0" (@call :sf.disk.sum)
@call "%~dp0..\..\.balib\cim\cim.cmd" :.cim.clean
@for %%V in (s b x mib dt df t) do @set ".sf.%%V="
@goto :eof

@rem sf.os(): S in env:.sf.os .sf.kernel
@rem   productNameAndKernelLine()
:sf.os
@set ".sf.pn="&@set ".sf.dv="
@for /f "tokens=1,2*" %%A in ('@call "%WinDir%\System32\reg.exe" query "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion" 2^>NUL') do @call :sf.os.v "%%A" "%%C"
  @if %.sf.build% GEQ 22000 (@set ".sf.pn=%.sf.pn:Windows 10=Windows 11%")
  @if defined .sf.pn (@set ".sf.os=%.sf.pn%")
  @if defined .sf.dv (@set ".sf.os=%.sf.os% %.sf.dv%")
@set ".sf.t=%PROCESSOR_ARCHITECTURE%"
  @if defined PROCESSOR_ARCHITEW6432 (@set ".sf.t=%PROCESSOR_ARCHITEW6432%")
  @if /i "%.sf.t%" == "AMD64" (@set ".sf.t=x86_64")
  @if /i "%.sf.t%" == "ARM64" (@set ".sf.t=aarch64")
  @if /i "%.sf.t%" == "x86" (@set ".sf.t=i686")
@set ".sf.kernel=%.sf.t% Windows_NT %.sf.ver%"
@set ".sf.pn="&@set ".sf.dv="
@goto :eof
  :sf.os.v
  @if /i "%~1" == "ProductName" (@set ".sf.pn=%~2")
  @if /i "%~1" == "DisplayVersion" (@set ".sf.dv=%~2")
  @if /i "%~1" == "ReleaseId" @if NOT defined .sf.dv (@set ".sf.dv=%~2")
  @if /i "%~1" == "CSDVersion" @if NOT defined .sf.dv (@set ".sf.dv=%~2")
@goto :eof

@rem sf.pkg(): S in env:.sf.pkg
@rem   countUninstallEntries()
:sf.pkg
@set ".sf.n=0"
@for %%K in ("HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall" "HKLM\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall" "HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall") do @for /f %%N in ('@call "%WinDir%\System32\reg.exe" query %%K 2^>NUL ^| "%WinDir%\System32\find.exe" /c "HKEY_"') do @set /a ".sf.n+=%%N"
@set ".sf.pkg=%.sf.n% (reg)"&@set ".sf.n="
@goto :eof

@rem sf.cpu(): S in env:.sf.cpu
@rem   processorNameCoresAndClock()
:sf.cpu
@set ".sf.k=HKLM\HARDWARE\DESCRIPTION\System\CentralProcessor\0"
@set ".sf.t="&@set ".sf.mhz="
@for /f "tokens=2*" %%A in ('@call "%WinDir%\System32\reg.exe" query "%.sf.k%" /v ProcessorNameString 2^>NUL') do @set ".sf.t=%%B"
@for /f "tokens=3" %%A in ('@call "%WinDir%\System32\reg.exe" query "%.sf.k%" /v ~MHz 2^>NUL') do @set /a ".sf.mhz=%%A"
  @if NOT defined .sf.t (@set ".sf.t=%PROCESSOR_IDENTIFIER%")
  @if NOT defined .sf.t (@goto :eof)
@for /f "delims=@" %%A in ("%.sf.t%") do @set ".sf.t=%%A"
@set ".sf.t=%.sf.t:(R)=%"
@set ".sf.t=%.sf.t:(TM)=%"
@set ".sf.t=%.sf.t: CPU=%"
@for /l %%I in (1,1,4) do @call set ".sf.t=%%.sf.t:  = %%"
@for /f "tokens=*" %%A in ("%.sf.t%") do @set ".sf.t=%%A"
  @if "%.sf.t:~-1%" == " " (@set ".sf.t=%.sf.t:~0,-1%")
@set ".sf.cpu=%.sf.t% @ %NUMBER_OF_PROCESSORS%x"
  @if NOT defined .sf.mhz (@goto :eof)
@set /a ".sf.x=%.sf.mhz%%%1000+1000"
@set /a ".sf.mhz=%.sf.mhz%/1000"
@set ".sf.cpu=%.sf.cpu% %.sf.mhz%.%.sf.x:~1%GHz"
@set ".sf.k="&@set ".sf.mhz="
@goto :eof

@rem sf.desk(): S in env:.sf.de .sf.wm
@rem   desktopShellAndWindowManagerFromTasks()
:sf.desk
@set ".sf.de=none"&@set ".sf.wm=win32k"
@for /f "tokens=1 delims=," %%A in ('@call "%WinDir%\System32\tasklist.exe" /nh /fo csv 2^>NUL') do @call :sf.desk.p "%%~A"
@goto :eof
  :sf.desk.p
  @if /i "%~1" == "explorer.exe" (@set ".sf.de=Explorer")
  @if /i "%~1" == "dwm.exe" (@set ".sf.wm=DWM")
@goto :eof

@rem sf.memup(): S in env:.sf.ram .sf.up
@rem   memoryUsageAndUptimeFromOperatingSystem()
:sf.memup
@set ".sf.t=%.cim[1].TotalVisibleMemorySize%"
@set ".sf.x=%.cim[1].FreePhysicalMemory%"
  @if defined .sf.t @if defined .sf.x (@set /a ".sf.t/=1024"&@set /a ".sf.x=(%.sf.t%-%.sf.x%)/1024")
  @if defined .sf.t @if defined .sf.x (@call :sf.memup.ram)
@set ".sf.b=#%.cim[1].LastBootUpTime%"
@set ".sf.s=#%.cim[1].LocalDateTime%"
  @if "%.sf.b:~14,1%" == "" (@goto :eof)
  @if "%.sf.s:~14,1%" == "" (@goto :eof)
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.jdn "%.sf.b:~1,4%-%.sf.b:~5,2%-%.sf.b:~7,2%"
@set ".sf.b0=%.dt.n%"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.jdn "%.sf.s:~1,4%-%.sf.s:~5,2%-%.sf.s:~7,2%"
@set /a ".sf.t=(%.dt.n%-%.sf.b0%)*86400+(1%.sf.s:~9,2%-100)*3600+(1%.sf.s:~11,2%-100)*60+(1%.sf.s:~13,2%-100)-(1%.sf.b:~9,2%-100)*3600-(1%.sf.b:~11,2%-100)*60-(1%.sf.b:~13,2%-100)"
@call "%~dp0..\..\.balib\dt\dt.cmd" :.dt.span %.sf.t%
@set ".sf.up=%.dt.sh%h %.dt.sm%m"
  @if NOT "%.dt.sd%" == "0" (@set ".sf.up=%.dt.sd%d %.sf.up%")
@for %%V in (.dt.n .dt.sd .dt.sh .dt.sm .dt.ss .sf.b0) do @set "%%V="
@goto :eof
  :sf.memup.ram
@set ".sf.ram=%.sf.x%MiB / %.sf.t%MiB"
@goto :eof

@rem sf.video(index): S in env:.sf.gpu .sf.res
@rem   firstAdapterNameAndEveryResolution(instanceIndex)
:sf.video
@call set ".sf.t=%%.cim[%~1].Name%%"
  @if NOT defined .sf.gpu (@set ".sf.gpu=%.sf.t%")
@call set ".sf.t=%%.cim[%~1].CurrentHorizontalResolution%%"
@call set ".sf.x=%%.cim[%~1].CurrentVerticalResolution%%"
  @if defined .sf.t @if defined .sf.x (@set ".sf.res=%.sf.res%, %.sf.t%x%.sf.x%")
@goto :eof

@rem sf.disk(index): N in env:.sf.dt .sf.df
@rem   addDiskSizeAndFreeSpaceInMib(instanceIndex)
:sf.disk
@call set ".sf.b=%%.cim[%~1].Size%%"
@call :sf.mib
@set /a ".sf.dt+=%.sf.mib%"
@call set ".sf.b=%%.cim[%~1].FreeSpace%%"
@call :sf.mib
@set /a ".sf.df+=%.sf.mib%"
@goto :eof
  :sf.mib
@set ".sf.mib=0"
  @if NOT defined .sf.b (@goto :eof)
@set ".sf.b=#%.sf.b%"
  @if "%.sf.b:~5%" == "" (@goto :eof)
@set ".sf.x=%.sf.b:~1,-4%"
@set /a ".sf.mib=%.sf.x%/65536*625+(%.sf.x%%%65536)*625/65536"
@goto :eof
  :sf.disk.sum
@set /a ".sf.t=(%.sf.dt%-%.sf.df%)*100/%.sf.dt%"
@set /a ".sf.x=(%.sf.dt%-%.sf.df%)/1024"
@set /a ".sf.dt/=1024"
@set ".sf.disk=%.sf.x%G / %.sf.dt%G (%.sf.t%%%)"
@goto :eof

@rem sf.rows(): S in env:.sf.row.01 .. .sf.row.13
@rem   composeLogoAndInformationRows()
:sf.rows
  @if defined .sf.logoonly (@for %%N in (01 02 03 04 05 06 07 08 09 10 11 12 13) do @call set ".sf.row.%%N=%%.sf.g.%%N%%")
  @if defined .sf.logoonly (@goto :eof)
@set ".sf.row.01=%.sf.g.01%%.sf.sep%%.sf.lc%%USERNAME%%.sf.r%@%.sf.lc%%COMPUTERNAME%%.sf.r%"
@set ".sf.row.02=%.sf.g.02%%.sf.sep%%.sf.lc%OS:%.sf.r% %.sf.os%"
@set ".sf.row.03=%.sf.g.03%%.sf.sep%%.sf.lc%Kernel:%.sf.r% %.sf.kernel%"
@set ".sf.row.04=%.sf.g.04%%.sf.sep%%.sf.lc%Uptime:%.sf.r% %.sf.up%"
@set ".sf.row.05=%.sf.g.05%%.sf.sep%%.sf.lc%Packages:%.sf.r% %.sf.pkg%"
@set ".sf.row.06=%.sf.g.06%%.sf.sep%%.sf.lc%Shell:%.sf.r% %.sf.shell%"
@set ".sf.row.07=%.sf.g.07%%.sf.sep%%.sf.lc%Resolution:%.sf.r% %.sf.res%"
@set ".sf.row.08=%.sf.g.08%%.sf.sep%%.sf.lc%DE:%.sf.r% %.sf.de%"
@set ".sf.row.09=%.sf.g.09%%.sf.sep%%.sf.lc%WM:%.sf.r% %.sf.wm%"
@set ".sf.row.10=%.sf.g.10%%.sf.sep%%.sf.lc%CPU:%.sf.r% %.sf.cpu%"
@set ".sf.row.11=%.sf.g.11%%.sf.sep%%.sf.lc%GPU:%.sf.r% %.sf.gpu%"
@set ".sf.row.12=%.sf.g.12%%.sf.sep%%.sf.lc%RAM:%.sf.r% %.sf.ram%"
@set ".sf.row.13=%.sf.g.13%%.sf.sep%%.sf.lc%Disk:%.sf.r% %.sf.disk%"
@goto :eof

@rem sf.clean(): void
@rem   removeCommandVariables()
:sf.clean
@for %%P in (.sf. argv[ argk[) do @for /f "delims==" %%V in ('@set %%P 2^>NUL') do @set "%%V="
@set "argc="
@goto :eof

@rem argp.parse(args...): goto main
@rem   parseCommandLineArgumentsInCallerFrame(commandLine)
:.argp.parse
@set ".argp.src=%~f0"&@set ".argp.name=%~n0"&@set ".argp.cli="
  @if NOT exist "%~f0" (@for %%E in (.cmd .bat) do @if exist "%~f0%%E" @set ".argp.src=%~f0%%E")
  :.argp.parse.init
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.begin
  @if defined .argp.err (@goto .argp.parse.fail)
  :.argp.parse.cap
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.pre
@(
  @echo on
  @for %%# in (%%#) do rem # %1 #
) >"%.argp.tmp%"
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.cap.post
  @if defined .argp.end (@goto .argp.parse.run)
@shift /1
@goto .argp.parse.cap
  :.argp.parse.run
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.step
  @if defined .argp.err (@goto .argp.parse.fail)
  @if defined .argp.done (@goto .argp.parse.done)
@call :%.argp.hit%
  @if defined .argp.halt (@set ".argp.halt="&@goto .std.err.out)
@goto .argp.parse.run
  :.argp.parse.done
  @if defined .argp.cli (@echo(argc=%argc%&@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean&@set "ERRORLEVEL=0"&@goto .std.err.out)
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean
@goto main
  :.argp.parse.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@goto .std.err.out

@rem argp.next(): void
@rem   returnFromHandlerToParser()
:.argp.next
@goto :eof

@rem argp.stop(): void in env:.argp.halt
@rem   endProgramFromHandler()
:.argp.stop
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.clean all
@set ".argp.halt=1"&@goto :eof

@rem argp.take(): goto .argp.ret
@rem   takeValueForHandler()
:.argp.take
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.pop
@goto %.argp.ret%

@rem argp.peek(): goto .argp.ret
@rem   lookAtNextWordForHandler()
:.argp.peek
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.look
@goto %.argp.ret%

@rem argp.need(): void in env:.argp.halt ERRORLEVEL
@rem   failForMissingValue()
:.argp.need
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.need.err
  :.argp.fail
@call "%~dp0..\..\.balib\argp\argp.cmd" :.argp.fail.out
@set ".argp.halt=1"&@goto :eof

@rem std.errOut(): N in env:ERRORLEVEL
@rem   returnFrozenErrorLevel()
:.std.err.out
  @set "ERRORLEVEL="&@call "%WinDir%\System32\cmd.exe" /D /K @exit /B %ERRORLEVEL%
