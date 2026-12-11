@echo off
rem Copy new results into runs\ and push them.
cd /d "%~dp0"
git pull --rebase --autostash -q
work\.venv\Scripts\python.exe scripts\collect_runs.py %1 || (pause & exit /b 1)
git add runs
git commit -m "runs: add Phase 0 results"
git pull --rebase -q && git push
