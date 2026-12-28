@ECHO OFF
REM ====================================================================
REM  MAKE_TOOLS.BAT - build the Windows cross tools: r99.exe, link99.exe
REM  and drel.exe, in this folder, with MinGW gcc on PATH.
REM
REM  The sources are K&R C that keep pointers in ints, so they must be
REM  built as 32-bit programs (they run on 64-bit Windows):
REM    - a 32-bit MinGW gcc needs nothing more (the default here);
REM    - a 64-bit mingw-w64 gcc needs SET ARCH=-m32 first (and its
REM      32-bit libraries).
REM  -std=gnu89: K&R definitions and implicit declarations, which newer
REM  gcc refuse by default.  -fcommon: shared globals defined in more
REM  than one file, which gcc 10 and later refuse without it.
REM
REM  Afterwards copy the .exe files into the toolchain folders that use
REM  them (SmallC99 toolchain\, TMS99105-Native-Toolchain r99\toolchain\,
REM  link99\tools\, fileedit\tools\).
REM ====================================================================
SETLOCAL
CD /D "%~dp0" || EXIT /B 1

SET "CC=gcc %ARCH% -w -fcommon -std=gnu89 -I Includes"

WHERE gcc >NUL 2>&1 || (ECHO *** gcc not found on PATH & GOTO FAILED)

ECHO --- r99
%CC% -o r99.exe r99\*.c cfunctions\*.c || GOTO FAILED

ECHO --- link99
%CC% -o link99.exe link99\link99.c rel99\GETREL.c rel99\PUTREL.c rel99\SEEREL.c cfunctions\*.c || GOTO FAILED

ECHO --- drel
%CC% -o drel.exe drel\drel.c rel99\GETREL.c rel99\PUTREL.c rel99\SEEREL.c cfunctions\*.c || GOTO FAILED

ECHO --- versions
link99.exe 2>&1 | FINDSTR /C:"Version"
ECHO.
ECHO Built r99.exe, link99.exe and drel.exe in %CD%
EXIT /B 0

:FAILED
ECHO *** MAKE_TOOLS FAILED
EXIT /B 1
