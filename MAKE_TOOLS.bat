@ECHO OFF
REM ====================================================================
REM  MAKE_TOOLS.BAT - build the Windows cross tools with MinGW gcc on
REM  PATH into toolchain\, the one folder of executables that every build
REM  in this repository uses:
REM    toolchain\r99.exe   toolchain\link99.exe   toolchain\drel.exe
REM  toolchain\ also holds smallcp.exe, lib99.exe and a99.exe, which are
REM  built elsewhere and kept here as they are.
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
REM  MAKE_CLIB99.bat and MAKE_IOLIB99.bat use these directly.  The other
REM  repositories keep their own copies: after a change, copy the new
REM  .exe files to SmallC99's toolchain\ and TMS99105-Native-Toolchain's
REM  r99\toolchain\, link99\tools\ and fileedit\tools\.
REM ====================================================================
SETLOCAL
CD /D "%~dp0" || EXIT /B 1

SET "CC=gcc %ARCH% -w -fcommon -std=gnu89 -I Includes"

WHERE gcc >NUL 2>&1 || (ECHO *** gcc not found on PATH & GOTO FAILED)

IF NOT EXIST toolchain\ MKDIR toolchain || GOTO FAILED

ECHO --- r99
DEL /F /Q toolchain\r99.exe 2>NUL
%CC% -o toolchain\r99.exe r99\*.c cfunctions\*.c || GOTO FAILED

ECHO --- link99
DEL /F /Q toolchain\link99.exe 2>NUL
%CC% -o toolchain\link99.exe link99\link99.c rel99\GETREL.c rel99\PUTREL.c rel99\SEEREL.c cfunctions\*.c || GOTO FAILED

ECHO --- drel
DEL /F /Q toolchain\drel.exe 2>NUL
%CC% -o toolchain\drel.exe drel\drel.c rel99\GETREL.c rel99\PUTREL.c rel99\SEEREL.c cfunctions\*.c || GOTO FAILED

ECHO --- version
REM link99 with no arguments prints its banner, and leaves its data
REM spill file DATA.DT$ behind: run it in toolchain\ and remove that.
PUSHD toolchain
link99.exe 2>&1 | FINDSTR /C:"Version"
DEL /F /Q DATA.DT$ 2>NUL
POPD
ECHO.
ECHO Built toolchain\r99.exe, toolchain\link99.exe and toolchain\drel.exe
EXIT /B 0

:FAILED
ECHO *** MAKE_TOOLS FAILED
EXIT /B 1
