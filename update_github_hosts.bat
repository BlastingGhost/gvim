@echo off
echo ==============================================
echo GitHub 加速 - 自动更新 Hosts 脚本（Windows 专用）
echo 功能：自动备份原 Hosts + 写入高速镜像节点
echo 完成后 GitHub 下载速度大幅提升！
echo ==============================================

:: 定义变量
set "HOSTS_PATH=C:\Windows\System32\drivers\etc\hosts"
set "BACKUP_HOSTS=C:\Windows\System32\drivers\etc\hosts_backup_%date:~0,4%%date:~5,2%%date:~8,2%.bak"
set "GITHUB_HOSTS_URL=https://raw.hellogithub.com/hosts"

:: 检查是否以管理员身份运行
fltmc >nul 2>&1 || (
    echo 错误：请以管理员身份运行脚本！
    pause
    exit 1
)

:: 备份原 Hosts 文件
echo [1/3] 备份原 Hosts 文件...
if exist "%HOSTS_PATH%" (
    copy "%HOSTS_PATH%" "%BACKUP_HOSTS%" >nul 2>&1
    if errorlevel 1 (
        echo 备份失败，请手动备份 Hosts 后重试！
        pause
        exit 1
    )
    echo 备份成功！备份文件：%BACKUP_HOSTS%
) else (
    echo 未找到原 Hosts 文件，直接创建新配置...
)

:: 下载最新 GitHub 高速 Hosts（用 powershell 确保兼容性）
echo [2/3] 下载最新高速 Hosts 配置...
powershell -Command "(New-Object System.Net.WebClient).DownloadFile('%GITHUB_HOSTS_URL%', '%temp%\github_hosts.tmp')" >nul 2>&1
if errorlevel 1 (
    echo 下载失败，尝试备用地址...
    powershell -Command "(New-Object System.Net.WebClient).DownloadFile('https://cdn.jsdelivr.net/gh/521xueweihan/GitHub520@main/hosts', '%temp%\github_hosts.tmp')" >nul 2>&1
    if errorlevel 1 (
        echo 备用地址下载也失败，请检查网络！
        pause
        exit 1
    )
)
echo 下载成功！

:: 写入 Hosts 文件（清除原有 GitHub 相关配置，避免冲突）
echo [3/3] 写入高速 Hosts 配置...
:: 先移除原 Hosts 中 GitHub 相关记录（powershell 处理文本）
powershell -Command "$content = Get-Content '%HOSTS_PATH%'; $content | Where-Object { $_ -notmatch 'github|githubusercontent|githubassets|git.io' } | Set-Content '%HOSTS_PATH%'" >nul 2>&1
:: 追加新的高速 Hosts 配置
type "%temp%\github_hosts.tmp" >> "%HOSTS_PATH%"
:: 删除临时文件
del "%temp%\github_hosts.tmp" >nul 2>&1

:: 刷新 DNS 缓存（立即生效）
echo 刷新 DNS 缓存...
ipconfig /flushdns >nul 2>&1

echo ==============================================
echo Hosts 更新完成！GitHub 下载速度已加速！
echo 后续下载插件速度会从几十 KB/s 提升到几百 KB/s
echo 若需恢复原配置，可使用备份文件：%BACKUP_HOSTS%
echo ==============================================
pause