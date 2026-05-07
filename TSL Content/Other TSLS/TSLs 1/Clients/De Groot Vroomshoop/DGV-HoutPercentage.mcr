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
PropString sDimStyle(0, _DimStyles, T("DimStyle"));
PropInt nColorText(0, 1, T("Text color"));
PropInt nColorLine(1, -1, T("Line color"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	_Pt0 = getPoint(T("Selecteer een invoeg punt"));
	
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Viewport vp = _Viewport[0];

Element el = vp.element();
if( !el.bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps;ps2ms.invert();

Display dpContent(nColorText);
dpContent.dimStyle(sDimStyle);
Display dpHeader(nColorText);
dpHeader.dimStyle(sDimStyle);
Display dpLine(nColorLine);
dpLine.dimStyle(sDimStyle);

//Calculate volume of element
PlaneProfile ppBruttoZn0 = el.profNetto(0);
PLine arPlOutlineZn0[] = ppBruttoZn0.allRings();
int arNPlOutLineIsOp[] = ppBruttoZn0.ringIsOpening();
double dHEl;
for( int i=-5;i<5;i++ ){
	dHEl = dHEl + el.zone(i).dH();
}
Body bdEl;
for( int i=0;i<arPlOutlineZn0.length();i++ ){
	if( !arNPlOutLineIsOp[i] ){
		bdEl.addPart( Body(arPlOutlineZn0[i], el.vecZ() * dHEl, -1) );
	}
}

PlaneProfile ppNettoZn0 = el.profNetto(0);
PLine arPlZn0[] = ppNettoZn0.allRings();
int arNPlIsOp[] = ppNettoZn0.ringIsOpening();

for( int i=0;i<arPlZn0.length();i++ ){
	if( arNPlIsOp[i] ){
		bdEl.subPart( Body(arPlZn0[i], el.vecZ() * dHEl, -1) );
	}
}
Body bdElPS = bdEl;bdElPS.transformBy(ms2ps);bdElPS.vis();

double dVolumeEl = bdEl.volume()/1000000000;//m^3
double dVolumeBm = 0;
Beam arBm[] =el.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	Body bdBm(bm.realBody());
	dVolumeBm = dVolumeBm + bdBm.volume()/1000000000;
	
	if( _bOnDebug ){
		Display dpDebug(-1);
		Body bdBmDebug = bm.realBody();
		bdBmDebug.transformBy(ms2ps);
		dpDebug.color(bm.color());
		dpDebug.draw(bdBmDebug);
	}
}

double dPerc = dVolumeBm/dVolumeEl * 100;
String sPerc;
sPerc.formatUnit(dPerc, 2, 1);
sPerc = sPerc + " %";

//Draw header and outline
double dRH = dpContent.textHeightForStyle("Percentage hout", sDimStyle) + U(4);
	
Point3d ptTxtSt = _Pt0 - _YW * 0.5 * dRH;

String arSName[] = {T("Percentage hout")};
String arSValue[] = {sPerc};
	
double dCWName = dpContent.textLengthForStyle("Percentage hout", sDimStyle);
double dCWValue = dpContent.textLengthForStyle(sPerc, sDimStyle);

double dCWExtra = U(2);
double arDColumnWidth[0];
arDColumnWidth.append(dCWName + dCWExtra);
arDColumnWidth.append(dCWValue + dCWExtra);

int nNrOfColumns = 2;
int nNrOfRows = 1;
double dRowLength = 0;
for(int i=0;i<arDColumnWidth.length();i++){
	dRowLength = dRowLength + arDColumnWidth[i];
}
	
//Draw header and outline of table.
Point3d ptTL = _Pt0;
Point3d ptTR = ptTL + _XW * dRowLength;
Point3d ptBR = ptTR - _YW * dRH * (nNrOfRows + 1);
Point3d ptBL = ptBR - _XW * dRowLength;
//outline
PLine plOutline(ptTL, ptTR, ptBR, ptBL); 
plOutline.close();
dpLine.draw(plOutline);
//header
PLine plHor(ptTL, ptTR);
Vector3d vMoveHor(-_YW * 0.9 * dRH);
plHor.transformBy(vMoveHor);
dpLine.draw(plHor);
vMoveHor = -_YW * 0.1 * dRH;
plHor.transformBy(vMoveHor);
dpLine.draw(plHor);
vMoveHor = -_YW * dRH;

Point3d ptTextHeader = ptTL - _YW * 0.5 * dRH + _XW * 0.5 * dCWExtra;
dpHeader.draw(T("Element informatie"),ptTextHeader, _XW, _YW, 1, 0);

//Draw conent
Point3d ptTextContentOrigin = ptTL - _YW * 1.5 * dRH + _XW * 0.5 * dCWExtra;
PLine plVerContentOrigin(ptTL, ptTL - _YW * dRH);
for(int i=0;i<nNrOfRows;i++){
	Point3d ptTextContent = ptTextContentOrigin;
	
	if( i != (nNrOfRows-1) ){
		plHor.transformBy(vMoveHor);
		dpLine.draw(plHor);
	}
	
	String arSContent[0];
	arSContent.append(arSName[i]);
	arSContent.append(arSValue[i]);
		
	PLine plVerContent;
	plVerContent = plVerContentOrigin;
	plVerContent.transformBy(vMoveHor);

	for(int j=0;j<nNrOfColumns;j++){
		dpContent.draw(arSContent[j],ptTextContent, _XW, _YW, 1, 0);
		Vector3d vMoveVer(_XW*arDColumnWidth[j]);
		plVerContent.transformBy(vMoveVer);
		dpLine.draw(plVerContent);
		ptTextContent = ptTextContent + _XW * arDColumnWidth[j];
	}
	ptTextContentOrigin.transformBy(vMoveHor);
	plVerContentOrigin.transformBy(vMoveHor);	
}



//Display dp(nColorText);
//dp.dimStyle(sDimStyle);

//dp.draw("Gewicht: "+sElMass, _Pt0, _XW, _YW, 1, 1.2);
//dp.draw("RC-waarde: "+sRc, _Pt0, _XW, _YW, 1, -1.2);


#End
#BeginThumbnail

#End
