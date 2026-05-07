#Version 7
#BeginDescription
Version 1.7.1 Datum 22.06.2005    Author: KR
   Bugfix for doubled tools in beams
Version 1.7   Datum 01.02.2005    Author: KC&AS
   Circular socket added with milling and view direction of fitting heights in one direction, and noggin assigned to wall element
Version 1.6    Datum 12.07.2004    Author: KC
   Combined,Single and Double milling corrected
Version 1.5    Datum 06.07.2004    Author: KC
   Milling set correctly for combined socket
Version 1.4    Datum 18.05.2004    Author: AS
   set overshoot to _kNo for kenmare
Version 1.3    Datum 28.04.2004    Author: TH
   combined installations added
Version 1.2    Datum 10.03.2004    Author: TH
   international + noggin
#Version 1.1    Datum 27.02.2004    Author: TH
Beschriftung RFB und FFB geändert
#Version 1.0    Datum 15.10.2003    Author: TH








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

// © 2003 Thorsten Huck hsb-Systems gmbh
U(1,"mm");
//setExecutionLoops(2);

int iXfach[] = {1,2,3,4,5};
PropInt iAnz(0,iXfach,T("Number"));
PropInt nZone(1,iXfach,T("Zone"));
int nZn = nZone;

String sA1[] = {T("vertical"), T("horizontal")};
PropString sOrient (0,sA1,T("Alignment"));
String sSchalter[] = {"doublesocket","Ausschalter","Serienschalter","Wechselschalter",
		"Kreuzschalter","Taster","Telefon","Antenne","Leuchte allgemein",
		"Raumthermostat","Jalousiemotor-Schalter","Jalousie-Motor",
		"Ausschalter beleuchtet","Dimmer","Taster beleuchet"};
PropString sTyp (1,sSchalter,"Installation");
String sA2[] = {T("bottom") + " + " + T("top"),T("bottom"), T("top"),T("none")};
PropString sTool (2,sA2,"Milling",1);
String sA3[] = {"BEM10","BEM15","BEM20","BEM25","BEM33","BEM50"};
PropString sBem(3,sA3,"Dimstyle",3);
PropString sExtraText(4,"","Extratext");
String sA4[] = {"Left","Mid","Right"};
PropString sTextAlign(5,sA4,"Textalignment",2);
String sA5[] = {"Yes","No"};
//PropString sShowSym(6,sA5,"in Elementansicht zeigen",1);
String sArShape[] = {T("round"), T("squared")};
PropString sShape(6,sArShape,T("Shape"),1);
String sArType[] = {T("combined"), T("single"), T("double")};
PropString sType(7,sArType,T("Type"),0);

double  arInstH[]={U(0),U(300), U(450),U(1100),U(1250),U(2050),U(2450)};
double InstH;
PropDouble InstStandardH(0,arInstH,T("Height of Installation"),1);
PropDouble InstSonderH(1,0,T("Special height"));
PropDouble dOK_FFB(2,U(160),T("OK FFB"));
PropDouble dRFB(3,U(0),T("RFB"));
PropDouble InstDM(4,U(68),T("Height Fixing/Width Combined Fixing"));
PropDouble dInstWidth(5,U(68),T("Width Single/Double Fixing"));
PropDouble dTDrill (6, U(40),T("Depth Single/Double/Comined Fixing"));
PropDouble InstAb(7,U(71),T("Offset"));
PropDouble dOffsetCombined(8,U(50),T("Offset for Combined"));

PropDouble BMill (9, U(50),T("Width") + " " + T("Milling"));
PropDouble TMill (10, U(25),T("Depth") + " " + T("Milling"));
PropDouble dSymbolAbst(11,U(150),T("Offset Symbol"));
PropDouble dSymbolScale(12,1,T("Scale Symbol"));
PropDouble dNogD(13,U(38), T("Depth Noggin"));
PropDouble dNogH(14,U(89), T("Height Noggin"));
PropDouble dNogOff(15,U(27), T("Offset Noggin"));

