# capture.ps1 - render the REAL generated surface and capture real screenshots.
# Headless Edge. No mocked DOM, no fabricated image: the HTML/CSS here are the
# bytes the agent actually wrote during UX probe V3-B2.
$ErrorActionPreference = "Stop"
$Lab = 'C:\laragon\www\ai-workbench-lab\rendered-visual-validation'
$Surface = Join-Path $Lab 'surface-B2-login'
$Shots = Join-Path $Lab 'screenshots'
$Edge = "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
New-Item -ItemType Directory -Path $Shots -Force | Out-Null
Get-ChildItem $Shots -File -ErrorAction SilentlyContinue | Remove-Item -Force

# Serve over http because the page uses ES modules; file:// blocks them and the
# rendered result would not be what a real user sees.
$job = Start-Job -ScriptBlock {
  param($dir)
  Set-Location $dir
  node -e "const http=require('http'),fs=require('fs'),p=require('path');const t={'.html':'text/html','.css':'text/css','.js':'text/javascript','.json':'application/json','.md':'text/markdown'};http.createServer((q,s)=>{let f=q.url==='/'?'/login.html':q.url.split('?')[0];const fp=p.join(process.cwd(),p.normalize(f).replace(/^(\.\.[\/\\])+/,''));fs.readFile(fp,(e,d)=>{if(e){s.writeHead(404);return s.end('nf')}s.writeHead(200,{'Content-Type':t[p.extname(fp)]||'text/plain'});s.end(d)})}).listen(8099,'127.0.0.1')" 2>&1
} -ArgumentList $Surface
Start-Sleep -Seconds 3
try {
  $check = Invoke-WebRequest -Uri 'http://127.0.0.1:8099/login.html' -UseBasicParsing -TimeoutSec 10
  Write-Output ("server_ok status=" + $check.StatusCode + " bytes=" + $check.RawContentLength)
  if ($check.StatusCode -ne 200) { throw "surface did not serve" }

  $viewports = @(
    @{ name = '375'; w = 375;  h = 812 },
    @{ name = '768'; w = 768;  h = 1024 },
    @{ name = '1024'; w = 1024; h = 768 },
    @{ name = '1280'; w = 1280; h = 800 }
  )
  foreach ($v in $viewports) {
    $out = Join-Path $Shots ("B2-login-default-" + $v.name + ".png")
    $profile = Join-Path $env:TEMP ("edge-qa-" + $v.name)
    if (Test-Path $profile) { Remove-Item $profile -Recurse -Force }
    $args = @('--headless=new','--disable-gpu','--no-sandbox','--hide-scrollbars',
              '--force-device-scale-factor=1',
              "--user-data-dir=$profile",
              "--window-size=$($v.w),$($v.h)",
              "--screenshot=$out",
              'http://127.0.0.1:8099/login.html')
    $pr = Start-Process -FilePath $Edge -ArgumentList $args -PassThru -WindowStyle Hidden -Wait
    if (Test-Path $out) {
      Write-Output ("captured " + (Split-Path -Leaf $out) + " bytes=" + (Get-Item $out).Length + " viewport=$($v.w)x$($v.h)")
    } else {
      Write-Output ("FAILED " + (Split-Path -Leaf $out))
    }
    Remove-Item $profile -Recurse -Force -ErrorAction SilentlyContinue
  }

  # Reduced-motion variant proves the media query is honored.
  $outRM = Join-Path $Shots 'B2-login-reduced-motion-1280.png'
  $profRM = Join-Path $env:TEMP 'edge-qa-rm'
  if (Test-Path $profRM) { Remove-Item $profRM -Recurse -Force }
  $pr2 = Start-Process -FilePath $Edge -ArgumentList @('--headless=new','--disable-gpu','--no-sandbox','--hide-scrollbars','--force-prefers-reduced-motion',"--user-data-dir=$profRM",'--window-size=1280,800',"--screenshot=$outRM",'http://127.0.0.1:8099/login.html') -PassThru -WindowStyle Hidden -Wait
  if (Test-Path $outRM) { Write-Output ("captured " + (Split-Path -Leaf $outRM) + " bytes=" + (Get-Item $outRM).Length) }
  Remove-Item $profRM -Recurse -Force -ErrorAction SilentlyContinue

  # Forced-colors-ish check: print computed styles by injecting a probe page is
  # not possible headlessly without devtools, so structural facts come from the
  # static audit instead (verify-surface-audit.ps1).
} finally {
  Stop-Job $job -ErrorAction SilentlyContinue
  Remove-Job $job -Force -ErrorAction SilentlyContinue
}