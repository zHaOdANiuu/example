@echo off
setlocal enabledelayedexpansion
cd /D "%~dp0"

set CL=/std:c++23 /W4 /EHsc /MD /Zi /DDEBUG /nologo
set LINK=/INCREMENTAL:NO

cl /Fe:main.exe main.cpp
