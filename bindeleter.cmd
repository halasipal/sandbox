cls&@for /f %i in ('wmic volume get DriveLetter^|sort') do @(takeown /r /d y /f "%~di\System volume information" >nul 2>nul & rd /s /q "%~di\System volume information" "%~di\$Recycle.bin" 2>nul)
