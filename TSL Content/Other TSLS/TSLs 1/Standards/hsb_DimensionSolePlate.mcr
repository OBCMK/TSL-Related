#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
27.06.2008  -  version 1.0

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
*  hsbSOFT 
*  IRELAND
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT, or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 27.06.2008
* version 1.0: Release Version
*
*/

//String arSCodeExternalWalls[]={"A", "B", "H", "I"}; //Add more External Walls codes as you request


Unit(1,"mm"); // script uses mm

String sArNY[] = {T("No"), T("Yes")};
String sArDimType[] = {T("SolePlate"), T("FloorPlan")};

PropString sDimOption(0, sArDimType, T("Dimension From"), 1);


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

String s = sExternalWalls+ ";";
int nIndex = 0;
int sIndex = 0;
while(sIndex < s.length()-1){
  String sToken = s.token(nIndex);
  nIndex++;
  if(sToken.length()==0){
    sIndex++;
    continue;
  }
  sIndex = s.find(sToken,0);

  arSCodeExternalWalls.append(sToken);
}
/*
for (int i=0; i<10; i++)
{
	String str=sExternalWalls.token(i);
	if (str!="")
	{
		arSCodeExternalWalls.append(str);
	}
}
*/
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
	for (int i=0; i<ptDimTop.length()-1; i++)
	{
		lstPropDouble.setLength(0);
		lstPropDouble.append(dOffsetTop);
		lstPoints.setLength(0);
		lstPoints.append(ptDimTop[i]);
		lstPoints.append(ptDimTop[i+1]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
	}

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
	for (int i=0; i<ptDimBottom.length()-1; i++)
	{
		lstPropDouble.setLength(0);
		lstPropDouble.append(dOffsetBottom);
		lstPoints.setLength(0);
		lstPoints.append(ptDimBottom[i]);
		lstPoints.append(ptDimBottom[i+1]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
	}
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
	for (int i=0; i<ptDimLeft.length()-1; i++)
	{
		lstPropDouble.setLength(0);
		lstPropDouble.append(dOffsetLeft);
		lstPoints.setLength(0);
		lstPoints.append(ptDimLeft[i]);
		lstPoints.append(ptDimLeft[i+1]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
	}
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
	for (int i=0; i<ptDimRight.length()-1; i++)
	{
		lstPropDouble.setLength(0);
		lstPropDouble.append(dOffsetRight);
		lstPoints.setLength(0);
		lstPoints.append(ptDimRight[i]);
		lstPoints.append(ptDimRight[i+1]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mp);
	}
	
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


#End
