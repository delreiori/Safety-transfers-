$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$port = 8480

$mime = @{
  '.html'='text/html; charset=utf-8'; '.css'='text/css'; '.js'='application/javascript';
  '.png'='image/png'; '.jpg'='image/jpeg'; '.jpeg'='image/jpeg'; '.svg'='image/svg+xml';
  '.webp'='image/webp'; '.ico'='image/x-icon'; '.json'='application/json';
  '.glb'='model/gltf-binary'; '.gltf'='model/gltf+json'; '.hdr'='image/vnd.radiance';
  '.mp4'='video/mp4'; '.woff2'='font/woff2'
}

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()
Write-Host "Serving $root on http://localhost:$port/"

while ($listener.IsListening) {
  # nada aqui pode derrubar o listener: tudo protegido
  try {
    $ctx = $listener.GetContext()
  } catch {
    Start-Sleep -Milliseconds 50
    continue
  }
  $res = $ctx.Response
  try {
    $rel = [System.Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath.TrimStart('/'))
    if ([string]::IsNullOrEmpty($rel)) { $rel = 'index.html' }
    $path = Join-Path $root $rel
    if (Test-Path -LiteralPath $path -PathType Leaf) {
      $bytes = [System.IO.File]::ReadAllBytes($path)
      $ext = [System.IO.Path]::GetExtension($path).ToLower()
      if ($mime.ContainsKey($ext)) { $res.ContentType = $mime[$ext] }
      $res.Headers.Add('Cache-Control', 'no-cache')
      $res.Headers.Add('Accept-Ranges', 'bytes')
      $total = $bytes.Length
      $range = $ctx.Request.Headers['Range']
      if ($range -and ($range -match 'bytes=(\d*)-(\d*)')) {
        $start = if ($matches[1] -ne '') { [int64]$matches[1] } else { 0 }
        $end   = if ($matches[2] -ne '') { [int64]$matches[2] } else { $total - 1 }
        if ($end -ge $total) { $end = $total - 1 }
        if ($start -le $end) {
          $len = $end - $start + 1
          $res.StatusCode = 206
          $res.Headers.Add('Content-Range', "bytes $start-$end/$total")
          $res.ContentLength64 = $len
          $res.OutputStream.Write($bytes, [int]$start, [int]$len)
        } else {
          $res.StatusCode = 416
          $res.Headers.Add('Content-Range', "bytes */$total")
        }
      } else {
        $res.ContentLength64 = $total
        $res.OutputStream.Write($bytes, 0, $total)
      }
    } else {
      $res.StatusCode = 404
      $msg = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found: $rel")
      $res.OutputStream.Write($msg, 0, $msg.Length)
    }
  } catch {
    try { $res.StatusCode = 500 } catch {}
  } finally {
    try { $res.OutputStream.Close() } catch {}
  }
}
