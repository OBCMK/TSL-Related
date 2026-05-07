#Version 8
#BeginDescription



















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050310
* Change:  First revision
*
* Revised: Anno Sportel 050329
* Change: Filter bridging based on hsbId.
*
* Revised: Anno Sportel 050329
* Change: Make the distances the dim looks into the element properties.
*
* Revised: Anno Sportel 050331
* Change: Add opening dimensioning
*
*/


Unit(1,"mm"); // script uses mm

PropString sDimStyleOutside(0, _DimStyles, T("Dimension style outside elements"));
PropString sDimStyleInside(1, _DimStyles, T("Dimension style inside elements"));

PropDouble dOffsetFromElementsOnOutside(0, U(500), T("Distance to the outside elements"));
PropDouble dBetweenLines(1, U(300), T("Distance between dimension lines"));

PropDouble dOffsetLeft1 (2, U(200), T("Offset Dimline to Left of internal Wall"));
PropDouble dOffsetRight1 (3, U(200), T("Offset Dimline to Right of internal Wall"));

PropDouble dOffsetTop1 (4, U(200), T("Offset Dimline to Top of internal Wall"));
PropDouble dOffsetBottom1 (5, U(200), T("Offset Dimline to Bottom of internal Wall"));




if (_bOnInsert) {
	PrEntity ssE(T("Please select Soleplates"),Beam());
 	if (ssE.go())
	{
 		Beam ents[0];
 		ents = ssE.beamSet();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Beam bm = (Beam) ents[i];
 			_Beam.append(bm);
 		 }
 	}
	return;
}


//-----------------------------------------------------------------------------------------------------------------------
//                                                 Add selected beams to local array arBm

if (_Beam.length()<1)
{
	eraseInstance();
	return;
}

Beam arBm[0];
arBm.append(_Beam);

Vector3d vx=_XW;
Vector3d vy=_YW;
Vector3d vz=_ZW;

Display dpOutside(-1);
dpOutside.dimStyle(sDimStyleOutside);
Display dpInside(-1);
dpInside.dimStyle(sDimStyleInside);

//-----------------------------------------------------------------------------------------------------------------------
//      Create bodies of beams, project vertexpoints to plane and add those points to an array
Plane pln (arBm[0].ptCen(), _ZW);
PlaneProfile ppPlanView(pln);

PlaneProfile ppAllBeams(pln);

Point3d ptAllVertex[0];

Body bdEl;
for(int i=0;i<arBm.length();i++){
	Beam bm = arBm[i];
	Body bdBm=bm.realBody();
	bdEl.addPart(bdBm);

	PlaneProfile ppBm = bdBm.shadowProfile(pln);
	PLine arPlBm[] = ppBm.allRings();
	int arBIsOpening[] = ppBm.ringIsOpening();
	for(int j=0;j<arPlBm.length();j++){
		PLine pl = arPlBm[j];
		if( !arBIsOpening[j] ){
			ptAllVertex.append(pl.vertexPoints(TRUE));
			ppAllBeams.joinRing(pl, FALSE);
		}
	}
}
ppAllBeams.shrink(-U(10));
ppAllBeams.shrink(U(10));

//ppAllBeams.vis();

PLine arPlAllRooms[] = ppAllBeams.allRings();
int arBIsOpeningRoom[] = ppAllBeams.ringIsOpening();

