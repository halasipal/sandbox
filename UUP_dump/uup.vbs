Class UpdFile
	Public name
	Public sha1
	Public size
	Public link
End Class

Class Update
	Public id
	Public guid
	Public rev
	Public prod
	Public ver
	Public files
End Class
	
Class UUP
	Private req
	Private cook
	Private upds
	
	Property Get cookie
		cookie = cook
	End Property
	
	Property Get updates
		updates = upds
	End Property
	
	Private Function decodeXML(text)
		symbols = Array(Array("&", "'", """", "<", ">"), Array("amp", "apos", "quot", "lt", "gt"))
		For i = 0 To UBound(symbols(0)) - 1
			text = Replace(text, "&" & symbols(1)(i) & ";", symbols(0)(i))
		Next
		decodeXML = text
	End Function
	
	Private Function createXmlBase(action)
		Set xml = CreateObject("Msxml2.DOMDocument")
		
		Set node = xml.createElement("s:Envelope")
		Call node.setAttribute("xmlns:s", "http://www.w3.org/2003/05/soap-envelope")
		xml.appendChild(node)
		
		Set elem = xml.createElement("s:Header")
		Call elem.setAttribute("xmlns:a", "http://www.w3.org/2005/08/addressing")
		Set node = node.appendChild(elem)
		
		Set child = xml.createTextNode("https://fe3.delivery.mp.microsoft.com/ClientWebService/client.asmx")
		Set elem = xml.createElement("a:To")
		elem.appendChild(child)
		node.appendChild(elem)
		
		Set child = xml.createTextNode("http://www.microsoft.com/SoftwareDistribution/Server/ClientWebService/" & action)
		Set elem = xml.createElement("a:Action")
		elem.appendChild(child)
		node.appendChild(elem)
		
		Set elem = xml.createElement("o:Security")
		Call elem.setAttribute("xmlns:o", "http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-secext-1.0.xsd")
		Set node = node.appendChild(elem)
		
		Set child = xml.createTextNode("")
		Set elem = xml.createElement("wuws:WindowsUpdateTicketsToken")
		Call elem.setAttribute("xmlns:wuws", "http://schemas.microsoft.com/msus/2014/10/WindowsUpdateAuthorization")
		Call elem.setAttribute("xmlns:wsu", "http://docs.oasis-open.org/wss/2004/01/oasis-200401-wss-wssecurity-utility-1.0.xsd")
		Call elem.setAttribute("wsu:id", "ClientMSA")
		elem.appendChild(child)
		node.appendChild(elem)
		
		Set node = xml.firstChild
		Set elem = xml.createElement("s:Body")
		Set node = node.appendChild(elem)
		
		Set elem = xml.createElement(action)
		Call elem.setAttribute("xmlns", "http://www.microsoft.com/SoftwareDistribution/Server/ClientWebService")
		Set node = node.appendChild(elem)
	
		Set createXmlBase = xml
	End Function

	Private	Function getUpdates(cookie, preFilter, prodPars, devAttrs)
		Set xml = createXmlBase("SyncUpdates")
		Set node = xml.selectSingleNode("//SyncUpdates")
		
		Set child = xml.createTextNode(cookie)
		Set elem = xml.createElement("EncryptedData")
		elem.appendChild(child)
		Set child = elem
		Set elem = xml.createElement("cookie")
		elem.appendChild(child)
		node.appendChild(elem)
		
		Set elem = xml.createElement("parameters")
		Set node = node.appendChild(elem)
		
		Set child = xml.createTextNode("Extended")
		Set elem = xml.createElement("XmlUpdateFragmentType")
		elem.appendChild(child)
		Set child = elem
		Set elem = xml.createElement("XmlUpdateFragmentTypes")
		elem.appendChild(child)
		Set child = elem
		Set elem = xml.createElement("ExtendedUpdateInfoParameters")
		elem.appendChild(child)
		node.appendChild(elem)
		
		Set child = xml.createTextNode(devAttrs)
		Set elem = xml.createElement("DeviceAttributes")
		elem.appendChild(child)
		Set child = elem
		Set elem = xml.createElement("ProductsParameters")
		elem.appendChild(child)
		node.appendChild(elem)
		
		Set child = xml.createTextNode(prodPars)
		Set elem = xml.createElement("Products")
		elem.appendChild(child)
		node.lastChild.appendChild(elem)
		
		If preFilter Then
			upds = Array(117765322,17,23111002,158941041,23110993,11,158941042,158941044,10809856,98959023,5169044,5143990, _
			105939029,30077688,105995585,10,23111003,160733049,139536037,3,130040031,8788830,138372036,24513870,2359974, _
			8806526,138372035,9125350,160733048,158941043,133399034,5169047,23111000,129905029,30486944,9154769,98959022, _
			59830006,2359977,106017178,23111001,107825194,28880263,160733050,19,142045136,159776047,60484010,23111004,2,5169043, _
				23110996,98959026,139536039,1,62450019,23110999,130040030,59830008,23110994,160733051,98959024,139536038,98959025, _
			62450020,59830007,130040032,62450018,160733056,23110995,139536040,130040033,160733055,161870057,161870059,161870058)
			
			Set elem = xml.createElement("InstalledNonLeafUpdateIDs")
			Set node = node.appendChild(elem)
			Set elem = xml.createElement("int")
			
			For Each id In upds
				Set child = xml.createTextNode(id)
				elem.appendChild(child)
				node.appendChild(elem.cloneNode(True))
				elem.removeChild(child)
			Next
		End If
		
		'SystemSpec (ArrayOfDevice type) for drivers, SkipSoftwareSync to true; GetAuthorizationCookie -> RegisterComputer could be reasonable
		'xml.save("upds")
		req.send(xml)
		xml.loadXML(req.ResponseText)
		xml.save("upds.xml")
		Set getUpdates = xml
	End Function
	
	Private Function parseUpdates(xml)
		Set parser = CreateObject("Msxml2.DOMDocument")
		Set upds = CreateObject("Scripting.Dictionary")
		
		For Each upd In xml.selectNodes("//NewUpdates/UpdateInfo")
			Set item = New Update
			
			key = upd.selectSingleNode("ID").text
			text = upd.selectSingleNode("Xml").text
			text = "<Root>" & decodeXML(text) & "</Root>"
			parser.loadXML(text)
			
			With parser.selectSingleNode("/Root/UpdateIdentity").attributes
				item.id = key
				item.guid = .getNamedItem("UpdateID").text
				item.rev = .getNamedItem("RevisionNumber").text
			End With
			
			Call upds.Add(key, item)
		Next
		
		For Each upd In xml.selectNodes("//ExtendedUpdateInfo/Updates/Update")
			key = upd.selectSingleNode("ID").text
			text = upd.selectSingleNode("Xml").text
			text = "<Root>" & decodeXML(text) & "</Root>"
			parser.loadXML(text)
			
			Set item = upds.Item(key)
			With parser.selectSingleNode("/Root/ExtendedProperties").attributes
				item.prod = .getNamedItem("ProductName").text
				item.ver = .getNamedItem("ReleaseVersion").text
			End With
			
			Set files = parser.selectNodes("/Root/Files/File")
			ReDim arr(files.length)

			For i = 0 To UBound(arr) - 1
				Set file = New UpdFile
				With files(i).attributes
					file.name = .getNamedItem("FileName").text
					file.sha1 = .getNamedItem("Digest").text
					file.size = .getNamedItem("Size").text
				End With
				Set arr(i) = file
			Next
			
			item.files = arr
		Next

		Set parseUpdates = upds
	End Function
	
	Private Function getCookie()
		Set xml = createXmlBase("GetCookie")
		'xml.save("cookie")
		req.send(xml)
		xml.loadXML(req.ResponseText)
		'xml.save("cookie.xml")
		getCookie = xml.selectSingleNode("//GetCookieResult/EncryptedData").text
	End Function	
	
	Function run()
		'cook = getCookie()
		'Set upds = getUpdates(cookie, True, "PN=Client.OS.RS2.amd64&V=0", _
		'	"E:IsFlightingEnabled=1&FlightRing=External&FlightingBranchName=Retail&OSVersion=10.0.19045.1")
	
		Set xml = CreateObject("Msxml2.DOMDocument")
		xml.load("upds.xml")
		Set upds = parseUpdates(xml)
		With upds.Items()(0)
			WScript.Echo .id & vbNewLine & .guid & vbNewLine & .rev & vbNewLine & .prod & vbNewLine & .ver & vbNewLine & _
						.files(0).name & vbTab & .files(UBound(.files) - 1).name & vbNewLine & _
						.files(0).sha1 & vbTab & .files(UBound(.files) - 1).sha1 & vbNewLine & _
						.files(0).size & vbTab & .files(UBound(.files) - 1).size & vbNewLine & _
						.files(0).link & vbTab & .files(UBound(.files) - 1).link & vbNewLine
		End With
	End Function
	
	Private Sub Class_Initialize()
		Set req = CreateObject("WinHttp.WinHttpRequest.5.1")
		Call req.open("GET", "https://fe3.delivery.mp.microsoft.com/ClientWebService/client.asmx", False)
		Call req.setRequestHeader("Content-Type", "application/soap+xml")
	End Sub
	
End Class


With New UUP
	.run
End With
