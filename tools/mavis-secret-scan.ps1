
$ErrorActionPreference='SilentlyContinue'
$j = Get-Content 'C:\Users\D\mavis-outlier\tools\mavis-git-dump.json' -Raw | ConvertFrom-Json
$patterns = @(
  @{n='openai';    re='sk-[A-Za-z0-9]{20,}'},
  @{n='anthropic'; re='sk-ant-[A-Za-z0-9_-]{20,}'},
  @{n='aws';       re='AKIA[0-9A-Z]{16}'},
  @{n='github_pat';re='gh[pousr]_[A-Za-z0-9]{30,}'},
  @{n='google';    re='AIza[0-9A-Za-z_-]{30,}'},
  @{n='slack';     re='xox[baprs]-[A-Za-z0-9-]{10,}'},
  @{n='privatekey';re='-----BEGIN (RSA |EC |OPENSSH |PGP )?PRIVATE KEY-----'},
  @{n='bearer';    re='(?i)authorization\s*[:=]\s*.?bearer\s+[A-Za-z0-9._-]{20,}'},
  @{n='apikey_assign'; re='(?i)(api[_-]?key|apikey|secret[_-]?key|access[_-]?token|auth[_-]?token|client[_-]?secret)\s*[:=]\s*["''][A-Za-z0-9_-\.]{16,}["'']'},
  @{n='pw_assign'; re='(?i)(password|passwd|pwd)\s*[:=]\s*["''][^"''\s]{6,}["'']'},
  @{n='hf_token';  re='hf_[A-Za-z0-9]{30,}'},
  @{n='generic_key'; re='(?i)(live|prod|real)_?(api_?key|token|secret)\s*[:=]\s*["''][A-Za-z0-9_-]{16,}["'']'}
)
$results = @()
foreach ($r in $j) {
  if ($r.status.Count -eq 0) { continue }
  foreach ($s in $r.status) {
    if (-not $s) { continue }
    $code = $s.Substring(0,2); $rel = $s.Substring(3).Trim()
    if ($rel -like '* -> *') { $rel = ($rel -split ' -> ')[-1] }
    $full = Join-Path $r.path $rel
    if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
    $fi = Get-Item -LiteralPath $full
    if ($fi.Length -gt 3MB) { continue }
    $hits = @()
    try {
      $content = [System.IO.File]::ReadAllText($full)
      foreach ($p in $patterns) {
        if ($content -match $p.re) { $hits += $p.n }
      }
    } catch {}
    if ($hits.Count -gt 0) {
      $results += [pscustomobject]@{ repo=$r.path; status=$code; file=$rel; hits=($hits -join ','); size=$fi.Length }
    }
  }
}
$results | Sort-Object repo, file | ConvertTo-Json -Depth 3
