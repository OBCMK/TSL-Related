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

double dInsulation = U(170);

double dSpecificMassInsulation = 15; //kg/m3
double dSpecificMassBeams = 500; //kg/m3
double dSpecificMassSheeting = 900; //kg/m3

double dThermalConductanceInsulation = 0.038;//W/mK
double dThermalConductanceBeams = 0.13;//W/mK
double dThermalConductanceSheeting = 0.18;//W/mK
double dThermalConductanceAir = 0.024;//W/mK

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	_Pt0 = getPoint(T("Select an insertion point"));
	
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

//Calculate insulation
PlaneProfile ppBruttoZn0 = el.profNetto(0);
PLine arPlOutlineZn0[] = ppBruttoZn0.allRings();
double dHZn0 = el.zone(0).dH();
Body bdZn0;
for( int i=0;i<arPlOutlineZn0.length();i++ ){
	bdZn0.addPart( Body(arPlOutlineZn0[i], el.vecZ() * dHZn0, -1) );
}
Body bdZn0PS = bdZn0;bdZn0PS.transformBy(ms2ps);bdZn0PS.vis();

PlaneProfile ppNettoZn0 = el.profNetto(0);
PLine arPlZn0[] = ppNettoZn0.allRings();
int arNPlIsOp[] = ppNettoZn0.ringIsOpening();

for( int i=0;i<arPlZn0.length();i++ ){
	if( arNPlIsOp[i] ){
		bdZn0.subPart( Body(arPlZn0[i], el.vecZ() * dHZn0, -1) );
	}
}

Body bdInsulation = bdZn0;
Body bdBm;

Beam arBm[] =el.beam();
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	bdInsulation.subPart(bm.envelopeBody());	
	bdBm.addPart(bm.realBody());
	
	if( _bOnDebug ){
		Display dpDebug(-1);
		Body bdBmDebug = bm.realBody();
		bdBmDebug.transformBy(ms2ps);
		dpDebug.color(bm.color());
		dpDebug.draw(bdBmDebug);
	}
}
Body bdInsulationPS = bdInsulation;bdInsulationPS.transformBy(ms2ps);bdInsulationPS.vis(1);
Body bdBmPS = bdBm; bdBmPS.transformBy(ms2ps);bdBmPS.vis(3);
Body bdBmRc = bdZn0;
bdBmRc.subPart(bdInsulation);

Body bdSh;
Sheet arSh[] = el.sheet(-1);
for( int i=0;i<arSh.length();i++ ){
	Sheet sh = arSh[i];
	
	bdSh.addPart(sh.realBody());
	
	if( _bOnDebug ){
		Display dpDebug(-1);
		Body bdSh = sh.realBody();
		bdSh.transformBy(ms2ps);
		dpDebug.color(sh.color());
		dpDebug.draw(bdSh);
	}
}
Body bdShPS = bdSh; bdShPS.transformBy(ms2ps);bdShPS.vis(210);

//Volume insulation, beams and sheeting
double dAir = el.zone(0).dH() - dInsulation;
double dVolumeInsulation = (bdInsulation.volume()/1000000000) * (dInsulation/el.zone(0).dH()) ; //m3
double dVolumeBeams = bdBm.volume()/1000000000; //m3
double dVolumeSheeting = bdSh.volume()/1000000000; //m3

//Mass element
double dElMass = 
	dVolumeInsulation * dSpecificMassInsulation + 
	dVolumeBeams * dSpecificMassBeams + 
	dVolumeSheeting * dSpecificMassSheeting;//kg
String sElMass;
sElMass.formatUnit(dElMass, 2, 1);
sElMass = sElMass + " kg";

//Rc element
double dFractionBm = bdBmRc.volume()/bdZn0.volume();
double dFractionInsulation = bdInsulation.volume()/bdZn0.volume();

double dSumRm = 
	el.zone(-1).dH()/dThermalConductanceSheeting + 
	dInsulation/(dFractionBm * dThermalConductanceBeams + dFractionInsulation * dThermalConductanceInsulation);// +
//	dAir/(dFractionBm * dThermalConductanceBeams + dFractionInsulation * dThermalConductanceAir);
dSumRm = dSumRm/1000;

double dAlpha = 0.05;
double dRse = 0.04;
double dRsi = 0.10;

double dRc = ((dSumRm + dRse + dRsi)/(1 + dAlpha)) - (dRse + dRsi);

String sRc;
sRc.formatUnit(dRc, 2, 1);
sRc = sRc + " m2K/W";


//Draw header and outline
double dRH = U(4);
	
Point3d ptTxtSt = _Pt0 - _YW * 0.5 * dRH;

String arSName[] = {T("Gewicht"), T("RC-waarde")};
String arSValue[] = {sElMass, sRc};
	
double dCWName = dpContent.textLengthForStyle("RC-waarde", sDimStyle);
double dCWValue = dpContent.textLengthForStyle(sRc, sDimStyle);

double dCWExtra = U(2);
double arDColumnWidth[0];
arDColumnWidth.append(dCWName + dCWExtra);
arDColumnWidth.append(dCWValue + dCWExtra);

int nNrOfColumns = 2;
int nNrOfRows = 2;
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
dpHeader.draw(T("Element information"),ptTextHeader, _XW, _YW, 1, 0);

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
