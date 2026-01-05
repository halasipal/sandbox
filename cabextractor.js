// CreateObject("VBScript") utasításhalmaz, nincsenek class-ok
with(new ActiveXObject("ADODB.Stream")){
	Charset = "windows-1252"
	Open
	LoadFromFile("7z2102.msi")
	Position = ReadText.search("MSCF")
	var data = ReadText
	Close
	Open
	WriteText(data)
	SaveToFile("7z.cab", 2)
	Close
}
