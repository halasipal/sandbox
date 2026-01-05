#sudo apt-add-repository universe -y
#sudo apt install xmlstarlet -y

devAttribs='E:InstallDate=0&FlightingBranchName=RelPrev&OSVersion=10.0.19045.1&AllowInPlaceUpgrade=1&IsFlightingEnabled=0'
lang=hu-hu

file=cookie
if [[ ! -e $file.xml ]]; then
	wget -q --no-check-certificate --header='Content-Type: application/soap+xml' --post-file=$file -O $file.xml https://fe3.delivery.mp.microsoft.com/ClientWebService/client.asmx
fi
cookie=$(xmlstarlet sel -t -v '//*[name()="EncryptedData"]' -n $file.xml)
# Replace cookie and device attributes
file=upds
xmlstarlet ed -L -u '//*[name()="EncryptedData"]' -v $cookie $file
xmlstarlet ed -L -u '//*[name()="DeviceAttributes"]' -v $devAttribs $file
wget -q --no-check-certificate --header='Content-Type: application/soap+xml' --post-file=$file -O $file.xml https://fe3.delivery.mp.microsoft.com/ClientWebService/client.asmx
# Create data xml
parsed=parsed.xml
echo "<Root>$(xmlstarlet sel -t -v '//*[name()="UpdateInfo"]/*[name()="Xml"]' -n $file.xml | xmlstarlet unesc)" > $parsed
echo "$(xmlstarlet sel -t -v '//*[name()="Update"]/*[name()="Xml"]' -n $file.xml | xmlstarlet unesc)</Root>" >> $parsed
# Fetch files and digests
file1=files.txt
file2=digests.txt
filtered=filtered.txt
xmlstarlet sel -t -v '//*[@FileName][@PatchingType!="Express"]/@FileName' -n $parsed > $file1
xmlstarlet sel -t -v '//*[@FileName][@PatchingType!="Express"]/@Digest' -n $parsed > $file2
paste $file2 $file1 > $filtered
# Filter language packages
combined=combined.txt
grep -i $lang $filtered > $combined
grep -Evi "(coren?|professionaln|ppipro)_$lang\.esd$" $combined > tmp; mv tmp $combined
# Filter related packages
f1='~.+-..~\.(cab|esd)$'
f2='(core(countryspecific)?|professional|ppipro)n?_.+-..\.esd$'
f3='Microsoft-Windows-LanguageFeatures-.*\.cab$'
f4='Microsoft.ModernApps.Client(N|\.(c|pp|enterprisen)).*\.esd$'
f5='Microsoft-Windows-Edition.*(core|ppipro|(professional|enterprise)(n|g)).*\.esd$'
f6='(psf|msu|(baseless|express)\.cab)$'
grep -Evi "($f1)|($f2)|($f3)|($f4)|($f5)|($f6)" $filtered > tmp; mv tmp $filtered
cat $combined >> $filtered
sort -o $filtered $filtered
# Replace updateid, revision and device attributes
file=files
xmlstarlet ed -L -u '//*[name()="UpdateID"]' -v $(xmlstarlet sel -t -v '/*/*/@UpdateID' -n $parsed) $file
xmlstarlet ed -L -u '//*[name()="RevisionNumber"]' -v $(xmlstarlet sel -t -v '/*/*/@RevisionNumber' -n $parsed) $file
xmlstarlet ed -L -u '//*[name()="deviceAttributes"]' -v $devAttribs $file
wget -q --no-check-certificate --header='Content-Type: application/soap+xml' --post-file=$file -O $file.xml https://fe3.delivery.mp.microsoft.com/ClientWebService/client.asmx
# Fetch urls and digests
file1=urls.txt
links=_links
xmlstarlet sel -t -v '//*[name()="Url"]' -n $file.xml | xmlstarlet unesc > $file1
xmlstarlet sel -t -v '//*[name()="FileDigest"]' -n $file.xml > $file2
paste $file2 $file1 > $links
sort -o $links $links
result=result.txt
fid=fid.txt
names=names.txt
ren=rename.sh
join $filtered $links > $result
awk -F'?' '{print "mv " substr($1,length($1)-35)}' $result > $fid
awk '{print $2}' $result > $names
awk '{print $3}' $result > $links
paste $fid $names > $ren
rm *.txt *.xml
#wget -i $links
for i in *==; do
	mv $i ${i:0:36}
done
. $ren

