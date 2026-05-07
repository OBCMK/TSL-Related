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
Unit(1,"mm");

PropDouble dBeamCutZ(0,U(10),"dZ");
PropDouble dBeamCutY(1,U(10),"dY");
PropDouble dBeamCutX(2,U(10),"dX");

if( _bOnInsert ){
	_Pt0 = getPoint(T("Select a point"));
	_Element.append(getElement(T("Select an element")));
	_Sip.append(getSip(T("Select a panel")));
	
	showDialog();
	return;
}

if( _Element.length() == 0 || _Sip.length() == 0 ){ eraseInstance(); return; }
setMarbleDiameter(U(1));

Element el = _Element[0];
Sip arSp[] = el.sip();

BeamCut beamCut(_Pt0, el.vecZ(), el.vecY(), el.vecX(), dBeamCutZ, dBeamCutY, dBeamCutX, 0, 1, 0);
beamCut.addMeToGenBeamsIntersect(arSp);


#End
#BeginThumbnail



#End
