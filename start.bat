@echo off
setlocal
set "TTCN_FILE=%~f0"
set "TTCN_MODE=%~1"
powershell.exe -NoLogo -NoProfile -Command "$src = Get-Content -LiteralPath $env:TTCN_FILE -Raw -Encoding UTF8; & ([scriptblock]::Create(($src -split '(?m)^# POWERSHELL\r?$', 2)[1]))"
if errorlevel 1 (
    pause
    exit /b 1
)
exit /b 0

# POWERSHELL
$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $env:TTCN_FILE
Set-Location -LiteralPath $project
$run = Join-Path $project '.ttcn-run'
$service = 'wampmysqld64'
$mysqlFile = Join-Path $run 'mysql.pid'
$url = 'http://localhost:5173/'
$started = [Collections.Generic.List[string]]::new()

function Get-MySqlId {
    $info = sc.exe queryex $service
    if (($info -join ' ') -match '\bPID\s*:\s*(\d+)') { return $Matches[1] }
    throw 'Không đọc được PID của MySQL.'
}

function Set-MySqlStatus($action, $target) {
    Write-Host "MySQL: $action (xác nhận quyền quản trị nếu Windows yêu cầu)..."
    $sc = Start-Process "$env:SystemRoot\System32\sc.exe" -ArgumentList "$action $service" -Verb RunAs -WindowStyle Hidden -Wait -PassThru
    if ($sc.ExitCode -ne 0) { throw "Lệnh sc.exe $action $service trả về lỗi $($sc.ExitCode)." }
    (Get-Service $service).WaitForStatus($target, [TimeSpan]::FromSeconds(30))
}

function Stop-ProjectMySql {
    if (!(Test-Path -LiteralPath $mysqlFile)) { return }
    if ((Get-Service $service).Status -eq 'Running' -and (Get-MySqlId) -eq (Get-Content -LiteralPath $mysqlFile)) {
        Set-MySqlStatus stop Stopped
    }
    Remove-Item -LiteralPath $mysqlFile
}

# Kiểm tra cả thời điểm khởi động để tránh dừng nhầm tiến trình có PID được dùng lại.
function Get-Server($name) {
    $file = Join-Path $run "$name.pid"
    if (!(Test-Path -LiteralPath $file)) { return }
    $processId, $birth = (Get-Content -LiteralPath $file) -split ' '
    $p = Get-Process -Id $processId -ErrorAction SilentlyContinue
    if ($p -and $p.ProcessName -eq 'node' -and $p.StartTime -and $p.StartTime.ToFileTimeUtc() -eq [long]$birth) {
        return $p
    }
    Remove-Item -LiteralPath $file
}

function Stop-Server($name) {
    $p = Get-Server $name
    if (!$p) { return }
    $p.Kill()
    if (!$p.WaitForExit(5000)) { throw "Không thể dừng $name." }
    Remove-Item -LiteralPath (Join-Path $run "$name.pid")
    Write-Host "Đã dừng $name."
}

function Start-Server($name, $command, $endpoint) {
    $p = Get-Server $name
    if (!$p) {
        Write-Host "Đang khởi động $name..."
        $p = Start-Process node.exe -ArgumentList $command -WorkingDirectory (Join-Path $project $name) -WindowStyle Hidden -PassThru -RedirectStandardOutput "$run\$name.log" -RedirectStandardError "$run\$name.err.log"
        try {
            "$($p.Id) $($p.StartTime.ToFileTimeUtc())" | Set-Content -LiteralPath "$run\$name.pid" -Encoding ASCII
        } catch {
            if (!$p.HasExited) { $p.Kill() }
            throw
        }
        $started.Add($name)
    }
    $limit = (Get-Date).AddSeconds(30)
    $reason = ''
    while ((Get-Date) -lt $limit -and !$p.HasExited) {
        try {
            $reply = Invoke-WebRequest -Uri $endpoint -UseBasicParsing -TimeoutSec 3
            if ($name -eq 'backend' -and ($reply.Content | ConvertFrom-Json).success -ne $true) {
                throw 'Chưa kết nối được MySQL.'
            }
            if ($name -eq 'frontend') {
                # Vite có thể thêm ?t=... sau khi cập nhật mã. Tải đúng URL mà trình duyệt nhận.
                if ($reply.Content -notmatch '<title>StudentTrack' -or $reply.Content -notmatch 'src="((?:/src/main\.jsx|/assets/[^"?]+\.js)(?:\?[^"]*)?)"') {
                    throw 'Không tìm thấy giao diện StudentTrack.'
                }
                $entry = $Matches[1]
                $js = Invoke-WebRequest -Uri ("http://localhost:5173" + $entry) -UseBasicParsing -TimeoutSec 5
                if ($entry.StartsWith('/src/') -and $js.Content -match '"(/node_modules/\.vite/deps/react\.js[^"]*)"') {
                    # Vite có thể đã trả về HTML trong khi vẫn đang chuẩn bị React.
                    $js = Invoke-WebRequest -Uri ("http://localhost:5173" + $Matches[1]) -UseBasicParsing -TimeoutSec 8
                }
                if ($js.Headers['Content-Type'] -notmatch 'javascript') { throw 'Chưa tải được JavaScript.' }
            }
            Write-Host "$name OK - $endpoint"
            return
        } catch { $reason = $_.Exception.Message }
        Start-Sleep -Milliseconds 400
    }
    throw "$name chưa sẵn sàng. $reason Xem $run\$name.err.log"
}

