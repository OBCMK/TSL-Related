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
	_Pt0 = getPoint(T("Selecteer startpunt voor doorsnede"));
	_PtG.append(getPoint(T("Selecteer eindpunt voor doorsnede")));
	
	_Element.append(getElement(T("Selecteer een element")));
}

Display dp(-1);
if( _PtG.length() > 0 ){
	dp.draw(PLine(_Pt0,_PtG[0]));
}
else{
	dp.draw(scriptName(), _Pt0, _XW, _YW,0,0);
}

if(_Element.length()==0 ){
	return;
}
Element el = _Element[0];
assignToElementGroup(el,TRUE,0,'T');
#End
#BeginThumbnail

#End
