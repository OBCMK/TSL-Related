#Version 7
#BeginDescription
erzeugt ein Rautenfenster, die Anwendung eines rautenförmigen AEC Profils ist erforderlich
creates rhomb shaped window, window style needs to be dependent from AEC profile

Version 1.0   18.05.2004   th@hsb-systems.de

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");
setExecutionLoops(2);
//general string arrays
String sArNY[] = {T("No"), T("Yes")};
String sArCourse[] =  {T("against Course"), T("with Course")};
String sArSide[] = {T("Left"), T("Right")};

PropInt nColor (1,30,T("Color") + " " + T("frame"));
PropDouble dFrameWidth(0, U(50), T("Width of frame"));
PropString sGenerateStud(0, sArNY, T("generate") + " " + T("central stud"),1);
PropDouble dStudWidth(1, U(50), T("Width of") + " " + T("central stud"));

PropString sShowDim(1, sArNY, T("show dimensioning"),1);

PropDouble dCutBack1(2, U(14), T("Cut back") + " " + T("Zone") + " 1");
PropDouble dCutBack1u(3, U(14), T("Cut back") + " " + T("Zone") + " 1" + " " + T("bottom"));
PropDouble dCutBack2(4, U(14), T("Cut back") + " " + T("Zone") + " 2");
PropDouble dCutBack2u(5, U(14), T("Cut back") + " " + T("Zone") + " 2" + " " + T("bottom"));
PropDouble dCutBack3(6, U(27), T("Cut back") + " " + T("Zone") + " 3");
PropDouble dCutBack3u(7, U(0), T("Cut back") + " " + T("Zone") + " 3" + " " + T("bottom"));
PropDouble dCutBack6(8, U(0), T("Cut back") + " " + T("Zone") + " -1");
PropDouble dCutBack6u(9, U(8), T("Cut back") + " " + T("Zone") + " -1" + " " + T("bottom"));
PropDouble dCutBack7(10, U(14), T("Cut back") + " " + T("Zone") + " -2");
PropDouble dCutBack7u(11, U(14), T("Cut back") + " " + T("Zone") + " -2" + " " + T("bottom"));
PropDouble dCutBack8(12, U(14), T("Cut back") + " " + T("Zone") + " -3");
PropDouble dCutBack8u(13, U(14), T("Cut back") + " " + T("Zone") + " -3" + " " + T("bottom"));

double dCBU[0],dCBO[0];
dCBO.append(dCutBack1);
dCBU.append(dCutBack1u);
dCBO.append(dCutBack2);
dCBU.append(dCutBack2u);
dCBO.append(dCutBack3);
dCBU.append(dCutBack3u);
dCBO.append(dCutBack6);
dCBU.append(dCutBack6u);
dCBO.append(dCutBack7);
dCBU.append(dCutBack7u);
dCBO.append(dCutBack8);
dCBU.append(dCutBack8u);


//Saw Props
PropInt nToolIndexSaw(10,1,T("Toolindex") + " " + T("Saw"));
PropString sTurnSaw(10,sArCourse,T("Turning Direction") + " " + T("Saw"));
int nTurnSaw = _kTurnAgainstCourse; if (sTurnSaw == sArCourse[1])nTurnSaw = _kTurnWithCourse;
//PropString sSideSaw(11,sArSide ,T("Side") + " " + T("Saw"));
//int nSideSaw = _kLeft; if (sSideSaw == sArSide[1])nSideSaw = _kRight;
PropString sVacuumSaw(12,sArNY,T("Vacuum") + " " + T("Saw"),1);
int nVacuumSaw = _kNo; if (sVacuumSaw == sArNY[1])nVacuumSaw = _kYes;
PropString sOverShootSaw1(13,sArNY,T("Overshoot") + " " + T("Saw") + " " + T("Zone") + " 1",1);
int nOverShootSaw1 = _kNo; if (sOverShootSaw1 == sArNY[1])nOverShootSaw1 = _kYes;
PropString sOverShootSaw3(14,sArNY,T("Overshoot") + " " + T("Saw") + " " + T("Zone") + " 3",0);
int nOverShootSaw3 = _kNo; if (sOverShootSaw3 == sArNY[1])nOverShootSaw3 = _kYes;
PropString sOverShootSaw6(15,sArNY,T("Overshoot") + " " + T("Saw") + " " + T("Zone") + " 6",1);
int nOverShootSaw6 = _kNo; if (sOverShootSaw6 == sArNY[1])nOverShootSaw6 = _kYes;