try {
    [void][IO.Directory]::CreateDirectory($run)
    $lock = [IO.File]::Open("$run\session.lock", 'OpenOrCreate', 'Write', 'None')
    if ($env:TTCN_MODE -eq '--stop') {
        Stop-Server frontend
        Stop-Server backend
        Stop-ProjectMySql
        Write-Host 'Đã dừng các dịch vụ do start.bat mở.'
        return
    }

    if (!(Get-Command node.exe -ErrorAction SilentlyContinue)) { throw 'Chưa tìm thấy Node.js.' }
    $ports = @{ backend = 5000; frontend = 5173 }
    foreach ($name in $ports.Keys) {
        $manifest = "$project\$name\package.json"
        if (!(Test-Path -LiteralPath $manifest) -or (Get-Content -Raw -LiteralPath $manifest | ConvertFrom-Json).name -ne "student-tracker-$name") {
            throw "Không tìm thấy StudentTrack tại $project\$name."
        }
        if (!(Test-Path -LiteralPath "$project\$name\node_modules")) { throw "Hãy chạy npm.cmd ci trong thư mục $project\$name." }
    }
    # Nếu thư mục dự án thay đổi, dừng đúng hai tiến trình của phiên trước.
    $projectFile = Join-Path $run 'project.txt'
    if (!(Test-Path -LiteralPath $projectFile) -or (Get-Content -LiteralPath $projectFile) -ne $project) {
        Stop-Server frontend
        Stop-Server backend
        Set-Content -LiteralPath $projectFile -Value $project -Encoding UTF8
    }
    Write-Host "StudentTrack: $project"
    $listeners = [Net.NetworkInformation.IPGlobalProperties]::GetIPGlobalProperties().GetActiveTcpListeners()
    foreach ($name in $ports.Keys) {
        if ($listeners.Port -contains $ports[$name] -and !(Get-Server $name)) {
            throw "Cổng $($ports[$name]) đang được sử dụng. Hãy dừng ứng dụng đang dùng cổng này trước."
        }
    }
    if ((Get-Service $service).Status -ne 'Running') {
        Set-MySqlStatus start Running
        Get-MySqlId | Set-Content -LiteralPath $mysqlFile -Encoding ASCII
        $started.Add('mysql')
    }
    Start-Server backend 'src/server.js' 'http://localhost:5000/api/health'
    $env:CI = 'true'
    $vite = 'node_modules/vite/bin/vite.js'
    $options = '--configLoader native --port 5173 --strictPort'
    try {
        Start-Server frontend "$vite $options" $url
    } catch {
        if ($started -notcontains 'frontend') { throw }
        Stop-Server frontend
        Write-Host 'Vite chưa chạy được ở chế độ phát triển. Đang tạo bản build StudentTrack...'
        Push-Location -LiteralPath "$project\frontend"
        try {
            node.exe $vite build --configLoader native
            if ($LASTEXITCODE -ne 0) { throw 'Không tạo được bản build của frontend.' }
        } finally { Pop-Location }
        Start-Server frontend "$vite preview $options" $url
    }
    if ($env:TTCN_MODE -ne '--no-browser') {
        try { Start-Process $url } catch { Write-Host "Hãy mở $url trong trình duyệt."; Read-Host 'Enter' }
    }
} catch {
    Write-Host "Lỗi: $($_.Exception.Message)" -ForegroundColor Red
    if ($started -contains 'frontend') { Stop-Server frontend }
    if ($started -contains 'backend') { Stop-Server backend }
    if ($started -contains 'mysql') { Stop-ProjectMySql }
    exit 1
} finally {
    if ($lock) { $lock.Dispose() }
}
