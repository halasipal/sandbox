@echo off
setlocal
rem ----------Init----------
set print=call :print
for /f "tokens=3" %%i in ('reg query HKLM\SYSTEM\CurrentControlSet\Control\Nls\CodePage /v ACP') do set ANSI=%%i

rem ----------Program----------
rem %print% árvíztûrõ tükörfúrógép
%print% A folytatáshoz nyomjon meg egy gombot.
endlocal
exit /b 0

:print
setlocal
if not defined ANSI goto :printoriginal
for /f "tokens=2 delims=:" %%i in ('chcp') do set OEM=%%i
if "%OEM%" == " %ANSI%" goto :printoriginal
set file=converter.cmd
(echo chcp %ANSI%^>nul) > %file%
(echo echo %*) >> %file%
(echo chcp %OEM%^>nul) >> %file%
call %file%
del %file%
endlocal
exit /b

:printoriginal
echo %*
exit /b