// START standard O-type code
if (_bOnInsert){
	showDialog();
	String sMsgTxt;
	sMsgTxt = T("select Element") + "," + T("<ENTER> um fortzufahrento proceed");
	_Element.append(getElement(sMsgTxt));
	
	if (_Element.length()<=0) {
		reportMessage (_Element.length() + " " + T("Element(s) selected. ") + scriptName() + T(" wird wieder entfernt"));
		eraseInstance();
		return;
	}
	Element elToUse[0];
	Element el1 = _Element[0];


	CoordSys cs[0];
	for (int i=0; i<_Element.length(); i++)  elToUse.append(_Element[i]);
	for (int i=0; i<elToUse.length(); i++)  cs.append(elToUse[i].coordSys());
	
	//// assign the array of beams of the elment to _Beam
	// _Beam =elToUse[0].beam();
	_Beam.append(getBeam(T("select left stud")));
	_Beam.append(getBeam(T("select right stud")));	
//START optional point selection
	sMsgTxt= T("select insertion point");
	_Pt0 = getPoint(sMsgTxt);
	sMsgTxt= T("select reference point of dim");
	_PtG.append(getPoint(sMsgTxt));
	
//_PtG[1] = pl0.closestPointTo(_PtG[1]) + vzE * dSymbolAbst;

	if (InstSonderH==0)InstH=InstStandardH + dRFB;
	else InstH=InstSonderH + dRFB;
	Beam bm;
	bm.dbCreate(_Pt0 + (InstH + dOK_FFB) * _ZW, cs[0].vecX(),cs[0].vecY(),cs[0].vecZ(),U(100),dNogH,dNogD,0,0,0);
	bm.stretchDynamicTo(_Beam[0]);
	bm.stretchDynamicTo(_Beam[1]);
	bm.assignToElementGroup(el1);

	_Beam.append(bm);

	return;
}

if (_Map.hasEntity("noggin")!=1)
	_Map.setEntity("noggin",_Beam[2]);


// KR: 21-6-2005: Do not add the beams twice
// instead of just appending the complete beam array: _Beam.append(_Element[0].beam());
// loop over them and check if they are already part of the array.
Beam arBm[] = _Element[0].beam();
for (int b=0; b<arBm.length(); b++) {
	 if (_Beam.find(arBm[b])<0) _Beam.append(arBm[b]);
}




// check if TSL is attached to element, if not, do nothing
if (_Element.length()==0) return; // 0 is a valid index now

// use the elToUse element reference further on
Element elToUse[0]; 
for (int i=0; i<_Element.length(); i++)   elToUse.append(_Element[i]);
CoordSys cs[0];
for (int i=0; i<elToUse.length(); i++)   cs.append(elToUse[i].coordSys());
ElemZone elZo0[0];
for (int i=0; i<elToUse.length(); i++)   elZo0.append(elToUse[i].zone(0));
Point3d p0[0];
Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());
	vy.append(cs[i].vecY());
	vz.append(cs[i].vecZ());
}

_Sheet = elToUse[0].sheet();


if (_bOnElementDeleted){
  _Beam.setLength(0);
  _Sheet.setLength(0);
}

// Use the stored array of beams instead of requery the element
Beam arBeam[0];
arBeam = _Beam;
Sheet arSheet[0];
arSheet = _Sheet;
// END standard O-type code
//_________________________________________________________________________________


int nTextAlign;
if (sTextAlign == sA4[0]) nTextAlign = -1;
if (sTextAlign == sA4[1]) nTextAlign = 0;
if (sTextAlign == sA4[2]) nTextAlign = 1;

//if (InstSonderH==0)
//InstStandardH=PropDouble (0,arInstH,T("Height of Installation"),1);
if (InstSonderH==0)InstH=InstStandardH + dRFB;
else InstH=InstSonderH + dRFB;


// get outline in planview of wall 0
PLine pl0 = elToUse[0].plOutlineWall();

// collect points of polyline 0
Point3d pPl0[] = pl0.vertexPoints(TRUE);

// calculate the average point for each polylines
Point3d pCenPl0(0,0,0);
for (int i=0; i<pPl0.length(); i++) { pCenPl0 += pPl0[i]; }
pCenPl0 /=pPl0.length();

//move pt0 to outer edge of polyline
_Pt0=pl0.closestPointTo(_Pt0);
Point3d pE0=_Pt0 + cs[0].vecY() * (InstH + dOK_FFB);
pE0.vis(3);


