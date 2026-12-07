@ECHO OFF

set OLDPATH=%PATH%

set VCARCH=%1
if "%VCARCH%"=="" set VCARCH=x64

set VCVARSALL=

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if exist "%VSWHERE%" (
    for /f "usebackq delims=" %%i in (`"%VSWHERE%" -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
        if not defined VCVARSALL if exist "%%i\VC\Auxiliary\Build\vcvarsall.bat" (
            set "VCVARSALL=%%i\VC\Auxiliary\Build\vcvarsall.bat"
        )
    )
)

if not defined VCVARSALL if exist "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvarsall.bat" (
    set "VCVARSALL=C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvarsall.bat"
)

if not defined VCVARSALL (
    echo ERROR: could not locate vcvarsall.bat in any Visual Studio installation 1>&2
    echo exit 1
    exit /b 1
)

call "%VCVARSALL%" %VCARCH% > NUL:

echo export INCLUDE='%INCLUDE%'
echo export LIB='%LIB%'
echo export LIBPATH='%LIBPATH%'

call set NEWPATH=%%PATH:%OLDPATH%=%%
set NEWPATH=%NEWPATH:C:=/c%
set NEWPATH=%NEWPATH:\=/%
set NEWPATH=%NEWPATH:;=:%
echo export PATH="%NEWPATH%:$PATH"
