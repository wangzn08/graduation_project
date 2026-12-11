$urls=@(
@('POLY-LargeBinary','https://ieeexplore.ieee.org/stampPDF/getPDF.jsp?tp=&arnumber=9075203'),
@('POLY-RacingBIKE','https://casa.rub.de/fileadmin/img/2_Forschung/2.1_Publikationen_PDFs/2021_Racing_BIKE_Improved_Polynomial_Multiplication_and_Inversion_in_Hardware_Publication_ClusterofExcellence_CASA_Bochum.pdf')
)
foreach($item in $urls){
try{$r=Invoke-WebRequest -Uri $item[1] -UseBasicParsing -TimeoutSec 40
$b=$r.RawContentStream.ToArray()
if([Text.Encoding]::ASCII.GetString($b,0,4) -eq '%PDF'){[IO.File]::WriteAllBytes((Join-Path (Get-Location) ("mian/references/POLY_GF/"+$item[0]+'.pdf')),$b);Write-Output ($item[0]+' OK')}}
catch{Write-Output $_.Exception.Message}
}
