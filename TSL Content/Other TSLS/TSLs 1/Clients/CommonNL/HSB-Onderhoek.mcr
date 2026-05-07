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
PropString sDimStyleText(0, _DimStyles, T("Dimstyle text"));

PropString sKOMO(1,"NR.20620/98", T("KOMO-keur"));
String arSStatus[] = {T("CONCEPT"), T("VOORLOPIG"), T("DEFINITIEF")};
PropString sStatus(2,arSStatus,T("Status"));

PropString sPrincipal(3,"",T("Opdrachtgever"));

PropString sDate(4,"00-00-0000", T("Datum"));

PropString sMod1(5,"00-00-'00", T("Gew. 1"));
PropString sMod2(6,"00-00-'00", T("Gew. 2"));
PropString sMod3(7,"00-00-'00", T("Gew. 3"));
PropString sMod4(8,"00-00-'00", T("Gew. 4"));
PropString sMod5(9,"00-00-'00", T("Gew. 5"));

PropString sScale(10,"1-35", T("Schaal"));
PropString sElNumber(11,"G2", T("Element nummer"));

if( _bOnInsert ){
	_Pt0 = getPoint(T("Selecteer rechter onderhoek"));
	_PtG.append(getPoint(T("Selecteer linker bovenhoek")));
	
	showDialogOnce("|_Default|");
	return;
}

if( _PtG.length() == 0 )return;

Display dpLine(1);
Display dpKOMO(2);
Display dpStatus(3);
Display dpText(-1);
dpText.dimStyle(sDimStyleText);

double dHeight = abs(_YU.dotProduct(_PtG[0] - _Pt0));
double dWidth = abs(_XU.dotProduct(_PtG[0] - _Pt0));

double dTextH = 4*dHeight/45;
dpKOMO.textHeight(.5*dTextH);
dpStatus.textHeight(.75*dTextH);
dpText.textHeight(.75*dTextH);
//Border
Point3d ptBorderTL = _PtG[0];
Point3d ptBorderBL = ptBorderTL - _YU * dHeight;
Point3d ptBorderBR = _Pt0;
Point3d ptBorderTR = _Pt0 + _YU * dHeight;
PLine plBorder(ptBorderTL, ptBorderBL, ptBorderBR, ptBorderTR);
plBorder.close();
dpLine.draw(plBorder);
//Horizontal Lines
PLine plH2_15(ptBorderBL + _YU * 2./15 * dHeight, ptBorderBR + _YU * 2./15 * dHeight - _XU * 15./80 * dWidth);
dpLine.draw(plH2_15);
PLine plH4_15(ptBorderBL + _YU * 4./15 * dHeight, ptBorderBR + _YU * 4./15 * dHeight - _XU * 15./80 * dWidth);
dpLine.draw(plH4_15);
PLine plH6_15(ptBorderBL + _YU * 6./15 * dHeight, ptBorderBR + _YU * 6./15 * dHeight);
dpLine.draw(plH6_15);
PLine plH9_15(ptBorderBL + _YU * 9./15 * dHeight, ptBorderBR + _YU * 9./15 * dHeight);
dpLine.draw(plH9_15);
PLine plH12_15(ptBorderBL + _YU * 12./15 * dHeight, ptBorderBR + _YU * 12./15 * dHeight);
dpLine.draw(plH12_15);
//Vertical Lines
PLine plV5_80(ptBorderBL + _XU * 5./80 * dWidth, ptBorderBL + _XU * 5./80 * dWidth + _YU * 2./15 * dHeight);
//dpLine.draw(plV5_80);
PLine plV17_80(ptBorderBL + _XU * 17./80 * dWidth, ptBorderBL + _XU * 17./80 * dWidth + _YU * 2./15 * dHeight);
dpLine.draw(plV17_80);
PLine plV29_80(ptBorderBL + _XU * 29./80 * dWidth, ptBorderBL + _XU * 29./80 * dWidth + _YU * 2./15 * dHeight);
dpLine.draw(plV29_80);
PLine plV41_80(ptBorderBL + _XU * 41./80 * dWidth, ptBorderBL + _XU * 41./80 * dWidth + _YU * 2./15 * dHeight);
dpLine.draw(plV41_80);
PLine plV53_80(ptBorderBL + _XU * 53./80 * dWidth, ptBorderBL + _XU * 53./80 * dWidth + _YU * 2./15 * dHeight);
dpLine.draw(plV53_80);
PLine plV65_80(ptBorderBL + _XU * 65./80 * dWidth, ptBorderBL + _XU * 65./80 * dWidth + _YU * 12./15 * dHeight);
dpLine.draw(plV65_80);

