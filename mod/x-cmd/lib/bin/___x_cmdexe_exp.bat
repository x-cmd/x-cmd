@echo off
setlocal
REM Copyright 2022-? Li Junhao (l@x-cmd.com). Licensed under the GNU AFFERO GENERAL PUBLIC LICENSE, Version 3.

set "gitbash="
for %%P in (
    "%___X_CMD_RCPWSH_MSYSBASH_PATH%"
    "%USERPROFILE%\.x-cmd.root\data\git-for-windows\bin\bash.exe"
    "%PROGRAMFILES%\Git\bin\bash.exe"
    "%PROGRAMFILES(X86)%\Git\bin\bash.exe"
    "%LOCALAPPDATA%\Programs\Git\bin\bash.exe"
    "%USERPROFILE%\AppData\Local\Programs\Git\bin\bash.exe"
    "%SCOOP%\apps\git\current\bin\bash.exe"
    "%SCOOP%\apps\portablegit\current\bin\bash.exe"
    "%SCOOP_GLOBAL%\apps\git\current\bin\bash.exe"
    "%SCOOP_GLOBAL%\apps\portablegit\current\bin\bash.exe"
    "%USERPROFILE%\scoop\apps\git\current\bin\bash.exe"
    "%USERPROFILE%\scoop\apps\portablegit\current\bin\bash.exe"
    "C:\scoop\apps\git\current\bin\bash.exe"
    "C:\scoop\apps\portablegit\current\bin\bash.exe"
) do (
    if not defined gitbash if exist %%P if exist "%%~dpPmsys-2.0.dll" set "gitbash=%%~P"
    if not defined gitbash if exist %%P if exist "%%~dpP..\usr\bin\msys-2.0.dll" set "gitbash=%%~P"
    if not defined gitbash if exist %%P if exist "%%~dpPcygwin1.dll" set "gitbash=%%~P"
)

if defined gitbash goto :start-gitbash

echo ERROR: Fail to install git-for-windows. Press any key to exit.
exit 1

:start-gitbash
if NOT EXIST "%USERPROFILE%\.x-cmd.root\bin\___x_cmdexe" (
    echo ERROR: Not found ___x_cmdexe
    exit 1
)

"%gitbash%" -i "%USERPROFILE%\.x-cmd.root\bin\___x_cmdexe_exp" %*  && exit 0 || exit 1
