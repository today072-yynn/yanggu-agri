@echo off
chcp 65001 >nul
cd /d "%~dp0"

echo 업로드할 파일을 선택해 주세요...

:: Windows 파일 선택 대화상자 호출 (다중 선택 가능)
for /f "usebackq delims=" %%I in (`powershell -NoProfile -Command "Add-Type -AssemblyName System.Windows.Forms; $f = New-Object System.Windows.Forms.OpenFileDialog; $f.InitialDirectory = '%~dp0'; $f.Title = 'GitHub에 업로드할 파일 선택 (Ctrl/Shift로 여러 개 선택 가능)'; $f.Multiselect = $true; if ($f.ShowDialog() -eq 'OK') { $f.FileNames }"`) do (
    echo [복사] %%~nxI
    copy /Y "%%I" "yanggu-agri\%%~nxI" >nul
    set "SELECTED=1"
)

if not defined SELECTED (
    echo.
    echo 선택된 파일이 없어 작업을 취소합니다.
    pause
    exit /b
)

cd /d "%~dp0yanggu-agri"

echo.
echo [1/4] Git 스테이징 중...
git add .

echo [2/4] 커밋 생성 중...
git commit -m "Update files (%date% %time%)"

echo [3/4] 원격 저장소 동기화 중...
git pull --rebase

echo [4/4] GitHub로 푸시 중...
git push

echo.
echo 작업이 완료되었습니다.
pause