if (_bOnInsert) {
  _Opening.append(getOpening()); // select an opening
   // make sure 0 is a valid index in the _Opening array
   if (_Opening.length()==0) { // if no openings attached
		eraseInstance(); // just erase from DB
		return;}
	showDialog();
   _Element.append(_Opening[0].element());
   // assign the array of beams of the elment to _Beam
   // _Beam =_Element[0].beam();
   // _Sheet = _Element[0].sheet();	
	return;
}
//erase tsl, if no opening found
if (!_Opening.length() > 0) {eraseInstance(); return;}

// reset colors if invalid input
if (nColor > 255 || nColor < 0) nColor.set(11);

_Element.append(_Opening[0].element());
_Pt0 = _Opening[0].coordSys().ptOrg();
_Pt0.vis(5);
// make sure we have the right type of opening

Opening opSf = _Opening[0];
setDependencyOnEntity(opSf);
double dOpHeight = opSf.height();
double dOpWidth = opSf.width();
// use the el element reference further on
Element el[0]; 
for (int i=0; i<_Element.length(); i++)   el.append(_Element[i]);
CoordSys cs[0];
for (int i=0; i<el.length(); i++)   cs.append(el[i].coordSys());
Point3d p0[0];
Vector3d vx[0],vy[0],vz[0];
for (int i=0; i<cs.length(); i++)  {
	p0.append(cs[i].ptOrg());
	vx.append(cs[i].vecX());	vx[0].vis(opSf.coordSys().ptOrg(),1);
	vy.append(cs[i].vecY());	vy[0].vis(opSf.coordSys().ptOrg(),3);
	vz.append(cs[i].vecZ());	vz[0].vis(opSf.coordSys().ptOrg(),150);
}

Vector3d vOpX = opSf.coordSys().vecX();
vOpX.vis(opSf.coordSys().ptOrg(),1);

PLine plOp = opSf.plShape(p0[0]);
Point3d pOp[] = plOp.vertexPoints(TRUE);
if (pOp.length() < 4) return;

// location of the rhomb vertices unknown -> sort them
	Point3d pSortH[0], pSortV[0];;
	pSortH = Line(p0[0], vx[0]).orderPoints(pOp);
	pSortV = Line(p0[0], vy[0]).orderPoints(pOp);

	pOp[0] = pSortH[pSortH.length()-1];
	pOp[1] = pSortV[pSortH.length()-1];
	pOp[2] = pSortH[0];
	pOp[3] = pSortV[0];

//define some vectors of the rhomb
	Vector3d vx0, vx1,vx2,vx3;
	vx0 = pOp[1] -  pOp[0];
	double dX0 = vx0.length() + 2 * dFrameWidth;
	vx0.normalize(); vx0.vis(pOp[0],0);

	vx1 =  pOp[3] - pOp[2];
	double dX1 = vx1.length() + 2 * dFrameWidth;
	vx1.normalize(); vx1.vis(pOp[2],1);

	vx2 =  pOp[2] - pOp[1];
	double dX2 = vx2.length();
	vx2.normalize(); vx2.vis(pOp[1],2);

	vx3 =  pOp[0] - pOp[3];
	double dX3 = vx3.length();
	vx3.normalize(); vx3.vis(pOp[3],3);

assignToElementGroup(el[0],TRUE,0,'E');

if (vx0.isParallelTo(vx[0]) || vx0.isParallelTo(vy[0])) {
	reportNotice("\n\n" + T("The selected opening does not have a rhomb shape!") +
					 "\n" + T("Assign an AEC profile with a rhomb shape to the") +
					 "\n" + T("selected window / door style and insert TSL again.") +
					 "\n" + T("The actual Instance of the TSL will be now deleted"));
	eraseInstance();
}

PlaneProfile ppOp(plOp);
ppOp.shrink(- dFrameWidth);
PLine plOpOutline[0];
plOpOutline = ppOp.allRings();

