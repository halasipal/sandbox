$extractorCsCode = @'
using System;
using System.Runtime.InteropServices;
using System.Security.Cryptography;
public class Extractor {
    struct Input {
        public IntPtr start, size;
        public int editable;
    }
    struct Output {
        public IntPtr start, size;
    }
    [DllImport("msdelta")]
    static extern bool DeltaFree(IntPtr buffer);
    [DllImport("msdelta")]
    static extern bool ApplyDeltaB(long flags, Input source, Input delta, ref Output target);

    public static byte[] ApplyDelta(byte[] mSource, byte[] mDelta) {
        var source = new Input {
            start = Marshal.AllocHGlobal(mSource.Length),
            size = new IntPtr(mSource.LongLength),
            editable = 1
        };
        var delta = new Input {
            start = Marshal.AllocHGlobal(mDelta.Length),
            size = new IntPtr(mDelta.LongLength),
            editable = 1
        };
        Marshal.Copy(mSource, 0, source.start, mSource.Length);
        Marshal.Copy(mDelta, 0, delta.start, mDelta.Length);
        var target = new Output {
            start = IntPtr.Zero,
            size = IntPtr.Zero
        };
        var result = ApplyDeltaB(0, source, delta, ref target);
        var tSize = (int)target.size;
        var output = new byte[tSize];
        Marshal.Copy(target.start, output, 0, tSize);
        Marshal.FreeHGlobal(source.start);
        Marshal.FreeHGlobal(delta.start);
        DeltaFree(target.start);
        SHA1 hash = SHA1.Create();
        string sha1 = "";
        foreach (var b in hash.ComputeHash(output)) {
            sha1 += b.ToString("x2");
        }
        Console.WriteLine("SHA1 of file is: " + sha1);
        return output;
    }
}
'@

Add-Type -TypeDefinition $extractorCsCode
$extractedBytes = [Extractor]::ApplyDelta(@(), (Get-Content "604" -Encoding Byte))
"File size is: $($extractedBytes.Count)"
sleep 10
