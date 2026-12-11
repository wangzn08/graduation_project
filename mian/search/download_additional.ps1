Get-Content mian/search/additional.json -Raw | ConvertFrom-Json | ForEach-Object -Parallel {
 $k=$_[0];$cat=$_[1];$u=$_[2]
 $dest=Join-Path (Get-Location) "mian/references/$cat/$k.pdf"
 New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
 try{$r=Invoke-WebRequest -Uri $u -UseBasicParsing -TimeoutSec 40 -ErrorAction Stop
 $b=$r.RawContentStream.ToArray()
 if($b.Length -gt 4 -and [Text.Encoding]::ASCII.GetString($b,0,4) -eq '%PDF'){[IO.File]::WriteAllBytes($dest,$b);Write-Output "$k OK"}
 }catch{Write-Output "$k failed"}
} -ThrottleLimit 6
