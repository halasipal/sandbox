@echo off
mvn enforcer:enforce versions:update-properties@strict versions:use-latest-versions@strict versions:commit clean package
exit /b 0

rem mvn archetype:generate -DgroupId=eu.loxon.projects -DartifactId=default-maven-project -Dversion=1.0 -DarchetypeArtifactId=maven-archetype-quickstart -DarchetypeVersion=1.4 -DinteractiveMode=false