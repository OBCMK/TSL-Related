#Version 8
#BeginDescription
Inserts lifting holes into Spacer floor cassettes.
V1.5











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  Space4 - Floor Lifting Holes
// Description	:  Automatically inserts lifting holes into the floor boarding.
// Author		:  DRT
// Date			:  June 2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 6/7/2006	DRT			Changed all constants to OPM poperties.
// 16/11/2009 CS-Ver1.3			Upgraded TSL to include flexibility of Grip points 2 point and all point movement.  Sheet edge distance dependant on No nail zone 
//									Beam edge distance dependant on edge of tooling at 45 degrees and distance from beams, Depth of lifting hole defaulted to 22mm
// 17/11/2009 CS-Ver1.4 			Hole hitting multiple sheet on all unlock bugfix
// 07/12/2009 CS-Ver1.5 			Centre of gravity code added
// #########################################################################


// Setup Properties.
Unit (1,"mm");

String arSYesNo[]= {T("No"),T("Yes")};
int arNYesNo[]={_kNo, _kYes};

PropInt nZoneIndex(0,1,T("Zone index"));

PropDouble dDepth(0,U(22),T("Lifting hole depth"));
PropDouble dAngle(1,U(45),T("Lifting hole angle"));
PropDouble dLength(2, U(80), T("Lifting hole length:"));
PropDouble dBeamDistance(3, U(50), T("Distance from beams:"));
PropDouble dSheetDistance(4, U(150), T("Distance from boards:"));

PropInt nToolingIndex(1,0,T("Tooling index"));

String arSSide[]= {T("Left"),T("Right")};
int arNSide[]={_kLeft, _kRight};
PropString strSide(0,arSSide,T("Side"));

int nSide = arNSide[arSSide.find(strSide,0)];
String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(1,arSTurn,T("Turning direction"));

int nTurn = arNTurn[arSTurn.find(strTurn,0)];
PropString strOShoot(2,arSYesNo,T("Overshoot"));

int nOShoot = arNYesNo[arSYesNo.find(strOShoot,0)];
PropString strVacuum(3,arSYesNo,T("Vacuum"));
int nVacuum = arNYesNo[arSYesNo.find(strVacuum,0)];

PropString strTwoPointUnlock(4,arSYesNo,T("Unlock two points parallel to element"));
int nTwoPointUL=arNYesNo[arSYesNo.find(strTwoPointUnlock,0)];
PropString strAllPointUnlock(5,arSYesNo,T("Unlock all points"));
int nAllPointUL=arNYesNo[arSYesNo.find(strAllPointUnlock,0)];


PropInt nNoNailZoneDimension(2,U(100),T("No Nail Zone width"));

// OnInsert functions.
if (_bOnInsert) {
	_Element.append(getElement("Floor cassette:"));
	if (_Element.length()>0){
		//showDialog();
		return;
	}
	eraseInstance();
	return;
}
if( _bOnElementDeleted ){
	eraseInstance();
	return;
}

// Assign selected element to el.
Element el = _Element[0];

// Define coordinate system.
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

_Pt0 = el.ptOrg()-vy * U(100);
Display dp(-1);
dp.textHeight(20); // specify textHeight
dp.draw("Lifting Holes",  _Pt0,_XW,_YW,1,1); // draw a string with center point at pnt2
assignToElementGroup(el,TRUE,0,'E');

Sheet sheets[] = el.sheet(nZoneIndex);

// Find the dimensions of the sheeting layer
double minX = 99999999, minY = 99999999, maxX = -99999999, maxY = -99999999;
for(int s=0;s<sheets.length();s++){
	Sheet sh = sheets[s];
	double dXDistance = abs(vx.dotProduct((sh.ptCen()+vx*sh.dW()/2+vy*sh.dL()/2) - el.ptOrg()));
	double dYDistance = abs(vy.dotProduct((sh.ptCen()+vx*sh.dW()/2+vy*sh.dL()/2) - el.ptOrg()));
	if (dXDistance > maxX) maxX = dXDistance;
	if (dYDistance > maxY) maxY = dYDistance;	
	dXDistance =abs( vx.dotProduct((sh.ptCen()-vx*sh.dW()/2-vy*sh.dL()/2) - el.ptOrg()));
	dYDistance = abs(vy.dotProduct((sh.ptCen()-vx*sh.dW()/2-vy*sh.dL()/2) - el.ptOrg()));
	if (dYDistance < minY) minY = dYDistance;
	if (dXDistance < minX) minX = dXDistance;
}