//KOMO
Point3d ptStartKOMO = ptBorderBL + _XU * 21./40 * dWidth + _YU * 3./15 * dHeight;
Point3d ptA = ptStartKOMO - _YU * .5 * dTextH;
Point3d ptB = ptA + _XU * dTextH;
Point3d ptC = ptStartKOMO + _XU * 2./3 * dTextH;
Point3d ptD = ptB + _YU * dTextH;
Point3d ptE = ptD - _XU * dTextH;
PLine plK(_ZU);
plK.addVertex(ptA);
plK.addVertex(ptB);
plK.addVertex(ptC);
plK.addVertex(ptD);
plK.addVertex(ptE);
PlaneProfile ppK(plK);
dpKOMO.draw(ppK, _kDrawFilled);
PLine plO(_ZU);
plO.createCircle(ptStartKOMO + _XU * 2 * dTextH, _ZU, .5 * dTextH);
PlaneProfile ppO(plO);
dpKOMO.draw(ppO, _kDrawFilled);
CoordSys csK(ptStartKOMO, _XU, _YU, _ZU);
csK.setToAlignCoordSys(ptStartKOMO, _XU, _YU, _ZU, ptA + _XU * 3.5 * dTextH, _YU, -_XU, _ZU);
plK.transformBy(csK);
PlaneProfile ppM(plK);
dpKOMO.draw(ppM, _kDrawFilled);
ppO.transformBy(_XU * 3 * dTextH);
dpKOMO.draw(ppO, _kDrawFilled);
dpKOMO.draw(sKOMO, ptStartKOMO + _XU * 6 * dTextH, _XU, _YU, 1, 0);

//Status
PLine plStatus(
	ptBorderBL + _XU * 42./80 * dWidth + _YU * 6./15 * dHeight, 
	ptBorderBL + _XU * 42./80 * dWidth + _YU * 4./15 * dHeight, 
	ptBorderBL + _XU * 65./80 * dWidth + _YU * 4./15 * dHeight, 
	ptBorderBL + _XU * 65./80 * dWidth + _YU * 6./15 * dHeight
);
plStatus.close();
PlaneProfile ppStatus(plStatus);
PlaneProfile ppStatusIn = ppStatus;
ppStatusIn.shrink(U(.25));
ppStatus.subtractProfile(ppStatusIn);
dpStatus.draw(ppStatus,_kDrawFilled);
dpStatus.draw(sStatus, ptBorderBL + _XU * 53./80 * dWidth + _YU * 5./15 * dHeight, _XU, _YU, 0, 0);

//Project
dpText.draw("Project: "+projectName(), ptBorderBL + _YU * 27./30 * dHeight + _XU * 1./80 * dWidth, _XU, _YU, 1, 0); 

//Onderwerp
dpText.draw("Onderwerp: "+projectRevision(), ptBorderBL + _YU * 21./30 * dHeight + _XU * 1./80 * dWidth, _XU, _YU, 1, 0); 

//Opdrachtgever
dpText.draw("Opdrachtgever: "+sPrincipal, ptBorderBL + _YU * 15./30 * dHeight + _XU * 1./80 * dWidth, _XU, _YU, 1, 0); 

//Getekend
dpText.draw("Get.: "+projectUser(), ptBorderBL + _YU * 5./15 * dHeight + _XU * 1./80 * dWidth, _XU, _YU, 1, 0); 

//D.d.
dpText.draw("D.d.: "+sDate, ptBorderBL + _YU * 3./15 * dHeight + _XU * 1./80 * dWidth, _XU, _YU, 1, 0); 

//Gew.
dpText.draw("Gew.: "+sMod1, ptBorderBL + _YU * 1./15 * dHeight + _XU * 1./80 * dWidth, _XU, _YU, 1, 0); 
dpText.draw(sMod2, ptBorderBL + _YU * 1./15 * dHeight + _XU * 18./80 * dWidth, _XU, _YU, 1, 0); 
dpText.draw(sMod3, ptBorderBL + _YU * 1./15 * dHeight + _XU * 30./80 * dWidth, _XU, _YU, 1, 0); 
dpText.draw(sMod4, ptBorderBL + _YU * 1./15 * dHeight + _XU * 42./80 * dWidth, _XU, _YU, 1, 0);
dpText.draw(sMod5, ptBorderBL + _YU * 1./15 * dHeight + _XU * 54./80 * dWidth, _XU, _YU, 1, 0); 

//Schaal
dpText.draw("Schaal: "+sScale, ptBorderBL + _YU * 21./30 * dHeight + _XU * 66./80 * dWidth, _XU, _YU, 1, 0); 

//Projectnr.
dpText.draw("Projectnr.:", ptBorderBL + _YU * 33./60 * dHeight + _XU * 66./80 * dWidth, _XU, _YU, 1, 0); 
dpKOMO.draw(projectNumber(), ptBorderBL + _YU * 27./60 * dHeight + _XU * 73./80 * dWidth, _XU, _YU, 0, 0); 

//Bladnr.
dpText.draw("Bladnr.:", ptBorderBL + _YU * 5./15 * dHeight + _XU * 66./80 * dWidth, _XU, _YU, 1, 0); 
dpKOMO.draw(sElNumber, ptBorderBL + _YU * 2./15 * dHeight + _XU * 73./80 * dWidth, _XU, _YU, 0, 0); 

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
