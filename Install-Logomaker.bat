@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Logomaker installer for Cadence Allegro
cd /d "%~dp0"

echo.
echo  Logomaker 4.1 installer for Cadence Allegro (17.2 and later)
echo  ------------------------------------------------------------
echo  Close Allegro before continuing. Nothing here needs admin rights,
echo  except installing ImageMagick if you do not have it yet.
echo.

rem ---- 1. Find the pcbenv folder (Allegro reads allegro.ilinit from here) ----
if defined HOME (set "PCBENV=%HOME%\pcbenv") else (set "PCBENV=C:\SPB_Data\pcbenv")
echo  Allegro settings folder: %PCBENV%
set "ANSWER="
set /p "ANSWER=  Press Enter to use it, or type a different pcbenv folder: "
if not "!ANSWER!"=="" set "PCBENV=!ANSWER!"
if not exist "%PCBENV%" mkdir "%PCBENV%"
if not exist "%PCBENV%" (
  echo  ERROR: could not create "%PCBENV%".
  goto :fail
)

rem ---- 2. Copy the SKILL program ----
copy /y "logoMaker_public.il" "%PCBENV%\" >nul || (echo  ERROR: could not copy logoMaker_public.il & goto :fail)
echo  [ok] logoMaker_public.il copied

rem ---- 3. Copy potrace + mkbitmap next to it, and check they run ----
if not exist "potrace\potrace.exe" (
  echo  ERROR: potrace.exe is missing from this package. Download the package again.
  goto :fail
)
if not exist "%PCBENV%\potrace" mkdir "%PCBENV%\potrace"
xcopy /y /q /e "potrace\*" "%PCBENV%\potrace\" >nul || (echo  ERROR: could not copy potrace & goto :fail)
"%PCBENV%\potrace\potrace.exe" -v >nul 2>&1 || (
  echo  ERROR: potrace was copied but will not run. It needs 64-bit Windows.
  goto :fail
)
setx POTRACE_PATH "%PCBENV%\potrace" >nul
echo  [ok] potrace installed in %PCBENV%\potrace

rem ---- 4. Add the load line to allegro.ilinit without touching anything else in it ----
set "ILINIT=%PCBENV%\allegro.ilinit"
set "ILFILE=%PCBENV:\=/%/logoMaker_public.il"
rem Skip if it already loads Logomaker, or loads every .il file in the folder (e.g. a "\\.il$" loop).
findstr /i /l /c:"logoMaker_public.il" /c:".il$" /c:"*.il" "%ILINIT%" >nul 2>&1
if errorlevel 1 (
  if exist "%ILINIT%" copy /y "%ILINIT%" "%ILINIT%.bak" >nul
  >>"%ILINIT%" echo.
  >>"%ILINIT%" echo load^("%ILFILE%"^)
  echo  [ok] load line added to allegro.ilinit ^(backup: allegro.ilinit.bak^)
) else (
  echo  [ok] allegro.ilinit already loads Logomaker
)

rem ---- 5. ImageMagick (required) ----
call :findIM
if not defined IMFOUND (
  echo.
  echo  ImageMagick is not installed. Logomaker needs it to read PNG, JPG, GIF and other images.
  set "IMSETUP="
  for %%F in ("ImageMagick-*.exe") do set "IMSETUP=%%F"
  if defined IMSETUP (
    echo  Starting the bundled installer !IMSETUP!. Keep the default options.
    start /wait "" "!IMSETUP!"
  ) else (
    echo  Opening the ImageMagick download page. Download "ImageMagick-...-Q16-x64-dll.exe",
    echo  install it with the default options, then come back to this window.
    start "" "https://imagemagick.org/script/download.php#windows"
    echo.
    pause
  )
  call :findIM
)
if defined IMFOUND (
  echo  [ok] ImageMagick found: !IMFOUND!
) else (
  echo.
  echo  ============================================================
  echo   NOT READY: ImageMagick still was not found.
  echo   1. Install it from https://imagemagick.org/script/download.php#windows
  echo      ^(Windows x64 "dll" version, default options^).
  echo   2. Run Install-Logomaker.bat again.
  echo   Logomaker itself is installed, but cannot read images until then.
  echo  ============================================================
  goto :fail
)

rem ---- 6. Optional: AI line art (needs Python 3) ----
set "PY="
for /f "delims=" %%P in ('where py.exe 2^>nul') do if not defined PY set "PY=%%P"
if not defined PY for /f "delims=" %%P in ('where python.exe 2^>nul ^| findstr /v /i "WindowsApps"') do if not defined PY set "PY=%%P"
echo.
if defined PY (
  set "ANSWER="
  set /p "ANSWER=  Install the optional AI line-art image type? About 60 MB, uses Python. [y/N]: "
  if /i "!ANSWER!"=="y" (
    if not exist "%PCBENV%\logomaker-tools" mkdir "%PCBENV%\logomaker-tools"
    copy /y "tools\lineart.py" "%PCBENV%\logomaker-tools\" >nul
    "!PY!" -m pip install --user --quiet onnxruntime pillow numpy && "!PY!" "%PCBENV%\logomaker-tools\lineart.py" --download-only && (echo  [ok] AI line art installed) || (
      echo  [!!] AI line art did NOT install ^(see the message above: often no internet, or an old Python^).
      echo       Logomaker works without it. Fix the problem and run this installer again to add it.
    )
  )
) else (
  echo  Optional AI line art skipped: Python 3 is not installed. Get it from python.org and re-run this installer.
)

echo.
echo  Done. Start Allegro and use  Tools ^> Logo Maker...  or type  logomaker  in the command window.
echo.
pause
exit /b 0

:findIM
rem Sets IMFOUND to a folder holding magick.exe or ImageMagick's convert.exe (never Windows' own convert.exe).
set "IMFOUND="
if defined MAGICK_HOME if exist "%MAGICK_HOME%\convert.exe" set "IMFOUND=%MAGICK_HOME%"
if defined MAGICK_HOME if exist "%MAGICK_HOME%\magick.exe" set "IMFOUND=%MAGICK_HOME%"
for %%R in ("%ProgramFiles%" "%ProgramW6432%" "C:\utils" "C:\utils\ImageMagick") do (
  if not defined IMFOUND for /d %%D in ("%%~R\ImageMagick-*") do (
    if exist "%%D\magick.exe" set "IMFOUND=%%D"
    if exist "%%D\convert.exe" if not defined IMFOUND set "IMFOUND=%%D"
  )
)
if not defined IMFOUND for /f "delims=" %%P in ('where magick.exe 2^>nul') do if not defined IMFOUND set "IMFOUND=%%~dpP"
exit /b 0

:fail
echo.
echo  Installation did not finish. See the message above.
pause
exit /b 1
