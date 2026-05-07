#Version 7
#BeginDescription






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
String sPathBlock = "H:\\tekenkamer\\HSB12\\TSL\\ROH Blocks\\";

PropString sDimStyleText(0, _DimStyles, T("Dimstyle text"));
PropInt nColorText(0, 7, T("Tekstkleur"));

String arSKOMO[] = {"NR.20620/98", "NR.20721/03", "     "};
PropString sKOMO(1,arSKOMO, T("KOMO-keur"));
String arSStatus[] = {T("CONCEPT"), T("VOORLOPIG"), T("DEFINITIEF"), T("      ")};
PropString sStatus(2,arSStatus,T("Status"));

PropString sProjectName(3,"",T("Project naam"));
if( sProjectName == "" ){
	sProjectName.set(projectName());
}

PropString sProjectRevision(4,"",T("Onderwerp"));
if( sProjectRevision== "" ){
	sProjectRevision.set(projectRevision());
}

PropString sProjectUser(5,"",T("Get.:"));
if( sProjectUser== "" ){
	sProjectUser.set(projectUser());
}

PropString sPrincipal(6,"",T("Opdrachtgever"));

PropString sDate(7,"00-00-0000", T("Datum"));

PropString sMod1(8,"00-00-'00", T("Gew. 1"));
PropString sMod2(9,"00-00-'00", T("Gew. 2"));
PropString sMod3(10,"00-00-'00", T("Gew. 3"));
PropString sMod4(11,"00-00-'00", T("Gew. 4"));
PropString sMod5(12,"00-00-'00", T("Gew. 5"));

PropString sScale(13,"1-35", T("Schaal"));
PropString sElNumber(14,"G2", T("Element nummer"));

PropDouble dScaleFactor(0,1,T("Schaalfactor onderhoek"));

PropDouble dAngle(1, 0, T("Rotatiehoek"));
dAngle.setFormat(_kAngle);

if( _bOnInsert ){
	String sInsertMode = getString(T("Koppel onderhoek aan viewport? [j/n]"));
	
	if( sInsertMode == "j" ){
		_Viewport.append(getViewport(T("Selecteer een viewport.\nHier wordt elementnummer en schaal op gebasseerd.")));
	}
}

if( _Viewport.length() > 0 ){
	Viewport vp = _Viewport[0];
	Element el = vp.element();
	sElNumber.set(el.number());
	sElNumber.setReadOnly(TRUE);
	
	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert();
	double dVpScale = ps2ms.scale();
	sScale.set("1-"+dVpScale);
	sScale.setReadOnly(TRUE);
}

if( _bOnInsert ){
	_Pt0 = getPoint(T("Selecteer rechter onderhoek"));
	showDialogOnce("|_Default|");
	return;
}

Vector3d vz = _ZW;
Vector3d vx = _XW.rotateBy(dAngle, vz);
Vector3d vy = _YW.rotateBy(dAngle, vz);

Display dpLine(1);
Display dpKOMO(2);
Display dpElNumber(2);
Display dpStatus(3);
Display dpText(nColorText);
dpText.dimStyle(sDimStyleText);

double dHeight = U(32.1926)*dScaleFactor;
double dWidth = U(140.6230)*dScaleFactor;

double dTextH = 4*dHeight/45;
dpKOMO.textHeight(.5*dTextH);
dpElNumber.textHeight(dTextH);
dpStatus.textHeight(.75*dTextH);
dpText.textHeight(.75*dTextH);

Point3d ptStartPoint = _Pt0 - vx * ( U(6) + dpText.textHeightForStyle("C:", dpText) ) * dScaleFactor + vy * U(14.2575) * dScaleFactor;

