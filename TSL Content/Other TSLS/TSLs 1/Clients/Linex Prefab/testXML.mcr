#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

String sTriggerReloadXML = T("Reload XML");
addRecalcTrigger(_kContext, sTriggerReloadXML );

//reload XML
if( _kExecuteKey == sTriggerReloadXML ){
	Map mp;
	int bRead = mp.readFromXmlFile("C:\\temp\\Sortbeam-AS.xml");
	_Map = Map();
	_Map.setMap("HEADS", mp);
}

String sTriggerResetShopdrawStatus = T("Reset shopdraw status");
addRecalcTrigger(_kContext, sTriggerResetShopdrawStatus );

//reset shopdraw status
if( _kExecuteKey == sTriggerResetShopdrawStatus ){
	Map mpHeads = _Map.getMap("HEADS");
	for( int i=0;i<mpHeads.length();i++ ){
		if( mpHeads.keyAt(i) != "HEAD" )
			continue;
		
		Map mpHead = mpHeads.getMap(i);
		mpHead.setInt("Shopdrawn", FALSE);
		mpHeads.appendMap("HEAD", mpHead);
		mpHeads.swapLastWith(i);
		mpHeads.removeAt(mpHeads.length()-1, FALSE);
	}
	_Map.setMap("HEADS", mpHeads);
}

Display dp(-1);
dp.textHeight(U(70));
dp.draw(scriptName(), _Pt0, _XW, _YW, 0, 0);

#End
#BeginThumbnail

#End
