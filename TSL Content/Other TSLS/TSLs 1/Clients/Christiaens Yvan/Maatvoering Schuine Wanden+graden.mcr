#Version 8
#BeginDescription
Created by: Anno Sportel (as@hsb-cad.com)
date: 04.06.2008
version 1.3









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2007 by
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 21.12.2007
* version 1.0: Initial version
* date: 21.01.2008
* version 1.1: Use profBrutto(0) instead of plEnvelope
* date: 01.02.2008
* version 1.2: Use all beams to calculate the outline of zone 0
* date: 04.06.2008
* version 1.3: Add smooth factor
*
*/

double dEps = Unit(.1, "mm");

PropDouble dOffset(0, U(300), T("Offset to element"));

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

PropDouble dShrink(1,U(100), T("Smooth factor"));

if(_bOnInsert){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
		
	return;
}

if (_Viewport.length()==0)return; // _Viewport array has some elements
Viewport vp = _Viewport[0];

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Display dp(-1);
double dVpScale = ps2ms.scale();
dp.dimStyle(sDimStyle, dVpScale); // dimstyle was adjusted for display in paper space, sets textHeight

Element el = vp.element();
//ElementWallSF elSF = (ElementWallSF)el;
//if( !elSF.bIsValid() ){
//	return;
//}

//Element coordsys
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

//Used to align dimline
LineSeg lsEl = el.segmentMinMax();
Point3d ptElStart = lsEl.ptStart(); //this is the point on the front of the element, in the lower left corner.
Point3d ptElMid = lsEl.ptMid();
Point3d ptElEnd = lsEl.ptEnd(); //this is the point on the back of the element, in the upper right corner.

//Outline this wall
PLine plEl = el.plOutlineWall();
Point3d arPtPl[] = plEl.vertexPoints(TRUE);

////PLine that describes the element
//PLine plEnv = elSF.plEnvelope();
//Point3d arPtEnvelope[] = plEnv.vertexPoints(FALSE);

Beam arBm[] = el.beam();
PlaneProfile ppElement(el.coordSys());// = el.profBrutto(0);
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	PlaneProfile ppBm = bm.realBody().shadowProfile(Plane(el.ptOrg(), el.vecZ()));
	ppElement.unionWith(ppBm);
}
//ppElement.vis(1);
ppElement.shrink(-dShrink);
//ppElement.vis(2);
ppElement.shrink(dShrink);
ppElement.vis(1);

int arBRingIsOpening[] = ppElement.ringIsOpening();
PLine arPlElement[] = ppElement.allRings();
Point3d arPtEnvelope[0];
for( int i=0;i<arPlElement.length();i++ ){
	if( arBRingIsOpening[i] )continue;
	PLine plEnv = arPlElement[i];
	plEnv.reverse();
	arPtEnvelope.append(plEnv.vertexPoints(TRUE));
}

Point3d arPtVertex[0];
int nNrOfLoops = 0;
if( arPtEnvelope.length() > 3 ){
	for( int i=0;i<arPtEnvelope.length();i++ ){
		Point3d ptOne;
		Point3d ptTwo;
		Point3d ptThree;
		
		if( i == arPtEnvelope.length() - 2 ){
			ptOne = arPtEnvelope[i];
			ptTwo = arPtEnvelope[i+1];
			ptThree = arPtEnvelope[0];
		}
		else if( i == arPtEnvelope.length() - 1 ){
			ptOne = arPtEnvelope[i];
			ptTwo = arPtEnvelope[0];
			ptThree = arPtEnvelope[1];
			i=-1;
		}
		else{
			ptOne = arPtEnvelope[i];
			ptTwo = arPtEnvelope[i+1];
			ptThree = arPtEnvelope[i+2];
		}
				
//		ptOne.vis(1);
//		ptTwo.vis(2);
//		ptThree.vis(3);
	
		if( arPtVertex.length() > 0 ){
			if( (ptTwo - arPtVertex[0]).length() < dEps )break;
		}
	
		//Vectors between points; normalized
		Vector3d vOneTwo = ptTwo - ptOne;
		Vector3d vTwoThree = ptThree - ptTwo;
		if( vOneTwo.length() > dEps && vTwoThree.length() > dEps ){
			vOneTwo.normalize();
			vTwoThree.normalize();
			double dXOneTwo = vx.dotProduct(vOneTwo);
			double dYOneTwo = vy.dotProduct(vOneTwo);
			double dXTwoThree = vx.dotProduct(vTwoThree);
			double dYTwoThree = vy.dotProduct(vTwoThree);
			
			//Check condition
			if( abs(dXOneTwo - dXTwoThree) > dEps || abs(dYOneTwo - dYTwoThree) > dEps ){
				arPtVertex.append(ptTwo);
			}
		}
		
		//Make sure that it doesnt is an infinte loop
		if( nNrOfLoops > 2*arPtEnvelope.length() ){
			reportWarning("\nBreak loop!");
			break;
		}
		nNrOfLoops++;
	}
}
else{
	arPtVertex = arPtEnvelope;
}