//Border
Point3d ptBorderTL = ptStartPoint - vx * dWidth + vy * dHeight;
Point3d ptBorderBL = ptBorderTL - vy * dHeight;
Point3d ptBorderBR = ptStartPoint;
Point3d ptBorderTR = ptStartPoint + vy * dHeight;
PLine plBorder(ptBorderTL, ptBorderBL, ptBorderBR, ptBorderTR);
plBorder.close();
dpLine.draw(plBorder);
//Horizontal Lines
PLine plH2_15(ptBorderBL + vy * 2./15 * dHeight, ptBorderBR + vy * 2./15 * dHeight - vx * 15./80 * dWidth);
dpLine.draw(plH2_15);
PLine plH4_15(ptBorderBL + vy * 4./15 * dHeight, ptBorderBR + vy * 4./15 * dHeight - vx * 15./80 * dWidth);
dpLine.draw(plH4_15);
PLine plH6_15(ptBorderBL + vy * 6./15 * dHeight, ptBorderBR + vy * 6./15 * dHeight);
dpLine.draw(plH6_15);
PLine plH9_15(ptBorderBL + vy * 9./15 * dHeight, ptBorderBR + vy * 9./15 * dHeight);
dpLine.draw(plH9_15);
PLine plH12_15(ptBorderBL + vy * 12./15 * dHeight, ptBorderBR + vy * 12./15 * dHeight);
dpLine.draw(plH12_15);
//Vertical Lines
PLine plV5_80(ptBorderBL + vx * 5./80 * dWidth, ptBorderBL + vx * 5./80 * dWidth + vy * 2./15 * dHeight);
//dpLine.draw(plV5_80);
PLine plV17_80(ptBorderBL + vx * 17./80 * dWidth, ptBorderBL + vx * 17./80 * dWidth + vy * 2./15 * dHeight);
dpLine.draw(plV17_80);
PLine plV29_80(ptBorderBL + vx * 29./80 * dWidth, ptBorderBL + vx * 29./80 * dWidth + vy * 2./15 * dHeight);
dpLine.draw(plV29_80);
PLine plV41_80(ptBorderBL + vx * 41./80 * dWidth, ptBorderBL + vx * 41./80 * dWidth + vy * 2./15 * dHeight);
dpLine.draw(plV41_80);
PLine plV53_80(ptBorderBL + vx * 53./80 * dWidth, ptBorderBL + vx * 53./80 * dWidth + vy * 2./15 * dHeight);
dpLine.draw(plV53_80);
PLine plV65_80(ptBorderBL + vx * 65./80 * dWidth, ptBorderBL + vx * 65./80 * dWidth + vy * 12./15 * dHeight);
dpLine.draw(plV65_80);

//KOMO
Point3d ptStartKOMO = ptBorderBL + vx * 21./40 * dWidth + vy * 3./15 * dHeight;
Point3d ptA = ptStartKOMO - vy * .5 * dTextH;
Point3d ptB = ptA + vx * dTextH;
Point3d ptC = ptStartKOMO + vx * 2./3 * dTextH;
Point3d ptD = ptB + vy * dTextH;
Point3d ptE = ptD - vx * dTextH;
PLine plK(vz);
plK.addVertex(ptA);
plK.addVertex(ptB);
plK.addVertex(ptC);
plK.addVertex(ptD);
plK.addVertex(ptE);
PlaneProfile ppK(plK);
dpKOMO.draw(ppK, _kDrawFilled);
PLine plO(vz);
plO.createCircle(ptStartKOMO + vx * 2 * dTextH, vz, .5 * dTextH);
PlaneProfile ppO(plO);
dpKOMO.draw(ppO, _kDrawFilled);
CoordSys csK(ptStartKOMO, vx, vy, vz);
csK.setToAlignCoordSys(ptStartKOMO, vx, vy, vz, ptA + vx * 3.5 * dTextH, vy, -vx, vz);
plK.transformBy(csK);
PlaneProfile ppM(plK);
dpKOMO.draw(ppM, _kDrawFilled);
ppO.transformBy(vx * 3 * dTextH);
dpKOMO.draw(ppO, _kDrawFilled);
dpKOMO.draw(sKOMO, ptStartKOMO + vx * 6 * dTextH, vx, vy, 1, 0);

//Status
PLine plStatus(
	ptBorderBL + vx * 42./80 * dWidth + vy * 6./15 * dHeight, 
	ptBorderBL + vx * 42./80 * dWidth + vy * 4./15 * dHeight, 
	ptBorderBL + vx * 65./80 * dWidth + vy * 4./15 * dHeight, 
	ptBorderBL + vx * 65./80 * dWidth + vy * 6./15 * dHeight
);
plStatus.close();
PlaneProfile ppStatus(plStatus);
PlaneProfile ppStatusIn = ppStatus;
ppStatusIn.shrink(U(.25));
ppStatus.subtractProfile(ppStatusIn);
dpStatus.draw(ppStatus,_kDrawFilled);
dpStatus.draw(sStatus, ptBorderBL + vx * 53./80 * dWidth + vy * 5./15 * dHeight, vx, vy, 0, 0);

