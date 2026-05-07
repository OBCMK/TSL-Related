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
	_Pt0 = getPoint(T("Select position for roofslope"));  
	_Viewport.append(getViewport(T("Select a viewport")));
	showDialogOnce("|_Default|");
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

//Restrict color index
if (nColor > 255 || nColor < -1) 
	nColor.set(-1);

//Restrict precision
if( nPrecision < 0 )
	nPrecision.set(0);

Viewport vp = _Viewport[0];
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps;ps2ms.invert();

double dScale = ps2ms.scale();
Display dp(nColor);
dp.dimStyle(sDimStyle, dScale);

Element el = vp.element();
if( !el.bIsValid() )return;
CoordSys csEl = el.coordSys();

double dRoofslope = csEl.vecZ().angleTo(_ZW, csEl.vecX());
if( dRoofslope > 180 )dRoofslope = 360 - dRoofslope;
String sRoofslope;
sRoofslope.formatUnit(dRoofslope, 2, nPrecision);
sRoofslope = "Helling:"+ sRoofslope;

double dLTxt = dp.textLengthForStyle(sRoofslope, sDimStyle) * 1.5;
double dHTxt = dp.textHeightForStyle(sRoofslope, sDimStyle) * 1.5;

dp.draw(sRoofslope, _Pt0 + _XW * .5 * dLTxt, _XW, _YW,0,0);

PLine plRect(_ZW);
plRect.addVertex(_Pt0 + _YW * dHTxt);
plRect.addVertex(_Pt0 - _YW * dHTxt);
plRect.addVertex(_Pt0 + _XW * dLTxt - _YW * dHTxt);
plRect.addVertex(_Pt0 + _XW * dLTxt + _YW * dHTxt);
plRect.close();
dp.draw(plRect);
#End
#BeginThumbnail

#End
