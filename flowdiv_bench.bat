@echo off
setlocal EnableExtensions
rem ===========================================================================
rem flowdiv-bench: isolated ComfyUI + flowdiv in a local venv.
rem Everything is created under .\work. Nothing outside this folder is changed.
rem Models are only READ from the existing ComfyUI install (extra_model_paths).
rem
rem   flowdiv_bench.bat           set up if needed, then start ComfyUI
rem   flowdiv_bench.bat update    pull ComfyUI + flowdiv, reinstall, then start
rem   flowdiv_bench.bat setup     set up only, do not start
rem   flowdiv_bench.bat torch     reinstall torch from TORCH_INDEX, then start
rem ===========================================================================

set "ROOT=%~dp0"
set "WORK=%ROOT%work"
set "MODELS_FROM=C:\Users\user\Desktop\Core\Expert\ComfyUI_windows_portable_nvidia_cu126\ComfyUI_windows_portable\ComfyUI"
set "TORCH_INDEX=https://download.pytorch.org/whl/cu130"
set "PORT=8189"
set "MODE=%~1"

where git >nul 2>nul || (echo [error] git not found. Install Git for Windows first. & goto :fail)
if not exist "%WORK%" mkdir "%WORK%"
cd /d "%WORK%"

rem --- 1. venv ---------------------------------------------------------------
if not exist ".venv\Scripts\python.exe" (
  echo [1/6] creating venv in %WORK%\.venv
  py -3.13 -m venv .venv 2>nul || python -m venv .venv || goto :fail
  ".venv\Scripts\python.exe" -m pip install -q --upgrade pip || goto :fail
)
set "VPY=%WORK%\.venv\Scripts\python.exe"

rem --- 2. torch (CUDA) -------------------------------------------------------
"%VPY%" -c "import torch" 2>nul || (
  echo [2/6] installing torch from %TORCH_INDEX%
  "%VPY%" -m pip install torch torchvision torchaudio --index-url %TORCH_INDEX% || goto :fail
)

if /i "%MODE%"=="torch" (
  echo reinstalling torch from %TORCH_INDEX%
  "%VPY%" -m pip install --force-reinstall --no-deps torch torchvision torchaudio --index-url %TORCH_INDEX% || goto :fail
)

rem --- 3. ComfyUI ------------------------------------------------------------
if not exist "ComfyUI\main.py" (
  echo [3/6] cloning ComfyUI
  git clone --depth 1 https://github.com/Comfy-Org/ComfyUI.git ComfyUI || goto :fail
  "%VPY%" -m pip install -q -r ComfyUI\requirements.txt || goto :fail
)
if /i "%MODE%"=="update" (
  git -C ComfyUI pull --ff-only || goto :fail
  "%VPY%" -m pip install -q -r ComfyUI\requirements.txt || goto :fail
)

rem --- 4. flowdiv (editable, from the private repo) --------------------------
if not exist "src\flowdiv\pyproject.toml" (
  echo [4/6] cloning flowdiv
  git clone https://github.com/CHML-real/flowdiv.git src\flowdiv || goto :fail
)
if /i "%MODE%"=="update" git -C src\flowdiv pull --ff-only || goto :fail
"%VPY%" -c "import flowdiv" 2>nul || (
  "%VPY%" -m pip install -q --no-deps -e src\flowdiv || goto :fail
)

rem --- 5. Phase 0 node (copied fresh every start) ----------------------------
echo [5/6] syncing Phase 0 node
robocopy "src\flowdiv\scripts\comfy_phase0" "ComfyUI\custom_nodes\flowdiv_phase0" /MIR /XD __pycache__ /NFL /NDL /NJH /NJS /NP >nul
if errorlevel 8 goto :fail

rem --- 6. read-only model paths ----------------------------------------------
if not exist "ComfyUI\extra_model_paths.yaml" (
  echo [6/6] linking models from %MODELS_FROM%
  (
    echo existing:
    echo     base_path: %MODELS_FROM%
    echo     checkpoints: models/checkpoints/
    echo     diffusion_models: models/diffusion_models/
    echo     unet: models/unet/
    echo     text_encoders: models/text_encoders/
    echo     clip: models/clip/
    echo     clip_vision: models/clip_vision/
    echo     vae: models/vae/
    echo     loras: models/loras/
    echo     upscale_models: models/upscale_models/
  ) > "ComfyUI\extra_model_paths.yaml"
)

rem --- environment record ----------------------------------------------------
"%VPY%" -c "import sys,torch,flowdiv;print('python',sys.version.split()[0]);print('torch',torch.__version__,'cuda',torch.version.cuda,torch.cuda.is_available());print('gpu',torch.cuda.get_device_name(0) if torch.cuda.is_available() else '-');print('flowdiv',flowdiv.__version__)" > env.txt || goto :fail
git -C src\flowdiv log -1 --format="flowdiv commit %%h %%cd" >> env.txt
git -C ComfyUI log -1 --format="comfyui commit %%h %%cd" >> env.txt
type env.txt
if /i "%MODE%"=="setup" (echo setup done. & goto :end)

echo.
echo ComfyUI: http://127.0.0.1:%PORT%   results: %WORK%\output\flowdiv_phase0
"%VPY%" ComfyUI\main.py --port %PORT% --output-directory "%WORK%\output" --auto-launch
goto :end

:fail
echo.
echo [failed] see the message above. Nothing outside %WORK% was changed.
pause
exit /b 1

:end
endlocal
