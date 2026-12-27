@echo off
setlocal

cd /d "%~dp0Website" || (
  echo Failed to locate the Website directory.
  exit /b 1
)

set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
if not exist "%VSWHERE%" (
  echo Could not find Visual Studio Installer's vswhere.exe at:
  echo "%VSWHERE%"
  echo Install or repair Visual Studio Build Tools 2022, then try again.
  exit /b 1
)

for /f "usebackq tokens=*" %%I in (`"%VSWHERE%" -latest -products Microsoft.VisualStudio.Product.BuildTools -requires Microsoft.Component.MSBuild -version "[17.0,18.0)" -property installationPath`) do set "VSINSTALL=%%I"
if not defined VSINSTALL (
  echo Could not locate a Visual Studio installation containing MSBuild.
  echo Verify that Visual Studio Build Tools 2022 is installed.
  exit /b 1
)

set "VSTOOLS=%VSINSTALL%\MSBuild\Microsoft\VisualStudio\v17.0"
if not exist "%VSTOOLS%\WebApplications\Microsoft.WebApplication.targets" (
  echo Required ASP.NET Web Application build targets were not found:
  echo "%VSTOOLS%\WebApplications\Microsoft.WebApplication.targets"
  echo In Visual Studio Installer, modify Build Tools 2022 and install
  echo the ASP.NET and web development build tools workload.
  exit /b 1
)

dotnet build -p:VSToolsPath="%VSTOOLS%"
set "BUILD_EXIT_CODE=%ERRORLEVEL%"

if %BUILD_EXIT_CODE% equ 0 (
  echo Build succeeded!
) else (
  echo Build failed with error level %BUILD_EXIT_CODE%
  pause
  exit /b %BUILD_EXIT_CODE%
)

cd /d "%~dp0"
echo If someone went wrong, issue an issue on github repo or dm my discord for help "intelinside.", yes with the dot
pause
exit /b 0