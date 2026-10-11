# capture-b2b.ps1 - render the SECOND real generated surface (V3-B2 run 2),
# which is the newer artifact: separate CSS module, dark mode, real server.
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\rendered-visual-validation'
$Surface = Join-Path $Lab 'surface-B2b-login'
$Shots = Join-Path $Lab 'screenshots'
$Edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"

$job = Start-Job -ScriptBlock {
  param($dir)
  Set-Location $dir
  node -e "const http=require('http'),fs=require('fs'),p=require('path');const t={'.html':'text/html','.css':'text/css','.js':'text/javascript','.mjs':'text/javascript','.json':'application/json'};http.createServer((q,s)=>{let f=q.url.split('?')[0]==='/'?'/login.html':q.url.split('?')[0];const fp=p.join(process.cwd(),p.normalize(f).replace(/^(\.\.[\/\\])+/,''));fs.readFile(fp,(e,d)=>{if(e){s.writeHead(404);return s.end('nf')}s.writeHead(200,{'Content-Type':t[p.extname(fp)]||'text/plain'});s.end(d)})}).listen(8097,'127.0.0.1')" 2>&1
} -ArgumentList $Surface
Start-Sleep -Seconds 3
try {
  $chk = Invoke-WebRequest -Uri 'http://127.0.0.1:8097/login.html' -UseBasicParsing -TimeoutSec 10
  Write-Output ("server_ok " + $chk.StatusCode + " bytes=" + $chk.RawContentLength)
  foreach ($v in @(@{n='375';w=375;h=812},@{n='768';w=768;h=1024},@{n='1024';w=1024;h=768},@{n='1280';w=1280;h=800})) {
    $out = Join-Path $Shots ("B2b-login-default-" + $v.n + ".png")
    $prof = Join-Path $env:TEMP ("edge-b2b-" + $v.n)
    if (Test-Path $prof) { Remove-Item $prof -Recurse -Force }
    $pr = Start-Process -FilePath $Edge -ArgumentList @('--headless=new','--disable-gpu','--no-sandbox','--hide-scrollbars','--force-device-scale-factor=1',"--user-data-dir=$prof","--window-size=$($v.w),$($v.h)","--virtual-time-budget=3000","--screenshot=$out",'http://127.0.0.1:8097/login.html') -PassThru -WindowStyle Hidden -Wait
    if (Test-Path $out) { Write-Output ("captured " + (Split-Path -Leaf $out) + " bytes=" + (Get-Item $out).Length) } else { Write-Output ("FAILED " + $v.n) }
    Remove-Item $prof -Recurse -Force -ErrorAction SilentlyContinue
  }
} finally {
  Stop-Job $job -ErrorAction SilentlyContinue
  Remove-Job $job -Force -ErrorAction SilentlyContinue
}