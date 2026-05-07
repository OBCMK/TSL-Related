#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropString sDimStyle(0,_DimStyles, T("Dimension style"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	_Pt0 = getPoint(T("Select a point"));
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return; }

Viewport vp = _Viewport[0];

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

Element el = vp.element();
String sCode = el.number();
Display dp(-1);
dp.dimStyle(sDimStyle);

dp.draw( "Element " + el.code() + el.number(), _Pt0, _XW, _YW, -2, 0);
dp.draw( _kPathDwg, _Pt0, _XW, _YW, 1, 0);



#End
#BeginThumbnail


#End
