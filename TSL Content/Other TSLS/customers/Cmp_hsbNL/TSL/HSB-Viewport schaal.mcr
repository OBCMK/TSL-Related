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
PropInt nPrecision(0, 1, T("Precision"));
PropString sDimStyle(0,_DimStyles, T("Dimension style"));
PropInt nColor(1,1,T("Color"));

if( _bOnInsert ){
	_Pt0 = getPoint(T("Select position for scale"));  
	_Viewport.append(getViewport(T("Select a viewport")));
	showDialogOnce("|_Default|");
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps;ps2ms.invert();

double dScale = ps2ms.scale();
String sScale;
sScale.formatUnit(dScale, 2, nPrecision);

Display dp(nColor);
dp.dimStyle(sDimStyle, dScale);
dp.draw("scale 1:"+sScale, _Pt0, _XW, _YW,0,0);

#End
#BeginThumbnail


#End
