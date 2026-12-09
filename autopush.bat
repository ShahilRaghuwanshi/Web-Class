@echo off
setlocal
cd /d "%~dp0"

for /f "delims=" %%b in ('git rev-parse --abbrev-ref HEAD 2^>nul') do set "BRANCH=%%b"
if "%BRANCH%"=="" set "BRANCH=main"

:loop
echo ==========================================
echo [%date% %time%] Syncing branch: %BRANCH%
echo ==========================================

git add .
git diff --cached --quiet
if errorlevel 1 (
  set "MSG="
  for /f "delims=" %%a in ('powershell -NoProfile -Command "[DateTime]::Now.ToString(\"hh:mm:ss tt - dd-MMM-yyyy\")"') do set "MSG=%%a"
  if not defined MSG set "MSG=autopush %date% %time%"
  git commit -m "%MSG%"
) else (
  echo Koi naya change nahi mila.
)

git fetch --prune origin
git pull origin %BRANCH% --rebase
if errorlevel 1 (
  echo [ERROR] Pull/Rebase mein conflict ya dikkat aayi. Rebase abort kar rahe hain...
  git rebase --abort >nul 2>&1
) else (
  git push -u origin %BRANCH%
  if errorlevel 1 echo [ERROR] Push mein dikkat aayi.
)

echo Agla check 5 minute baad hoga...
timeout /t 300
goto loop