PLine plFp[0];
ppOp.shrink(dFrameWidth);
for (int i = 0; i < dCBO.length(); i++) {

	//create top triangle
	PLine plTmpO[0];
	//PLine plRingO(vz[0]);
	ppOp.shrink(-dCBO[i]);	//expand pline
	plTmpO = ppOp.allRings();
	Point3d pTmpO[] = plTmpO[0].vertexPoints(TRUE);

	// location of the rhomb vertices unknown -> sort them
	pSortH = Line(p0[0], vx[0]).orderPoints(pTmpO);
	pSortV = Line(p0[0], vy[0]).orderPoints(pTmpO);

	pTmpO[0] = pSortH[pSortH.length()-1];
	pTmpO[1] = pSortV[pSortH.length()-1];
	pTmpO[2] = pSortH[0];	
	pTmpO[3] = pSortV[0];

	ppOp.shrink(dCBO[i]);// shrink back to origin

	//create bottom triangle
	PLine plTmpU[0];

	ppOp.shrink(-dCBU[i]);	//expand pline
	plTmpU = ppOp.allRings();
	Point3d pTmpU[] = plTmpU[0].vertexPoints(TRUE);

	// location of the rhomb vertices unknown -> sort them
	pSortH = Line(p0[0], vx[0]).orderPoints(pTmpU);
	pSortV = Line(p0[0], vy[0]).orderPoints(pTmpU);

	pTmpU[0] = pSortH[pSortH.length()-1];
	pTmpU[1] = pSortV[pSortH.length()-1];
	pTmpU[2] = pSortH[0];
	pTmpU[3] = pSortV[0];

	ppOp.shrink(dCBU[i]); // shrink back to origin

	//find left intersecting point on horizontal axis
	Point3d pTmpL[0];
	if (dCBO[i] >= dCBU[i])
		//reference from bottom 
		pTmpL = plTmpO[0].intersectPoints(pTmpU[3],-vx1);
	else
		//refernce from top
		pTmpL = plTmpU[0].intersectPoints(pTmpO[1],vx2);		
	pTmpL[1].vis(2);

	//find right intersecting point on horizontal axis
	Point3d pTmpR[0];
	if (dCBO[i] >= dCBU[i])
		//reference from bottom 
		pTmpR = plTmpO[0].intersectPoints(pTmpU[3],vx3);
	else
		//refernce from top
		pTmpR = plTmpU[0].intersectPoints(pTmpO[1],-vx0);
	pTmpR[1].vis(0);

	PLine plRing(vz[0]);
	plRing.addVertex(pTmpR[1]);
	plRing.addVertex(pTmpO[1]);
	plRing.addVertex(pTmpL[1]);
	plRing.addVertex(pTmpU[3]);
	plRing.close();
	plFp.append(plRing);

	plFp[plFp.length()-1].vis(i);
}


if(_bOnDebug) {
	Display  dp(5);
	dp.draw(plOp);
	dp.draw(plOpOutline[0]);
}

Point3d pOpOutline[] = plOpOutline[0].vertexPoints(TRUE);
	// location of the rhomb vertices unknown -> sort them
	pSortH = Line(p0[0], vx[0]).orderPoints(pOpOutline);
	pSortV = Line(p0[0], vy[0]).orderPoints(pOpOutline);

	pOpOutline[0] = pSortH[pSortH.length()-1];
	pOpOutline[1] = pSortV[pSortH.length()-1];
	pOpOutline[2] = pSortH[0];
	pOpOutline[3] = pSortV[0];

/*if (!vOpX.isCodirectionalTo(vx[0])) {
	//pOp.swap(1,3);
	pOpOutline.swap(0,2);
	pOpOutline.swap(1,3);
}*/

for (int i = 0; i < pOp.length(); i++) pOp[i].vis(i);
//for (int i = 0; i < pOpOutline.length(); i++) pOpOutline[i].vis(i);

