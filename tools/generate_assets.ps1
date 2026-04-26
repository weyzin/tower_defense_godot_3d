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

function Fill-Rect {
	param($Graphics, [string]$Hex, [float]$X, [float]$Y, [float]$W, [float]$H, [int]$Alpha = 255)
	$brush = New-Brush $Hex $Alpha
	$Graphics.FillRectangle($brush, $X, $Y, $W, $H)
	$brush.Dispose()
}

function Fill-Ellipse {
	param($Graphics, [string]$Hex, [float]$X, [float]$Y, [float]$W, [float]$H, [int]$Alpha = 255)
	$brush = New-Brush $Hex $Alpha
	$Graphics.FillEllipse($brush, $X, $Y, $W, $H)
	$brush.Dispose()
}

function Stroke-Ellipse {
	param($Graphics, [string]$Hex, [float]$X, [float]$Y, [float]$W, [float]$H, [float]$Width = 2.0, [int]$Alpha = 255)
	$pen = New-Pen $Hex $Width $Alpha
	$Graphics.DrawEllipse($pen, $X, $Y, $W, $H)
	$pen.Dispose()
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

function Draw-Line {
	param($Graphics, [string]$Hex, [float]$X1, [float]$Y1, [float]$X2, [float]$Y2, [float]$Width = 1.0, [int]$Alpha = 255)
	$pen = New-Pen $Hex $Width $Alpha
	$Graphics.DrawLine($pen, $X1, $Y1, $X2, $Y2)
	$pen.Dispose()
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

function Save-Asset {
	param([string]$Name, [int]$Width, [int]$Height, [scriptblock]$Draw)
	$bitmap = [System.Drawing.Bitmap]::new($Width, $Height, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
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

function Draw-Stars {
	param($Graphics, [int]$Width, [int]$Height, [int]$Seed, [int]$Count)
	$rng = [System.Random]::new($Seed)
	for ($i = 0; $i -lt $Count; $i++) {
		$x = $rng.Next(0, $Width)
		$y = $rng.Next(0, $Height)
		$size = $rng.Next(1, 4)
		$alpha = $rng.Next(90, 230)
		$color = if ($rng.NextDouble() -lt 0.18) { "#9bf3ff" } elseif ($rng.NextDouble() -lt 0.34) { "#ffd27a" } else { "#ffffff" }
		Fill-Ellipse $Graphics $color $x $y $size $size $alpha
	}
}

function Draw-SpaceTile {
	param($Graphics, [int]$Seed, [string]$Base, [string]$Nebula, [string]$Grid)
	Fill-Rect $Graphics $Base 0 0 92 92
	$rng = [System.Random]::new($Seed)
	for ($i = 0; $i -lt 5; $i++) {
		$x = $rng.Next(-10, 65)
		$y = $rng.Next(-8, 70)
		$w = $rng.Next(30, 64)
		$h = $rng.Next(18, 48)
		Fill-Ellipse $Graphics $Nebula $x $y $w $h $rng.Next(24, 58)
	}
	Draw-Stars $Graphics 92 92 ($Seed + 100) 22
	Fill-Rect $Graphics $Grid 0 0 92 3 120
	Fill-Rect $Graphics $Grid 0 0 3 92 95
	Fill-Rect $Graphics "#050914" 89 0 3 92 125
	Fill-Rect $Graphics "#050914" 0 89 92 3 125
}

Save-Asset "space_background.png" 1152 720 {
	param($g)
	$rect = [System.Drawing.Rectangle]::new(0, 0, 1152, 720)
	$brush = [System.Drawing.Drawing2D.LinearGradientBrush]::new($rect, (New-Color "#050713"), (New-Color "#102035"), 90.0)
	$g.FillRectangle($brush, $rect)
	$brush.Dispose()
	Fill-Ellipse $g "#3a126b" -140 60 520 260 78
	Fill-Ellipse $g "#0f86a6" 680 50 620 310 55
	Fill-Ellipse $g "#9b3fbd" 350 420 590 240 48
	Fill-Ellipse $g "#f4b860" 115 440 260 90 34
	Draw-Stars $g 1152 720 412 260
	for ($i = 0; $i -lt 9; $i++) {
		$x = 60 + ($i * 126)
		Draw-Line $g "#5d8bff" $x 120 ($x + 220) 610 1.0 18
	}
}

Save-Asset "tile_space_a.png" 92 92 {
	param($g)
	Draw-SpaceTile $g 11 "#101a34" "#3454d1" "#4db7ff"
}

Save-Asset "tile_space_b.png" 92 92 {
	param($g)
	Draw-SpaceTile $g 29 "#15153a" "#8b3bd6" "#86f2ff"
}

Save-Asset "defender_basic.png" 80 80 {
	param($g)
	Fill-Ellipse $g "#000000" 13 62 54 10 40
	$flame1 = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(8, 31),
		[System.Drawing.PointF]::new(22, 24),
		[System.Drawing.PointF]::new(22, 38)
	)
	Fill-Polygon $g "#37d5ff" $flame1 170
	$flame2 = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(6, 48),
		[System.Drawing.PointF]::new(25, 40),
		[System.Drawing.PointF]::new(24, 56)
	)
	Fill-Polygon $g "#6dffb8" $flame2 150
	$hull = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(14, 40),
		[System.Drawing.PointF]::new(34, 18),
		[System.Drawing.PointF]::new(66, 28),
		[System.Drawing.PointF]::new(72, 40),
		[System.Drawing.PointF]::new(66, 52),
		[System.Drawing.PointF]::new(34, 62)
	)
	Fill-Polygon $g "#2f84ff" $hull 255
	Stroke-Polygon $g "#143e91" $hull 3 255
	$wingTop = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(30, 26),
		[System.Drawing.PointF]::new(45, 7),
		[System.Drawing.PointF]::new(52, 32)
	)
	$wingBottom = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(30, 54),
		[System.Drawing.PointF]::new(45, 73),
		[System.Drawing.PointF]::new(52, 48)
	)
	Fill-Polygon $g "#6ec7ff" $wingTop 255
	Fill-Polygon $g "#6ec7ff" $wingBottom 255
	Stroke-Polygon $g "#195fbe" $wingTop 2 255
	Stroke-Polygon $g "#195fbe" $wingBottom 2 255
	Fill-Ellipse $g "#bff8ff" 38 31 17 17 235
	Stroke-Ellipse $g "#114a78" 38 31 17 17 2 255
	Fill-RoundRect $g "#b7ecff" 61 35 14 10 4 255
}

