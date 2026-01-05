Set iso = GetObject("winmgmts:{impersonationLevel=impersonate}!\\.\root\Microsoft\Windows\Storage:MSFT_DiskImage." & _
	"StorageType=1,ImagePath=""C:\\path\\isoname.iso""")
iso.Mount 0, False
WScript.Sleep 5000
iso.Dismount
WScript.Quit

' In .js:  GetObject("winmgmts://./root/Microsoft/Windows/Storage:MSFT_DiskImage.StorageType=1,ImagePath=\"C:/path/isoname.iso\"").Mount(0, false);
