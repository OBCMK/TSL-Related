#Version 7
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
if( _bOnInsert ){
	_Element.append(getElement(T("Select an element")));
	_Entity.append(getEntPLine(T("Select a polyline as opening")));
	return;
}

if( _Element.length()==0 || _Entity.length()!=2 ){
	reportMessage(T("\nError during insert!")); 
	eraseInstance();
	return;
}

Element el = _Element[0];

//Opening
Entity ent=_Entity[1];
EntPLine ePlServiceDuct;
if( ent.bIsKindOf(EntPLine()) ){
	ePlServiceDuct = (EntPLine)_Entity[1];
}
else{
	reportError(T("Selected opening is not of type polyline"));
}

PLine plServiceDuct = ePlServiceDuct.getPLine();

Sheet arSh[] = el.sheet();
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	sh.joinRing(plServiceDuct, _kSubtract);
}
eraseInstance();


#End
#BeginThumbnail

#End
