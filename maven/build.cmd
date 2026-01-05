@echo off
for %%i in (mvn.cmd) do call "%%~$PATH:i" enforcer:enforce versions:update-properties@strict versions:use-latest-versions@strict clean package
echo.
echo.
call run.cmd
pause>nul
echo.
echo.
for %%i in (mvn.cmd) do call "%%~$PATH:i" versions:revert
exit /b 0

rem mvn archetype:generate -DgroupId=eu.loxon.projects -DartifactId=default-maven-project -Dversion=1.0 -DarchetypeArtifactId=maven-archetype-quickstart -DarchetypeVersion=1.4 -DinteractiveMode=false