@echo off
setlocal

pushd "%~dp0"
if errorlevel 1 (
    echo Failed to switch to the script directory.
    exit /b 1
)

rem Schedule this file with Windows Task Scheduler for automatic renewal.
echo Attempting to renew certificates...
docker compose run --rm certbot renew
if errorlevel 1 (
    echo Certbot renewal failed.
    popd
    exit /b 1
)

docker compose exec nginx nginx -s reload
if errorlevel 1 (
    echo Failed to reload Nginx.
    popd
    exit /b 1
)

echo Certbot finished. Nginx was reloaded.
popd
exit /b 0
