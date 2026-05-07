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
PropString sVacuumSaw(12,sArNY,T("Vacuum") + " " + T("Saw"));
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
   _Element.append(_Opening[0].element());
   // assign the array of beams of the elment to _Beam
    _Beam =_Element[0].beam();
    _Sheet = _Element[0].sheet();	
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

assignToElementGroup(el[0],TRUE,0,'E');

PLine plOp = opSf.plShape(p0[0]);
PlaneProfile ppOp(plOp);
ppOp.shrink(- dFrameWidth);
PLine plOpOutline[0];
plOpOutline = ppOp.allRings();

PLine plFp[0];
ppOp.shrink(dFrameWidth);
for (int i = 0; i < dCBO.length(); i++) {
	PLine plTmp[0];
	PLine plRing(vz[0]);
	ppOp.shrink(-dCBO[i]);	
	plTmp = ppOp.allRings();
	Point3d pTmp[] = plTmp[0].vertexPoints(TRUE);
	if (!vOpX.isCodirectionalTo(vx[0])) pTmp.swap(1,3);
	plRing.addVertex(pTmp[0]);
	plRing.addVertex(pTmp[1]);
	plRing.addVertex(pTmp[2]);
	plRing.close();
	plFp.append(plRing);
	ppOp.shrink(dCBO[i]);
}
for (int i = 0; i < dCBU.length(); i++) {
	PLine plTmp[0];
	PLine plRing(vz[0]);
	ppOp.shrink(-dCBU[i]);	
	plTmp = ppOp.allRings();
	Point3d pTmp[] = plTmp[0].vertexPoints(TRUE);
	if (!vOpX.isCodirectionalTo(vx[0])) pTmp.swap(1,3);
	plRing.addVertex(pTmp[2]);
	plRing.addVertex(pTmp[3]);
	plRing.addVertex(pTmp[0]);
	plRing.close();
	plFp.append(plRing);
	ppOp.shrink(dCBU[i]);
}





Display  dp(5);

dp.draw(plOp);
dp.draw(plOpOutline[0]);
Point3d pOp[] = plOp.vertexPoints(TRUE);
Point3d pOpOutline[] = plOpOutline[0].vertexPoints(TRUE);
if (!vOpX.isCodirectionalTo(vx[0])) {
	pOp.swap(0,2);
	//pOp.swap(1,3);
	pOpOutline.swap(0,2);
	pOpOutline.swap(1,3);
}
for (int i = 0; i < pOp.length(); i++) pOp[i].vis(i);
for (int i = 0; i < pOpOutline.length(); i++) pOpOutline[i].vis(i);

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
	Vector3d vx0, vx1,vx2,vx3;
	vx0 = pOp[1] -  pOp[0];
	double dX0 = vx0.length() + 2 * dFrameWidth;
	vx0.normalize();
	bm[0].dbCreate(pOp[0] - vx0 *  dFrameWidth,vx0, vx0.crossProduct(vz[0]), vz[0], dX0, dFrameWidth,el[0].zone(0).dH(), 1,1,-1);
	bm[0].setColor(32);
	bm[0].setLabel(T("Raute"));
	bm[0].assignToElementGroup(el[0],TRUE,0,'Z');
	_Beam.append(bm[0]);

	vx1 =  pOp[3] - pOp[2];
	double dX1 = vx1.length() + 2 * dFrameWidth;
	vx1.normalize();
	bm[1].dbCreate(pOp[2] - vx1 *  dFrameWidth,vx1, vx1.crossProduct(vz[0]), vz[0], dX1, dFrameWidth,el[0].zone(0).dH(), 1,1,-1);
	bm[1].setColor(32);
	bm[1].setLabel(T("Raute"));
	bm[1].assignToElementGroup(el[0],TRUE,0,'Z');
	_Beam.append(bm[1]);

	vx2 =  pOp[2] - pOp[1];
	double dX2 = vx2.length();
	vx2.normalize();
	bm[2].dbCreate(pOp[1],vx2, vx2.crossProduct(vz[0]), vz[0], dX2, dFrameWidth,el[0].zone(0).dH(), 1,1,-1);
	bm[2].setColor(32);
	bm[2].setLabel(T("Raute"));
	bm[2].assignToElementGroup(el[0],TRUE,0,'Z');
	_Beam.append(bm[2]);

	vx3 =  pOp[0] - pOp[3];
	double dX3 = vx3.length();
	vx3.normalize();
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

FreeProfile fpRaute1u(plFp[6], pMidU);
FreeProfile fpRaute2u(plFp[7], pMidU);
FreeProfile fpRaute3u(plFp[8], pMidU);
FreeProfile fpRaute6u(plFp[9], pMidU);
FreeProfile fpRaute7u(plFp[10], pMidU);
FreeProfile fpRaute8u(plFp[11], pMidU);

for (int i = 0; i < sh1.length(); i++){
	sh1[i].addTool(fpRaute1);
	sh1[i].addTool(fpRaute1u);
}
for (int i = 0; i < sh2.length(); i++){
	sh2[i].addTool(fpRaute2);
	sh2[i].addTool(fpRaute2u);
}
for (int i = 0; i < sh3.length(); i++){
	sh3[i].addTool(fpRaute3);
	sh3[i].addTool(fpRaute3u);
}
for (int i = 0; i < sh6.length(); i++){
	sh6[i].addTool(fpRaute6);
	sh6[i].addTool(fpRaute6u);
}
for (int i = 0; i < sh7.length(); i++){
	sh7[i].addTool(fpRaute7);
	sh7[i].addTool(fpRaute7u);
}
for (int i = 0; i < sh8.length(); i++){
	sh8[i].addTool(fpRaute8);
	sh8[i].addTool(fpRaute8u);
}

#End
#BeginThumbnail

#End
