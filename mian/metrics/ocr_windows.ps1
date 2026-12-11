param([string]$JobsPath='mian/metrics/ocr-jobs.json')
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null=[Windows.Media.Ocr.OcrEngine,Windows.Foundation,ContentType=WindowsRuntime]
$null=[Windows.Storage.StorageFile,Windows.Storage,ContentType=WindowsRuntime]
$null=[Windows.Graphics.Imaging.BitmapDecoder,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
$null=[Windows.Graphics.Imaging.SoftwareBitmap,Windows.Graphics.Imaging,ContentType=WindowsRuntime]
$null=[Windows.Storage.Streams.IRandomAccessStream,Windows.Storage.Streams,ContentType=WindowsRuntime]
$null=[Windows.Media.Ocr.OcrResult,Windows.Foundation,ContentType=WindowsRuntime]
$asTask = ([System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {$_.Name -eq 'AsTask' -and $_.IsGenericMethod -and $_.GetParameters().Count -eq 1})[0]
function Await-Result($operation,[Type]$resultType){
 $task=$asTask.MakeGenericMethod($resultType).Invoke($null,@($operation))
 $task.Wait()
 $task.Result
}
$engine=[Windows.Media.Ocr.OcrEngine]::TryCreateFromUserProfileLanguages()
$jobs=Get-Content -LiteralPath $JobsPath -Raw -Encoding UTF8 | ConvertFrom-Json
$folder=Join-Path (Get-Location) 'mian/metrics/ocr-results'
New-Item -ItemType Directory -Force $folder | Out-Null
foreach($job in $jobs){
 $target=Join-Path $folder ($job.id+'.json')
 if(Test-Path -LiteralPath $target){continue}
 try{
  $file=Await-Result ([Windows.Storage.StorageFile]::GetFileFromPathAsync($job.image)) ([Windows.Storage.StorageFile])
  $stream=Await-Result ($file.OpenAsync([Windows.Storage.FileAccessMode]::Read)) ([Windows.Storage.Streams.IRandomAccessStream])
  $decoder=Await-Result ([Windows.Graphics.Imaging.BitmapDecoder]::CreateAsync($stream)) ([Windows.Graphics.Imaging.BitmapDecoder])
  $bitmap=Await-Result ($decoder.GetSoftwareBitmapAsync()) ([Windows.Graphics.Imaging.SoftwareBitmap])
  $result=Await-Result ($engine.RecognizeAsync($bitmap)) ([Windows.Media.Ocr.OcrResult])
  $words=@()
  foreach($line in $result.Lines){
   foreach($word in $line.Words){
    $box=$word.BoundingRect
    $words+=@{text=$word.Text;bbox=@($box.X,$box.Y,($box.X+$box.Width),($box.Y+$box.Height))}
   }
  }
  @{id=$job.id;engine='Windows.Media.Ocr';words=$words;text=$result.Text} | ConvertTo-Json -Depth 7 | Set-Content -LiteralPath $target -Encoding UTF8
  $stream.Dispose()
  $bitmap.Dispose()
  Write-Output ($job.id+' '+$words.Count)
 }catch{Write-Output ($job.id+' ERROR '+$_.Exception.GetBaseException().Message); break}
}

