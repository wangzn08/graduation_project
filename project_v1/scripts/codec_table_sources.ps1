# Active independent codec only. No rejected variant or production KEM import.
function Get-CodecTableSources([string]$Root) {
    Get-Content -LiteralPath (Join-Path $Root 'scripts/codec_table_sources.f') | ForEach-Object {
        $relative=$_.Trim()
        if($relative -notmatch '^(core|codec)/[a-z0-9_]+\.sv$') {throw "Unexpected codec source: $relative"}
        (Resolve-Path -LiteralPath (Join-Path $Root "src/rtl/$relative")).Path
    }
}
