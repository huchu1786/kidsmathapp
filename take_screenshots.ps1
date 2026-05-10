$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
$dir = "screenshots"
New-Item -ItemType Directory -Force -Path $dir | Out-Null

function TakeShot($name) {
    & $adb -s emulator-5554 shell screencap -p /sdcard/shot.png
    & $adb -s emulator-5554 pull /sdcard/shot.png "$dir\$name"
    Write-Host "Saved: $name"
}

function Tap($x, $y) {
    & $adb -s emulator-5554 shell input tap $x $y
    Start-Sleep -Milliseconds 400
}

function Back() {
    & $adb -s emulator-5554 shell input keyevent 4
    Start-Sleep -Seconds 1
}

function TypeText($text) {
    & $adb -s emulator-5554 shell input text $text
    Start-Sleep -Milliseconds 500
}

# Get screen dimensions
$size = (& $adb -s emulator-5554 shell wm size) -replace "Physical size: ",""
$parts = $size.Trim() -split "x"
$W = [int]$parts[0]
$H = [int]$parts[1]
Write-Host "Screen: ${W}x${H}"

$cx = $W / 2  # Center X

# ===========================================================
# SCREENSHOT 1 - Splash Screen (already on splash at launch)
# ===========================================================
Write-Host "=== Screenshot 1: Splash Screen ==="
Start-Sleep -Seconds 3
TakeShot "01_splash_screen.png"

# ===========================================================
# SCREENSHOT 2 - Profile Setup (tap Let's Play!)
# ===========================================================
Write-Host "=== Screenshot 2: Profile Setup ==="
Tap $cx ($H * 0.72)   # Tap "Let's Play!" button area
Start-Sleep -Seconds 2
TakeShot "02_profile_setup.png"

# ===========================================================
# SCREENSHOT 3 - Home Screen Math Tab
# (Fill profile if not already done)
# ===========================================================
Write-Host "=== Screenshot 3: Home Screen ==="
# Check if we're on profile setup by trying to fill it
Tap $cx ($H * 0.55)   # Tap name input
Start-Sleep -Milliseconds 500
TypeText "Rayan"
Tap $cx ($H * 0.80)   # Tap Start Adventure button
Start-Sleep -Seconds 3
TakeShot "03_home_math_tab.png"

# ===========================================================
# SCREENSHOT 4 - Games Tab
# ===========================================================
Write-Host "=== Screenshot 4: Games Tab ==="
Tap ($W * 0.5) ($H * 0.215)  # Games tab
Start-Sleep -Seconds 1
TakeShot "04_games_tab.png"

# ===========================================================
# SCREENSHOT 5 - Learn Tab
# ===========================================================
Write-Host "=== Screenshot 5: Learn Tab ==="
Tap ($W * 0.83) ($H * 0.215)  # Learn tab
Start-Sleep -Seconds 1
TakeShot "05_learn_tab.png"

# ===========================================================
# SCREENSHOT 6 - Counting Fun
# ===========================================================
Write-Host "=== Screenshot 6: Counting Fun ==="
Tap ($W * 0.17) ($H * 0.215)  # Math tab
Start-Sleep -Seconds 1
Tap ($W * 0.27) ($H * 0.40)   # Counting Fun card
Start-Sleep -Seconds 3
TakeShot "06_counting_fun.png"
Back

# ===========================================================
# SCREENSHOT 7 - Math Practice
# ===========================================================
Write-Host "=== Screenshot 7: Math Practice ==="
Start-Sleep -Seconds 1
Tap ($W * 0.73) ($H * 0.40)   # Math Practice card
Start-Sleep -Seconds 3
TakeShot "07_math_practice.png"
Back

# ===========================================================
# SCREENSHOT 8 - Timed Math
# ===========================================================
Write-Host "=== Screenshot 8: Timed Math ==="
Start-Sleep -Seconds 1
Tap ($W * 0.27) ($H * 0.62)   # Timed Math card
Start-Sleep -Seconds 3
TakeShot "08_timed_math.png"
Back

# ===========================================================
# SCREENSHOT 9 - Tic-Tac-Toe
# ===========================================================
Write-Host "=== Screenshot 9: Tic-Tac-Toe ==="
Start-Sleep -Seconds 1
Tap ($W * 0.5) ($H * 0.215)   # Games tab
Start-Sleep -Seconds 1
Tap ($W * 0.27) ($H * 0.40)   # Tic-Tac-Toe card
Start-Sleep -Seconds 3
TakeShot "09_tic_tac_toe.png"
Back

# ===========================================================
# SCREENSHOT 10 - Fun Quiz
# ===========================================================
Write-Host "=== Screenshot 10: Fun Quiz ==="
Start-Sleep -Seconds 1
Tap ($W * 0.83) ($H * 0.215)  # Learn tab
Start-Sleep -Seconds 1
Tap ($W * 0.27) ($H * 0.62)   # Fun Quiz card
Start-Sleep -Seconds 3
TakeShot "10_fun_quiz.png"

Write-Host ""
Write-Host "=== ALL 10 SCREENSHOTS COMPLETE ==="
Get-ChildItem screenshots\*.png | ForEach-Object { Write-Host "$($_.Name) - $([math]::Round($_.Length/1KB))KB" }
