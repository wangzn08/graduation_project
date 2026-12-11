$jobs=@(
@('POLY_GF','POLY-RacingBIKE','https://opencryptology.org/2021/1344.pdf'),
@('RS','RS-Massey','https://ieeexplore.ieee.org/stampPDF/getPDF.jsp?tp=&arnumber=1054260')
)
$jobs | ForEach-Object -Parallel {
 $cat=$_[0];$id=$_[1];$url=$_[2]
 try{$r=Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 30
 $b=$r.RawContentStream.ToArray()
 if([Text.Encoding]::ASCII.GetString($b,0,4) -eq '%PDF'){[IO.File]::WriteAllBytes((Join-Path (Get-Location) ("mian/references/$cat/$id.pdf")),$b);Write-Output "$id OK"}}
 catch{Write-Output "$id failed"}
} -ThrottleLimit 2
