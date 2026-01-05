// C:\Windows\Microsoft.NET\Framework64\v4.0.30319\csc.exe /o /nologo /nowin32manifest /target:library <cs_code_file>
// C:\Windows\Microsoft.NET\Framework64\v4.0.30319\regasm.exe /tlb /codebase <dll_component_name> (need elevated rights)
/* C# code:
namespace IMAPI2FS {
	public class MyExtFsiStreamReader {
		public byte[] ReadFsiStream(System.Runtime.InteropServices.ComTypes.IStream fsiStream) {
			System.Runtime.InteropServices.ComTypes.STATSTG stat;
			fsiStream.Stat(out stat, 1);
			var data = new byte[stat.cbSize];
			fsiStream.Read(data, data.Length, System.IntPtr.Zero);
			return data;
		}
	}
}
    static void Main() {
        var image = new IMAPI2FS.MsftFileSystemImageClass().CreateResultImage();
        var stream = (System.Runtime.InteropServices.ComTypes.IStream)image.ImageStream;
        var length = image.TotalBlocks * image.BlockSize;
        byte[] buffer = new byte[length];
        stream.Read(buffer, length, System.IntPtr.Zero);
        System.Console.WriteLine(System.Text.Encoding.ASCII.GetString(buffer));
    }

*/

function saveEmptyIso(isoFile) {
	var BINARY = 1;
	var OVERWRITE = 2;
	var iso = new ActiveXObject("IMAPI2FS.MsftFileSystemImage");
	var reader = new ActiveXObject("IMAPI2FS.MyExtFsiStreamReader");
	var writer = new ActiveXObject("ADODB.Stream");
	writer.Open();
	writer.Type = BINARY;
	writer.Write(reader.ReadFsiStream(iso.CreateResultImage().ImageStream));
	writer.SaveToFile(isoFile, OVERWRITE);
	writer.Close();
	iso = reader = writer = null;
}


saveEmptyIso("test.iso");
