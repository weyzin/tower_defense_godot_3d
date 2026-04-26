Add-Type -AssemblyName System.Drawing

$ProjectRoot = Split-Path -Parent $PSScriptRoot
$OutputDir = Join-Path $ProjectRoot "assets\sprites"
New-Item -ItemType Directory -Force -Path $OutputDir | Out-Null

function New-Color {
	param([string]$Hex, [int]$Alpha = 255)
	$base = [System.Drawing.ColorTranslator]::FromHtml($Hex)
	return [System.Drawing.Color]::FromArgb($Alpha, $base.R, $base.G, $base.B)
}

function New-Brush {
	param([string]$Hex, [int]$Alpha = 255)
	return [System.Drawing.SolidBrush]::new((New-Color $Hex $Alpha))
}

function New-Pen {
	param([string]$Hex, [float]$Width = 1.0, [int]$Alpha = 255)
	return [System.Drawing.Pen]::new((New-Color $Hex $Alpha), $Width)
}

function Fill-Ellipse {
	param($Graphics, [string]$Hex, [float]$X, [float]$Y, [float]$W, [float]$H, [int]$Alpha = 255)
	$brush = New-Brush $Hex $Alpha
	$Graphics.FillEllipse($brush, $X, $Y, $W, $H)
	$brush.Dispose()
}

function Fill-Rect {
	param($Graphics, [string]$Hex, [float]$X, [float]$Y, [float]$W, [float]$H, [int]$Alpha = 255)
	$brush = New-Brush $Hex $Alpha
	$Graphics.FillRectangle($brush, $X, $Y, $W, $H)
	$brush.Dispose()
}

function Fill-RoundRect {
	param($Graphics, [string]$Hex, [float]$X, [float]$Y, [float]$W, [float]$H, [float]$Radius, [int]$Alpha = 255)
	$path = [System.Drawing.Drawing2D.GraphicsPath]::new()
	$diameter = $Radius * 2.0
	$path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
	$path.AddArc($X + $W - $diameter, $Y, $diameter, $diameter, 270, 90)
	$path.AddArc($X + $W - $diameter, $Y + $H - $diameter, $diameter, $diameter, 0, 90)
	$path.AddArc($X, $Y + $H - $diameter, $diameter, $diameter, 90, 90)
	$path.CloseFigure()
	$brush = New-Brush $Hex $Alpha
	$Graphics.FillPath($brush, $path)
	$brush.Dispose()
	$path.Dispose()
}

function Stroke-RoundRect {
	param($Graphics, [string]$Hex, [float]$X, [float]$Y, [float]$W, [float]$H, [float]$Radius, [float]$Width = 2.0, [int]$Alpha = 255)
	$path = [System.Drawing.Drawing2D.GraphicsPath]::new()
	$diameter = $Radius * 2.0
	$path.AddArc($X, $Y, $diameter, $diameter, 180, 90)
	$path.AddArc($X + $W - $diameter, $Y, $diameter, $diameter, 270, 90)
	$path.AddArc($X + $W - $diameter, $Y + $H - $diameter, $diameter, $diameter, 0, 90)
	$path.AddArc($X, $Y + $H - $diameter, $diameter, $diameter, 90, 90)
	$path.CloseFigure()
	$pen = New-Pen $Hex $Width $Alpha
	$Graphics.DrawPath($pen, $path)
	$pen.Dispose()
	$path.Dispose()
}

function Fill-Polygon {
	param($Graphics, [string]$Hex, [System.Drawing.PointF[]]$Points, [int]$Alpha = 255)
	$brush = New-Brush $Hex $Alpha
	$Graphics.FillPolygon($brush, $Points)
	$brush.Dispose()
}

function Stroke-Polygon {
	param($Graphics, [string]$Hex, [System.Drawing.PointF[]]$Points, [float]$Width = 2.0, [int]$Alpha = 255)
	$pen = New-Pen $Hex $Width $Alpha
	$Graphics.DrawPolygon($pen, $Points)
	$pen.Dispose()
}

function Draw-Line {
	param($Graphics, [string]$Hex, [float]$X1, [float]$Y1, [float]$X2, [float]$Y2, [float]$Width = 1.0, [int]$Alpha = 255)
	$pen = New-Pen $Hex $Width $Alpha
	$Graphics.DrawLine($pen, $X1, $Y1, $X2, $Y2)
	$pen.Dispose()
}