if( arPtVertex.length() > 0 ){
	arPtVertex.append(arPtVertex[0]);
}
for( int i=1;i<arPtVertex.length();i++ ){
	Point3d ptPrev = arPtVertex[i-1];
	Point3d ptThis = arPtVertex[i];
	ptPrev.vis(4);
	ptThis.vis(5);
	//Vector that describes the direction
	Vector3d vLnSeg(ptThis - ptPrev);
	double dLength = vLnSeg.length();
	vLnSeg.normalize();
	
	//Length in main directions (vx & vy)
	double dLnSegX = vx.dotProduct(vLnSeg);
	double dLnSegY = vy.dotProduct(vLnSeg);
		
	//Check if it is a valid lineSeg
	if( (abs(dLnSegX) > dEps) && (abs(dLnSegY) > dEps) && ((1 - abs(dLnSegY)) > dEps) ){
		//Angled lnSeg
		LineSeg lnSeg(ptThis, ptPrev);
		
		//Points to dimension
		Point3d arPtDim[] = {ptPrev, ptThis};
		
		//Vector perpendicular to line
		Vector3d vPerp = vz.crossProduct(vLnSeg);
		Point3d ptDim = ptThis + vPerp * dOffset;
		
		//DimLine
		DimLine dimLine(ptDim, vLnSeg, vPerp);
		Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
		dim.setReadDirection(vPerp);
		dim.transformBy(ms2ps);
		
		//Draw dim
		dp.draw(dim);		
		
		//Create pline for angle
		Point3d ptAngle;
		Vector3d vAngle;
		if( vy.dotProduct(vLnSeg) > 0){
			ptAngle = ptPrev + vLnSeg * .25 * dLength;
			vAngle = vLnSeg;
		}
		else{
			ptAngle = ptThis - vLnSeg * .25 * dLength;
			vAngle = -vLnSeg;
		}
		PLine plAngle;
		PLine plArc(vz);
		Vector3d vTxt;
		double dAngle;
		if( vx.dotProduct(vPerp) < 0 ){
			plAngle.addVertex(ptAngle + vx * U(200));
			plArc.addVertex(ptAngle + vx * U(100));
			plArc.addVertex(ptAngle + vAngle * U(100), U(100), _kCCWise);
			
			vTxt = vx + vAngle;
			vTxt.normalize();
			
			dAngle = vx.angleTo(vAngle, vz);
		}
		else{
			plAngle.addVertex(ptAngle - vx * U(200));
			plArc.addVertex(ptAngle - vx * U(100));
			plArc.addVertex(ptAngle + vAngle * U(100), U(100), _kCWise);
			
			vTxt = -vx + vAngle;
			vTxt.normalize();

			dAngle = (-vx).angleTo(vAngle, -vz);
		}
		plAngle.addVertex(ptAngle);
		plAngle.addVertex(ptAngle + vAngle * U(200));
		
		//Draw angle
		plAngle.transformBy(ms2ps);
		dp.draw(plAngle);
		plArc.transformBy(ms2ps);
		dp.draw(plArc);
		
		Point3d ptTxt = ptAngle + vTxt * U(200);
		ptTxt.transformBy(ms2ps);
		String sAngle;
		sAngle.formatUnit(dAngle, 2, 0);
		dp.draw(sAngle + "°", ptTxt, vx, vy, 1, 0, _kDeviceX);
		
		//For debug
		lnSeg.transformBy(ms2ps);
		lnSeg.vis(i);
	}
}

/*
Point3d ptTop = ptElEnd; ptTop.transformBy(ms2ps);
Point3d ptBottom = ptElStart; ptBottom.transformBy(ms2ps);
if( _YW.dotProduct(ptTop - ptBottom) < 0 ){
	Point3d ptTmp = ptTop;
	ptTop = ptBottom;
	ptBottom = ptTmp;
}
Point3d ptDimLine;
if( nAlignment == 0 ){ //Horizontal top
	ptDimLine = ptTop + _YW * dOffset/dVpScale;
}
else{ //Horizontal bottom
	ptDimLine = ptBottom - _YW * dOffset/dVpScale;
}
ptDimLine.transformBy(ps2ms);
Vector3d vxDim = _XW;
Vector3d vyDim = _YW;
vxDim.transformBy(ps2ms);
vyDim.transformBy(ps2ms);

DimLine dimLine(ptDimLine, vxDim, vyDim);
Dim dim(dimLine, arPtDim, "<>", "<>", _kDimPar, _kDimNone);
dim.transformBy(ms2ps);
dp.draw(dim);




#End
#BeginThumbnail




#End