//calculate vector to outside of installation
Vector3d vzE =  _Pt0 -pCenPl0;
vzE = vzE - vzE.dotProduct(cs[0].vecX()) * cs[0].vecX();
vzE.normalize();
vzE.vis(_Pt0,3);



// check side of elektra
int bIsOnIconSide;
if (vzE.isCodirectionalTo(cs[0].vecZ())) bIsOnIconSide=1;
else bIsOnIconSide=-1;
nZn = nZn * bIsOnIconSide;//now zone where installation is located


Entity ent;
Beam bm;
ent = _Map.getEntity("noggin");
bm = (Beam)ent;
double dMillOffset = 0;
for (int i = 1; i <6; i++) dMillOffset = dMillOffset + _Element[0].zone(bIsOnIconSide * i).dH();
bm.setPtCtrl(pE0 - vzE * (0.5 * dNogD + dMillOffset + dNogOff) , cs[0].vecX());
bm.setD(cs[0].vecY(), dNogH);
bm.setD(cs[0].vecZ(), dNogD);
// find thickness of zone
double dSheetD=0;
int nDrawZone=0;
for (int i=1; i<=5; i++) {
	dSheetD =dSheetD +elToUse[0].zone(bIsOnIconSide*i).dH();
	if ( elToUse[0].zone(bIsOnIconSide*i).dH() > 0 ) nDrawZone = i;
}

assignToElementGroup(elToUse[0],TRUE,0,'E');

Point3d p00;
Vector3d vOff;
Display dpTemp(142);
if (sOrient == "horizontal") vOff = cs[0].vecX();
else  vOff = cs[0].vecY();
p00 = pE0 - vOff * InstAb * (iAnz-1)/2;

//change heigth if type 'single' is in use
double dTmpHeight = InstDM;
if (sType == sArType[1] && sShape == sArShape[1]) dTmpHeight = dInstWidth;

