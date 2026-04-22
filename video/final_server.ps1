$port = 3000
$webRoot = "D:\wangyesheji\web"
try {
    $listener = New-Object System.Net.HttpListener
    $listener.Prefixes.Add("http://localhost:$port/")
    $listener.Start()
    Write-Host "SUCCESS: Server started on port $port"
    Write-Host "Video URL: http://localhost:$port/video/1.mp4"
    Write-Host "Video v1 URL: http://localhost:$port/video/v1.mp4"
    Write-Host "HTML URL: http://localhost:$port/index.html"
    Write-Host "Press Ctrl+C to stop"

    while ($listener.IsListening) {
        $ctx = $listener.GetContext()
        $req = $ctx.Request
        $res = $ctx.Response

        Write-Host "Request: $($req.RawUrl)"

        $url = [System.Uri]::UnescapeDataString($req.RawUrl)
        $path = Join-Path $webRoot $url.TrimStart("/")

        if (Test-Path $path -PathType Container) {
            $path = Join-Path $path "index.html"
        }

        if (Test-Path $path -PathType Leaf) {
            $data = Get-Content $path -Encoding Byte
            $res.ContentLength64 = $data.Length
            $ext = [System.IO.Path]::GetExtension($path)
            switch ($ext) {
                ".html" { $res.ContentType = "text/html" }
                ".css" { $res.ContentType = "text/css" }
                ".js" { $res.ContentType = "application/javascript" }
                ".mp4" { $res.ContentType = "video/mp4" }
                ".png" { $res.ContentType = "image/png" }
                ".jpg" { $res.ContentType = "image/jpeg" }
                default { $res.ContentType = "application/octet-stream" }
            }
            $res.OutputStream.Write($data, 0, $data.Length)
            Write-Host "Sent file: $path"
        } else {
            $res.StatusCode = 404
            $msg = [System.Text.Encoding]::UTF8.GetBytes("<h1>404 Not Found: $url</h1>")
            $res.ContentLength64 = $msg.Length
            $res.OutputStream.Write($msg, 0, $msg.Length)
            Write-Host "404: $path"
        }
        $res.Close()
    }
} catch {
    Write-Host "ERROR: $($_.Exception.Message)"
}