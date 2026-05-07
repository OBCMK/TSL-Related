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

//String arSCodeExternalWalls[]={	"A", "B", "H", "I"}; //Add more External Walls codes as you request


Unit(1,"mm"); // script uses mm

String sArNY[] = {T("No"), T("Yes")};
String sArDimType[] = {T("SolePlate"), T("FloorPlan")};

PropString sDimOption(0, sArDimType, T("Dimension Top"), 1);


PropString sDimStyleOutside(1, _DimStyles, T("Dimension style outside elements"));
PropString sDimStyleInside(2, _DimStyles, T("Dimension style inside elements"));

PropDouble dOffsetFromElementsOnOutside(0, U(500), T("Distance to the outside elements"));
PropDouble dBetweenLines(1, U(350), T("Distance between dimension lines"));

PropDouble dOffsetInternal (2, U(250), T("Offset Dimline Internal Wall"));

PropString sDimTop(3, sArNY, T("Dimension Top"), 1);
int bDimTop= sArNY.find(sDimTop,0);

PropString sDimBottom(4, sArNY, T("Dimension Bottom"), 1);
int bDimBottom= sArNY.find(sDimBottom,0);

PropString sDimLeft(5, sArNY, T("Dimension Left"), 1);
int bDimLeft= sArNY.find(sDimLeft,0);

PropString sDimRight(6, sArNY, T("Dimension Right"), 1);
int bDimRight= sArNY.find(sDimRight,0);

//PropString sGrpNm0(7, "House Level", T("House Level group name"));
PropString sGrpNm1(7, "00_GF-Soleplates", T("House Level group name"));
sGrpNm1.setDescription("");
PropString sGrpNm2(8, "GF-Soleplates", T("Floor Level group name"));
sGrpNm2.setDescription("");

PropString sDispRepOp(9, "", T("Show Opening Dim in Disp Rep"));
sDispRepOp.setDescription("");

PropString sExternalWalls (10, "A;B;C;D", T("External Wall Type"));
sExternalWalls.setDescription("Please set the wall types, use ; to insert more than 1");

//String sAngleStud = sCutNPAngleStud.token(1,">");

String arSCodeExternalWalls[0];

for (int i=0; i<10; i++)
{
	String str=sExternalWalls.token(i);
	if (str!="")
	{
		arSCodeExternalWalls.append(str);
	}
}
//PropDouble dOffsetLeft1 (2, U(200), T("Offset Dimline to Left of internal Wall"));
//PropDouble dOffsetRight1 (3, U(200), T("Offset Dimline to Right of internal Wall"));

//PropDouble dOffsetTop1 (4, U(200), T("Offset Dimline to Top of internal Wall"));
//PropDouble dOffsetBottom1 (5, U(200), T("Offset Dimline to Bottom of internal Wall"));

if (_bOnInsert) {
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
}

int bDimOption= sArDimType.find(sDimOption,0);

