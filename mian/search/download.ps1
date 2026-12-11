$items=Get-Content mian/search/screened.json -Raw | ConvertFrom-Json
$items | Where-Object {$_.pdf_url -and $_.category -ne 'HQC'} | ForEach-Object -Parallel {
 $dest=Join-Path (Get-Location) ('mian/'+$_.path)
 if(Test-Path -LiteralPath $dest){return}
 New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
 try{
 $r=Invoke-WebRequest -Uri $_.pdf_url -UseBasicParsing -TimeoutSec 45 -ErrorAction Stop
 $b=$r.RawContentStream.ToArray()
 if($b.Length -gt 4 -and [Text.Encoding]::ASCII.GetString($b,0,4) -eq '%PDF'){[IO.File]::WriteAllBytes($dest,$b);Write-Output "$($_.id) OK"}else{Write-Output "$($_.id) HTML"}
 }catch{Write-Output "$($_.id) $($_.Exception.Message)"}
} -ThrottleLimit 8
