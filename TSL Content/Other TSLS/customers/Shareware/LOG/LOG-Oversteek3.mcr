#Version 8
#BeginDescription
Extends the top beams (Logs) in an Element.
Select the Element and then the side you want the top beams (Logs) to be extended.
You have an option to make a single cut underneath the lowest top beam and a dubble cut at the end of each beam in that element.









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 2
#KeyWords 
#BeginContents
//
//

Unit(1,"mm");
PropDouble Overhang(1,1000, "Oversteek");
PropInt iEqual(2,1, "# gelijke");
PropInt iStepInput(3,2,"# stappen");
PropDouble xStep(4,300, "Lengte stappen");
PropDouble Corner(5,60,"hoek");
PropDouble Afschuining(6,25,"afschuining");

if (_bOnInsert) {
  _Element.append(getElement());
  _Pt0 = getPoint("Select the point which determines the side");
  return;
}

int iStep = iStepInput;
if (iStep==0){
	iStep = 1;
}



// check execute conditions
if (_Element.length()==0) return;
ElementLog elLog = (ElementLog) _Element[0];
if (!elLog.bIsValid()) return;

assignToElementGroup(elLog, TRUE, 0, 'E');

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

for (int i =1; i<=iStep-1; i=i+1) {
	pnts.append( Point3d(xStep*i,(i-1)*dStep,0)); 
	pnts.append( Point3d(xStep*i,i*dStep ,0) );
}
	pnts.append( Point3d(Overhang,(iStep-1)*dStep,0)); 
	pnts.append( Point3d(Overhang,iStep*dStep ,0) );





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
	
	if(i== iStart ){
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
/`4444`%%%%`!1110!__9
`



#End
