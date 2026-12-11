# Installs flowdiv into ComfyUI's Python and copies the Phase 0 node.
# Usage: powershell -ExecutionPolicy Bypass -File install_phase0.ps1 -CUI "D:\ComfyUI"
# Needs git and access to the private repo (gh auth login or a credential manager).
param([string]$CUI = "C:\ComfyUI", [string]$Ref = "main")
$PY = @("$CUI\venv\Scripts\python.exe","$CUI\.venv\Scripts\python.exe","$CUI\..\python_embeded\python.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $PY) { throw "ComfyUI python not found under $CUI" }
$TMP = Join-Path $env:TEMP "flowdiv-src"
if (Test-Path $TMP) { Remove-Item $TMP -Recurse -Force }
git clone --depth 1 --branch $Ref https://github.com/CHML-real/flowdiv.git $TMP
& $PY -m pip install --no-deps $TMP
$DST = Join-Path $CUI "custom_nodes\flowdiv_phase0"
if (Test-Path $DST) { Remove-Item $DST -Recurse -Force }
Copy-Item (Join-Path $TMP "scripts\comfy_phase0") $DST -Recurse
& $PY -c "import flowdiv,torch;print('flowdiv',flowdiv.__version__,'torch',torch.__version__)"
"installed node to $DST — restart ComfyUI"
