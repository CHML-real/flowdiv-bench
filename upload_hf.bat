@echo off
setlocal
rem Upload results to a Hugging Face dataset repo.
rem   upload_hf.bat <hf-user>/<dataset-name>      e.g. upload_hf.bat myname/flowdiv-bench
rem First time only: this script asks you to log in with a Hugging Face write token.
cd /d "%~dp0"
set "REPO=%~1"
if "%REPO%"=="" set /p REPO=Hugging Face dataset repo (user/name): 
if "%REPO%"=="" (echo no repo given & exit /b 1)
set "VPY=%~dp0work\.venv\Scripts\python.exe"
set "HF=%~dp0work\.venv\Scripts\hf.exe"
"%VPY%" -m pip install -q -U huggingface_hub || goto :fail
"%HF%" auth whoami >nul 2>nul || "%HF%" auth login || goto :fail

set "STAGE=%~dp0work\hf_stage"
if exist "%STAGE%" rmdir /s /q "%STAGE%"
mkdir "%STAGE%"
copy /y hf\README.md "%STAGE%\README.md" >nul
for %%D in (runs analysis machines workflows plans) do robocopy "%%D" "%STAGE%\%%D" /E /NFL /NDL /NJH /NJS /NP >nul
"%HF%" repo create "%REPO%" --repo-type dataset --exist-ok || goto :fail
"%HF%" upload "%REPO%" "%STAGE%" . --repo-type dataset --commit-message "flowdiv bench results" || goto :fail
echo.
echo done: https://huggingface.co/datasets/%REPO%
goto :end
:fail
echo [failed] see the message above.
pause
exit /b 1
:end
endlocal