for(int j=0;j<arPlAllRooms.length();j++){
	PLine pl = arPlAllRooms[j];
	if( arBIsOpeningRoom[j] )
	{
		Point3d ptVertexRoom[0];
		ptVertexRoom.append(pl.vertexPoints(TRUE));
		pl.vis(2);
		Point3d ptCenter;
		ptCenter.setToAverage(ptVertexRoom);
		ptCenter.vis();
		
		Line lnXCen (ptCenter, vx);
		Line lnYCen (ptCenter, vy);
		
		Point3d ptAllHor[0];
		Point3d ptAllVer[0];
		
		ptAllHor.append(ptVertexRoom);
		ptAllVer.append(ptVertexRoom);
		
		ptAllHor=lnXCen.projectPoints(ptAllHor);
		ptAllHor=lnXCen.orderPoints(ptAllHor);
		
		ptAllVer=lnYCen.projectPoints(ptAllVer);
		ptAllVer=lnYCen.orderPoints(ptAllVer);
		
		Line lnLeft (ptAllHor[0], vy);
		Line lnRight (ptAllHor[ptAllHor.length()-1], vy);
		Line lnTop (ptAllVer[ptAllVer.length()-1], vx);
		Line lnBottom (ptAllVer[0], vx);
		
		Point3d ptBL=lnLeft.closestPointTo(lnBottom);ptBL.vis();
		Point3d ptBR=lnRight.closestPointTo(lnBottom);ptBR.vis();
		Point3d ptTL=lnLeft.closestPointTo(lnTop);ptTL.vis();
		Point3d ptTR=lnRight.closestPointTo(lnTop);ptTR.vis();

		//Point3d ptVerticalLeft[]=pl.intersectPoints(Line(ptBL+vx*(dOffsetLeft1), vy));
		//Point3d ptVerticalRigth[]=pl.intersectPoints(Line(ptBR-vx*(dOffsetRight1), vy));
		//Point3d ptHorizontalTop[]=pl.intersectPoints(Line(ptTL-vy*(dOffsetTop1), vx));
		//Point3d ptHorizontalBottom[]=pl.intersectPoints(Line(ptBL+vy*(dOffsetBottom1), vx));
		
		int nShowVer=FALSE;
		int nShowHor=FALSE;

		
		Point3d ptDimTop[0];
		Point3d ptDimBottom[0];
		Point3d ptDimLeft[0];
		Point3d ptDimRight[0];
		
		for (int i=0; i<ptVertexRoom.length(); i++)
		{
			ptVertexRoom[i].vis();
			if (vy.dotProduct(ptVertexRoom[i]-ptCenter)>0)
			{
				ptDimTop.append(ptVertexRoom[i]);
			}
			else
			{
				ptDimBottom.append(ptVertexRoom[i]);
			}
			if (vx.dotProduct(ptVertexRoom[i]-ptCenter)>0)
			{
				ptDimRight.append(ptVertexRoom[i]);
			}
			else
			{
				ptDimLeft.append(ptVertexRoom[i]);
			}
		}
		
		Point3d ptSortTop[0];
		Point3d ptSortBottom[0];
		Point3d ptSortLeft[0];
		Point3d ptSortRight[0];
		
		ptSortTop.append(ptDimTop);
		ptSortBottom.append(ptDimBottom);
		ptSortLeft.append(ptDimLeft);
		ptSortRight.append(ptDimRight);
		
		ptSortTop=lnLeft.projectPoints(ptSortTop);
		ptSortTop=lnLeft.orderPoints(ptSortTop);
		
		ptSortBottom=lnLeft.projectPoints(ptSortBottom);
		ptSortBottom=lnLeft.orderPoints(ptSortBottom);
		
		ptSortLeft=lnTop.projectPoints(ptSortLeft);
		ptSortLeft=lnTop.orderPoints(ptSortLeft);
		
		ptSortRight=lnTop.projectPoints(ptSortRight);
		ptSortRight=lnTop.orderPoints(ptSortRight);
		
	

		Point3d ptDisTop=ptSortTop[0];
		Point3d ptDisBottom=ptSortBottom[ptSortBottom.length()-1];
		Point3d ptDisLeft=ptSortLeft[ptSortLeft.length()-1];
		Point3d ptDisRight=ptSortRight[0];
		
		ptDisTop.vis(3);
		ptDisBottom.vis(3);
		ptDisLeft.vis(3);
		ptDisRight.vis(3);
		
		if (ptDimTop.length()>2)
			ptDisTop=ptDisTop-(vy*(vy.dotProduct(ptDisTop-ptTL)*0.5));
		
		if (ptDimBottom.length()>2)
			ptDisBottom=ptDisBottom-(vy*(vy.dotProduct(ptDisBottom-ptBL)*0.5));
		
		if (ptDimLeft.length()>2)
			ptDisLeft=ptDisLeft-(vx*(vx.dotProduct(ptDisLeft-ptBL)*0.5));
		
		if (ptDimRight.length()>2)
			ptDisRight=ptDisRight-(vx*(vx.dotProduct(ptDisRight-ptBR)*0.5));
		
		ptDisTop=ptDisTop-vy*(dOffsetTop1);
		ptDisBottom=ptDisBottom+vy*(dOffsetBottom1);
		ptDisLeft=ptDisLeft+vx*(dOffsetLeft1);
		ptDisRight=ptDisRight-vx*(dOffsetRight1);
		
		Line lnLeftA (ptDisLeft, vy);
		Line lnRigthA (ptDisRight, vy);
		Line lnTopA (ptDisTop, vx);
		Line lnBottomA (ptDisBottom, vx);
		
		


		ptDimTop=lnTopA.projectPoints(ptDimTop);
		ptDimTop=lnTopA.orderPoints(ptDimTop);

		ptDimBottom=lnBottomA.projectPoints(ptDimBottom);
		ptDimBottom=lnBottomA.orderPoints(ptDimBottom);

		ptDimRight=lnRigthA.projectPoints(ptDimRight);
		ptDimRight=lnRigthA.orderPoints(ptDimRight);

		ptDimLeft=lnLeftA.projectPoints(ptDimLeft);
		ptDimLeft=lnLeftA.orderPoints(ptDimLeft);


		if (ptDimTop.length()>1)
		{
			DimLine dimLine(ptDisTop, vx, vy);
			Dim dim(dimLine, ptDimTop, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);
		}

		if (ptDimTop.length()!=ptDimBottom.length())
			nShowHor=TRUE;
		else
			for (int i=0; i<ptDimTop.length(); i++)
				if (vx.dotProduct(ptDimTop[i]-ptDimBottom[i])>U(1))
					nShowHor=TRUE;

		if (nShowHor)
		{
			DimLine dimLine(ptDisBottom, vx, vy);
			Dim dim(dimLine, ptDimBottom, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);

		}
		
		if (ptDimLeft.length()>1)
		{
			DimLine dimLine(ptDisLeft, vy, -vx);
			Dim dim(dimLine, ptDimLeft, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);
		}
		
		if (ptDimRight.length()!=ptDimLeft.length())
			nShowVer=TRUE;
		else
			for (int i=0; i<ptDimRight.length(); i++)
				if (vy.dotProduct(ptDimRight[i]-ptDimLeft[i])>U(1))
					nShowVer=TRUE;
					
		
		if (nShowVer)
		{
			DimLine dimLine(ptDisRight, vy, -vx);
			Dim dim(dimLine, ptDimRight, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);
		}

		/*
		if (ptVerticalLeft.length()>1)
		{
			DimLine dimLine(ptVerticalLeft[0], vy, -vx);
			Dim dim(dimLine, ptVerticalLeft, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);
		}
		if (ptVerticalRigth.length()!=ptVerticalLeft.length())
			nShowVert=TRUE;
		else
			for (int i=0; i<ptVerticalLeft.length(); i++)
				if (vy.dotProduct(ptVerticalRigth[i]-ptVerticalLeft[i])>U(2))
					nShowVert=TRUE;
		
		if (nShowVert)
		{
			DimLine dimLine(ptVerticalRigth[0], vy, -vx);
			Dim dim(dimLine, ptVerticalRigth, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);

		}
		
		if (ptHorizontalTop.length()>1)
		{
			DimLine dimLine(ptHorizontalTop[0], vx, vy);
			Dim dim(dimLine, ptHorizontalTop, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);
		}
		
		if (ptHorizontalTop.length()!=ptHorizontalBottom.length())
			nShowHor=TRUE;
		else
			for (int i=0; i<ptHorizontalTop.length(); i++)
				if (vx.dotProduct(ptHorizontalTop[i]-ptHorizontalBottom[i])>U(2))
					nShowHor=TRUE;

		if (nShowHor)
		{
			DimLine dimLine(ptHorizontalBottom[0], vx, vy);
			Dim dim(dimLine, ptHorizontalBottom, "<>", "<>", _kDimDelta);
			dpInside.draw(dim);
		}
		*/
	}
}