//reportNotice(minX + " + " + minY + " + " + maxX + " + " + maxY);

// Set the four corners of the sheeting layer.
Point3d ptBL = el.ptOrg() + vx*minX + vy*minY;
Point3d ptTL = el.ptOrg() + vx*minX + vy*maxY;
Point3d ptTR = el.ptOrg() + vx*maxX + vy*maxY;
Point3d ptBR = el.ptOrg() + vx*maxX + vy*minY;
ptBL.vis();
ptTL.vis();
ptTR.vis();
ptBR.vis();

// Find sheeting layer dimension
double xLength = abs(vx.dotProduct(ptBR - ptBL));
double yLength = abs(vy.dotProduct(ptTL- ptBL));

// Use the grip positions to set the current position of the milling lines. 
// a start position then use 1/3 of board layer.
double dSideOffsetXTL;
double dSideOffsetXBL;
double dSideOffsetXTR;
double dSideOffsetXBR;
double dSideOffsetYTL;
double dSideOffsetYBL;
double dSideOffsetYTR;
double dSideOffsetYBR;

Map mpOffset=_Map.getMap("Offsets");
int nGrip = -1;
if (_PtG.length()>0) {
	// If one of the grip points has changed then use this to set the position
	// otherwise just take the position of the first one.

	if (_kNameLastChangedProp=="_PtG0")	nGrip = 0;
	if (_kNameLastChangedProp=="_PtG1")	nGrip = 1;
	if (_kNameLastChangedProp=="_PtG2")	nGrip = 2;
	if (_kNameLastChangedProp=="_PtG3")	nGrip = 3;

	if (nGrip==-1){
		dSideOffsetXTL=mpOffset.getDouble("dSideOffsetXTL");
		dSideOffsetXBL=mpOffset.getDouble("dSideOffsetXBL");
		dSideOffsetXTR=mpOffset.getDouble("dSideOffsetXTR");
		dSideOffsetXBR=mpOffset.getDouble("dSideOffsetXBR");
		dSideOffsetYTL=mpOffset.getDouble("dSideOffsetYTL");
		dSideOffsetYBL=mpOffset.getDouble("dSideOffsetYBL");
		dSideOffsetYTR=mpOffset.getDouble("dSideOffsetYTR");
		dSideOffsetYBR=mpOffset.getDouble("dSideOffsetYBR");
	}
	else
	{
		if(nAllPointUL==0)
		{
			Point3d cornerPoints[] = {ptBL, ptTL, ptTR, ptBR};
			double dNewXOffset = abs(vx.dotProduct(cornerPoints[nGrip] - _PtG[nGrip])); 
			// Make sure that the grip stays in it's own quadrant.
			if (dNewXOffset>xLength/2){
				dNewXOffset = (xLength/2)-dLength/2;	
			}
			double dNewYOffset = abs(vy.dotProduct(cornerPoints[nGrip] - _PtG[nGrip]));
			if (dNewYOffset>yLength/2){
				dNewYOffset = (yLength/2)-dLength/2;	
			}
			//ALL POINTS LOCKED
			if(nTwoPointUL==0)
			{		

				dSideOffsetXTL=dNewXOffset;
				dSideOffsetXBL=dNewXOffset;
				dSideOffsetXTR=dNewXOffset;
				dSideOffsetXBR=dNewXOffset;
				dSideOffsetYTL=dNewYOffset;
				dSideOffsetYBL=dNewYOffset;
				dSideOffsetYTR=dNewYOffset;
				dSideOffsetYBR=dNewYOffset;
			}
			else
			{		
				//TWO POINTS UNLOCKED
				dSideOffsetYTL=dNewYOffset;
				dSideOffsetYBL=dNewYOffset;
				dSideOffsetYTR=dNewYOffset;
				dSideOffsetYBR=dNewYOffset;
				
				
				if(nGrip==0 || nGrip==1)
				{
					dSideOffsetXTR=mpOffset.getDouble("dSideOffsetXTR");
					dSideOffsetXBR=mpOffset.getDouble("dSideOffsetXBR");
					dSideOffsetXBL=dNewXOffset;
					dSideOffsetXTL=dNewXOffset;
				}
				if(nGrip==2 || nGrip==3)
				{
					dSideOffsetXTL=mpOffset.getDouble("dSideOffsetXTL");
					dSideOffsetXBL=mpOffset.getDouble("dSideOffsetXBL");
					dSideOffsetXBR=dNewXOffset;
					dSideOffsetXTR=dNewXOffset;
				}
			}
		}
		else
		{
			//ALL POINTS UNLOCKED
			Point3d cornerPoints[] = {ptBL, ptTL, ptTR, ptBR};
			double dNewXOffset = abs(vx.dotProduct(cornerPoints[nGrip] - _PtG[nGrip])); 
			// Make sure that the grip stays in it's own quadrant.
			if (dNewXOffset>xLength/2){
				dNewXOffset = (xLength/2)-dLength/2;	
			}
			double dNewYOffset = abs(vy.dotProduct(cornerPoints[nGrip] - _PtG[nGrip]));
			if (dNewYOffset>yLength/2){
				dNewYOffset = (yLength/2)-dLength/2;	
			}
			if(nGrip==0)
			{
				dSideOffsetXTL=mpOffset.getDouble("dSideOffsetXTL");
				dSideOffsetXBL=dNewXOffset;
				dSideOffsetXTR=mpOffset.getDouble("dSideOffsetXTR");
				dSideOffsetXBR=mpOffset.getDouble("dSideOffsetXBR");
				dSideOffsetYTL=mpOffset.getDouble("dSideOffsetYTL");
				dSideOffsetYBL=dNewYOffset;
				dSideOffsetYTR=mpOffset.getDouble("dSideOffsetYTR");
				dSideOffsetYBR=mpOffset.getDouble("dSideOffsetYBR");
			}
			if(nGrip==1)
			{
				dSideOffsetXTL=dNewXOffset;
				dSideOffsetXBL=mpOffset.getDouble("dSideOffsetXBL");
				dSideOffsetXTR=mpOffset.getDouble("dSideOffsetXTR");
				dSideOffsetXBR=mpOffset.getDouble("dSideOffsetXBR");
				dSideOffsetYTL=dNewYOffset;
				dSideOffsetYBL=mpOffset.getDouble("dSideOffsetYBL");
				dSideOffsetYTR=mpOffset.getDouble("dSideOffsetYTR");
				dSideOffsetYBR=mpOffset.getDouble("dSideOffsetYBR");
			}
			if(nGrip==2)
			{
				dSideOffsetXTL=mpOffset.getDouble("dSideOffsetXTL");
				dSideOffsetXBL=mpOffset.getDouble("dSideOffsetXBL");
				dSideOffsetXTR=dNewXOffset;
				dSideOffsetXBR=mpOffset.getDouble("dSideOffsetXBR");
				dSideOffsetYTL=mpOffset.getDouble("dSideOffsetYTL");
				dSideOffsetYBL=mpOffset.getDouble("dSideOffsetYBL");
				dSideOffsetYTR=dNewYOffset;
				dSideOffsetYBR=mpOffset.getDouble("dSideOffsetYBR");
			}
			if(nGrip==3)
			{
				dSideOffsetXTL=mpOffset.getDouble("dSideOffsetXTL");
				dSideOffsetXBL=mpOffset.getDouble("dSideOffsetXBL");
				dSideOffsetXTR=mpOffset.getDouble("dSideOffsetXTR");
				dSideOffsetXBR=dNewXOffset;
				dSideOffsetYTL=mpOffset.getDouble("dSideOffsetYTL");
				dSideOffsetYBL=mpOffset.getDouble("dSideOffsetYBL");
				dSideOffsetYTR=mpOffset.getDouble("dSideOffsetYTR");
				dSideOffsetYBR=dNewYOffset;
			}									
		}			
	}
}
else {
	// Create the grip points and set the initial position of the lifting holes.
	_PtG.append(_Pt0);
	_PtG.append(_Pt0);
	_PtG.append(_Pt0);
	_PtG.append(_Pt0);
	dSideOffsetXTL=xLength / 3;
	dSideOffsetXBL=xLength / 3;
	dSideOffsetXTR=xLength / 3;
	dSideOffsetXBR=xLength / 3;
	dSideOffsetYTL=yLength /3;
	dSideOffsetYBL=yLength /3;
	dSideOffsetYTR=yLength /3;
	dSideOffsetYBR=yLength /3;
}

