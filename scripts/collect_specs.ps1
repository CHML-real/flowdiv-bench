# Usage: powershell -ExecutionPolicy Bypass -File collect_specs.ps1 -CUI "D:\ComfyUI"
param([string]$CUI = "C:\ComfyUI")
$OUT = "$env:USERPROFILE\Desktop\flowdiv_specs2.txt"
"===== CPU =====" | Out-File $OUT
Get-CimInstance Win32_Processor | Select-Object Name,NumberOfCores,NumberOfLogicalProcessors | Format-List | Out-File $OUT -Append
"===== RAM (GB) =====" | Out-File $OUT -Append
[math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB,1) | Out-File $OUT -Append
"===== PAGEFILE =====" | Out-File $OUT -Append
Get-CimInstance Win32_PageFileUsage | Select-Object Name,AllocatedBaseSize | Format-Table | Out-File $OUT -Append
"===== DISK (GB) =====" | Out-File $OUT -Append
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | Select-Object DeviceID,@{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,1)}},@{n='SizeGB';e={[math]::Round($_.Size/1GB,1)}} | Format-Table | Out-File $OUT -Append
"===== ComfyUI =====" | Out-File $OUT -Append
if (Test-Path "$CUI\main.py") {
  "path: $CUI" | Out-File $OUT -Append
  git -C $CUI log -1 --format="%h %cd" | Out-File $OUT -Append
  Get-Content "$CUI\comfyui_version.py" -ErrorAction SilentlyContinue | Out-File $OUT -Append
  $PY = @("$CUI\venv\Scripts\python.exe","$CUI\.venv\Scripts\python.exe","$CUI\..\python_embeded\python.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
  "python: $PY" | Out-File $OUT -Append
  if ($PY) {
    & $PY -c "import sys,torch;print(sys.version);print('torch',torch.__version__,'cuda',torch.version.cuda,torch.cuda.is_available())" | Out-File $OUT -Append
    & $PY -m pip list 2>$null | Select-String -Pattern "torch|xformers|sage|triton|safetensors|numpy|gguf" | Out-File $OUT -Append
  }
  Get-ChildItem "$CUI\custom_nodes" -Directory | Select-Object -ExpandProperty Name | Out-File $OUT -Append
  "===== models (GB) =====" | Out-File $OUT -Append
  Get-ChildItem "$CUI\models" -Recurse -File -Include *.safetensors,*.gguf -ErrorAction SilentlyContinue | Select-Object @{n='GB';e={[math]::Round($_.Length/1GB,2)}},FullName | Format-Table -AutoSize | Out-File $OUT -Append -Width 300
} else {
  "main.py not found at $CUI; searching C:\ and D:\ ..." | Out-File $OUT -Append
  foreach ($d in "C:\","D:\") { if (Test-Path $d) {
    Get-ChildItem $d -Recurse -Filter main.py -ErrorAction SilentlyContinue | Where-Object { Test-Path (Join-Path $_.DirectoryName "comfy") } | Select-Object -ExpandProperty DirectoryName | Out-File $OUT -Append
  } }
}
"done: $OUT"