//bdEl.vis();
_Pt0 = bdEl.ptCen();

PlaneProfile ppEl = bdEl.shadowProfile(pln);
Point3d arPtPl[0];
PLine arPlEl[] = ppEl.allRings();
int arBIsOpening[] = ppEl.ringIsOpening();

for(int j=0;j<arPlEl.length();j++){
	PLine pl = arPlEl[j];
	if( !arBIsOpening[j] ){
		arPtPl.append(pl.vertexPoints(TRUE));
		ppPlanView.joinRing(pl, FALSE);
	}
}


//for (int i=0; i<ptAllVertex.length(); i++)
//{
//	ptAllVertex[i].vis();
//}
ppPlanView.shrink(-U(10));
ppPlanView.shrink(U(15));
ppPlanView.vis(2);


Point3d ptAllToDim[0];
Point3d ptDimTop[0];
Point3d ptDimBottom[0];
Point3d ptDimLeft[0];
Point3d ptDimRight[0];

for (int i=0; i<ptAllVertex.length(); i++)
{
	if (ppPlanView.pointInProfile(ptAllVertex[i])==_kPointOutsideProfile)
	{
		ptAllToDim.append(ptAllVertex[i]);
	}
}

for (int i=0; i<ptAllToDim.length(); i++)
{
	ptAllToDim[i].vis();
	if (vy.dotProduct(ptAllToDim[i]-_Pt0)>0)
	{
		ptDimTop.append(ptAllToDim[i]);
	}
	else
	{
		ptDimBottom.append(ptAllToDim[i]);
	}
	if (vx.dotProduct(ptAllToDim[i]-_Pt0)>0)
	{
		ptDimRight.append(ptAllToDim[i]);
	}
	else
	{
		ptDimLeft.append(ptAllToDim[i]);
	}
}

Line lnXCen (_Pt0, vx);
Line lnYCen (_Pt0, vy);

