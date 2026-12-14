@echo off
setlocal EnableDelayedExpansion

REM Change to the directory where this batch script is located
cd /d "%~dp0"

REM Extract only the current folder name (e.g., MainFolder) for display output
for %%I in ("%CD%") do set "parent_folder=%%~nxI"

echo Organizing media files in: "%CD%"
echo.

set "created_folders=0"
set "moved_files=0"
set "skipped_files=0"

REM Process image files named IMG_YYYY_MM_DD_HH_MM_SS.* with optional suffixes (-2, (1), _1)
for %%F in (
    "IMG_????_??_??_??_??_??.*"
    "IMG_????_??_??_??_??_??-*.*"
    "IMG_????_??_??_??_??_??(*).*"
    "IMG_????_??_??_??_??_?? (*).*"
    "IMG_????_??_??_??_??_??_*.*"
) do (
    call :OrganizeFile "%%~nxF"
)

REM Process video files named VID_YYYY_MM_DD_HH_MM_SS.* with optional suffixes (-2, (1), _1)
for %%F in (
    "VID_????_??_??_??_??_??.*"
    "VID_????_??_??_??_??_??-*.*"
    "VID_????_??_??_??_??_??(*).*"
    "VID_????_??_??_??_??_?? (*).*"
    "VID_????_??_??_??_??_??_*.*"
) do (
    call :OrganizeFile "%%~nxF"
)

echo.
echo Done.
echo Folders created : %created_folders%
echo Files moved     : %moved_files%
echo Files skipped   : %skipped_files%
pause
exit /b 0

:OrganizeFile
set "file_name=%~1"

REM Extract YYYY, MM, and DD from positions after "IMG_" or "VID_"
set "year_part=%file_name:~4,4%"
set "sep1=%file_name:~8,1%"
set "month_part=%file_name:~9,2%"
set "sep2=%file_name:~11,1%"
set "day_part=%file_name:~12,2%"
set "date_folder=%year_part%_%month_part%_%day_part%"

REM Check underscore separators
if not "%sep1%"=="_" (
    call :SkipInvalid "%file_name%"
    exit /b 0
)
if not "%sep2%"=="_" (
    call :SkipInvalid "%file_name%"
    exit /b 0
)

REM Validate numeric values and basic month/day bounds
call :IsTwoDigitNumber "%month_part%" month_ok
call :IsTwoDigitNumber "%day_part%" day_ok
call :IsFourDigitNumber "%year_part%" year_ok

if "%year_ok%"=="0" (
    call :SkipInvalid "%file_name%"
    exit /b 0
)
if "%month_ok%"=="0" (
    call :SkipInvalid "%file_name%"
    exit /b 0
)
if "%day_ok%"=="0" (
    call :SkipInvalid "%file_name%"
    exit /b 0
)

REM Strip leading zero for numeric comparison in batch
set /a "month_num=100%month_part% %% 100"
set /a "day_num=100%day_part% %% 100"

if %month_num% LSS 1 (
    call :SkipInvalid "%file_name%"
    exit /b 0
)
if %month_num% GTR 12 (
    call :SkipInvalid "%file_name%"
    exit /b 0
)
if %day_num% LSS 1 (
    call :SkipInvalid "%file_name%"
    exit /b 0
)
if %day_num% GTR 31 (
    call :SkipInvalid "%file_name%"
    exit /b 0
)

REM Create the destination folder if it does not exist yet
if not exist "%date_folder%\" (
    mkdir "%date_folder%"
    if not errorlevel 1 (
        echo [NEW FOLDER] %parent_folder%\%date_folder%
        set /a created_folders+=1
    ) else (
        echo [ERROR] Could not create folder: %parent_folder%\%date_folder%
        set /a skipped_files+=1
        exit /b 0
    )
)

REM Prevent overwriting an existing file with the same name
if exist "%date_folder%\%file_name%" (
    echo [SKIP] File already exists in destination: %parent_folder%\%date_folder%\%file_name%
    set /a skipped_files+=1
    exit /b 0
)

REM Move the file into its corresponding date folder without printing moved items
move "%file_name%" "%date_folder%\" >nul
if not errorlevel 1 (
    set /a moved_files+=1
) else (
    echo [ERROR] Failed to move: %parent_folder%\%file_name%
    set /a skipped_files+=1
)

exit /b 0

:SkipInvalid
echo [SKIP] Invalid date pattern: %parent_folder%\%~1
set /a skipped_files+=1
exit /b 0

:IsTwoDigitNumber
set "val=%~1"
set "%~2=0"
for %%A in (00 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 32 33 34 35 36 37 38 39 40 41 42 43 44 45 46 47 48 49 50 51 52 53 54 55 56 57 58 59 60 61 62 63 64 65 66 67 68 69 70 71 72 73 74 75 76 77 78 79 80 81 82 83 84 85 86 87 88 89 90 91 92 93 94 95 96 97 98 99) do (
    if "%val%"=="%%A" set "%~2=1"
)
exit /b 0

:IsFourDigitNumber
set "val=%~1"
set "c1=%val:~0,1%"
set "c2=%val:~1,1%"
set "c3=%val:~2,1%"
set "c4=%val:~3,1%"
set "%~2=0"
call :IsTwoDigitNumber "0%c1%" ok1
call :IsTwoDigitNumber "0%c2%" ok2
call :IsTwoDigitNumber "0%c3%" ok3
call :IsTwoDigitNumber "0%c4%" ok4
if "%ok1%"=="1" if "%ok2%"=="1" if "%ok3%"=="1" if "%ok4%"=="1" set "%~2=1"
exit /b 0