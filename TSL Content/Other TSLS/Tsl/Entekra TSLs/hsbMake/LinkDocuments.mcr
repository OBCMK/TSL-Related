#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl attaches a list of document names to an element.
/// </summary>

/// #Versions


Unit (0.001, "mm");
String documentsKey = "Documents";
String documentKey = "Document";

PropString propDocumentNames(0, "", T("|Document Names|"));

if( _bOnInsert)
{
	Element selectedElement = getElement(T("|Select an element|"));
	_Element.append(selectedElement);
	
	Map documentsMap = selectedElement.subMapX(documentsKey);
	String attachedDocuments;
	for (int i = 0; i < documentsMap.length();i++)
	{
		if (documentsMap.keyAt(i).makeUpper() != documentKey.makeUpper()) continue;
		attachedDocuments += (documentsMap.getString(i) + ";");
	}
	
	propDocumentNames.set(attachedDocuments);
	setCatalogFromPropValues("AttachedDocuments");
	
	showDialog("AttachedDocuments");
	
	return;
}

if (_Element.length() == 0)
{
	eraseInstance();
	return;
}
Element element = _Element[0];

String documentNames[] = propDocumentNames.tokenize(';');

Map documentsMap;
for (int i = 0; i < documentNames.length();i++)
{
	documentsMap.appendString(documentKey, documentNames[i]);
}
element.setSubMapX(documentsKey, documentsMap);

eraseInstance();
return;
#End
#BeginThumbnail

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]" />
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End