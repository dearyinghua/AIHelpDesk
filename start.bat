@echo off
setlocal
cd /d "%~dp0"
title ChatterMate

where docker >nul 2>&1
if errorlevel 1 goto nodocker

docker info >nul 2>&1
if errorlevel 1 goto startdocker
goto compose

:nodocker
echo [ChatterMate] 未找到 docker 命令。请先安装 Docker Desktop。
pause
exit /b 1

:startdocker
echo [ChatterMate] Docker 未在运行，正在启动 Docker Desktop...
if not exist "%ProgramFiles%\Docker\Docker\Docker Desktop.exe" goto nodesktop
start "" "%ProgramFiles%\Docker\Docker\Docker Desktop.exe"
set /a TRIES=0

:waitloop
set /a TRIES+=1
if %TRIES% GTR 40 goto dockertimeout
echo [ChatterMate] 等待 Docker 就绪... (%TRIES%/40)
timeout /t 3 /nobreak >nul
docker info >nul 2>&1
if errorlevel 1 goto waitloop

:compose
echo.
echo [ChatterMate] 正在启动数据库、Redis、后端、前端和后台任务...
echo [ChatterMate] 第一次会构建镜像，可能要几分钟。
echo.
docker compose version >nul 2>&1
if errorlevel 1 goto oldcompose
docker compose up -d
if errorlevel 1 goto failed
goto ready

:oldcompose
docker-compose up -d
if errorlevel 1 goto failed

:ready
echo.
echo [ChatterMate] 已在后台运行。
echo   管理后台  http://localhost:3000
echo   后端 API  http://localhost:8000
echo.
echo 停止服务：docker compose down
echo 查看日志：docker compose logs -f
echo.
start "" "http://localhost:3000"
echo 按任意键关闭此窗口，服务会继续在后台运行。
pause >nul
exit /b 0

:nodesktop
echo [ChatterMate] 找不到 Docker Desktop。请先手动启动它，再双击本脚本。
pause
exit /b 1

:dockertimeout
echo [ChatterMate] 等待超时。请确认 Docker Desktop 已启动，然后重新双击本脚本。
pause
exit /b 1

:failed
echo.
echo [ChatterMate] 启动失败。可执行 docker compose logs 查看原因。
pause
exit /b 1