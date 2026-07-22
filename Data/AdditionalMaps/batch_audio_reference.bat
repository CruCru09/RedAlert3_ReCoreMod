@echo off
setlocal enabledelayedexpansion

REM Clear previous temporary files
del "%TEMP%\audio_entries.tmp" /f /q >nul 2>&1

REM Check if folder path is provided as command line argument
if "%~1" neq "" (
    set "FOLDER_PATH=%~1"
) else (
    REM Get folder path from user input
    echo Please enter the folder path to search for WAV files:
    set /p "FOLDER_PATH=Folder path: "
)

REM Remove quotes if any
set "FOLDER_PATH=!FOLDER_PATH:"=!"

REM Check if folder exists
if not exist "!FOLDER_PATH!" (
    echo Error: Folder '!FOLDER_PATH!' does not exist
    goto :end
)

REM Check if it's a valid folder
if not exist "!FOLDER_PATH!\*" (
    echo Error: '!FOLDER_PATH!' is not a valid folder
    goto :end
)

REM Get base folder name for File attribute
for %%I in ("!FOLDER_PATH!") do set "BASE_FOLDER=%%~nxI"

REM Count variable
set "COUNT=0"
echo.
echo WAV files found and generated audio references:
echo ----------------------------------------

REM Loop through WAV files in the folder
for %%F in ("!FOLDER_PATH!\*.wav") do (
    set /a "COUNT+=1"
    
    REM Get filename without extension as ID
    set "FILE_NAME=%%~nxF"
    set "FILE_ID=%%~nF"
    
    REM Build file path for File attribute
    set "FILE_PATH=!BASE_FOLDER!/!FILE_NAME!"
    
    REM Generate and display XML entry
    echo ^<AudioFile id="!FILE_ID!" File="!FILE_PATH!" GUIPreset="Default" PCCompression="XAS" IsStreamedOnPC="false" /^>
    
    REM Save to temporary file with proper indentation
    echo    ^<AudioFile id="!FILE_ID!" File="!FILE_PATH!" GUIPreset="Default" PCCompression="XAS" IsStreamedOnPC="false" /^> >> "%TEMP%\audio_entries.tmp"
)

REM Check if any WAV files were found
if !COUNT! equ 0 (
    echo No WAV files found in folder '!FOLDER_PATH!'
    goto :end
)

REM Show statistics
echo ----------------------------------------
echo Found !COUNT! WAV files

REM Ask if user wants to save to file
set /p "SAVE_TO_FILE=Save generated references to file? (y/n): "
if /i "!SAVE_TO_FILE!" equ "y" goto :save_file
if /i "!SAVE_TO_FILE!" equ "yes" goto :save_file

goto :end

:save_file
REM Save to XML file
set "OUTPUT_FILE=audio_references.xml"
(
    echo ^<?xml version="1.0" encoding="UTF-8"?^>
    echo ^<AudioFiles^>
    type "%TEMP%\audio_entries.tmp"
    echo ^</AudioFiles^>
) > "!OUTPUT_FILE!"

REM Clean up temporary file
del "%TEMP%\audio_entries.tmp" /f /q >nul 2>&1

echo.
echo References saved to file: !OUTPUT_FILE!

:end
echo.
echo Press any key to exit...
pause >nul
endlocal