el[0].setOpeningOverwrite(opSf);
Sheet sh1[] = el[0].sheet(1);
Sheet sh2[] = el[0].sheet(2);
Sheet sh3[] = el[0].sheet(3);
Sheet sh6[] = el[0].sheet(-1);
Sheet sh7[] = el[0].sheet(-2);
Sheet sh8[] = el[0].sheet(-3);
Beam bmAll[] = el[0].beam();

	//filter and sort all horizontal beams
	Beam bmHTop[0], bmHBot[0];
	for (int i = 0; i < bmAll.length(); i++) {
		if(bmAll[i].name("hsbId") == "32") bmHBot.append(bmAll[i]);
		if(bmAll[i].name("hsbId") == "3" ||
			bmAll[i].name("hsbId") == "4" ||
			bmAll[i].name("hsbId") == "5" ||
			bmAll[i].name("name") == T("Fusspfette")) bmHTop.append(bmAll[i]);
	}
	bmHBot = vy[0].filterBeamsPerpendicularSort(bmHBot);
	bmHTop = vy[0].filterBeamsPerpendicularSort(bmHTop);





if (_bOnElementConstructed) {
	Beam bm[4], bmC;

	bm[0].dbCreate(pOp[0] - vx0 *  dFrameWidth,vx0, vx0.crossProduct(vz[0]), vz[0], dX0, dFrameWidth,el[0].zone(0).dH(), 1,1,-1);
	bm[0].setColor(32);
	bm[0].setLabel(T("Raute"));
	bm[0].assignToElementGroup(el[0],TRUE,0,'Z');
	_Beam.append(bm[0]);


	bm[1].dbCreate(pOp[2] - vx1 *  dFrameWidth,vx1, vx1.crossProduct(vz[0]), vz[0], dX1, dFrameWidth,el[0].zone(0).dH(), 1,1,-1);
	bm[1].setColor(32);
	bm[1].setLabel(T("Raute"));
	bm[1].assignToElementGroup(el[0],TRUE,0,'Z');
	_Beam.append(bm[1]);


	bm[2].dbCreate(pOp[1],vx2, vx2.crossProduct(vz[0]), vz[0], dX2, dFrameWidth,el[0].zone(0).dH(), 1,1,-1);
	bm[2].setColor(32);
	bm[2].setLabel(T("Raute"));
	bm[2].assignToElementGroup(el[0],TRUE,0,'Z');
	_Beam.append(bm[2]);


	bm[3].setLabel(T("Raute"));
	bm[3].dbCreate(pOp[3],vx3, vx3.crossProduct(vz[0]), vz[0], dX3, dFrameWidth,el[0].zone(0).dH(), 1,1,-1);
	bm[3].setColor(32);
	bm[3].assignToElementGroup(el[0],TRUE,0,'Z');
	_Beam.append(bm[3]);

	bm[2].stretchDynamicTo(bm[0]);
	bm[3].stretchDynamicTo(bm[0]);
	bm[2].stretchDynamicTo(bm[1]);
	bm[3].stretchDynamicTo(bm[1]);

	//Body bdUL, bdUR;
	//bdUL = bm[1].realBody();
	//bdUR = bm[2].realBody();
	Beam bmV[0];
	bmV = vy[0].filterBeamsParallel(bmAll);
	//calculate x-pos as I could'nt get hasIntersection (bodies) to work
	double dMinX, dMaxX;
	dMinX = abs(vx[0].dotProduct(pOp[0]- p0[0]));
	dMaxX = abs(vx[0].dotProduct(pOp[2]- p0[0])); 
	for (int i = 0; i < bmV.length();i++) {
		Beam bmBotSplit, bmMidSplit, bmTopSplit;
		double dbmVX = abs(vx[0].dotProduct(bmV[i].ptCen()-p0[0]));
		//split studs if in range
		if ( (dMinX < dbmVX && dMaxX > dbmVX) ||
 			  (dMinX > dbmVX && dMaxX < dbmVX)){
				
			bmBotSplit  = bmV[i];
			bmBotSplit.setColor(nColor);
			bmMidSplit = bmV[i].dbSplit( bmV[i].ptCen() + vy[0] * 0.5 * bmV[i].solidLength(),pOp[3]);
			bmTopSplit = bmMidSplit.dbSplit(pOp[1], bmMidSplit.ptCen() + vy[0] * 0.5 * bmMidSplit.solidLength());
			bmMidSplit.dbErase();
		}
		//stretch to windowframe
	 	if (abs(vx[0].dotProduct(pOp[1] - p0[0])) < dbmVX){
			bmTopSplit.stretchDynamicTo(bm[0]);	
			bmBotSplit.stretchDynamicTo(bm[3]);
		}
		else {
			bmTopSplit.stretchDynamicTo(bm[2]);
			bmBotSplit.stretchDynamicTo(bm[1]);
		}

		//bmV[i].setColor(32);
		//Body bdV = bmV[i].realBody();
		//if (bdUL.hasIntersection(bdV)) {
		//	reportNotice("\n UL intersects with " + i);
		//	bmV[i].setColor(66);
		//}
		//if (bdUR.hasIntersection(bdV)) {
		//	reportNotice("\n UR intersects with " + i);
		//	bmV[i].setColor(88);
		//}	 		
	}
	
	// generate central stud if selected
	if (sGenerateStud == sArNY[1]) {
		bmC.dbCreate(pOpOutline[1], vy[0], vz[0], vx[0], U(100), el[0].zone(0).dH(), dStudWidth, 1, -1,0);
		if ( bmHTop.length() > 0) bmC.stretchDynamicTo(bmHTop[0]);
		bmC.assignToElementGroup(el[0],TRUE,0,'Z');
		bmC.setColor(nColor);
		_Beam.append(bmC);

		bmC.dbCreate(pOpOutline[3], vy[0], vz[0], vx[0], U(100), el[0].zone(0).dH(), dStudWidth, -1, -1,0);
		if ( bmHBot.length() > 0) bmC.stretchDynamicTo(bmHBot[bmHBot.length()-1]);
		bmC.assignToElementGroup(el[0],TRUE,0,'Z');
		bmC.setColor(nColor);
		_Beam.append(bmC);
	}

}