//Project
dpText.draw("Project: "+sProjectName, ptBorderBL + vy * 27./30 * dHeight + vx * 1./80 * dWidth, vx, vy, 1, 0); 

//Onderwerp
dpText.draw("Onderwerp: "+sProjectRevision, ptBorderBL + vy * 21./30 * dHeight + vx * 1./80 * dWidth, vx, vy, 1, 0); 

//Opdrachtgever
dpText.draw("Opdrachtgever: "+sPrincipal, ptBorderBL + vy * 15./30 * dHeight + vx * 1./80 * dWidth, vx, vy, 1, 0); 

//Getekend
dpText.draw("Get.: "+sProjectUser, ptBorderBL + vy * 5./15 * dHeight + vx * 1./80 * dWidth, vx, vy, 1, 0); 

//D.d.
dpText.draw("D.d.: "+sDate, ptBorderBL + vy * 3./15 * dHeight + vx * 1./80 * dWidth, vx, vy, 1, 0); 

//Gew.
dpText.draw("Gew.: "+sMod1, ptBorderBL + vy * 1./15 * dHeight + vx * 1./80 * dWidth, vx, vy, 1, 0); 
dpText.draw(sMod2, ptBorderBL + vy * 1./15 * dHeight + vx * 18./80 * dWidth, vx, vy, 1, 0); 
dpText.draw(sMod3, ptBorderBL + vy * 1./15 * dHeight + vx * 30./80 * dWidth, vx, vy, 1, 0); 
dpText.draw(sMod4, ptBorderBL + vy * 1./15 * dHeight + vx * 42./80 * dWidth, vx, vy, 1, 0);
dpText.draw(sMod5, ptBorderBL + vy * 1./15 * dHeight + vx * 54./80 * dWidth, vx, vy, 1, 0); 

//Schaal
dpText.draw("Schaal: "+sScale, ptBorderBL + vy * 21./30 * dHeight + vx * 66./80 * dWidth, vx, vy, 1, 0); 

//Projectnr.
dpText.draw("Projectnr.:", ptBorderBL + vy * 33./60 * dHeight + vx * 66./80 * dWidth, vx, vy, 1, 0); 
dpKOMO.draw(projectNumber(), ptBorderBL + vy * 27./60 * dHeight + vx * 73./80 * dWidth, vx, vy, 0, 0); 

//Bladnr.
dpText.draw("Bladnr.:", ptBorderBL + vy * 5./15 * dHeight + vx * 66./80 * dWidth, vx, vy, 1, 0); 
dpElNumber.draw(sElNumber, ptBorderBL + vy * 2./15 * dHeight + vx * 73./80 * dWidth, vx, vy, 0, 0); 


//Kingma-Logo
Point3d ptLogo = ptBorderBL - vx * U(54.4235) * dScaleFactor - vy * U(11.2575) * dScaleFactor;
dpText.draw(Block(sPathBlock + "logo kingma.dwg"), ptLogo, vx * dScaleFactor, vy * dScaleFactor, vz * dScaleFactor);

//Kingma-adres
Point3d ptAddress = ptBorderBL - vy * U(11.2575) * dScaleFactor;
dpText.draw(Block(sPathBlock + "adres kingma.dwg"), ptAddress, vx * dScaleFactor, vy * dScaleFactor, vz * dScaleFactor);

//Location
Point3d ptLocation = _Pt0 + vy * U(14.2575) * dScaleFactor - vx * U(3);
dpText.draw(dwgFullName(), ptLocation, vy, -vx, 1,2.5);

/*
String sTriggerAddLine = "Add Line";
addRecalcTrigger(_kContext, sTriggerAddLine);

if( _bOnWriteEnabled && _kExecuteKey == sTriggerAddLine ){
	_PtG.append(getPoint(T("Selecteer een beginpunt")));
	_PtG.append(getPoint(T("Selecteer een eindpunt")));
}

for( int i=1;i<(_PtG.length()-1);i+=2 ){
	Point3d ptLineStart = _PtG[i];
	Point3d ptLineEnd = _PtG[i+1];
	
	PLine pLine(ptLineStart,ptLineEnd);
	dpLine.draw(pLine);
}
	
	
	






#End
#BeginThumbnail






#End