function Save-Asset {
	param([string]$Name, [scriptblock]$Draw)
	$bitmap = [System.Drawing.Bitmap]::new(256, 256, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
	$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
	$graphics.Clear([System.Drawing.Color]::Transparent)
	& $Draw $graphics
	$path = Join-Path $OutputDir $Name
	$bitmap.Save($path, [System.Drawing.Imaging.ImageFormat]::Png)
	$graphics.Dispose()
	$bitmap.Dispose()
	Write-Output "Wrote $path"
}

function Save-ButtonIcon {
	param([string]$SourceName, [string]$IconName, [string]$GlowHex)
	$sourcePath = Join-Path $OutputDir $SourceName
	$iconPath = Join-Path $OutputDir $IconName
	$source = [System.Drawing.Image]::FromFile($sourcePath)
	$icon = [System.Drawing.Bitmap]::new(44, 44, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
	$graphics = [System.Drawing.Graphics]::FromImage($icon)
	$graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
	$graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
	$graphics.Clear([System.Drawing.Color]::Transparent)
	Fill-RoundRect $graphics "#101827" 1 1 42 42 8 255
	Stroke-RoundRect $graphics $GlowHex 1 1 42 42 8 2 230
	$graphics.DrawImage($source, 4, 4, 36, 36)
	$icon.Save($iconPath, [System.Drawing.Imaging.ImageFormat]::Png)
	$graphics.Dispose()
	$icon.Dispose()
	$source.Dispose()
	Write-Output "Wrote $iconPath"
}

function Add-PanelMarks {
	param($g, [string]$Glow)
	for ($i = 0; $i -lt 5; $i++) {
		$x = 58 + ($i * 28)
		Draw-Line $g "#1d2530" $x 156 ($x + 18) 166 2 170
		Fill-RoundRect $g $Glow ($x + 3) 149 13 5 2 210
	}
}

Save-Asset "unit_tower_shooter.png" {
	param($g)
	Fill-Ellipse $g "#000000" 39 188 178 30 70
	Fill-Ellipse $g "#1e242b" 52 142 152 52 255
	Fill-Ellipse $g "#333c45" 65 128 126 48 255
	Fill-RoundRect $g "#d7dce1" 42 101 172 76 20 255
	Stroke-RoundRect $g "#4b5664" 42 101 172 76 20 5 255
	Fill-RoundRect $g "#1d2b36" 67 128 28 38 6 255
	Fill-RoundRect $g "#126ed4" 72 134 18 22 4 255
	Fill-RoundRect $g "#1d2b36" 160 128 28 38 6 255
	Fill-RoundRect $g "#126ed4" 165 134 18 22 4 255
	Fill-RoundRect $g "#f0f4f6" 86 72 86 70 14 255
	Stroke-RoundRect $g "#596370" 86 72 86 70 14 4 255
	Fill-RoundRect $g "#1e76d6" 101 85 26 38 5 255
	Fill-RoundRect $g "#1e76d6" 136 85 20 38 5 255
	Fill-RoundRect $g "#1c242c" 88 90 108 20 8 255
	Fill-RoundRect $g "#15191f" 178 89 55 15 6 255
	Fill-RoundRect $g "#15191f" 177 114 57 15 6 255
	Fill-RoundRect $g "#3c4650" 224 85 18 23 5 255
	Fill-RoundRect $g "#3c4650" 224 110 18 23 5 255
	Fill-Ellipse $g "#19d7ff" 238 89 10 10 240
	Fill-Ellipse $g "#19d7ff" 238 114 10 10 240
	Fill-Ellipse $g "#7ef6ff" 241 91 4 4 255
	Fill-Ellipse $g "#7ef6ff" 241 116 4 4 255
	Fill-RoundRect $g "#12bfff" 113 153 30 28 8 230
	Fill-RoundRect $g "#183442" 116 156 24 22 5 255
	Add-PanelMarks $g "#28cfff"
}

Save-Asset "unit_tower_tank.png" {
	param($g)
	Fill-Ellipse $g "#000000" 31 190 190 32 75
	Fill-RoundRect $g "#252a30" 42 151 172 48 15 255
	Fill-RoundRect $g "#bf7b10" 51 139 154 35 14 255
	Fill-RoundRect $g "#d7d9da" 57 103 142 64 18 255
	Stroke-RoundRect $g "#5b5f64" 57 103 142 64 18 5 255
	Fill-RoundRect $g "#e5e9eb" 78 70 108 74 18 255
	Stroke-RoundRect $g "#60666e" 78 70 108 74 18 4 255
	Fill-RoundRect $g "#252a31" 94 82 76 20 7 255
	Fill-RoundRect $g "#ff9f14" 108 75 48 10 4 245
	Fill-RoundRect $g "#1d242a" 181 101 52 18 7 255
	Fill-RoundRect $g "#373d42" 225 96 17 28 5 255
	Fill-Ellipse $g "#ffa51a" 237 103 9 9 245
	Fill-RoundRect $g "#363d44" 82 122 28 36 6 255
	Fill-RoundRect $g "#ffa51a" 88 134 17 8 3 245
	Fill-RoundRect $g "#363d44" 151 122 28 36 6 255
	Fill-RoundRect $g "#ffa51a" 157 134 17 8 3 245
	Fill-RoundRect $g "#f4f5f2" 108 112 39 44 4 255
	Fill-Polygon $g "#30373e" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(126,124),
		[System.Drawing.PointF]::new(138,145),
		[System.Drawing.PointF]::new(114,145)
	)) 210
	Fill-RoundRect $g "#ff9d16" 89 177 78 9 3 245
	Fill-RoundRect $g "#ffbd38" 96 178 12 7 2 255
	Fill-RoundRect $g "#ffbd38" 115 178 12 7 2 255
	Fill-RoundRect $g "#ffbd38" 134 178 12 7 2 255
}

