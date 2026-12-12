@echo off
setlocal
cd /d "%~dp0"
if defined TT_VCVARS (
  call "%TT_VCVARS%" x64 >nul 2>&1
) else (
  call "C:\Program Files\Microsoft Visual Studio\18\Community\VC\Auxiliary\Build\vcvarsall.bat" x64 >nul 2>&1
)
if errorlevel 1 (
  echo ENV SETUP FAILED
  exit /b 1
)
if defined TT_GEN (
  set "GEN=%TT_GEN%"
) else (
  set "GEN=%~dp0..\generated"
)
if defined TT_FOUNDATION (
  set "FOUNDATION=%TT_FOUNDATION%"
) else (
  set "FOUNDATION=%USERPROFILE%\.nuget\packages\microsoft.windowsappsdk.foundation\2.7.0"
)
set "BOOTDLL=%FOUNDATION%\runtimes\win-x64\native\Microsoft.WindowsAppRuntime.Bootstrap.dll"
copy /Y "%BOOTDLL%" . >nul 2>&1
copy /Y "%~dp0..\zigdll\zig-out\bin\zig_swaps.dll" . >nul 2>&1
copy /Y "%~dp0..\zigdll\zig-out\lib\zig_swaps.lib" . >nul 2>&1
set "EXTRA="
if defined SWAP_MASK set "EXTRA=/DSWAP_MASK=%SWAP_MASK%"
if defined SWAP_DEFINE set "EXTRA=%EXTRA% /D%SWAP_DEFINE%"
cl /nologo /std:c++20 /EHsc /W3 /D_WIN32_WINNT=0x0A00 /DUNICODE /D_UNICODE /I"%GEN%" /I"%FOUNDATION%\include" %EXTRA% main.cpp /link /OUT:cpp-mixed.exe "%FOUNDATION%\lib\native\x64\Microsoft.WindowsAppRuntime.Bootstrap.lib" zig_swaps.lib user32.lib ole32.lib oleaut32.lib shell32.lib
if errorlevel 1 (
  echo CL FAILED
  exit /b 1
)
echo BUILD OK
endlocal