Point3d ptAllHor[0];
Point3d ptAllVer[0];

ptAllHor.append(ptAllVertex);
ptAllVer.append(ptAllVertex);

ptAllHor=lnXCen.projectPoints(ptAllHor);
ptAllHor=lnXCen.orderPoints(ptAllHor);

ptAllVer=lnYCen.projectPoints(ptAllVer);
ptAllVer=lnYCen.orderPoints(ptAllVer);

Line lnLeft (ptAllHor[0], vy);
Line lnRight (ptAllHor[ptAllHor.length()-1], vy);
Line lnTop (ptAllVer[ptAllVer.length()-1], vx);
Line lnBottom (ptAllVer[0], vx);

Point3d ptBL=lnLeft.closestPointTo(lnBottom);
Point3d ptBR=lnRight.closestPointTo(lnBottom);
Point3d ptTL=lnLeft.closestPointTo(lnTop);
Point3d ptTR=lnRight.closestPointTo(lnTop);

//TOP
double dOffsetTop=dOffsetFromElementsOnOutside;
if( ptDimTop.length() > 1 ){
	Line ln(ptTL + vy * dOffsetTop, vx);
	ptDimTop= ln.projectPoints(ptDimTop);
	ptDimTop= ln.orderPoints(ptDimTop);
	DimLine dimLine(ptTL +vy * dOffsetTop, vx, vy);
	Dim dim(dimLine, ptDimTop, "<>", "<>", _kDimDelta);
	
	dpOutside.draw(dim);
	dOffsetTop += dBetweenLines;
	
	DimLine dimLineTotal(ptTL +vy * dOffsetTop, vx, vy);
	Dim dimTotal(dimLineTotal, ptDimTop[0], ptDimTop[ptDimTop.length()-1], _kDimDelta);
	
	dpOutside.draw(dimTotal);
	dOffsetTop += dBetweenLines;
	
}


//BOTTOM
double dOffsetBottom=dOffsetFromElementsOnOutside;
if( ptDimBottom.length() > 1 ){
	Line ln(ptBL - vy * dOffsetBottom, vx);
	ptDimBottom= ln.projectPoints(ptDimBottom);
	ptDimBottom= ln.orderPoints(ptDimBottom);
	DimLine dimLine(ptBL - vy * dOffsetBottom, vx, vy);
	Dim dim(dimLine, ptDimBottom, "<>", "<>", _kDimDelta);
	
	dpOutside.draw(dim);
	dOffsetBottom += dBetweenLines;
	
	DimLine dimLineTotal(ptBL - vy * dOffsetBottom, vx, vy);
	Dim dimTotal(dimLineTotal, ptDimBottom[0], ptDimBottom[ptDimBottom.length()-1], _kDimDelta);
	
	dpOutside.draw(dimTotal);
	dOffsetBottom += dBetweenLines;
}


//LEFT
double dOffsetLeft=dOffsetFromElementsOnOutside;
if( ptDimLeft.length() > 1 ){
	Line ln(ptBL - vx * dOffsetLeft, vy);
	ptDimLeft= ln.projectPoints(ptDimLeft);
	ptDimLeft= ln.orderPoints(ptDimLeft);
	DimLine dimLine(ptBL - vx * dOffsetLeft, vy, -vx);
	Dim dim(dimLine, ptDimLeft, "<>", "<>", _kDimDelta);
	
	dpOutside.draw(dim);
	dOffsetLeft += dBetweenLines;
	
	DimLine dimLineTotal(ptBL -vx * dOffsetLeft, vy, -vx);
	Dim dimTotal(dimLineTotal, ptDimLeft[0], ptDimLeft[ptDimLeft.length()-1], _kDimDelta);
	
	dpOutside.draw(dimTotal);
	dOffsetLeft += dBetweenLines;
}


//RIGHT
double dOffsetRight=dOffsetFromElementsOnOutside;
if( ptDimRight.length() > 1 ){
	Line ln(ptBR + vx * dOffsetRight, vy);
	ptDimRight= ln.projectPoints(ptDimRight);
	ptDimRight= ln.orderPoints(ptDimRight);
	DimLine dimLine(ptBR + vx * dOffsetRight, vy, -vx);
	Dim dim(dimLine, ptDimRight, "<>", "<>", _kDimDelta);
	
	dpOutside.draw(dim);
	dOffsetRight += dBetweenLines;

	DimLine dimLineTotal(ptBR +vx * dOffsetRight, vy, -vx);
	Dim dimTotal(dimLineTotal, ptDimRight[0], ptDimRight[ptDimRight.length()-1], _kDimDelta);
	
	dpOutside.draw(dimTotal);
	dOffsetRight += dBetweenLines;
}




#End
#BeginThumbnail

#End