// Loop around the lifting holes until a suitable position is found...
Point3d ptBLHole;
Point3d ptBRHole;
Point3d ptTLHole;
Point3d ptTRHole;
Beam arAllBeams[] = el.beam();
int bNoProblem = FALSE; 
Point3d holePoints[] = {ptBL,ptTL, ptTR, ptBR};
// 

int counter=0;
while (!bNoProblem)
{
	if(counter==500) 
	{
		reportError("Maximum loop exceeded");
	}
	counter++;
	// Lets be optimistic here :-)
		bNoProblem = TRUE;
	// Read through all holes and test it's position.
	for(int i = 0;i<holePoints.length();i++)
	{
		
		// Calc lifting hole positions.
		Point3d ptNewHole;
		if (i==0) ptNewHole =  holePoints[i] + vx*dSideOffsetXBL+ vy*dSideOffsetYBL;
		if (i==1) ptNewHole =  holePoints[i] + vx*dSideOffsetXTL- vy*dSideOffsetYTL;
		if (i==2) ptNewHole =  holePoints[i] - vx*dSideOffsetXTR- vy*dSideOffsetYTR;
		if (i==3) ptNewHole = holePoints[i] - vx*dSideOffsetXBR+ vy*dSideOffsetYBR;			
		
		// Now perform various tests to see if this is a valid position.
		// Check for holes over beams
		
		double dBeamBodySize = (dBeamDistance*2 + abs(dLength*sin(45))) ; 
		Body bdBody = Body(ptNewHole,vx,vy,vz,dBeamBodySize,dBeamBodySize,el.zone(1).dH(),0,0,-1);
		bdBody.vis();
		for(int b=0;b < arAllBeams.length();b++)
		{
			Beam bm = arAllBeams[b];
			if (bdBody.hasIntersection(bm.realBody()))
			{
				bNoProblem = FALSE;
				
				if(nTwoPointUL==0 && nAllPointUL==0)
				{
					dSideOffsetXBL-=5;
					dSideOffsetXTL-=5;
					dSideOffsetXTR-=5;
					dSideOffsetXBR-=5;
				}
				if(nTwoPointUL==1 && nAllPointUL==0)
				{
					if (i==0 || i==1) 
					{
							dSideOffsetXBL-=5; dSideOffsetXTL-=5;
					}
					if (i==2 || i==3) 
					{
							dSideOffsetXTR-=5; dSideOffsetXBR-=5;
					}
				}
				if(nAllPointUL==1)
				{
					if(i==0) dSideOffsetXBL-=5;
					if(i==1) dSideOffsetXTL-=5;
					if(i==2) dSideOffsetXTR-=5;
					if(i==3) dSideOffsetXBR-=5;												
				}
				
				
				break;
				
			}	
		}
		// Check for holes next to sheet edges.
		// Find the sheet we are currently in.
		Body bdHoleBody = Body(ptNewHole,vx,vy,vz,nNoNailZoneDimension,nNoNailZoneDimension,el.zone(1).dH(),0,0,1);
		Sheet shSheet[0];
		double dXDistance, dYDistance;
		for(int s = 0; s < sheets.length(); s++)
		{
			Sheet sh = sheets[s];
			/*
			dXDistance = abs(vx.dotProduct(ptNewHole - sh.ptCen()));
			dYDistance = abs(vy.dotProduct(ptNewHole - sh.ptCen()));
			if (dXDistance <= sh.dW()/2 && dYDistance <= sh.dL()/2) 
			{
				shSheet = sh;
				break;
			}
			*/
			Body bdSheet=sh.realBody();
			int nSheetIntersection=bdSheet.hasIntersection(bdHoleBody);
			if(nSheetIntersection==1)
			{
				shSheet.append(sh);
			}
		}
		if(shSheet.length()==0)
		{
			continue;
		}
		if(shSheet.length()>1)
		{
			if(i==0) dSideOffsetYBL-=nNoNailZoneDimension+dSheetDistance;
			if(i==1) dSideOffsetYTL-=nNoNailZoneDimension+dSheetDistance;
			if(i==2) dSideOffsetYTR-=nNoNailZoneDimension+dSheetDistance;
			if(i==3) dSideOffsetYBR-=nNoNailZoneDimension+dSheetDistance;	
			shSheet.setLength(0);
			for(int s = 0; s < sheets.length(); s++)
			{
				Sheet sh = sheets[s];
				Body bdSheet=sh.realBody();
				int nSheetIntersection=bdSheet.hasIntersection(bdHoleBody);
				if(nSheetIntersection==1)
				{
					shSheet.append(sh);
				}
			}										
		}
		else
		{

			Body bdSheetBody=shSheet[0].realBody();
			// Now see if we are too close to an edge.
			//Define lines to check the distance between body and sheet
			Point3d ptHoleBodyCen=bdHoleBody.ptCen();
			Line lnVecX(ptHoleBodyCen,vx);
			Line lnVecY(ptHoleBodyCen,vy);

			//Calculate distance between the points of each of the line intersections with Sheet and Hole
			//Intersect Points with Hole body
			Point3d ptHoleIntersectX[]=bdHoleBody.intersectPoints(lnVecX);
			Point3d ptSheetIntersectX[]=bdSheetBody.intersectPoints(lnVecX);
			int nHoleTooCloseX=0;
			//Check if any of the points are less than required amount
			for(int y=0;y<ptHoleIntersectX.length();y++)
			{
				Point3d ptHoleCurr=ptHoleIntersectX[y];
				for(int z=0;z<ptSheetIntersectX.length();z++)
				{
					Point3d ptSheetCurr=ptSheetIntersectX[z];
					//Calculate distance between points
					double dDifference=abs((ptSheetCurr-ptHoleCurr).length());
					if(dDifference<dSheetDistance) {nHoleTooCloseX=1;}
				}
			}
		
			
			
			//double dSheetTestDistance = dLength + dSheetDistance;
			//if (shSheet.dW()/2 - dXDistance < dSheetTestDistance || (shSheet.dW() - dXDistance) < dSheetTestDistance)
			if(nHoleTooCloseX==1)
			{
				bNoProblem = FALSE;
				if(nTwoPointUL==0 && nAllPointUL==0)
				{
					dSideOffsetXBL-=5;
					dSideOffsetXTL-=5;
					dSideOffsetXTR-=5;
					dSideOffsetXBR-=5;
				}
				if(nTwoPointUL==1 && nAllPointUL==0)
				{
					if (i==0 || i==1) 
					{

							dSideOffsetXBL-=5; dSideOffsetXTL-=5;
					}
					if (i==2 || i==3) 
					{

							dSideOffsetXTR-=5; dSideOffsetXBR-=5;

					}
				}
				if(nAllPointUL==1)
				{
					if(i==0) dSideOffsetXBL-=5;
					if(i==1) dSideOffsetXTL-=5;
					if(i==2) dSideOffsetXTR-=5;
					if(i==3) dSideOffsetXBR-=5;												
				}
			} 
			//Calculate distance between the points of each of the line intersections with Sheet and Hole
			//Intersect Points with Hole body
			Point3d ptHoleIntersectY[]=bdHoleBody.intersectPoints(lnVecY);
			Point3d ptSheetIntersectY[]=bdSheetBody.intersectPoints(lnVecY);
			int nHoleTooCloseY=0;
			//Check if any of the points are less than required amount
			for(int y=0;y<ptHoleIntersectY.length();y++)
			{
				Point3d ptHoleCurr=ptHoleIntersectY[y];
				for(int z=0;z<ptSheetIntersectY.length();z++)
				{
					Point3d ptSheetCurr=ptSheetIntersectY[z];
					//Calculate distance between points
					double dDifference=abs((ptSheetCurr-ptHoleCurr).length());
					if(dDifference<dSheetDistance) {nHoleTooCloseY=1;}
				}
			}
		
//			if (shSheet.dL()/2 - dYDistance < dSheetTestDistance || (shSheet.dL() - dYDistance) < dSheetTestDistance)
			if(nHoleTooCloseY==1)
			{
				bNoProblem = FALSE;
				if(nTwoPointUL==0 && nAllPointUL==0)
				{
					dSideOffsetYBL-=5;
					dSideOffsetYTL-=5;
					dSideOffsetYTR-=5;
					dSideOffsetYBR-=5;
				}
				else
				if(nTwoPointUL==1 && nAllPointUL==0)
				{
					if (i==0 || i==1) 
					{

							dSideOffsetYBL-=5; dSideOffsetYTL-=5;
					}
					if (i==2 || i==3) 
					{

							dSideOffsetYTR-=5; dSideOffsetYBR-=5;
					}
				}
				if(nAllPointUL==1)
				{
					if(i==0) dSideOffsetYBL-=5;
					if(i==1) dSideOffsetYTL-=5;
					if(i==2) dSideOffsetYTR-=5;
					if(i==3) dSideOffsetYBR-=5;												
				}				
				
			}
		} 	
	}
}



