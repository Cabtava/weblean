# Uses the existing wordmark's Arial Bold fallback and site colors.
# No external packages or image assets are needed.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$outputDirectory = Join-Path $PSScriptRoot '..\dist'
$background = [System.Drawing.ColorTranslator]::FromHtml('#171917')
$foreground = [System.Drawing.ColorTranslator]::FromHtml('#f3f3ee')
$master = [System.Drawing.Bitmap]::new(512, 512)
$graphics = [System.Drawing.Graphics]::FromImage($master)
$graphics.Clear($background)
$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$path = [System.Drawing.Drawing2D.GraphicsPath]::new()
$family = [System.Drawing.FontFamily]::new('Arial')
$path.AddString('w', $family, [int][System.Drawing.FontStyle]::Bold, 400, [System.Drawing.PointF]::new(0, 0), [System.Drawing.StringFormat]::GenericTypographic)
$bounds = $path.GetBounds()
$scale = 368 / $bounds.Width
$matrix = [System.Drawing.Drawing2D.Matrix]::new($scale, 0, 0, $scale, (512 - $bounds.Width * $scale) / 2 - $bounds.X * $scale, (512 - $bounds.Height * $scale) / 2 - $bounds.Y * $scale)
$path.Transform($matrix)
$brush = [System.Drawing.SolidBrush]::new($foreground)
$graphics.FillPath($brush, $path)
$icoImages = @()
foreach ($size in @(16, 32, 48, 180)) {
    $bitmap = [System.Drawing.Bitmap]::new($size, $size)
    $renderer = [System.Drawing.Graphics]::FromImage($bitmap)
    $renderer.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $renderer.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $renderer.DrawImage($master, 0, 0, $size, $size)
    $stream = [System.IO.MemoryStream]::new()
    $bitmap.Save($stream, [System.Drawing.Imaging.ImageFormat]::Png)
    $bytes = $stream.ToArray()
    if ($size -eq 180) { $filename = 'apple-touch-icon.png' }
    elseif ($size -in @(16, 32)) { $filename = "favicon-${size}x${size}.png" }
    else { $filename = $null }
    if ($filename) { [System.IO.File]::WriteAllBytes((Join-Path $outputDirectory $filename), $bytes) }
    if ($size -ne 180) { $icoImages += @{ Size = $size; Bytes = $bytes } }
    $stream.Dispose(); $renderer.Dispose(); $bitmap.Dispose()
}
$icoStream = [System.IO.MemoryStream]::new()
$writer = [System.IO.BinaryWriter]::new($icoStream)
$writer.Write([uint16]0); $writer.Write([uint16]1); $writer.Write([uint16]$icoImages.Count)
$offset = 6 + 16 * $icoImages.Count
foreach ($entry in $icoImages) {
    $writer.Write([byte]$entry.Size); $writer.Write([byte]$entry.Size)
    $writer.Write([byte]0); $writer.Write([byte]0)
    $writer.Write([uint16]1); $writer.Write([uint16]32)
    $writer.Write([uint32]$entry.Bytes.Length); $writer.Write([uint32]$offset)
    $offset += $entry.Bytes.Length
}
foreach ($entry in $icoImages) { $writer.Write([byte[]]$entry.Bytes) }
[System.IO.File]::WriteAllBytes((Join-Path $outputDirectory 'favicon.ico'), $icoStream.ToArray())
$writer.Dispose(); $icoStream.Dispose(); $brush.Dispose(); $matrix.Dispose()
$path.Dispose(); $family.Dispose(); $graphics.Dispose(); $master.Dispose()
Write-Output 'Generated favicon.ico (16/32/48), PNG icons (16/32), and Apple touch icon (180).'