if (_bOnInsert)
{
	if (bDimOption)//FloorPlan
	{
		PrEntity ssE(T("Please select Elements"),Element());
	 	if (ssE.go())
		{
	 		Element ents[0];
	 		ents = ssE.elementSet();
	 		for (int i = 0; i < ents.length(); i++ )
			{
				ElementWall el = (ElementWall) ents[i];
				if (el.bIsValid())
				{
					_Element.append(el);
				}
	 		}
	 	}
	}
	else
	{
		PrEntity ssE(T("Please select Soleplates"),Beam());
	 	if (ssE.go())
		{
	 		Beam ents[0];
	 		ents = ssE.beamSet();
	 		for (int i = 0; i < ents.length(); i++ )
			{
	 			Beam bm = (Beam) ents[i];
				if (bm.bIsValid())
				{
	 				_Beam.append(bm);
				}
	 		}
	 	}
	}
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
//-----------------------------------------------------------------------------------------------------------------------
//                                                 Add selected beams to local array arBm

if (_Beam.length()<1 && _Element.length()<1)
{
	eraseInstance();
	return;
}

Vector3d vx=_XW;
Vector3d vy=_YW;
Vector3d vz=_ZW;


Display dpOutside(-1);
dpOutside.dimStyle(sDimStyleOutside);
Display dpInside(-1);
dpInside.dimStyle(sDimStyleInside);



/*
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
*/
Point3d ptBase;
if (_Beam.length()>0)
{
	ptBase=_Beam[0].ptCen();
}
else if (_Element.length()>0)
{
	ptBase=_Element[0].ptOrg();

}
Plane pln (ptBase, _ZW);
PlaneProfile ppAllBeams(pln);
Body bdEl;
PlaneProfile ppPlanView(pln);
Point3d ptAllVertex[0];

Opening opAll[0];
int bElements=FALSE;

if (_Beam.length()>0)
{
	Beam arBm[0];
	arBm.append(_Beam);
	for(int i=0;i<arBm.length();i++){
		Beam bm = arBm[i];
		Body bdBm=bm.realBody();
		bdEl.addPart(bdBm);
	
		PlaneProfile ppBm = bdBm.shadowProfile(pln);
		ppBm.shrink(-U(10));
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
}
else if (_Element.length()>0)
{	
	Element elAr[0];
	elAr.append(_Element);
	bElements=TRUE;
	pln=Plane (_Element[0].ptOrg(), _ZW);
	
	for(int i=0;i<_Element.length();i++){
		String sCode = _Element[i].code();
		if( arSCodeExternalWalls.find(sCode) != -1 )
			opAll.append(_Element[i].opening());
		
		Element el = _Element[i];
		PLine plEl=el.plOutlineWall();
		Body bdBm (plEl, _ZW*U(30), 1);
		bdEl.addPart(bdBm);
		
		PlaneProfile ppBm = bdBm.shadowProfile(pln);
		ppBm.shrink(-U(10));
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
}

bdEl.vis();

//-----------------------------------------------------------------------------------------------------------------------
//      Create bodies of beams, project vertexpoints to plane and add those points to an array


ppAllBeams.shrink(-U(100));
ppAllBeams.shrink(U(110));

//ppAllBeams.vis();

PLine arPlAllRooms[] = ppAllBeams.allRings();
int arBIsOpeningRoom[] = ppAllBeams.ringIsOpening();


//Clonning TSL 
TslInst tsl;
String sScriptName = "hsb_DimensionSlave"; // name of the script of the Metal Part
Vector3d vecUcsX = _XW;
Vector3d vecUcsY = _YW;
Entity lstEnts[0];
Beam lstBeams[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];

lstPropString.append(sDimStyleInside);
lstPropString.append(sGrpNm1);
lstPropString.append(sGrpNm2);
lstPropString.append(sDispRepOp);
lstPropDouble.append(dOffsetInternal);

for(int j=0;j<arPlAllRooms.length();j++){
	PLine pl = arPlAllRooms[j];
	if( arBIsOpeningRoom[j] )
	{
		PlaneProfile ppRoom (pl);
		Point3d ptVertexRoom[0];
		ptVertexRoom.append(pl.vertexPoints(FALSE));
		pl.vis(2);
		Point3d ptCenter;
		ptCenter.setToAverage(ptVertexRoom);
		ptCenter.vis();
		
		for (int i=0; i<ptVertexRoom.length()-1; i++)
		{
			LineSeg ls(ptVertexRoom[i], ptVertexRoom[i+1]);
			Point3d ptCenterSeg=ls.ptMid();
			Vector3d vecDirection=ptVertexRoom[i+1]-ptVertexRoom[i];
			vecDirection.normalize();
			vecDirection.vis(ptCenter, i);
			if (vecDirection.dotProduct(_XW)<0)
				vecDirection=-vecDirection;
			
			if (vecDirection.dotProduct(_YW)<-0.2)
				vecDirection=-vecDirection;

			Vector3d vecOffset=vecDirection.crossProduct(_ZW);

			Point3d ptToDim[0];
			ptToDim.append(ptVertexRoom[i]);
			ptToDim.append(ptVertexRoom[i+1]);
			
			Vector3d vecText=vecOffset;
			if (vecText.dotProduct(_YW)<0)
				vecText=-vecText;
			if (vecText.dotProduct(_XW)>0.5)
				vecText=-vecText;
			ptCenterSeg=ptCenterSeg+vecOffset*(U(20));
			ptCenterSeg.vis();
			if ((ppRoom.pointInProfile(ptCenterSeg)==_kPointOutsideProfile))
				vecOffset=-vecOffset;
			//Create the TSL
			lstPoints.setLength(0);
			lstPoints.append(ptToDim);
			
			//vecDirection.vis(ptToDim[0]);
			//vecOffset.vis(ptToDim[0]);
			
			Map mp;
			mp.setVector3d("vx", vecDirection);
			mp.setVector3d("vy", vecOffset);
			mp.setVector3d("vText", vecText);
			mp.setVector3d("vz", _ZW);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

			//DimLine dimLine(ptVertexRoom[i]-vecOffset*(dOffsetInternal), vecDirection, vy);
			//Dim dim(dimLine, ptToDim, "<>", "<>", _kDimDelta);
			//dpInside.draw(dim);
		}
		
		
		/*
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
		*/
		/*OLD COMMENT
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
Point3d ptOpDimTop[0];
Point3d ptOpDimBottom[0];
Point3d ptOpDimLeft[0];
Point3d ptOpDimRight[0];

//Dimension the Openings
ptAllToDim.append(arPtPl);
Point3d ptOpSides[0];
Point3d ptOpTopBottom[0];
for (int i=0 ; i<opAll.length(); i++)
{
	Opening op=opAll[i];
	CoordSys csOp=op.coordSys();
	Vector3d vzOp=csOp.vecZ();
	PLine plOp=op.plShape();
	Point3d ptOpVertex[]=plOp.vertexPoints(TRUE);
	if (abs(_XW.dotProduct(vzOp))>0.95)//side
	{
		ptOpSides.append(ptOpVertex);
	}
	else//Top
	{
		ptOpTopBottom.append(ptOpVertex);
	}
}

for (int i=0; i<ptOpTopBottom.length(); i++)
{
	ptOpTopBottom[i].vis();
	if (vy.dotProduct(ptOpTopBottom[i]-_Pt0)>0)
	{
		ptOpDimTop.append(ptOpTopBottom[i]);
	}
	else
	{
		ptOpDimBottom.append(ptOpTopBottom[i]);
	}
}

for (int i=0; i<ptOpSides.length(); i++)
{
	if (vx.dotProduct(ptOpSides[i]-_Pt0)>0)
	{
		ptOpDimRight.append(ptOpSides[i]);
	}
	else
	{
		ptOpDimLeft.append(ptOpSides[i]);
	}
}


//for (int i=0; i<ptAllVertex.length(); i++)
//{
//	if (ppPlanView.pointInProfile(ptAllVertex[i])==_kPointOutsideProfile)
//	{
//		ptAllToDim.append(ptAllVertex[i]);
//	}
//}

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

//Find the extremes of the elements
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

lstPropString.setLength(0);

lstPropString.append(sDimStyleOutside);
lstPropString.append(sGrpNm1);
lstPropString.append(sGrpNm2);
lstPropString.append(sDispRepOp);


//TOP
double dOffsetTop=dOffsetFromElementsOnOutside;
if( ptDimTop.length() > 1 && bDimTop){
	
	Map mp;
	mp.setVector3d("vx", vx);
	mp.setVector3d("vy", vy);
	mp.setVector3d("vText", vy);
	mp.setVector3d("vz", _ZW);

	//Line ln(ptTL + vy * dOffsetTop, vx);
	Line ln(ptTL, vx);
	
	ptDimTop= ln.projectPoints(ptDimTop);
	ptDimTop= ln.orderPoints(ptDimTop);
	
	ptOpDimTop.append(ptDimTop);
	//ptOpDimTop.append(ptDimTop[0]);
	//ptOpDimTop.append(ptDimTop[ptDimTop.length()-1]);
	
	ptOpDimTop= ln.projectPoints(ptOpDimTop);
	ptOpDimTop= ln.orderPoints(ptOpDimTop);
	
	if (bElements && ptOpDimTop.length()>2)
	{
		//DimLine dimLineOp(ptTL +vy * dOffsetTop, vx, vy);
		//Dim dimOp(dimLineOp, ptOpDimTop, "<>", "<>", _kDimDelta);
		
		//dpOutside.draw(dimOp);
		
		for (int i=0; i<ptOpDimTop.length()-1; i++)
		{
			lstPropDouble.setLength(0);
			lstPropDouble.append(dOffsetTop);
			lstPoints.setLength(0);
			lstPoints.append(ptOpDimTop[i]);
			lstPoints.append(ptOpDimTop[i+1]);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
		}
		
		dOffsetTop += dBetweenLines;
	}
		
	//DimLine dimLine(ptTL +vy * dOffsetTop, vx, vy);
	//Dim dim(dimLine, ptDimTop, "<>", "<>", _kDimDelta);
	
	//dpOutside.draw(dim);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetTop);
	lstPoints.setLength(0);
	lstPoints.append(ptDimTop);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

	dOffsetTop += dBetweenLines;
	
	//DimLine dimLineTotal(ptTL +vy * dOffsetTop, vx, vy);
	//DimLine dimLineTotal(ptTL, vx, vy);
	//Dim dimTotal(dimLineTotal, ptDimTop[0], ptDimTop[ptDimTop.length()-1], _kDimClassic);
	
	//dpOutside.draw(dimTotal);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetTop);
	lstPoints.setLength(0);
	lstPoints.append(ptDimTop[0]);
	lstPoints.append(ptDimTop[ptDimTop.length()-1]);
	
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

	dOffsetTop += dBetweenLines;
	
}


//BOTTOM
double dOffsetBottom=dOffsetFromElementsOnOutside;
if( ptDimBottom.length() > 1 && bDimBottom)
{
	Map mp;
	mp.setVector3d("vx", vx);
	mp.setVector3d("vy", -vy);
	mp.setVector3d("vText", vy);
	mp.setVector3d("vz", _ZW);

	//Line ln(ptBL - vy * dOffsetBottom, vx);
	Line ln(ptBL, vx);
		
	ptDimBottom= ln.projectPoints(ptDimBottom);
	ptDimBottom= ln.orderPoints(ptDimBottom);
	
	ptOpDimBottom.append(ptDimBottom);
	//ptOpDimBottom.append(ptDimBottom[0]);
	//ptOpDimBottom.append(ptDimBottom[ptDimBottom.length()-1]);
	
	ptOpDimBottom= ln.projectPoints(ptOpDimBottom);
	ptOpDimBottom= ln.orderPoints(ptOpDimBottom);
	
	if (bElements && ptOpDimBottom.length()>2)
	{
		//DimLine dimLineOp(ptBL - vy * dOffsetBottom, vx, vy);
		//Dim dimOp(dimLineOp, ptOpDimBottom, "<>", "<>", _kDimDelta);
		
		//dpOutside.draw(dimOp);
		for (int i=0; i<ptOpDimBottom.length()-1; i++)
		{

			lstPropDouble.setLength(0);
			lstPropDouble.append(dOffsetBottom);
			lstPoints.setLength(0);
			lstPoints.append(ptOpDimBottom[i]);
			lstPoints.append(ptOpDimBottom[i+1]);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
		}
		
		dOffsetBottom+= dBetweenLines;
	}
		
	//DimLine dimLine(ptBL - vy * dOffsetBottom, vx, vy);
	//Dim dim(dimLine, ptDimBottom, "<>", "<>", _kDimDelta);
	
	//dpOutside.draw(dim);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetBottom);
	lstPoints.setLength(0);
	lstPoints.append(ptDimBottom);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

	dOffsetBottom += dBetweenLines;
	
	//DimLine dimLineTotal(ptBL - vy * dOffsetBottom, vx, vy);
	//DimLine dimLineTotal(ptBL, vx, vy);
	//Dim dimTotal(dimLineTotal, ptDimBottom[0], ptDimBottom[ptDimBottom.length()-1], _kDimClassic);
	
	//dpOutside.draw(dimTotal);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetBottom);
	lstPoints.setLength(0);
	lstPoints.append(ptDimBottom[0]);
	lstPoints.append(ptDimBottom[ptDimBottom.length()-1]);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

	dOffsetBottom += dBetweenLines;
}


//LEFT
double dOffsetLeft=dOffsetFromElementsOnOutside;
if( ptDimLeft.length() > 1 && bDimLeft)
{
	Map mp;
	mp.setVector3d("vx", vy);
	mp.setVector3d("vy", -vx);
	mp.setVector3d("vText", -vx);
	mp.setVector3d("vz", _ZW);

	//Line ln(ptBL - vx * dOffsetLeft, vy);
	Line ln(ptBL, vy);
	
	ptDimLeft= ln.projectPoints(ptDimLeft);
	ptDimLeft= ln.orderPoints(ptDimLeft);
	
	ptOpDimLeft.append(ptDimLeft);
	//ptOpDimLeft.append(ptDimLeft[0]);
	//ptOpDimLeft.append(ptDimLeft[ptDimLeft.length()-1]);
	
	ptOpDimLeft= ln.projectPoints(ptOpDimLeft);
	ptOpDimLeft= ln.orderPoints(ptOpDimLeft);
	
	if (bElements && ptOpDimLeft.length()>2)
	{
		//DimLine dimLineOp(ptBL - vx * dOffsetLeft, vy, -vx);
		//Dim dimOp(dimLineOp, ptOpDimLeft, "<>", "<>", _kDimDelta);
	
		//dpOutside.draw(dimOp);
		for (int i=0; i<ptOpDimLeft.length()-1; i++)
		{

			lstPropDouble.setLength(0);
			lstPropDouble.append(dOffsetLeft);
			lstPoints.setLength(0);
			lstPoints.append(ptOpDimLeft[i]);
			lstPoints.append(ptOpDimLeft[i+1]);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
		}
		dOffsetLeft+= dBetweenLines;
	}
	
	//DimLine dimLine(ptBL - vx * dOffsetLeft, vy, -vx);
	//Dim dim(dimLine, ptDimLeft, "<>", "<>", _kDimDelta);
	
	//dpOutside.draw(dim);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetLeft);
	lstPoints.setLength(0);
	lstPoints.append(ptDimLeft);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

	dOffsetLeft += dBetweenLines;
	
	//DimLine dimLineTotal(ptBL -vx * dOffsetLeft, vy, -vx);
	//DimLine dimLineTotal(ptBL, vy, -vx);
	//Dim dimTotal(dimLineTotal, ptDimLeft[0], ptDimLeft[ptDimLeft.length()-1], _kDimClassic);
	
	//dpOutside.draw(dimTotal);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetLeft);
	lstPoints.setLength(0);
	lstPoints.append(ptDimLeft[0]);
	lstPoints.append(ptDimLeft[ptDimLeft.length()-1]);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
	
	dOffsetLeft += dBetweenLines;
}


//RIGHT
double dOffsetRight=dOffsetFromElementsOnOutside;
if( ptDimRight.length() > 1 && bDimRight)
{
	Map mp;
	mp.setVector3d("vx", vy);
	mp.setVector3d("vy", vx);
	mp.setVector3d("vText", -vx);
	mp.setVector3d("vz", _ZW);

	//Line ln(ptBR + vx * dOffsetRight, vy);
	Line ln(ptBR, vy);
		
	ptDimRight= ln.projectPoints(ptDimRight);
	ptDimRight= ln.orderPoints(ptDimRight);
	
	ptOpDimRight.append(ptDimRight);
	//ptOpDimRight.append(ptDimRight[0]);
	//ptOpDimRight.append(ptDimRight[ptDimRight.length()-1]);
	
	ptOpDimRight= ln.projectPoints(ptOpDimRight);
	ptOpDimRight= ln.orderPoints(ptOpDimRight);
	
	if (bElements && ptOpDimRight.length()>2)
	{
		for (int i=0; i<ptOpDimRight.length()-1; i++)
		{
			//DimLine dimLineOp(ptBR + vx * dOffsetRight, vy, -vx);
			//Dim dimOp(dimLineOp, ptOpDimRight, "<>", "<>", _kDimDelta);
			
			//dpOutside.draw(dimOp);
			lstPropDouble.setLength(0);
			lstPropDouble.append(dOffsetRight);
			lstPoints.setLength(0);
			lstPoints.append(ptOpDimRight[i]);
			lstPoints.append(ptOpDimRight[i+1]);
			tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
		}
	
		dOffsetRight+= dBetweenLines;
	}
	
	//DimLine dimLine(ptBR + vx * dOffsetRight, vy, -vx);
	//Dim dim(dimLine, ptDimRight, "<>", "<>", _kDimDelta, _kDimNone);
	
	//dpOutside.draw(dim);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetRight);
	lstPoints.setLength(0);
	lstPoints.append(ptDimRight);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

	dOffsetRight += dBetweenLines;

	//DimLine dimLineTotal(ptBR +vx * dOffsetRight, vy, -vx);
	//DimLine dimLineTotal(ptBR, vy, -vx);
	//Dim dimTotal(dimLineTotal, ptDimRight[0], ptDimRight[ptDimRight.length()-1], _kDimClassic);
	
	//dpOutside.draw(dimTotal);
	lstPropDouble.setLength(0);
	lstPropDouble.append(dOffsetRight);
	lstPoints.setLength(0);
	lstPoints.append(ptDimRight[0]);
	lstPoints.append(ptDimRight[ptDimRight.length()-1]);
	tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);

	dOffsetRight += dBetweenLines;
}

eraseInstance();



#End
#BeginThumbnail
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
0*`"BBB@`HHHH`****`/_V8HH
`

#End