Point3d pMidO, pMidU;
pMidO = (pOp[0] + pOp[1] + pOp[2]) / 3;
pMidU = (pOp[2] + pOp[3] + pOp[0]) / 3;

FreeProfile fpRaute1(plFp[0], pMidO);
FreeProfile fpRaute2(plFp[1], pMidO);
FreeProfile fpRaute3(plFp[2], pMidO);
FreeProfile fpRaute6(plFp[3], pMidO);
FreeProfile fpRaute7(plFp[4], pMidO);
FreeProfile fpRaute8(plFp[5], pMidO);

for (int i = 0; i < sh1.length(); i++) sh1[i].addTool(fpRaute1);
for (int i = 0; i < sh2.length(); i++) sh2[i].addTool(fpRaute2);
for (int i = 0; i < sh3.length(); i++) sh3[i].addTool(fpRaute3);
for (int i = 0; i < sh6.length(); i++) sh6[i].addTool(fpRaute6);
for (int i = 0; i < sh7.length(); i++) sh7[i].addTool(fpRaute7);
for (int i = 0; i < sh8.length(); i++) sh8[i].addTool(fpRaute8);

ElemSaw elemSaw1(1, plFp[0], el[0].zone(1).dH(), nToolIndexSaw, _kLeft, nTurnSaw, nOverShootSaw1);
ElemSaw elemSaw3(3, plFp[2], el[0].zone(3).dH(), nToolIndexSaw, _kLeft, nTurnSaw, nOverShootSaw3);
ElemSaw elemSaw6(6, plFp[5], el[0].zone(-1).dH(), nToolIndexSaw, _kLeft, nTurnSaw, nOverShootSaw6);

el[0].addTool(elemSaw1);
el[0].addTool(elemSaw3);
el[0].addTool(elemSaw6);

if (sShowDim == sArNY[1]) {
//define dimlines
	Display dpElement(-1);
	dpElement.addViewDirection(vz[0]);
	dpElement.elemZone(el[0],0, 'D');
	if (_PtG.length() <= 0) _PtG.append((pOp[0] *3 + pOp[1])/4);
	DimLine dl;
	Dim dim;
	dl=DimLine(_PtG[0],vx3,-vx3.crossProduct(vz[0]));
	dim=Dim(dl,pOp[0] ,pOp[3]);
	dpElement.dimStyle("HSB25");
	dpElement.draw(dim);
}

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"/-9%!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0!?0[D!/<9K4D=0`4`%`!0`4`%`!0`4`%`&=6104`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`7
MHCF)3[8K1;$CZ8!0`4`%`!0`4`%`!0`4`9U9%!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!<MR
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
<0`4`%`!0`J<2)_O"FMP9H5H2%`!0`4`%``#_V0!0
`


#End