// Calculate the new milling positions.
ptBLHole =  ptBL + vx*dSideOffsetXBL+ vy*dSideOffsetYBL;
ptTLHole =  ptTL + vx*dSideOffsetXTL- vy*dSideOffsetYTL;
ptTRHole =  ptTR - vx*dSideOffsetXTR- vy*dSideOffsetYTR;
ptBRHole = ptBR - vx*dSideOffsetXBR+ vy*dSideOffsetYBR;	

ptBLHole.vis();
ptTLHole.vis();
ptTRHole.vis();
ptBRHole.vis();
// Set the new values for the grip points.
_PtG[0] = ptBLHole;
_PtG[1] = ptTLHole;
_PtG[2] = ptTRHole;
_PtG[3] = ptBRHole;
Point3d millingPoints[] = {ptBLHole, ptTLHole, ptTRHole, ptBRHole};
int angleToggle = -1;
for(int i = 0; i < millingPoints.length(); i++){
	PLine line(vz);
	line.addVertex(millingPoints[i]-vx*(dLength/2));
	line.addVertex(millingPoints[i]+vx*(dLength/2));
	CoordSys csRotate;
	csRotate.setToRotation(dAngle*angleToggle, vz, millingPoints[i]);
	line.transformBy(csRotate);
	ElemMill tool(nZoneIndex,line,dDepth,nToolingIndex,nSide,nTurn,nOShoot);
	tool.setVacuum(nVacuum);
	el.addTool(tool);
	angleToggle*=-1;
	
	// Add no nailing zone.
	int nWidth = nNoNailZoneDimension/2;
	PLine noNailLine(millingPoints[i] - vx*nWidth - vy*nWidth,
	                                  millingPoints[i] + vx*nWidth - vy*nWidth,
                                         millingPoints[i] + vx*nWidth + vy*nWidth,
                                         millingPoints[i] - vx*nWidth + vy*nWidth);
	noNailLine.close();
	ElemNoNail noNailZone(nZoneIndex,noNailLine);
	el.addTool(noNailZone);
	
	// Add text
	dp.textHeight(20); // specify textHeight
	dp.draw("Lifting Hole",  millingPoints[i]+_YW*nWidth-_XW*nWidth,_XW,_YW,1,1); // draw a string with center point at pnt2
}
Map mp;
mp.setDouble("dSideOffsetXTL", dSideOffsetXTL, _kNoUnit);
mp.setDouble("dSideOffsetXBL", dSideOffsetXBL, _kNoUnit);
mp.setDouble("dSideOffsetXTR", dSideOffsetXTR, _kNoUnit);
mp.setDouble("dSideOffsetXBR", dSideOffsetXBR, _kNoUnit);
mp.setDouble("dSideOffsetYTL", dSideOffsetYTL, _kNoUnit);
mp.setDouble("dSideOffsetYBL", dSideOffsetYBL, _kNoUnit);
mp.setDouble("dSideOffsetYTR", dSideOffsetYTR, _kNoUnit);
mp.setDouble("dSideOffsetYBR", dSideOffsetYBR, _kNoUnit);	
_Map.setMap("Offsets",mp);

