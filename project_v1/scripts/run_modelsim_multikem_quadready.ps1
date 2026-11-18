param(
    [ValidateRange(1,1000)][int]$Cases = 10,
    [ValidateSet(2)][int]$PVal = 2,
    [switch]$Window,
    [switch]$RangePipeline,
    [switch]$FoPipeline,
    [switch]$Profile,
    [switch]$SharedFunnel,
    [switch]$RsConst,
    [switch]$VectorPipeline,
    [switch]$Bitmap,
    [switch]$ResidentProduct,
    [switch]$DirectResidual,
    [switch]$PackResults,
    [switch]$SdpVectors,
    [switch]$StreamFoV,
    [switch]$ResidualQueue,
    [switch]$HostWritePipe,
    [switch]$DenseSupport,
    [switch]$FoldDenseError,
    [switch]$BitmapLookahead,
    [switch]$DecHOverlap,
    [switch]$BramAccum,
    [switch]$HashMulOverlap,
    [switch]$VendorRam,
    [ValidatePattern('^[a-z0-9_]*$')][string]$RunTag = 'quadready'
)

$ErrorActionPreference = "Stop"
if (!$Window -or !$SdpVectors -or !$VendorRam) {
    throw 'quad requires -Window -SdpVectors -VendorRam'
}
$ProjectRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
$SimDir = Join-Path $ProjectRoot "sim"
$Filelist = Join-Path $ProjectRoot "sim\modelsim_filelist_kem_quadreg.f"
$VectorRoot = Join-Path $ProjectRoot "sim\multikem_vectors"
$LogDir = Join-Path $ProjectRoot "reports\modelsim"
$Summary = Join-Path $LogDir "multikem_summary.txt"
$Library = "work_multikem_hybrid"
if ($Window) {
    $Library = 'work_multikem_window'
    $LogDir = Join-Path $LogDir 'l8_window'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($RangePipeline) {
    $variant = if ($Window) { 'l8_window_range' } else { 'range_pipeline' }
    $Library = "work_multikem_$variant"
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/$variant"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($FoPipeline) {
    $Library += '_fo'
    $LogDir = Join-Path $LogDir 'fo_pipeline'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($SharedFunnel) {
    $Library += '_shared'
    $LogDir = Join-Path $LogDir 'shared_funnel'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($RsConst) {
    $Library += '_rsconst'
    $LogDir = Join-Path $LogDir 'rs_const'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($VectorPipeline) {
    $Library += '_vector'
    $LogDir = Join-Path $LogDir 'vector_pipeline'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($Bitmap) {
    $Library += '_bitmap'
    $LogDir = Join-Path $LogDir 'bitmap'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($ResidentProduct) {
    if (!$Window -or $BramAccum) { throw 'ResidentProduct requires the window accumulator' }
    $Library += '_resident'
    $LogDir = Join-Path $LogDir 'resident_product'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($DirectResidual) {
    if (!$ResidentProduct -or $HashMulOverlap) { throw 'DirectResidual requires ResidentProduct without HashMulOverlap' }
    $Library += '_directres'
    $LogDir = Join-Path $LogDir 'direct_residual'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($PackResults) {
    $Library += '_packresults'
    $LogDir = Join-Path $LogDir 'pack_results'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($SdpVectors) {
    if (!$PackResults -or !$DirectResidual -or !$VendorRam) {
        throw 'SdpVectors requires PackResults, DirectResidual and VendorRam'
    }
    $Library += '_sdp'
    # ModelSim's native Windows log writer still has a MAX_PATH limit.
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/sdp/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($StreamFoV) {
    if (!$SdpVectors -or !$VectorPipeline -or !$FoPipeline) {
        throw 'StreamFoV requires SdpVectors, VectorPipeline and FoPipeline'
    }
    $Library += '_fov'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/sdp/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($ResidualQueue) {
    if (!$SdpVectors) { throw 'ResidualQueue requires SdpVectors' }
    $Library += '_rq'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/sdp/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($HostWritePipe) {
    if (!$PackResults) { throw 'HostWritePipe requires PackResults' }
    $Library += '_hwp'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/hostpipe/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($DenseSupport) {
    if (!$Bitmap) { throw 'DenseSupport requires Bitmap' }
    $Library += '_ds'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/dense/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($FoldDenseError) {
    if (!$DenseSupport -or !$HostWritePipe -or !$StreamFoV) {
        throw 'FoldDenseError requires DenseSupport, HostWritePipe and StreamFoV'
    }
    $Library += '_fde'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/dense/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($BitmapLookahead) {
    if (!$Bitmap) { throw 'BitmapLookahead requires Bitmap' }
    $Library += '_bla'
    $LogDir = Join-Path $ProjectRoot "reports/modelsim/dense/$Library"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($DecHOverlap) {
    if (!$ResidualQueue) { throw 'DecHOverlap requires ResidualQueue' }
    $Library += '_dho'
    $LogDir = Join-Path $ProjectRoot ("reports/modelsim/dho/" + ($Library -replace '^work_multikem_', ''))
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($HashMulOverlap) {
    $Library += '_overlap'
    $LogDir = Join-Path $LogDir 'hash_mul_overlap'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($BramAccum) {
    $Library += '_bramacc'
    $LogDir = Join-Path $LogDir 'bram_accum'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($Profile) {
    $Library += '_profile'
    $LogDir = Join-Path $LogDir 'profile'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($VendorRam) {
    $Library += '_vendor'
    $LogDir = Join-Path $LogDir 'vendor_ram'
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
if ($RunTag) {
    $Library += "_$RunTag"
    $LogDir = Join-Path $LogDir "run_$RunTag"
    $Summary = Join-Path $LogDir 'multikem_summary.txt'
}
$ModelSimBin = "E:\modelsim\win64"
$LicenseFile = "E:\modelsim\LICENSE.TXT"

if ($RunTag) { $VectorRoot = Join-Path $VectorRoot "run_$RunTag" }
& (Join-Path $PSScriptRoot "generate_multikem_vectors.ps1") -Cases $Cases -RunTag $RunTag
if ($LASTEXITCODE -ne 0) { throw "multi-KEM vector generation failed" }

$env:LM_LICENSE_FILE = $LicenseFile
$env:MGLS_LICENSE_FILE = $LicenseFile
$env:PATH = "$ModelSimBin;$env:PATH"
New-Item -ItemType Directory -Force $LogDir | Out-Null
$sourceRoot = Join-Path $ProjectRoot 'src/rtl'
Get-ChildItem -LiteralPath $sourceRoot -Recurse -Filter '*.sv' |
    Sort-Object FullName | ForEach-Object {
        $hash = Get-FileHash -LiteralPath $_.FullName -Algorithm SHA256
        '{0} {1}' -f $hash.Hash,$_.FullName
    } | Set-Content -LiteralPath (Join-Path $LogDir 'rtl_sha256.txt') -Encoding ascii

$summaryLines = @(
    "HQC PROJECT-LOCAL MULTI-KEM REGRESSION",
    "CASES=$Cases",
    "P=$PVal"
    "WINDOW_MODE=$([int][bool]$Window)"
    "RANGE_PIPELINE=$([int][bool]$RangePipeline)"
    "FO_PIPELINE=$([int][bool]$FoPipeline)"
    "SHARED_FUNNEL=$([int][bool]$SharedFunnel)"
    "RS_CONST=$([int][bool]$RsConst)"
    "VECTOR_PIPELINE=$([int][bool]$VectorPipeline)"
    "SAMPLER_BITMAP=$([int][bool]$Bitmap)"
    "BRAM_ACCUM=$([int][bool]$BramAccum)"
    "HASH_MUL_OVERLAP=$([int][bool]$HashMulOverlap)"
    "SDP_VECTORS=$([int][bool]$SdpVectors)"
    "STREAM_FO_V=$([int][bool]$StreamFoV)"
    "RESIDUAL_QUEUE=$([int][bool]$ResidualQueue)"
    "HOST_WRITE_PIPE=$([int][bool]$HostWritePipe)"
    "DENSE_SUPPORT=$([int][bool]$DenseSupport)"
    "FOLD_DENSE_ERROR=$([int][bool]$FoldDenseError)"
    "BITMAP_LOOKAHEAD=$([int][bool]$BitmapLookahead)"
    "DEC_H_OVERLAP=$([int][bool]$DecHOverlap)"
)
$mutationNames = @()
Set-Content -Path $Summary -Value 'STATUS=RUNNING' -Encoding ASCII

# Bind the dirty-worktree candidate to the synthesis inputs and archive them.
$identityDir = Join-Path $ProjectRoot "reports/identities/$RunTag"
New-Item -ItemType Directory -Force $identityDir | Out-Null
$activePaths = @(Get-Content -LiteralPath $Filelist | Where-Object { $_.Trim() } |
    ForEach-Object { [IO.Path]::GetFullPath((Join-Path $SimDir $_.Trim())) })
$activePaths += @('hqc_bram_sdpram','hqc_sdp_clock_quad_ready','hqc_vec128_sdp_phase','hqc_vec128_sdp_quad_registered') |
    ForEach-Object { Join-Path $ProjectRoot "src/rtl/mem/$_.sv" }
$activePaths += Join-Path $ProjectRoot 'src/rtl/sampler/hqc_fast_range_const.sv'
$nativeDirs = @(Get-ChildItem (Join-Path $ProjectRoot 'reports/l8_window') -Directory | Where-Object Name -match ("_$RunTag" + '$'))
if ($nativeDirs.Count -ne 1) { throw 'Run matching synthesis before the identity-bound regression' }
$nativeManifest = @{}
foreach($line in Get-Content (Join-Path $nativeDirs[0].FullName 'rtl_sha256.txt')) {
    if($line -match '^([A-Fa-f0-9]{64}) (.+)$') { $nativeManifest[$Matches[2]]=$Matches[1] }
}
foreach($path in $activePaths | Where-Object { $_ -match '[\\/]src[\\/]rtl[\\/]' }) {
    if($nativeManifest[$path] -ne (Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash) {
        throw "Active RTL differs from native synthesis: $path"
    }
}
$activePaths += @($Filelist,$PSCommandPath,(Join-Path $PSScriptRoot 'synth_quadready_kem.ps1'),(Join-Path $PSScriptRoot 'synth_quadready_kem.tcl'))
$activePaths += @(Get-ChildItem (Join-Path $ProjectRoot 'reports/wb_anchor_vectors') -File -Filter '*.mem' | ForEach-Object FullName)
$activePaths += @(Get-ChildItem (Join-Path $ProjectRoot 'golden/hqc_c_ref') -Recurse -File | ForEach-Object FullName)
$activePaths += @(Get-ChildItem $VectorRoot -Recurse -File | ForEach-Object FullName)
$identity = foreach($path in $activePaths | Sort-Object -Unique) {
    $relative = $path.Substring(([string]$ProjectRoot).Length).TrimStart([char[]]'\/')
    $target = Join-Path $identityDir "project_v1/$relative"
    New-Item -ItemType Directory -Force (Split-Path $target -Parent) | Out-Null
    Copy-Item -LiteralPath $path -Destination $target
    [pscustomobject]@{Path=$relative;SHA256=(Get-FileHash -Algorithm SHA256 -LiteralPath $path).Hash}
}
$identity | ConvertTo-Json | Set-Content (Join-Path $identityDir 'sha256.json') -Encoding ASCII
$summaryLines += 'ACTIVE_RTL_NATIVE_SYNTHESIS_IDENTITY=PASS'

Push-Location $SimDir
try {
    $libraryPath = [IO.Path]::GetFullPath((Join-Path $SimDir $Library))
    $simPath = [IO.Path]::GetFullPath([string]$SimDir).TrimEnd('\') + '\'
    if (-not $libraryPath.StartsWith($simPath, [StringComparison]::OrdinalIgnoreCase)) {
        throw "Library path outside simulation directory: $libraryPath"
    }
    if (Test-Path -LiteralPath $libraryPath) {
        Remove-Item -LiteralPath $libraryPath -Recurse -Force
    }
    & vlib $Library
    if ($LASTEXITCODE -ne 0) { throw "vlib failed" }
    & vmap $Library $Library
    if ($LASTEXITCODE -ne 0) { throw "vmap failed" }
    $variantDefines = @('+define+HQC_VECTOR_QUAD','+define+HQC_HOST_TAIL_PIPE','+define+HQC_CODEC_HYBRID','+define+HQC_RANK_BUDGET','+define+HQC_DIRECT_RECOVERY')
    if ($VendorRam) {
        $variantDefines += '+define+HQC_VIVADO'
        & vlog -sv -work $Library `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv' `
            'E:/vivado/Vivado/2022.2/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv'
        if ($LASTEXITCODE -ne 0) { throw 'XPM model compile failed' }
        & vlog -work $Library 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6.v' `
            'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/LUT6_2.v' 'E:/vivado/Vivado/2022.2/data/verilog/src/unisims/RAM32X1S.v'
        if ($LASTEXITCODE -ne 0) { throw 'LUT6 model compile failed' }
    }
    if ($Profile) { $variantDefines += '+define+HQC_PROFILE' }
    if ($SharedFunnel) { $variantDefines += '+define+HQC_SHARED_FUNNEL' }
    if ($RsConst) { $variantDefines += '+define+HQC_RS_CONST' }
    if ($VectorPipeline) { $variantDefines += '+define+HQC_VECTOR_PIPELINE' }
    if ($Bitmap) { $variantDefines += '+define+HQC_SAMPLER_BITMAP' }
    if ($ResidentProduct) { $variantDefines += '+define+HQC_RESIDENT_PRODUCT' }
    if ($DirectResidual) { $variantDefines += '+define+HQC_DIRECT_RESIDUAL' }
    if ($PackResults) { $variantDefines += '+define+HQC_PACK_RESULTS' }
    if ($StreamFoV) { $variantDefines += '+define+HQC_STREAM_FO_V' }
    if ($ResidualQueue) { $variantDefines += '+define+HQC_RESIDUAL_QUEUE' }
    if ($HostWritePipe) { $variantDefines += '+define+HQC_HOST_WRITE_PIPE' }
    if ($DenseSupport) { $variantDefines += '+define+HQC_DENSE_SUPPORT' }
    if ($FoldDenseError) { $variantDefines += '+define+HQC_FOLD_DENSE_ERROR' }
    if ($BitmapLookahead) { $variantDefines += '+define+HQC_BITMAP_LOOKAHEAD' }
    if ($DecHOverlap) { $variantDefines += '+define+HQC_DEC_H_OVERLAP' }
    if ($BramAccum) { $variantDefines += '+define+HQC_BRAM_ACCUM' }
    if ($HashMulOverlap) { $variantDefines += '+define+HQC_HASH_MUL_OVERLAP' }
    if ($Window) { $variantDefines += '+define+HQC_L8_WINDOW' }
    if ($FoPipeline) { $variantDefines += '+define+HQC_FO_PIPELINE' }
    $variantSources = @()
    $simExtra = @()
    if ($SdpVectors) {
        $variantDefines += '+define+HQC_SDP_VECTORS'
        $verilog = 'E:/vivado/Vivado/2022.2/data/verilog/src'
        & vlog -work $Library "$verilog/unisims/BUFG.v" "$verilog/unisims/MMCME2_BASE.v" `
            "$verilog/unisims/MMCME2_ADV.v" "$verilog/glbl.v"
        if ($LASTEXITCODE -ne 0) { throw 'MMCM model compile failed' }
        foreach ($name in @('hqc_bram_sdpram','hqc_sdp_clock_quad_ready','hqc_vec128_sdp_phase','hqc_vec128_sdp_quad_registered')) {
            $variantSources += Join-Path $ProjectRoot "src/rtl/mem/$name.sv"
        }
        $simExtra += "$Library.glbl"
    }
    if ($RangePipeline) {
        $variantDefines += '+define+HQC_RANGE_PIPELINE'
        $variantSources += Join-Path $ProjectRoot 'src/rtl/sampler/hqc_fast_range_const.sv'
    }
    & vlog -sv -work $Library "+define+PVAL=$PVal" "+define+VARIANT=1" "+define+WB=64" @variantDefines @variantSources -f $Filelist -l (Join-Path $LogDir "multikem_compile.log")
    if ($LASTEXITCODE -ne 0) { throw "vlog failed" }

    for ($case = 0; $case -lt $Cases; $case++) {
        $caseName = "case_{0:D2}" -f $case
        $caseDir = (Join-Path $VectorRoot $caseName).Replace('\','/')
        $caseLog = Join-Path $LogDir ("multikem_{0}.log" -f $caseName)
        $profileArgs = @()
        if ($Profile) {
            $profileArgs += "+PROFILE_CSV=$($LogDir.Replace('\','/'))/profile_$caseName.csv"
        }
        & vsim -c -quiet -L $Library "$Library.tb_hqc_kem" @simExtra "+VEC_DIR=$caseDir" "+RUN_REJECT" "+USE_SERIALIZED_CT" @profileArgs -do "run -all; quit -f" -l $caseLog
        if ($LASTEXITCODE -ne 0) { throw "vsim failed for $caseName" }

        $logText = Get-Content $caseLog -Raw
        $normalPasses = ([regex]::Matches($logText, "SIM RESULT: ALL TESTS PASSED")).Count
        $rejectPasses = ([regex]::Matches($logText, "SIM RESULT: FO REJECT PASSED")).Count
        if ($normalPasses -ne 3 -or $rejectPasses -ne 1 -or
            $logText -notmatch '# Errors: 0,') {
            throw "$caseName failed: normal=$normalPasses reject=$rejectPasses (see $caseLog)"
        }
        $metadata = @{}
        foreach ($line in Get-Content -LiteralPath (Join-Path $VectorRoot "$caseName\reject_mutation.txt")) {
            $parts = $line -split '=', 2
            if ($parts.Count -eq 2) { $metadata[$parts[0]] = $parts[1] }
        }
        if (-not $metadata.NAME -or -not $metadata.BYTE_OFFSET -or -not $metadata.MASK) {
            throw "$caseName has incomplete FO-reject mutation metadata"
        }
        $mutationNames += $metadata.NAME
        $summaryLines += ("{0}=PASS normal={1} reject={2} mutation={3} byte={4} mask={5}" -f
            $caseName,$normalPasses,$rejectPasses,$metadata.NAME,$metadata.BYTE_OFFSET,$metadata.MASK)
        Write-Host "PASS $caseName (normal=$normalPasses, FO-reject=$rejectPasses, mutation=$($metadata.NAME))"
    }
}
finally {
    Pop-Location
}

$summaryLines += "FO_REJECT_CASES=$Cases"
$summaryLines += "FO_REJECT_MUTATIONS=$($mutationNames -join ',')"
$summaryLines += "STATUS=PASS"
Set-Content -Path $Summary -Value $summaryLines -Encoding ascii
Write-Host "PASS $Cases project-local C KEM vector sets; summary: $Summary"
