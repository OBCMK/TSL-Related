#Version 8
#BeginDescription












#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit(1,"mm");

int arTypes[]={0,1,2,3,4,5};
PropInt nType(0,arTypes,"Type index",0); // index 0 is default

PropDouble Overhang(1,1000, "Oversteek");
PropInt iEqualInput(2,1, "# gelijke");
PropInt iStepInput(3,2, "# stappen");
PropDouble Corner(4,60,"hoek");
PropDouble Afschuining(5,25,"afschuining");

int iEqual;
int iStep;
if (Overhang == 0){
	iEqual = 0;
	iStep = 0;
}else{
	iEqual = iEqualInput;
	iStep = iStepInput;
}

if (_bOnInsert) {
  _Element.append(getElement());
  _Pt0 = getPoint("Select the point which determines the side");
  return;
}

double xStep;
if (iStep==0){
	xStep = 0;
}else{
	xStep = Overhang/iStep;
}

// check execute conditions
if (_Element.length()==0) return;
ElementLog elLog = (ElementLog) _Element[0];
if (!elLog.bIsValid()) return;

// coordsys of the element, determination of side, and repositioning of point
CoordSys csEl= elLog.coordSys(_Pt0);
_Pt0 = csEl.ptOrg();
Point3d ptMid; ptMid.setToAverage(elLog.plOutlineWall().vertexPoints(TRUE));
Vector3d vecDir = _Pt0 - ptMid;
char cSide = 'L';
if (vecDir.dotProduct(csEl.vecX())>0) cSide = 'R';

Point3d ptz=_Pt0;

if (cSide=='L')
	ptz = _Pt0+csEl.vecX();
else {
	ptz = _Pt0-csEl.vecX();
}



Point3d pt = _Pt0;
PLine plWall = elLog.plEnvelope( );
Line lnVertical(pt, elLog.vecY());
Line lnVerticalz(ptz, elLog.vecY());


ptz.vis(1);
plWall.vis();
lnVertical.vis();
Point3d pntsWall[ ] = plWall.intersectPoints(lnVertical);
Point3d pntsWallz[ ] = plWall.intersectPoints(lnVerticalz);

if (pntsWall.length()<2) {
 // reportNotice("7777");
  return;
}

double dz = pntsWall[pntsWall.length()-1].Z() -  pntsWallz[pntsWallz.length()-1].Z();

Vector3d vecUp = pntsWall[pntsWall.length()-1] - pntsWall[0];

double LogsY[ ] = elLog.arLogYValues(vecUp.Z()+dz*Overhang);
for (int i =0; i<LogsY.length() ; i=i+1) {
	Point3d Log1Y = pt + elLog.vecY()*LogsY[i];
	Log1Y.vis(4);
}

int iStart = LogsY.length()-iEqual-iStep;
if (iStart < 1){
	iStart = 0;
}
// calculate a new set of points to serve as right contour
double dStep = elLog.dVisibleHeight() + elLog.dGap();
Point3d pnts[0]; // initial array lengthth 0
pnts.append(_PtW); // reference point is 0,0,0

for (int i =1; i<=iStep; i=i+1) {
	pnts.append( Point3d(xStep*i,(i-1)*dStep,0)); 
	pnts.append( Point3d(xStep*i,i*dStep ,0) );
}

if (iStep == 0) pnts.append(Point3d(0,200,0));

if (nType == 4) {
pnts.append(Point3d(0,(iStep)*dStep,0));
pnts.append(Point3d(0,(iStep+1)*dStep,0));
}



// just visualize the set of points
PLine plVis(_ZW); // set normal
for (int i =0; i<pnts.length(); i=i+1) {
  plVis.addVertex(pnts[i]);
}
plVis.vis();

if (cSide=='L')
	elLog.setContourPtsLeft(pnts, elLog.dHeightFromCourseNr(iStart));
else {
	elLog.setContourPtsRight(pnts, elLog.dHeightFromCourseNr(iStart));
}


///////////////////////////////////////////////////////


Beam arBm[ ]= elLog.beam();

vecDir = csEl.vecX();
if (cSide=='L'){
	vecDir = -vecDir;
}

arBm = vecDir.filterBeamsParallelUnique(arBm);
Vector3d vecDirY=csEl.vecY();
arBm = vecDirY.filterBeamsPerpendicularSort(arBm);

for (int i =0; i<arBm.length() ; i=i+1) {
	if(i<iStart && Afschuining>0 && nType ==2){
		Point3d ptE = arBm[i].ptCen()+ 0.5*vecDir*arBm[i].dL()-0.5*vecDirY*arBm[i].dH()+vecDirY*Afschuining;
		Cut ctCorner(ptE,vecDir-vecDirY);
		arBm[i].addTool(ctCorner,0);

		ptE = arBm[i].ptCen()+ 0.5*vecDir*arBm[i].dL()+0.5*vecDirY*arBm[i].dH()-vecDirY*(Afschuining+elLog.dTongue());
		Cut ctCorner2(ptE,vecDir+vecDirY);
		arBm[i].addTool(ctCorner2,0);

		

	}
	
	if(i>= iStart && i<(iStart+iStep) && (nType > 1) &&(nType !=4)){
		Point3d ptE = arBm[i].ptCen()+ 0.5*vecDir*arBm[i].dL()-0.5*vecDirY*arBm[i].dH()+vecDirY*Corner;
		Cut ctCorner(ptE,vecDir-vecDirY);
		arBm[i].addTool(ctCorner,0);
		ptE.vis();
	}

	
	if( i>(iStart+iStep)  && i<(iStart+iStep+iEqual)){


	}



 
}
















#End
#BeginThumbnail








#End