Save-Asset "defender_tank.png" 80 80 {
	param($g)
	Fill-Ellipse $g "#000000" 12 63 56 11 45
	$flame = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(9, 39),
		[System.Drawing.PointF]::new(25, 29),
		[System.Drawing.PointF]::new(25, 49)
	)
	Fill-Polygon $g "#ffcc4d" $flame 175
	$hull = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(17, 40),
		[System.Drawing.PointF]::new(32, 17),
		[System.Drawing.PointF]::new(61, 24),
		[System.Drawing.PointF]::new(70, 40),
		[System.Drawing.PointF]::new(61, 56),
		[System.Drawing.PointF]::new(32, 63)
	)
	Fill-Polygon $g "#e0a62d" $hull 255
	Stroke-Polygon $g "#765016" $hull 3 255
	Fill-RoundRect $g "#ffd866" 29 29 30 22 5 255
	Stroke-RoundRect $g "#8a611c" 29 29 30 22 5 2 255
	Fill-Ellipse $g "#fff3a6" 37 33 10 10 200
	$shield = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(20, 24),
		[System.Drawing.PointF]::new(31, 8),
		[System.Drawing.PointF]::new(43, 24)
	)
	Fill-Polygon $g "#8df6ff" $shield 185
	Stroke-Polygon $g "#2f9fc4" $shield 2 255
	Fill-RoundRect $g "#ffe897" 58 35 14 10 4 255
}

