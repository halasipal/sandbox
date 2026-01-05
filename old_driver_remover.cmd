@echo off
dism > nul
if %errorlevel% neq 0 (
	echo You should run it with elevated privileges.
	pause > nul
	exit /b
)
set prev='
set silent=n
if /i "%1" equ "/y" (
	set silent=a
)
set file1=%~dp0drivers.txt
set file2=%~dp0ordered.txt
del %file1% 2> nul
del %file2% 2> nul

setlocal enabledelayedexpansion
for /f "delims=| tokens=1,2,6,7" %%i in ('dism /online /get-drivers /format:table') do (
	set oem=%%i
	set date=%%k
	if "%%i" neq "!oem:.inf=!" (
		echo %%j !date: =! %%l %%i>> %file1%
	)
)
if exist %file1% (
	type %file1% | sort /r /o %file2%
	for /f "delims=" %%i in (%file2%) do call :remove %%i
)
endlocal

echo Finished. Press any key for cleanup.
pause > nul
del %file1% 2> nul
del %file2% 2> nul
exit /b

:remove
if "!prev:%1=!" neq "!prev!" (
	echo Preferred: !prev!
	echo Removable: %*
	if "!silent!" equ "n" (
		choice /m "Remove? A/Y/[N]: " /n /c ayn /d n /t 10
		if !errorlevel! equ 1 (
			set silent=a
		) else if !errorlevel! equ 2 (
			set silent=y
		) else (
			set silent=n
		)
	)
	if "!silent!" neq "n" (
		pnputil /d %4 /u > nul
		echo %4 removed
		echo.
	)
	if "!silent!" equ "y" (
		set silent=n
	)
) else (
	set prev=%*
)
exit /b