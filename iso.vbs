'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /o /nologo /nowin32manifest /target:library <cs_code_file>
'C:\Windows\Microsoft.NET\Framework64\v4.0.30319\regasm.exe /tlb /codebase <dll_component_name> (need elevated rights)
'C# code:
'namespace IMAPI2FS {
'	public class MyExtFsiStreamReader {
'		public byte[] ReadFsiStream(System.Runtime.InteropServices.ComTypes.IStream fsiStream) {
'			System.Runtime.InteropServices.ComTypes.STATSTG stat;
'			fsiStream.Stat(out stat, 1);
'			var data = new byte[stat.cbSize];
'			fsiStream.Read(data, data.Length, System.IntPtr.Zero);
'			return data;
'		}
'	}
'}

Sub saveEmptyIso(isoFile)
	BINARY = 1
	OVERWRITE = 2
	Set iso = CreateObject("IMAPI2FS.MsftFileSystemImage")
	Set reader = CreateObject("IMAPI2FS.MyExtFsiStreamReader")
	Set writer = CreateObject("ADODB.Stream")
	writer.Open
	writer.Type = BINARY
	writer.Write reader.ReadFsiStream(iso.CreateResultImage.ImageStream)
	writer.SaveToFile isoFile, OVERWRITE
	writer.Close
	iso = Null
	reader = Null
	writer = Null
End Sub

saveEmptyIso "test.iso"
