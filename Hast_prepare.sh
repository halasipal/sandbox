setxkbmap hu
sudo apt update
sudo apt install git dotnet6 -y
wget --content-disposition "https://code.visualstudio.com/sha/download?build=stable&os=linux-deb-x64"
for pkg in code_*.deb; do sudo dpkg -i $pkg; done
git clone --recurse-submodules -j8 https://github.com/Lombiq/Hastlayer-SDK.git
for proj in $(find Hastlayer-SDK -type f -name "*.csproj"); do
	sed -i "s/<PropertyGroup>/<PropertyGroup><LangVersion>10.0<\/LangVersion>/gi" $proj
done
sed -i "s/\"x\"u8.ToArray()/{ (byte)'x' }/" Hastlayer-SDK/src/Hastlayer/Hast.Communication/Constants/CommandTypes.cs
sed -i "s/\"w\"u8.ToArray()/{ (byte)'w' }/" Hastlayer-SDK/src/Hastlayer/Hast.Communication/Constants/CommandTypes.cs
mv Hastlayer-SDK/src/Samples/Hast.Samples.Consumer/SampleRunners/FSharpParallelAlgorithmSampleRunner.cs Hastlayer-SDK/src/Samples/Hast.Samples.Consumer/SampleRunners/FSharpParallelAlgorithmSampleRunner.fs
sed -i "s/using Hast.Samples.FSharpSampleAssembly;/\/\/using Hast.Samples.FSharpSampleAssembly;/" Hastlayer-SDK/src/Samples/Hast.Samples.Consumer/Program.cs
sed -i "s/Sample.FSharpParallelAlgorithm/\/\/Sample.FSharpParallelAlgorithm/" Hastlayer-SDK/src/Samples/Hast.Samples.Consumer/Program.cs
sed -i "s/typeof(FSharpParallelAlgorithmContainer).Assembly/\/\/typeof(FSharpParallelAlgorithmContainer).Assembly/" Hastlayer-SDK/src/Samples/Hast.Samples.Consumer/Program.cs
sed -i "s/typeof(Microsoft.FSharp.Core.LiteralAttribute).Assembly/\/\/typeof(Microsoft.FSharp.Core.LiteralAttribute).Assembly/" Hastlayer-SDK/src/Samples/Hast.Samples.Consumer/Program.cs