for ( int i = 1; i <= iAnz; i++) {
	//dp.elemZone(_Element[0],1,'Z');
	p00.vis(2);
	
	//START temporarly for classic layout
	PLine pl2(cs[0].vecZ());
	PLine pl3(cs[0].vecZ());
	int nFlip = 1;
	if (dOffsetCombined < 0) nFlip = -1;

	if(sShape == sArShape[0]) {
		pl2.addVertex(p00+cs[0].vecX()*0.5*InstDM ,1);
		pl2.addVertex(p00-cs[0].vecX()*0.5*InstDM ,1);
		pl2.addVertex(p00+cs[0].vecX()*0.5*InstDM ,1);
		ElemMill elemMill0 (nZn, pl2, dTDrill,21,_kRight,_kTurnWithCourse,_kNo); //1 = toolingindex, may want to createa propint for that
		elToUse[0].addTool(elemMill0);
	}
	if(sShape == sArShape[1]) {
		pl2.addVertex(p00 +cs[0].vecX()*0.5*dInstWidth+ cs[0].vecY()*0.5*dTmpHeight );
		pl2.addVertex(p00-cs[0].vecX()*0.5*dInstWidth+ cs[0].vecY()*0.5*dTmpHeight );
		pl2.addVertex(p00-cs[0].vecX()*0.5*dInstWidth- cs[0].vecY()*0.5*dTmpHeight );
		pl2.addVertex(p00+cs[0].vecX()*0.5*dInstWidth- cs[0].vecY()*0.5*dTmpHeight );
		pl2.addVertex(p00+cs[0].vecX()*0.5*dInstWidth+ cs[0].vecY()*0.5*dTmpHeight );
		ElemMill elemMill0 (nZn, pl2, dTDrill,21,_kLeft,_kTurnWithCourse,_kNo); //1 = toolingindex, may want to createa propint for that
		elToUse[0].addTool(elemMill0);
		
	}
	if(sShape == sArShape[1] && sType == sArType[0]) {//squared and combined
		pl3.addVertex(p00 + nFlip * cs[0].vecX() * (0.5* dInstWidth + dTmpHeight + nFlip * dOffsetCombined) + cs[0].vecY()*0.5*dTmpHeight );
		pl3.addVertex(p00 + nFlip * cs[0].vecX() * (0.5* dInstWidth + nFlip * dOffsetCombined) + cs[0].vecY()*0.5*dTmpHeight );
		pl3.addVertex(p00 + nFlip * cs[0].vecX() * (0.5* dInstWidth + nFlip * dOffsetCombined) - cs[0].vecY()*0.5*dTmpHeight );
		pl3.addVertex(p00 + nFlip * cs[0].vecX() * (0.5* dInstWidth + dTmpHeight + nFlip * dOffsetCombined) - cs[0].vecY()*0.5*dTmpHeight );
		pl3.close();
		ElemMill elemMill0 (nZn, pl3, dTDrill,21,_kLeft,_kTurnWithCourse,_kNo); //1 = toolingindex, may want to createa propint for that
		elToUse[0].addTool(elemMill0);

	}

	dpTemp.draw(pl2);
	dpTemp.draw(pl3);
	dpTemp.addViewDirection(vzE);
	dpTemp.addViewDirection(-vzE);
	if (i == 1){
      dpTemp.draw("h=" + (InstH -dRFB), 
                  p00 + (bIsOnIconSide * vx[0] + vy[0]) * InstDM,
                  bIsOnIconSide * vx[0], vy[0],1,1,_kDevice);
      dpTemp.draw(sExtraText, 
                  p00 + (bIsOnIconSide * vx[0] - vy[0]) * InstDM,
                  bIsOnIconSide * vx[0], vy[0],1,-1,_kDevice);
    }

	//END temporarly for classic layout


//xxxxxxxxxxxxxxxxxxx
	if(sShape == sArShape[1]){ //if shape is squared	
		BeamCut bc1 (p00, vzE, vx[0], vy[0],dTDrill, dInstWidth, dTmpHeight ,1,0,0);
		for ( int j = 0; j < arSheet.length(); j++) arSheet[j].addTool(bc1);
		for ( int j = 0; j < arBeam.length(); j++) arBeam[j].addTool(bc1);
		if(sType == sArType[0]){
			BeamCut bc2 (p00 + nFlip * cs[0].vecX() * (nFlip * dOffsetCombined + 0.5 * (dTmpHeight + dInstWidth)) , vzE, vx[0], vy[0],dTDrill, dTmpHeight , dTmpHeight ,1,0,0);
			for ( int j = 0; j < arSheet.length(); j++) arSheet[j].addTool(bc2);
			for ( int j = 0; j < arBeam.length(); j++) arBeam[j].addTool(bc2);
		}

	}
	else{// if shape is round
		Drill dr0 (p00, p00 - vzE * dTDrill, InstDM / 2);

		for ( int j = 0; j < arSheet.length(); j++) arSheet[j].addTool(dr0);
		for ( int j = 0; j < arBeam.length(); j++) arBeam[j].addTool(dr0);
	}
	//ElemDrill InstDrill(1, p00, -vz, dSheetD,0);
	//_Element[0].addTool(InstDrill);
	p00 = p00 + vOff * InstAb;
}

//Milling wirechase


//**********************
Point3d pBc0;
Point3d pBc1 = _Pt0 + (dOffsetCombined + (InstDM/2) + (dInstWidth/2)) * _XW ;
Point3d pBc2 = _Pt0 + vy[0] * (InstH + dOK_FFB);
Point3d pBc3 = _Pt0 + vy[0] * (InstH + dOK_FFB) + (dOffsetCombined+ (InstDM/2) + (dInstWidth/2)) * _XW;


pBc0 = _Pt0;
pBc1.vis(1);
pBc2.vis(2);
pBc3.vis(4);

double dLengthCanal;
if ( sType == sArType[0]){
reportNotice("stype = 0");
if (sTool == sA2[0]) {
reportNotice("stool = 0");
dLengthCanal = U(10000);
BeamCut bc0(pBc0,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc0);
	BeamCut bc1(pBc1,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc1);
}
else if (sTool == sA2[1]){ 
reportNotice("stool = 1");
dLengthCanal = InstH + dOK_FFB;
BeamCut bc0(pBc0,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc0);
	BeamCut bc1(pBc1,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc1);
}
else if (sTool == sA2[2]) {
reportNotice("stool = 2");
dLengthCanal = U(10000);
BeamCut bc2(pBc2,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc2);
BeamCut bc3(pBc3,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc3);
pBc0.vis(4);
}
else return;
}







