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

PropInt nDistribution(0, 1, T("Distribution number"));


if( _bOnInsert ){
	PrEntity ssE(T("Select a set of elements"), ElementWallSF());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	_Pt0 = getPoint(T("Select a point for the distribution of the studs"));
	
	showDialogOnce();
	return;
}

if( _Element.length() == 0 ){eraseInstance(); return;}

double dSymbolSize = U(1000);
Display dp(-1);
dp.textHeight(.25*dSymbolSize);
Point3d ptXLeft = _Pt0 - _XW * .5 * dSymbolSize;
Point3d ptXRight = _Pt0 + _XW * .5 * dSymbolSize;
Point3d ptYLeft = _Pt0 - _YW * .5 * dSymbolSize;
Point3d ptYRight = _Pt0 + _YW * .5 * dSymbolSize;
PLine plSymbolX(ptXLeft, ptXRight);
PLine plArrowXLeft(ptXLeft + (_XW - _YW)* .07 * dSymbolSize, ptXLeft + (_XW + _YW)* .07 * dSymbolSize, ptXLeft - _XW * .07 * dSymbolSize, ptXLeft + (_XW - _YW)* .07 * dSymbolSize);
PLine plArrowXRight(ptXRight - (_XW - _YW)* .07 * dSymbolSize, ptXRight - (_XW + _YW)* .07 * dSymbolSize, ptXRight + _XW * .07 * dSymbolSize, ptXRight - (_XW - _YW)* .07 * dSymbolSize);
PLine plSymbolY(ptYLeft, ptYRight);
PLine plArrowYLeft(ptYLeft + (_YW - _XW)* .07 * dSymbolSize, ptYLeft + (_YW + _XW)* .07 * dSymbolSize, ptYLeft - _YW * .07 * dSymbolSize, ptYLeft + (_YW - _XW)* .07 * dSymbolSize);
PLine plArrowYRight(ptYRight - (_YW - _XW)* .07 * dSymbolSize, ptYRight - (_YW + _XW)* .07 * dSymbolSize, ptYRight + _YW * .07 * dSymbolSize, ptYRight - (_YW - _XW)* .07 * dSymbolSize);

dp.draw(plSymbolX);
dp.draw(plArrowXLeft);
dp.draw(plArrowXRight);
dp.draw(plSymbolY);
dp.draw(plArrowYLeft);
dp.draw(plArrowYRight);
dp.draw(nDistribution, _Pt0 + (.75*_XW+_YW) * .25 * dSymbolSize, _XW, _YW, 0, 0);

for( int e=0;e<_Element.length();e++ ){
	ElementWallSF el = (ElementWallSF)_Element[e];
	
	Vector3d vx = el.vecX();
	Vector3d vy = el.vecY();
	Vector3d vz = el.vecZ();
	
	Point3d ptFirstStud;
	
}

#End
#BeginThumbnail

#End
