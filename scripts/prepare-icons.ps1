$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root 'build\generated'
New-Item -ItemType Directory -Force $out | Out-Null
$source = [System.Drawing.Icon]::new((Join-Path $root 'icon.ico'), 48, 48)
$bitmap = $source.ToBitmap()
try {
    foreach ($size in @(256, 150, 50, 44)) {
        $target = [System.Drawing.Bitmap]::new($size, $size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
        $g = [System.Drawing.Graphics]::FromImage($target)
        try {
            $g.Clear([System.Drawing.Color]::Transparent)
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
            $g.DrawImage($bitmap, 0, 0, $size, $size)
            $name = if ($size -eq 256) { 'icon.png' } else { "$size.png" }
            $target.Save((Join-Path $out $name), [System.Drawing.Imaging.ImageFormat]::Png)
        } finally {
            $g.Dispose()
            $target.Dispose()
        }
    }
} finally {
    $bitmap.Dispose()
    $source.Dispose()
}