// Draw Element in debug.
if (_bOnDebug){
	GenBeam arGBm[] = el.genBeam();
	Display dpDebug(-1);
	for(int i=0;i<arGBm.length();i++){
		GenBeam gBm = arGBm[i];
		dpDebug.color(gBm.color());
		dpDebug.draw(gBm.realBody());
	}
}



//Create marker for Center of Gravity
if( !el.bIsValid() )return;
Beam bmAll[]=el.beam();
Sheet shAll[]=el.sheet(); 

	////////////////////////////////////////////////////////////////////////

//	Initialize Weight
//Initialize Volume
double dVolume=0;

String sMaterial[]={	"C16",		"C24",		"Versalam",		"Steel", 		"BCI",			"POSI",		"Plywood",		"TR26", 	"Glulam",//Timbers
						"OSB",		"OSB3",	"Weyroc",		"Caberdek",	"Plasterboard", "CHIP18",//Sheets
						"SIP",  // SIPs,
						"TW55"}; // Insulation
//Factor Setup in kg/m3				
int nFactor[]={			486,		486,		550,			1000,			690,			350,			530,			486, 	430,//Timbers
						611,		611,		750,			660,			950, 		660, //Sheets
						50, //SIPs
						32}; //Insulation


	int	nDefaultBmFactor 	=	(U(550)); // if factor not found
	int nDefaultShFactor 	 	 = 	(U(950)); // if factor not found

	////////////////////////////////////////////////////////////////////////

	Point3d ptBodyCen[0];
	double dBodyWeight[0];
	//Beam	
	for (int i=0; i<bmAll.length(); i++) {
		// loop over list items
		Beam Bm = bmAll[i];
		
		String sAssignedMaterial="";
		String sCurrName=Bm.name();
		String sCurrMaterial	=	Bm.material();
		String sCurrGrade		=	Bm.grade();
		String sCurrProf	=	Bm.extrProfile();
		String sCurrBmCode   =	Bm.beamCode();
		int nBeamH=Bm.dH();
		int nBeamW=Bm.dW();
		//Set Material Types depending on beams
		//Timbers
		if (nBeamW<=25) {sAssignedMaterial="Plywood";}
		if (nBeamW>25 && nBeamW<=40) {sAssignedMaterial="C16";}
		if (nBeamW>40 && nBeamW<=44) {sAssignedMaterial="C24";} // check gluelam spec
		if (nBeamW>=45) {sAssignedMaterial="Versalam";}
		int nFoundGlulam=sCurrMaterial.find("Glulam",0);	if(nFoundGlulam!=-1){	sAssignedMaterial="Glulam";	}
		int nFoundCLS=sCurrMaterial.find("CLS",0);	if(nFoundCLS!=-1){	sAssignedMaterial="C16";	}		
		int nFoundC24=sCurrMaterial.find("C24",0);	if(nFoundC24!=-1){	sAssignedMaterial="C24";	}		
		int nFoundParallam=sCurrMaterial.find("C24",0);	if(nFoundParallam!=-1){	sAssignedMaterial="Versalam";	} //Factor not known yet
		int nFoundTimberstrand=sCurrMaterial.find("C24",0);	if(nFoundTimberstrand!=-1){	sAssignedMaterial="Versalam";	} // Factor same as Versalam
		int nFoundVersaLam=sCurrMaterial.find("Versa",0); if(nFoundVersaLam!=-1){	sAssignedMaterial="Versalam";}
		int nFoundTR26=sCurrMaterial.find("TR26",0); if(nFoundTR26!=-1){	sAssignedMaterial="TR26";}
		int nFoundWallplate=sCurrName.find("Wall",0); if(nFoundWallplate!=-1){	sAssignedMaterial="TR26";}
		int nFoundBCI=sCurrProf.find("BCI",0);if(nFoundBCI!=-1){sAssignedMaterial="BCI";}
		int nFoundJJI=sCurrProf.find("JJII",0);if(nFoundJJI!=-1){sAssignedMaterial="C16";}		
		
		//Steel
		if (sCurrName=="Steel") {sAssignedMaterial="Steel";}
		//No material found
		if(sAssignedMaterial==""){sAssignedMaterial="Steel";}
	
	
	//Find factors relating to above material types
	int nFindMaterial=sMaterial.find(sAssignedMaterial);
	int nFoundFactor=0;
	if (nFindMaterial!=-1) {
		nFoundFactor=nFactor[nFindMaterial];
	}
	else {
		nFoundFactor=nDefaultBmFactor ;
	}
	//reportNotice(nBeamW+"x"+nBeamH+"=>"+sAssignedMaterial+"\n");
	double dElVolBm 	= Bm.volume();
	dVolume=dVolume+dElVolBm;
	double dCurrBmWeight=nFoundFactor* dElVolBm /1000000000;	
	//Calculate Centre
	Body bd=Bm.realBody();
	bd.vis();
	Point3d ptCentre=bd.ptCen();
	ptBodyCen.append(ptCentre);
	dBodyWeight.append(dCurrBmWeight);
	}
	
	
	
	////////////////////////////////////////////////////////////////////////
		