Save-Asset "unit_alien_fast.png" {
	param($g)
	Fill-Ellipse $g "#000000" 35 189 188 28 62
	Fill-Polygon $g "#17111f" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(28,140),
		[System.Drawing.PointF]::new(98,74),
		[System.Drawing.PointF]::new(147,83),
		[System.Drawing.PointF]::new(230,49),
		[System.Drawing.PointF]::new(180,136),
		[System.Drawing.PointF]::new(102,174)
	)) 255
	Fill-Polygon $g "#5b2a90" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(44,136),
		[System.Drawing.PointF]::new(107,87),
		[System.Drawing.PointF]::new(150,95),
		[System.Drawing.PointF]::new(209,70),
		[System.Drawing.PointF]::new(170,127),
		[System.Drawing.PointF]::new(106,158)
	)) 255
	Stroke-Polygon $g "#28133f" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(44,136),
		[System.Drawing.PointF]::new(107,87),
		[System.Drawing.PointF]::new(150,95),
		[System.Drawing.PointF]::new(209,70),
		[System.Drawing.PointF]::new(170,127),
		[System.Drawing.PointF]::new(106,158)
	)) 5 255
	Fill-Polygon $g "#a45dff" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(74,129),
		[System.Drawing.PointF]::new(124,99),
		[System.Drawing.PointF]::new(154,111),
		[System.Drawing.PointF]::new(122,143)
	)) 210
	Fill-RoundRect $g "#e383ff" 111 116 42 13 6 240
	Fill-Ellipse $g "#c94dff" 96 94 15 15 230
	Fill-Ellipse $g "#c94dff" 159 100 12 12 230
	Draw-Line $g "#b340ff" 38 165 11 189 7 220
	Draw-Line $g "#b340ff" 66 176 42 211 7 210
	Draw-Line $g "#b340ff" 201 108 238 81 5 190
	Fill-Ellipse $g "#f2a4ff" 8 187 10 10 210
	Fill-Ellipse $g "#f2a4ff" 39 209 9 9 190
}

Save-Asset "unit_alien_tank.png" {
	param($g)
	Fill-Ellipse $g "#000000" 25 190 205 33 72
	Fill-Polygon $g "#1c221c" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(30,154),
		[System.Drawing.PointF]::new(65,97),
		[System.Drawing.PointF]::new(118,68),
		[System.Drawing.PointF]::new(181,91),
		[System.Drawing.PointF]::new(225,150),
		[System.Drawing.PointF]::new(190,181),
		[System.Drawing.PointF]::new(70,183)
	)) 255
	Fill-Polygon $g "#555a4b" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(47,151),
		[System.Drawing.PointF]::new(76,108),
		[System.Drawing.PointF]::new(121,82),
		[System.Drawing.PointF]::new(174,101),
		[System.Drawing.PointF]::new(205,148),
		[System.Drawing.PointF]::new(178,168),
		[System.Drawing.PointF]::new(78,169)
	)) 255
	Stroke-Polygon $g "#252923" ([System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(47,151),
		[System.Drawing.PointF]::new(76,108),
		[System.Drawing.PointF]::new(121,82),
		[System.Drawing.PointF]::new(174,101),
		[System.Drawing.PointF]::new(205,148),
		[System.Drawing.PointF]::new(178,168),
		[System.Drawing.PointF]::new(78,169)
	)) 5 255
	Fill-RoundRect $g "#2c332c" 92 111 67 52 17 255
	Fill-RoundRect $g "#83f030" 117 122 20 36 7 240
	Fill-Ellipse $g "#8cff32" 73 139 13 13 230
	Fill-Ellipse $g "#8cff32" 170 139 13 13 230
	Fill-Ellipse $g "#9cff45" 97 101 10 10 220
	Fill-Ellipse $g "#9cff45" 151 104 10 10 220
	Fill-RoundRect $g "#333a31" 38 162 43 25 9 255
	Fill-RoundRect $g "#333a31" 176 162 43 25 9 255
	Fill-RoundRect $g "#79e82a" 48 169 18 7 3 230
	Fill-RoundRect $g "#79e82a" 190 169 18 7 3 230
	Draw-Line $g "#2a2f29" 82 118 109 92 4 180
	Draw-Line $g "#2a2f29" 145 94 174 119 4 180
}

Save-ButtonIcon "unit_tower_shooter.png" "button_basic.png" "#16cfff"
Save-ButtonIcon "unit_tower_tank.png" "button_tank.png" "#ffad27"
