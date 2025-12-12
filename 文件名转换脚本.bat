@echo off
chcp 936 >nul
title Image Rename Tool
echo Image File Rename Script
echo ============================
echo Function: 1. Change all PNG extensions to JPG
echo           2. Rename all JPG files to sequential numbers
echo.

setlocal enabledelayedexpansion

REM Set folder path
set "folder=."

echo Scanning image files...
REM Count files
set png_count=0
set jpg_count=0
for %%f in ("%folder%\*.png") do set /a png_count+=1
for %%f in ("%folder%\*.jpg") do set /a jpg_count+=1
set /a total_files=png_count+jpg_count

echo Found !total_files! image files:
echo  - Original JPG files: !jpg_count!
echo  - Original PNG files: !png_count!
echo.

if !total_files!==0 (
    echo No PNG or JPG files found!
    pause >nul
    exit /b
)

set /p confirm=Confirm to change all PNG extensions to JPG? (y/n): 
if /i not "!confirm!"=="y" (
    echo Operation cancelled.
    pause >nul
    exit /b
)

echo.
echo ===== STEP 1: Change PNG extensions to JPG =====
set png_converted=0
if !png_count! gtr 0 (
    echo Changing PNG file extensions to JPG...
    for %%f in ("%folder%\*.png") do (
        echo   Converting: %%~nxf
        ren "%%f" "%%~nf.jpg" 2>nul
        if !errorlevel!==0 (
            set /a png_converted+=1
        ) else (
            echo   Warning: Failed to convert - %%~nxf
        )
    )
) else (
    echo No PNG files to convert
)

echo.
echo ===== STEP 2: Rename all JPG files =====
set count=1
set renamed_count=0

echo Renaming all JPG files...
echo Note: Using temporary file names to avoid conflicts

REM First pass: rename to temporary names
for %%f in ("%folder%\*.jpg") do (
    echo   Step 1: %%~nxf to temp_!count!.jpg
    ren "%%f" "temp_!count!.jpg" 2>nul
    if !errorlevel!==0 (
        set /a renamed_count+=1
    ) else (
        echo   Warning: First pass failed for - %%~nxf
    )
    set /a count+=1
)

echo.
echo Step 2: Renaming to final names...

REM Second pass: rename to final sequential names
set count=1
for %%f in ("%folder%\temp_*.jpg") do (
    echo   Step 2: %%~nxf to !count!.jpg
    ren "%%f" "!count!.jpg" 2>nul
    if !errorlevel! neq 0 (
        echo   Warning: Second pass failed for - %%~nxf
    )
    set /a count+=1
)

echo.
echo ============================
echo Processing Complete!
echo Step 1: Converted PNG files: !png_converted!/!png_count!
echo Step 2: Total renamed files: !renamed_count!/!total_files!
echo Final file count: !renamed_count!
echo.
echo All PNG files have been renamed with .jpg extension
echo All files are now named: 1.jpg, 2.jpg, 3.jpg, etc.
echo.
echo Press any key to exit...
pause >nul