Save-Asset "enemy_basic.png" 80 80 {
	param($g)
	Fill-Ellipse $g "#000000" 14 62 52 10 45
	Fill-Ellipse $g "#6ea832" 17 15 46 48 255
	Stroke-Ellipse $g "#345e1a" 17 15 46 48 3 255
	Fill-Ellipse $g "#9bea58" 24 22 32 25 255
	Fill-Ellipse $g "#f5fff4" 29 25 8 10 255
	Fill-Ellipse $g "#f5fff4" 44 25 8 10 255
	Fill-Ellipse $g "#18220e" 32 28 4 5 255
	Fill-Ellipse $g "#18220e" 47 28 4 5 255
	Fill-RoundRect $g "#4d7f22" 26 50 8 14 3 255
	Fill-RoundRect $g "#4d7f22" 47 50 8 14 3 255
	Draw-Line $g "#9bea58" 26 18 18 5 3 255
	Draw-Line $g "#9bea58" 52 18 62 5 3 255
	Fill-Ellipse $g "#d5ff73" 15 1 8 8 255
	Fill-Ellipse $g "#d5ff73" 58 1 8 8 255
}

Save-Asset "enemy_fast.png" 80 80 {
	param($g)
	Fill-Ellipse $g "#000000" 12 62 52 10 40
	Fill-RoundRect $g "#9c3ed6" 20 18 40 43 17 255
	Stroke-RoundRect $g "#4d1d73" 20 18 40 43 17 3 255
	Fill-Ellipse $g "#e3fcff" 28 26 9 12 255
	Fill-Ellipse $g "#e3fcff" 43 26 9 12 255
	Fill-Ellipse $g "#20102e" 31 30 4 5 255
	Fill-Ellipse $g "#20102e" 46 30 4 5 255
	Fill-RoundRect $g "#ff8df0" 31 44 18 6 3 230
	Draw-Line $g "#d889ff" 20 24 9 12 3 180
	Draw-Line $g "#d889ff" 59 24 70 12 3 180
	Draw-Line $g "#ffb7fb" 8 36 20 35 2 145
	Draw-Line $g "#ffb7fb" 7 49 22 47 2 120
	Fill-Ellipse $g "#f8d5ff" 5 9 6 6 190
	Fill-Ellipse $g "#f8d5ff" 69 9 6 6 190
}

Save-Asset "projectile_seed.png" 24 24 {
	param($g)
	Fill-Ellipse $g "#000000" 4 17 15 4 30
	Fill-Ellipse $g "#a9ffff" 4 6 14 10 255
	Fill-Ellipse $g "#38d6ff" 9 4 11 14 230
	Stroke-Ellipse $g "#1e72ff" 4 6 16 11 2 255
	Draw-Line $g "#c9ffff" 2 11 9 11 2 160
}

Save-Asset "button_basic.png" 44 44 {
	param($g)
	Fill-RoundRect $g "#10182e" 1 1 42 42 8 255
	$ship = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(8, 22),
		[System.Drawing.PointF]::new(20, 10),
		[System.Drawing.PointF]::new(36, 22),
		[System.Drawing.PointF]::new(20, 34)
	)
	Fill-Polygon $g "#3aa4ff" $ship 255
	Stroke-Polygon $g "#d0fbff" $ship 1.5 255
	Fill-Ellipse $g "#d0fbff" 19 18 7 7 230
}

Save-Asset "button_tank.png" 44 44 {
	param($g)
	Fill-RoundRect $g "#221b31" 1 1 42 42 8 255
	$ship = [System.Drawing.PointF[]]@(
		[System.Drawing.PointF]::new(8, 22),
		[System.Drawing.PointF]::new(19, 9),
		[System.Drawing.PointF]::new(36, 18),
		[System.Drawing.PointF]::new(36, 26),
		[System.Drawing.PointF]::new(19, 35)
	)
	Fill-Polygon $g "#f0b740" $ship 255
	Stroke-Polygon $g "#fff0a6" $ship 1.5 255
	Fill-Ellipse $g "#aaf7ff" 18 17 8 8 210
}
