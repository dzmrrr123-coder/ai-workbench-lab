# capture-states.ps1 - capture REAL interaction states by driving the real page.
# No hand-built mock DOM: the iframe loads the unmodified login.html, real
# handlers run, and we dispatch the events the page itself listens for.
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\rendered-visual-validation'
$Surface = Join-Path $Lab 'surface-B2-login'
$Shots = Join-Path $Lab 'screenshots'
$Edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
New-Item -ItemType Directory -Path $Shots -Force | Out-Null

$job = Start-Job -ScriptBlock {
  param($dir)
  Set-Location $dir
  node -e "const http=require('http'),fs=require('fs'),p=require('path');const t={'.html':'text/html','.css':'text/css','.js':'text/javascript','.json':'application/json'};http.createServer((q,s)=>{let f=q.url.split('?')[0]==='/'?'/login.html':q.url.split('?')[0];const fp=p.join(process.cwd(),p.normalize(f).replace(/^(\.\.[\/\\])+/,''));fs.readFile(fp,(e,d)=>{if(e){s.writeHead(404);return s.end('nf')}s.writeHead(200,{'Content-Type':t[p.extname(fp)]||'text/plain'});s.end(d)})}).listen(8098,'127.0.0.1')" 2>&1
} -ArgumentList $Surface
Start-Sleep -Seconds 3
try {
  $states = @(
    @{ n = 'focus';   q = 'focus';   w = 1280; h = 800 },
    @{ n = 'error';   q = 'error';   w = 1280; h = 800 },
    @{ n = 'loading'; q = 'loading'; w = 1280; h = 800 },
    @{ n = 'note';    q = 'note';    w = 1280; h = 800 },
    @{ n = 'pressed'; q = 'pressed'; w = 1280; h = 800 },
    @{ n = 'error-375';   q = 'error';   w = 375; h = 812 }
  )
  foreach ($s in $states) {
    $out = Join-Path $Shots ("B2-login-state-" + $s.n + ".png")
    $prof = Join-Path $env:TEMP ("edge-st-" + $s.n)
    if (Test-Path $prof) { Remove-Item $prof -Recurse -Force }
    $url = "http://127.0.0.1:8098/_state-driver.html?state=$($s.q)"
    $pr = Start-Process -FilePath $Edge -ArgumentList @(
      '--headless=new','--disable-gpu','--no-sandbox','--hide-scrollbars',
      '--force-device-scale-factor=1', "--user-data-dir=$prof",
      "--window-size=$($s.w),$($s.h)", "--virtual-time-budget=2500",
      "--screenshot=$out", $url) -PassThru -WindowStyle Hidden -Wait
    if (Test-Path $out) {
      Write-Output ("captured " + (Split-Path -Leaf $out) + " bytes=" + (Get-Item $out).Length)
    } else { Write-Output ("FAILED " + (Split-Path -Leaf $out)) }
    Remove-Item $prof -Recurse -Force -ErrorAction SilentlyContinue
  }
} finally {
  Stop-Job $job -ErrorAction SilentlyContinue
  Remove-Job $job -Force -ErrorAction SilentlyContinue
}