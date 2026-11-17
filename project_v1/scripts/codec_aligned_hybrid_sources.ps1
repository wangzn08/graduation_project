# Active independent codec only. No rejected variant or production KEM import.
function Get-CodecAlignedHybridSources([string]$Root) {
    Get-Content -LiteralPath (Join-Path $Root 'scripts/codec_aligned_hybrid_sources.f') | ForEach-Object {
        $relative=$_.Trim()
        if($relative -notmatch '^(core|codec)/[a-z0-9_]+\.sv$') {throw "Unexpected codec source: $relative"}
        (Resolve-Path -LiteralPath (Join-Path $Root "src/rtl/$relative")).Path
    }
}
