' CreateObject("VBScript.RegExp") betölti a teljes VBS utasításhalmazt VbsEdit-ben
With CreateObject("ADODB.Stream")
	.Charset = "windows-1252"
	.Open
	.LoadFromFile "7z.msi"
	.Position = InStr(.ReadText, "MSCF") - 1
	data = .ReadText
	.Close
	.Open
	.WriteText data
	.SaveToFile "7z.cab", 2
	.Close
End With
