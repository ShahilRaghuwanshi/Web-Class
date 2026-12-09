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
  for /f "delims=" %%a in ('powershell -NoProfile -EncodedCommand "WFAgAC0ATgBvAFAAcgBvAGYAaQBsAGUAIAAtAEMAbwBtAG0AYQBuAGQAIAAiAFsARABhAHQAZQBUAGkAbQBlAF0AOgA6AE4AbwB3AC4AVABvAFMAdAByAGkAbgBnACgAJwBoAGgAOgBtAG0AOgBzAHMAIAB0AHQAIAB8ACAAZABkAC0ATQBNAE0ALQB5AHkAeQB5ACcAKQAiAA==" 2^>nul') do set "MSG=%%a"
  if not defined MSG set "MSG=%date% %time%"
  git commit -m "%MSG%"
) else (
  echo Koi naya change nahi mila.
)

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