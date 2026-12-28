@ECHO OFF
REM ====================================================================
REM  MAKE_TOOLS.BAT - build the Windows cross tools with MinGW gcc on
REM  PATH, each into a binary\ folder beside its source:
REM    r99\binary\r99.exe   link99\binary\link99.exe   drel\binary\drel.exe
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
REM  them: clib99\toolchain\ and iolib99\toolchain\ here (before running
REM  MAKE_CLIB99.bat / MAKE_IOLIB99.bat), SmallC99's toolchain\, and
REM  TMS99105-Native-Toolchain's r99\toolchain\, link99\tools\ and
REM  fileedit\tools\.
REM ====================================================================
SETLOCAL
CD /D "%~dp0" || EXIT /B 1

SET "CC=gcc %ARCH% -w -fcommon -std=gnu89 -I Includes"

WHERE gcc >NUL 2>&1 || (ECHO *** gcc not found on PATH & GOTO FAILED)

FOR %%D IN (r99 link99 drel) DO IF NOT EXIST %%D\binary\ MKDIR %%D\binary || GOTO FAILED

ECHO --- r99
DEL /F /Q r99\binary\r99.exe 2>NUL
%CC% -o r99\binary\r99.exe r99\*.c cfunctions\*.c || GOTO FAILED

ECHO --- link99
DEL /F /Q link99\binary\link99.exe 2>NUL
%CC% -o link99\binary\link99.exe link99\link99.c rel99\GETREL.c rel99\PUTREL.c rel99\SEEREL.c cfunctions\*.c || GOTO FAILED

ECHO --- drel
DEL /F /Q drel\binary\drel.exe 2>NUL
%CC% -o drel\binary\drel.exe drel\drel.c rel99\GETREL.c rel99\PUTREL.c rel99\SEEREL.c cfunctions\*.c || GOTO FAILED

ECHO --- version
REM link99 with no arguments prints its banner, and leaves its data
REM spill file DATA.DT$ behind: run it in binary\ and remove that.
PUSHD link99\binary
link99.exe 2>&1 | FINDSTR /C:"Version"
DEL /F /Q DATA.DT$ 2>NUL
POPD
ECHO.
ECHO Built r99\binary\r99.exe, link99\binary\link99.exe and drel\binary\drel.exe
EXIT /B 0

:FAILED
ECHO *** MAKE_TOOLS FAILED
EXIT /B 1
