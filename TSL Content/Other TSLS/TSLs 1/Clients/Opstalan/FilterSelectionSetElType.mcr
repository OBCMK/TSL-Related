#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
12.06.2009  -  version 1.0

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnMapIO){
	String arElType[] = {"Elementtekening","Zaagschema","Segmenttekening"};
	PropString pElType(0,arElType,"Selecteer type tekening");
	pElType.setDescription(T("Bepaal welke type productietekening wordt uitgewerkt"));
	
	// find value in _Map, if found, change the property values
	String strKeyElType = "showProdTek"; // key in _Map
	
	if (_Map.hasString(strKeyElType)) {
		int nInd = _Map.getString(strKeyElType).atoi();
		String strElT = arElType[nInd];
		pElType.set(strElT); // set the property value from the _Map contents
		
		Entity arEl[0];
		for( int i=0;i<_Entity.length();i++ ){
			Entity ent = _Entity[i];
			Element el = (Element)ent;
			if( el.bIsValid() && el.quantity() > 0 ){
				String sElName = el.number();
				reportNotice("\nelnumber: " + sElName);
				if(nInd=0){
					if(sElName.left(2)!="ME"  && sElName.left(3)!="CMB" ){
						arEl.append(el);
					}
				}
				if(nInd=1){
					if(sElName.left(3)=="CMB"){
						arEl.append(el);
					}
				}
				if(nInd=2){
					if(sElName.left(2)=="ME"){
						arEl.append(el);
					}
				}
			}
		}
	_Entity.setLength(0);
	_Entity.append(arEl);
	}
}

#End
#BeginThumbnail


#End
