#Version 7
#BeginDescription
Deze tsl plaatst de barcode op de productie tekening.
De barcode ziet er als volgt uit:
 *<projectnumber><element number>*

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
Unit (1,"mm");
double dEps = U(0.1);

PropString sDimStyle(0, _DimStyles, T("Dimension style"));
PropDouble dTextHeight(0, U(6), T("Text height"));

//Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	_Pt0 = getPoint(T("Selecteer de rechterbovenhoek voor de element informatie"));
	
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Display dp(-1);
dp.dimStyle(sDimStyle);
dp.textHeight(dTextHeight);

Viewport vp = _Viewport[0];
Element el = vp.element();
if( !el.bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
CoordSys csEl = el.coordSys();

assignToElementGroup(el, TRUE, 0, 'I');

dp.draw("*"+projectNumber()+el.number()+"*", _Pt0, _XW, _YW, 1, 1);




#End
#BeginThumbnail






#End
