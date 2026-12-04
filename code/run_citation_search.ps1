# Windows PowerShell 5.1. Uses seed IDs recovered from the previous raw responses.
$ErrorActionPreference = 'Stop'
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$key = $env:OPENALEX_API_KEY
if (-not $key) { $key = Read-Host 'OpenAlex API key (required)' }
if (-not $key) { throw 'API key required' }
$key = $key.Trim()
$out = Join-Path $PSScriptRoot ('Citation_Search_'+(Get-Date -Format 'yyyyMMdd_HHmmss'))
New-Item -ItemType Directory -Path $out | Out-Null
$seeds = @(Import-Csv -LiteralPath (Join-Path $PSScriptRoot 'Seeds_Flat.csv') -Encoding UTF8)
if ($seeds.Count -ne 40) { throw 'Expected exactly 40 seed rows' }
if (@($seeds.seed_id | Select-Object -Unique).Count -ne 40) { throw 'Duplicate seed IDs' }
foreach ($item in $seeds) {
    if ($item.seed_id -notmatch '^(ST|RV|CA)\d{3}$') { throw 'Invalid scalar seed ID' }
    if ($item.openalex_id -and $item.openalex_id -notmatch '^W\d+$') { throw 'Invalid scalar OpenAlex ID' }
    $checkRefs = @($item.refs_joined -split ';' | Where-Object { $_ })
    if ($checkRefs.Count -ne [int]$item.expected_refs) { throw 'Reference count mismatch' }
    foreach ($ref in $checkRefs) { if ($ref -notmatch '^W\d+$') { throw 'Invalid reference ID' } }
}
Write-Host ('Validated seed rows: ' + $seeds.Count)
$logs = New-Object 'System.Collections.Generic.List[object]'
$links = New-Object 'System.Collections.Generic.List[object]'
$requests = New-Object 'System.Collections.Generic.List[object]'
function Get-Page([hashtable]$Params,[string]$Name) {
    $parts = @($Params.GetEnumerator() | ForEach-Object {
        [uri]::EscapeDataString([string]$_.Key)+'='+[uri]::EscapeDataString([string]$_.Value)
    })
    $uri = 'https://api.openalex.org/works?'+($parts -join '&')+'&api_key='+[uri]::EscapeDataString($key)
    for($attempt=1;$attempt -le 3;$attempt++) {
        try {
            $response = Invoke-WebRequest -Uri $uri -UseBasicParsing -TimeoutSec 45 -ErrorAction Stop
            $raw = [Text.Encoding]::UTF8.GetString($response.RawContentStream.ToArray())
            [IO.File]::WriteAllText((Join-Path $out $Name),$raw,[Text.Encoding]::UTF8)
            $parsed = ConvertFrom-Json -InputObject $raw
            $requests.Add([pscustomobject]@{file=$Name;attempt=$attempt;status='OK';http_status=[int]$response.StatusCode})
            Start-Sleep -Milliseconds 350
            return $parsed
        } catch {
            $http = ''
            if ($_.Exception.Response) { try { $http = [int]$_.Exception.Response.StatusCode } catch {} }
            $requests.Add([pscustomobject]@{file=$Name;attempt=$attempt;status='FAILED';http_status=$http})
            # Do not log exception URLs: they may contain the API key.
            if ($http -in @(400,401,403,404)) { break }
            if ($attempt -lt 3) { Start-Sleep -Seconds (3*$attempt) }
        }
    }
    throw "Request failed: $Name"
}
function Add-Link($Seed,$Direction,$Work) {
    $links.Add([pscustomobject]@{seed_id=$Seed;direction=$Direction;openalex_id=$Work.id;doi=$Work.doi;title=$Work.display_name;year=$Work.publication_year;type=$Work.type})
}
function Save-Progress {
    $logs | Export-Csv (Join-Path $out 'Citation_Log.csv') -NoTypeInformation -Encoding UTF8
    $requests | Export-Csv (Join-Path $out 'API_Request_Log.csv') -NoTypeInformation -Encoding UTF8
    if ($links.Count -gt 0) {
        $links | Export-Csv (Join-Path $out 'Citation_Raw_Links.csv') -NoTypeInformation -Encoding UTF8
    }
}
$fields='id,doi,display_name,publication_year,type'
try {
    $probeId = [string]$seeds[0].openalex_id
    $probe = Get-Page @{filter=('openalex:'+$probeId);'per-page'=5;select=$fields} 'Preflight.json'
    $match = @($probe.results | Where-Object { ([string]$_.id).Split('/')[-1] -eq $probeId })
    if ($match.Count -ne 1) { throw 'Preflight ID match failed' }
    Write-Host ('Preflight OK: '+$probeId)
} catch {
    $logs.Add([pscustomobject]@{seed_id='PREFLIGHT';direction='resolve';status='FAILED';expected=1;retrieved=0;note='API or response validation failed; no citation run'})
    Save-Progress
    Compress-Archive -Path "$out\*" -DestinationPath "$out.zip" -Force
    Write-Host "Search archive: $out.zip"
    return
}
foreach($s in $seeds) {
    $sid=[string]$s.seed_id
    $wid=[string]$s.openalex_id
    $refs=@($s.refs_joined -split ';' | Where-Object {$_} | Select-Object -Unique)
    if(-not $wid) {
        try {
            $page=Get-Page @{filter=('doi:'+$s.doi);'per-page'=10} ($sid+'_resolve_retry.json')
            $found=@($page.results | Where-Object { ([string]$_.doi -replace '^https?://(dx\.)?doi\.org/','').Trim() -eq ([string]$s.doi).Trim() })
            if($found.Count -ne 1) { throw 'No unique DOI match' }
            $wid=([string]$found[0].id).Split('/')[-1]
            $refs=@($found[0].referenced_works | Where-Object {$_} | ForEach-Object { ([string]$_).Split('/')[-1] } | Select-Object -Unique)
        } catch {
            $logs.Add([pscustomobject]@{seed_id=$sid;direction='resolve';status='UNRESOLVED';expected='';retrieved='';note='Manual publisher/database verification required'})
            Write-Host "$sid unresolved"
            Save-Progress
            continue
        }
    }
    foreach($direction in @('backward','forward')) {
        $seen=New-Object 'System.Collections.Generic.HashSet[string]'
        $expected=$null
        $status='COMPLETE_INDEXED'
        $note=''
        try {
            if($direction -eq 'backward') {
                $expected=$refs.Count
                for($i=0;$i -lt $refs.Count;$i+=20) {
                    $last=[Math]::Min($i+19,$refs.Count-1)
                    $batch=@($refs[$i..$last])
                    $page=Get-Page @{filter=('openalex:'+($batch -join '|'));'per-page'=50;select=$fields} ($sid+'_backward_'+$i+'.json')
                    foreach($w in @($page.results)) {
                        if($null -eq $w) { continue }
                        $short=([string]$w.id).Split('/')[-1]
                        if($short -in $batch -and $seen.Add($short)) { Add-Link $sid $direction $w }
                    }
                }
                if($expected -lt 5) { $status='SPARSE_INDEX'; $note='Sparse indexed references; verify publisher bibliography manually' }
                if($seen.Count -ne $expected) {
                    $status='PARTIAL'
                    $missing=@($refs | Where-Object {-not $seen.Contains([string]$_)})
                    $note='Missing indexed IDs: '+($missing -join ';')
                }
            } else {
                $cursor='*'
                $j=0
                do {
                    $page=Get-Page @{filter=('cites:'+$wid);'per-page'=100;cursor=$cursor;select=$fields} ($sid+'_forward_'+$j+'.json')
                    if($j -eq 0) { $expected=[int]$page.meta.count }
                    foreach($w in @($page.results)) {
                        if($null -eq $w) { continue }
                        $short=([string]$w.id).Split('/')[-1]
                        if($short -and $seen.Add($short)) { Add-Link $sid $direction $w }
                    }
                    $next=[string]$page.meta.next_cursor
                    $j++
                    if($next -and $next -eq $cursor) { throw 'Repeated pagination cursor' }
                    $cursor=$next
                } while($cursor -and @($page.results).Count -gt 0)
                if($seen.Count -ne $expected) { $status='PARTIAL'; $note='Unique results differ from reported API count' }
                elseif($expected -eq 0) { $note='Zero indexed citing works; not proof of no citations elsewhere' }
            }
        } catch {
            $status='FAILED_OR_PARTIAL'
            $note='Request or pagination failed; partial records retained'
        }
        $logs.Add([pscustomobject]@{seed_id=$sid;direction=$direction;status=$status;expected=$expected;retrieved=$seen.Count;note=$note})
        Write-Host "$sid $direction $status $($seen.Count)"
        Save-Progress
    }
}
Save-Progress
Copy-Item (Join-Path $PSScriptRoot 'Seeds_Flat.csv') $out
Copy-Item (Join-Path $PSScriptRoot 'Seed_Resolution_Audit.csv') $out
Compress-Archive -Path "$out\*" -DestinationPath "$out.zip" -Force
Write-Host "Search archive: $out.zip"
