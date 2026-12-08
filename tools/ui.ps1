param(
  [Parameter(Mandatory = $true)][string]$Action,
  [string]$Value = '',
  [int]$Index = 0
)

$hdc = 'D:\HUAWEI\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe'
$root = 'D:\Closing'
$dumpPath = Join-Path $root 'docs\layout.json'

function Get-Nodes {
  & $hdc shell uitest dumpLayout -p /data/local/tmp/layout.json | Out-Null
  & $hdc file recv /data/local/tmp/layout.json $dumpPath | Out-Null
  $json = Get-Content $dumpPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $list = New-Object System.Collections.ArrayList
  function Walk($n) {
    if ($n.attributes.text -and $n.attributes.text -ne '') {
      [void]$list.Add([pscustomobject]@{ text = $n.attributes.text; bounds = $n.attributes.bounds })
    }
    foreach ($c in $n.children) { Walk $c }
  }
  Walk $json
  return $list
}

function Get-Center($bounds) {
  $m = [regex]::Match($bounds, '\[(\d+),(\d+)\]\[(\d+),(\d+)\]')
  if (-not $m.Success) { return $null }
  $x = ([int]$m.Groups[1].Value + [int]$m.Groups[3].Value) / 2
  $y = ([int]$m.Groups[2].Value + [int]$m.Groups[4].Value) / 2
  return @([int]$x, [int]$y)
}

switch ($Action) {
  'tap' {
    $nodes = Get-Nodes
    $hits = @($nodes | Where-Object { $_.text -eq $Value })
    if ($hits.Count -le $Index) {
      Write-Output "NOT_FOUND: $Value"
      exit 1
    }
    $c = Get-Center $hits[$Index].bounds
    & $hdc shell uitest uiInput click $c[0] $c[1] | Out-Null
    Write-Output "TAP $Value at $($c[0]),$($c[1])"
  }
  'shot' {
    $file = Join-Path $root "docs\$Value.jpeg"
    & $hdc shell "snapshot_display -f /data/local/tmp/shot.jpeg" | Out-Null
    & $hdc file recv /data/local/tmp/shot.jpeg $file | Out-Null
    Write-Output "SHOT $file"
  }
  'tapPrefix' {
    $nodes = Get-Nodes
    $hits = @($nodes | Where-Object { $_.text.StartsWith($Value) })
    if ($hits.Count -le $Index) {
      Write-Output "NOT_FOUND: $Value"
      exit 1
    }
    $c = Get-Center $hits[$Index].bounds
    & $hdc shell uitest uiInput click $c[0] $c[1] | Out-Null
    Write-Output ("TAP ~{0} at {1},{2}" -f $Value, $c[0], $c[1])
    Start-Sleep -Milliseconds 500
    exit 0
  }
  'dump' {
    $nodes = Get-Nodes
    $nodes | ForEach-Object { "$($_.text) | $($_.bounds)" }
  }
  'swipe' {
    $parts = $Value.Split(',')
    & $hdc shell uitest uiInput swipe $parts[0] $parts[1] $parts[2] $parts[3] 300 | Out-Null
    Write-Output "SWIPE $Value"
  }
  default { Write-Output "unknown action" }
}