//Sheet	
	for (int i=0; i<shAll.length(); i++) {
	    	// loop over list items
	    	Sheet Sh = shAll[i];
		String sAssignedMaterial="";
		String sMaterialSh=Sh.material();
		//Wall Sheets	
		if (sMaterialSh=="TW55")		{sAssignedMaterial="TW55";}
		if (sMaterialSh=="Weyroc")		{sAssignedMaterial="Weyroc";}
		if (sMaterialSh=="Caberdek")		{sAssignedMaterial="Caberdek";}
		if (sMaterialSh=="Plywood")		{sAssignedMaterial="Plywood";}
		if (sMaterialSh=="CHIP18")		{sAssignedMaterial="CHIP18";}
		int nFoundOSB=sMaterialSh.find("OSB", 1); if (nFoundOSB!=-1) {sAssignedMaterial="OSB"; }
		int nFoundPB=sMaterialSh.find("Plasterboard", 0);if (nFoundPB!=-1) {sAssignedMaterial="Plasterboard"; }
		int nFoundCHIP=sMaterialSh.find("CHIP", 0);if (nFoundCHIP!=-1) {sAssignedMaterial="Caberdek"; }
		int nFoundCaberdek=sMaterialSh.find("Caberdek", 0);if (nFoundCaberdek!=-1) {sAssignedMaterial="Caberdek"; }
										
		double dElVolSh 	= Sh.volume();
		dVolume=dVolume+dElVolSh;
		//Find factors relating to above material types
		int nFindMaterial=sMaterial.find(sAssignedMaterial);
		int nFoundFactor=0;
		if (nFindMaterial!=-1) {
			nFoundFactor=nFactor[nFindMaterial];
		}
		else {
			nFoundFactor=nDefaultShFactor ;
		}
		double dCurrShWeight=nFoundFactor* dElVolSh /1000000000;	
		
		Body bd=Sh.realBody();
		bd.vis();
		Point3d ptCentre=bd.ptCen();
		ptBodyCen.append(ptCentre);
		dBodyWeight.append(dCurrShWeight);
	}	

	Point3d ptCentroid;
	//Calculate THE centroid pointof the element
	double dWeights;
	for( int i=0;i<ptBodyCen.length();i++ ){
		if( dWeights == 0 ){
			ptCentroid = ptBodyCen[i];
			dWeights= dBodyWeight[i];
		}
		else{
			Vector3d vec(ptCentroid - ptBodyCen[i]);
			double dFraction =  1 - 1/(dWeights/dBodyWeight[i] +1);
				
			ptCentroid = ptBodyCen[i] + vec * dFraction;
			dWeights= dWeights + dBodyWeight[i];
		}		
	}
	ptCentroid.vis();

	////////////////////////////////////////////////////////////////////////
	
	//Draw
	Vector3d vecXDiag1= vx.rotateBy(U(45),vz);
	Vector3d vecXDiag2= vx.rotateBy(U(-45),vz);
	PLine plHorizontal(ptCentroid+U(100)*vecXDiag1,ptCentroid+U(100)*-vecXDiag1);
	PLine plVertical(ptCentroid+U(100)*vecXDiag2,ptCentroid+U(100)*-vecXDiag2);
	Display dp2(3);
	dp2.elemZone(el,-1,'T');
	dp2.dimStyle("Standard");
	dp2.textHeight(25);
	dp2.draw(plHorizontal);
	dp2.draw(plVertical);
	dp2.draw("C.O.G", ptCentroid+U(100)*vy, vx,vy,0,0,_kDevice);
	



return;






#End
#BeginThumbnail












#End