else if( ( sType == sArType[1]) || ( sType == sArType[2])){
reportNotice("stype = 1");
if (sTool == sA2[0]) {
reportNotice("stool = 1");
dLengthCanal = U(10000);
BeamCut bc0(pBc0,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc0);
}
else if (sTool == sA2[1]){ 
reportNotice("stool = 1");
dLengthCanal = InstH + dOK_FFB;
BeamCut bc0(pBc0,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc0);
}
else if (sTool == sA2[2]) {
reportNotice("stool = 2");
dLengthCanal = U(10000);
BeamCut bc2(pBc2,vy[0],vx[0],-vzE,dLengthCanal,BMill,TMill + dMillOffset,1,0,1);
	for ( int j = 0; j < arBeam.length(); j++) 
		arBeam[j].addTool(bc2);
pBc0.vis(4);
}
else return;
}


else return;

_Pt0.vis(1);

//Visualisation
Block blSymbol(sTyp);

//offset Grip
//_PtG[1] = pl0.closestPointTo(_PtG[1]) + vzE * dSymbolAbst;
if (_PtG.length() < 2) _PtG.append(_Pt0 + vz[0] * U(150)* bIsOnIconSide);

CoordSys csRot;
csRot.setToRotation(bIsOnIconSide * 90,vx[0],_Pt0);

Display dpModel(142);
dpModel.addHideDirection(vzE);
dpModel.draw(blSymbol,_PtG[1],bIsOnIconSide * dSymbolScale * vx[0],
	           -bIsOnIconSide * dSymbolScale * vz[0],dSymbolScale * vy[0]);

Display dpPlan(1);
dpPlan.addViewDirection(_ZW);
dpPlan.addHideDirection(vzE);
dpPlan.addHideDirection(-vzE);
dpPlan.dimStyle(sBem);
//dpPlan.textHeight(U(40));
dpPlan.draw("n=" + iAnz + " h=" + (InstH-dRFB),
		_PtG[1] - vzE * U(10) - vx[0] * U(10) * nTextAlign * bIsOnIconSide, 
		-bIsOnIconSide * dSymbolScale * vx[0],
		bIsOnIconSide * dSymbolScale * vz[0],
		nTextAlign,-1);
dpPlan.draw(sExtraText,
		_PtG[1] - vzE * U(110) - vx[0] * U(10) * nTextAlign * bIsOnIconSide, 
		-bIsOnIconSide * dSymbolScale * vx[0],
		bIsOnIconSide * dSymbolScale * vz[0],
		nTextAlign,-1);
PLine plTxt(_Pt0, _Pt0 + vzE * 0.1 * dSymbolAbst, _PtG[1] - vzE * U(100),
		 _PtG[1] );
dpPlan.draw(plTxt);

Display dpElement(1);
//if (sShowSym == sA5[0]) {
//	dpElement.addViewDirection(vzE);
//	dpElement.dimStyle(sBem);
//	dpElement.elemZone(elToUse[0],0,'Z');//nDrawZone * bIsOnIconSide,'Z');
//	dpElement.draw(blSymbol,_PtG[1] - vy[0] * dSymbolAbst,bIsOnIconSide * dSymbolScale * vx[0],
//	           dSymbolScale * vy[0],dSymbolScale * vz[0]);
//	plTxt.transformBy(csRot);
//	dpElement.draw(plTxt);
//}
Display dpDimXZ(1);
double test = bIsOnIconSide * nDrawZone;
dpDimXZ.elemZone(elToUse[0],bIsOnIconSide * nDrawZone,'Z');
dpDimXZ.dimStyle(sBem);
dpDimXZ.addViewDirection(vzE);
dpDimXZ.addViewDirection(-vzE);
Point3d pdimXZ[] = {_Pt0, _PtG[0]};
DimLine dlXZ (_Pt0 + vy[0] * (InstH), bIsOnIconSide * vx[0],  vy[0]);
Dim dimXZ (dlXZ,pdimXZ,"<>","<>",_kDimDelta);
dpDimXZ.draw(dimXZ);




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P".LB@H`*`"@!3T7Z?UH`2@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`4]%^G]:`$H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`%/1?I_6@!*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`6JV%N%%^X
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
!V0!0
`










#End
