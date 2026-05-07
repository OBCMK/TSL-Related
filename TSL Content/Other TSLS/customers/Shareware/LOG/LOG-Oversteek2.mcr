#Version 8
#BeginDescription
Extends the top beams (Logs) in an Element.
Select the Element and then the side you want the top beams (Logs) to be extended.
You have an option to make a single cut underneath ALL the top beams and a dubble cut at the end of each beam in that element.






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"mm");
PropDouble Overhang(1,1000, "Oversteek");
PropInt iEqual(2,1, "# gelijke");
PropInt iStepInput(3,2, "# stappen");
PropDouble Corner(4,60,"hoek");
PropDouble Afschuining(5,25,"afschuining");

if (_bOnInsert) {
  _Element.append(getElement());
  _Pt0 = getPoint("Select the point which determines the side");
  return;
}

int iStep = iStepInput;
if (iStep==0){
	iStep = 1;
}
double xStep = Overhang/iStep;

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

Point3d pt = _Pt0;
PLine plWall = elLog.plEnvelope( );
Line lnVertical(pt, elLog.vecY());
plWall.vis();
lnVertical.vis();
Point3d pntsWall[ ] = plWall.intersectPoints(lnVertical);

if (pntsWall.length()<2) {
 // reportNotice("7777");
  return;
}

Vector3d vecUp = pntsWall[pntsWall.length()-1] - pntsWall[0];

double LogsY[ ] = elLog.arLogYValues(vecUp.Z());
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
	if(i<iStart && Afschuining>0){
		Point3d ptE = arBm[i].ptCen()+ 0.5*vecDir*arBm[i].dL()-0.5*vecDirY*arBm[i].dH()+vecDirY*Afschuining;
		Cut ctCorner(ptE,vecDir-vecDirY);
		arBm[i].addTool(ctCorner,0);

		ptE = arBm[i].ptCen()+ 0.5*vecDir*arBm[i].dL()+0.5*vecDirY*arBm[i].dH()-vecDirY*(Afschuining+elLog.dTongue());
		Cut ctCorner2(ptE,vecDir+vecDirY);
		arBm[i].addTool(ctCorner2,0);

		

	}
	
	if(i>= iStart && i<(iStart+iStep)){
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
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
'L81LM#__V9JS
`


#End
