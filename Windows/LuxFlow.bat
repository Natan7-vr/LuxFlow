@echo off
cd /d "%~dp0"
rem opcoes de memoria: menos RAM (a Java comeca pequena, cresce so quando precisa e devolve a sobra; sem limite fixo)
start "" javaw -XX:+UseSerialGC -Xss256k -XX:ReservedCodeCacheSize=32m -XX:TieredStopAtLevel=1 -XX:-UsePerfData -Xms16m -XX:MinHeapFreeRatio=10 -XX:MaxHeapFreeRatio=30 -jar LuxFlow.jar
