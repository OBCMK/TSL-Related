#Version 8
#BeginDescription
Created by: Alberto Jena (aj@hsb-cad.com)
date: 17.05.2010
version 1.0: Release Version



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
* date: 17.05.2010
* version 1.0: Release Version
*
*/


Unit(1,"mm");
double dEps = U(0.1);

int arNZone[] = { -5, -4, -3, -2, -1, 1, 2, 3, 4, 5};
PropInt nZone(0, arNZone, T("Zone"), 5);


if(_bOnInsert)
{
	if (_kExecuteKey=="")
		showDialogOnce();
}

double dOffsetOpening=0;
double dOffsetTop=0;
double dOffsetSide=0;

double dMinFlushGap=U(2);// This is the minimun thistance between a sheet and a Beam to change the tool index from rebate to cut

//Insert done in script
if(_bOnInsert){

	//Select a set of elements
	PrEntity ssE("\nSelect a set of elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for (int i=0; i<ents.length(); i++) {
			Element el = (Element)ents[i]; // cast the entity to a element    
			_Element.append(el);
		}
	}
	//Check if there are elements selected.
	if(_Element.length() == 0){eraseInstance(); return;}
	
	String strScriptName = scriptName(); // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	
	int lstPropInt[0];
	lstPropInt.append(nZone);
	double lstPropDouble[0];
	
	String lstPropString[0];
	
	for( int e=0;e<_Element.length();e++ )
	{
		Element el=_Element[e];
		TslInst arTslAttached[] = el.tslInst();
		for( int i=0;i<arTslAttached.length();i++ ){
			TslInst tslAttached = arTslAttached[i];
			if( tslAttached.scriptName() == strScriptName ){
				tslAttached.dbErase();
			}
		}
		
		lstElements.setLength(0);
		lstElements.append(el);
		
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints,lstPropInt, lstPropDouble, lstPropString ); // create new instance
	}

	//Return to drawing
	eraseInstance();
	return;
}


//Tool Index
int nToolingIndexRebate=1; //Left, Right, Bottom
int nToolingIndex=2; //All Other Milling

int nSideOpening = _kRight; //Align for the opening
int nSide = _kLeft; //Align for all other millings

//Turn Direction
int nTurnRebate = _kTurnAgainstCourse; //For the Rebate tool, Left, Right, Bottom
int nTurn = _kTurnWithCourse; //Turn for all the other millings

//Overshoot
int nOShoot = _kNo;

//Vacuum
int nVacuum = _kNo;


//Check if there are elements selected.
if(_Element.length() == 0){eraseInstance(); return;}

//Assign selected element to el.
Element el = _Element[0];

if (!el.bIsValid()){eraseInstance(); return;}

//Define a ccordsys of the element.
CoordSys csEl = el.coordSys();
//Define a useful set of vectors.
Vector3d vx = csEl.vecX();//vx.vis(_Pt0,1);
Vector3d vy = csEl.vecY();//vy.vis(_Pt0,3);
Vector3d vz = csEl.vecZ();//vz.vis(_Pt0,150);

//Place _Pt0 in origin of element
_Pt0 = csEl.ptOrg();

double dGapZn = 0;

Plane plnZ(_Pt0, vz);

Beam bmAll[]=el.beam();

if (bmAll.length()<1)
	return;

double dBmWidth=el.dBeamHeight();

Point3d ptAllBm[0];
PlaneProfile ppAllBm (csEl);

for (int i=0; i<bmAll.length(); i++)
{
	PlaneProfile ppBm=bmAll[i].realBody().shadowProfile(plnZ);
	ppBm.transformBy(U(0.01)*vx.rotateBy(i*123.456, vz));
	ppBm.vis(31);
	PLine plOutAllBm[]=ppBm.allRings();
	ppBm.shrink(-U(3));
	ppAllBm.unionWith(ppBm);
	
	if (plOutAllBm.length()>0)
	{
		PLine plOutBm=plOutAllBm[0];
		ptAllBm.append(plOutBm.vertexPoints(TRUE));
	}
}

ppAllBm.vis(32);

Line lnX (_Pt0, vx);
Line lnY (_Pt0, vy);

Point3d ptAllVertBm[0];
ptAllVertBm.append(ptAllBm);
Point3d ptAllHorBm[0];
ptAllHorBm.append(ptAllBm);

ptAllVertBm=lnY.projectPoints(ptAllVertBm);
ptAllVertBm=lnY.orderPoints(ptAllVertBm);

ptAllHorBm=lnX.projectPoints(ptAllHorBm);
ptAllHorBm=lnX.orderPoints(ptAllHorBm);

Point3d ptTopBm=ptAllVertBm[ptAllVertBm.length()-1];
Point3d ptBottomBm=ptAllVertBm[0];
Point3d ptLeftBm=ptAllHorBm[0];
Point3d ptRightBm=ptAllHorBm[ptAllHorBm.length()-1];

Line lnTopBm (ptTopBm, vx);
Line lnBottomBm (ptBottomBm, vx);
Line lnLeftBm (ptLeftBm, vy);
Line lnRightBm (ptRightBm, vy);

Point3d ptTLBm=lnTopBm.closestPointTo(lnLeftBm);
Point3d ptTRBm=lnTopBm.closestPointTo(lnRightBm);
Point3d ptBLBm=lnBottomBm.closestPointTo(lnLeftBm);
Point3d ptBRBm=lnBottomBm.closestPointTo(lnRightBm);

ptTLBm=plnZ.closestPointTo(ptTLBm); //ptTLBm.vis(1);
ptTRBm=plnZ.closestPointTo(ptTRBm); //ptTRBm.vis(2);
ptBLBm=plnZ.closestPointTo(ptBLBm); //ptBLBm.vis(3);
ptBRBm=plnZ.closestPointTo(ptBRBm); //ptBRBm.vis(4);


PLine arPlMill[0];
PLine arPlMillLeft[0];
PLine arPlMillRight[0];
PLine arPlMillTop[0];
PLine arPlMillBottom[0];
PLine arPlMillOpening[0];

Sheet arSh[]=el.sheet(nZone);
if (arSh.length()<1)
{
	eraseInstance();
	return;
}

PlaneProfile ppSh (plnZ);
for(int i = 0; i < arSh.length(); i++)
{
	PlaneProfile ppSheet (csEl);
	ppSheet.joinRing(arSh[i].plEnvelope(), FALSE);
	ppSheet.shrink(-U(5));
	

	ppSh.unionWith (ppSheet);
}
ppSh.shrink(U(5));

LineSeg lsEl= ppSh.extentInDir(vx);
Point3d ptLeft=lsEl.ptStart();
Point3d ptRight=lsEl.ptEnd();
//ppSh.vis(1);


Map mpMill;

if (_bOnElementConstructed)
{
	_Map=Map();
}

if (_Map.hasMap("mpMill"))
{
	mpMill=_Map.getMap("mpMill");
	for( int j=0; j<mpMill.length(); j++ )
	{
		 if (mpMill.keyAt(j)=="plOp")
		{
			arPlMillOpening.append(mpMill.getPLine(j));
		}
	}
}
else
{
	Opening op[]=el.opening();
	for( int j=0; j<op.length(); j++ )
	{
		Opening opSF= (Opening) op[j];
		if (!opSF.bIsValid())
			continue;
		
		//Get the shape of the opening as a poly line
		PLine plOp = opSF.plShape();

		PlaneProfile ppOp (csEl);
		ppOp.joinRing(plOp, FALSE);
		
		ppOp.shrink(U(-5));
		ppOp.shrink(U(5));
		
		PLine plOpAll[]=ppOp.allRings();
		if (plOpAll.length()<=0)
		{
			continue;
		}
		PLine plOpNew=plOpAll[0];
		
		arPlMillOpening.append(plOpNew);
	}
}

_Map=Map();

PlaneProfile ppOp (csEl);
for(int i = 0; i < arPlMillOpening.length(); i++)
{
	PlaneProfile ppOpening (csEl);
	ppOpening.joinRing(arPlMillOpening[i], FALSE);
	ppOpening.shrink(-U(5));
	//ppOpening.shrink(U(5));

	ppOp.unionWith (ppOpening);
}

ppOp.vis(1);

LineSeg lnSegX =ppSh.extentInDir(vx);
//lnSegX.vis();

Point3d ptBL=lnSegX.ptStart(); //ptBL.vis(1);
Point3d ptTR=lnSegX.ptEnd(); //ptTR.vis(1);
Point3d ptTL=lnSegX.ptStart()+ vy * abs(vy.dotProduct(lnSegX.ptStart()-lnSegX.ptEnd())); //ptTL.vis(1);
Point3d ptBR=lnSegX.ptStart()+ vx * abs(vx.dotProduct(lnSegX.ptStart()-lnSegX.ptEnd())); //ptBR.vis(1);

//Depth of the Sheeting
double dDepth = el.zone(nZone).dH();

	//Milling Around the element
	PLine arPlPProf[] = ppSh.allRings();
	int arBPlIsOpening[] = ppSh.ringIsOpening();
		
	if (arPlPProf.length()<=0)
		return;
	
	//LineSeg lsLeft;
	//int nToolLeft;
	//LineSeg lsRight;
	//int nToolRight;
	
	for(int j=0;j<arPlPProf.length();j++)
	{
		if( arBPlIsOpening[j])
			continue;
		
		PLine pl = arPlPProf[j];
		pl.vis(3);
		
		Point3d arPt[0];
		arPt.append( pl.vertexPoints(FALSE) );
		
		for(int k=0;k<(arPt.length());k++){
			if (ppOp.pointInProfile(arPt[k])==_kPointInProfile)
			{
				arPt.removeAt(k);
				k--;
			}
		}
		
		if (arPt.length()<2)
		{
			return;
		}
		
		PLine plNewOnlyOut(vz);
		for(int k=0; k<arPt.length()-1;k++)
			plNewOnlyOut.addVertex(arPt[k]);
		
		plNewOnlyOut.close();
		plNewOnlyOut.vis();
		//plNewOnlyOut.reverse();
		arPt=plNewOnlyOut.vertexPoints(FALSE);
		
		Point3d ptCent;
		ptCent.setToAverage(arPt);
		int nSumPos=0;
		
		//Check if the PLine is clockwise or anti clockwise
		for(int k=0; k<arPt.length()-1;k++)
		{
			Point3d ptThis = arPt[k]; //ptThis.vis(k+1);
			Point3d ptNext = arPt[k+1]; //ptNext.vis(k+2);
			Vector3d vLine = ptNext - ptThis;
			vLine.normalize(); //vLine.vis(ptThis,1);
			
			Vector3d vCentDir(ptCent-ptNext);
			vCentDir.normalize(); //vCentDir.vis(ptThis,1);
			Vector3d vNormalSeg=vLine.crossProduct(vz);
			vNormalSeg.normalize();
			
			if (vNormalSeg.dotProduct(vCentDir)>0) //Clockwise
			{
				nSumPos-=1;
			}
			else //AntiClockWise
			{
				nSumPos+=1;
			}
		}
		
		if (nSumPos>=0)
		{
			//reportNotice("\n Anti Clockwise");
			plNewOnlyOut.reverse();
		}

		plNewOnlyOut.vis();
		
		Point3d ptToMill[0];
		
		//Tool Index
		//int nToolingIndexRebate=1; //Left, Right, Bottom
		//int nToolingIndex=2; //All Other Milling
		
		ptToMill=plNewOnlyOut.vertexPoints(FALSE);
		
		PLine plToMill(vz);
		int nHasToJoint=FALSE;
		
		for(int k=0; k<ptToMill.length()-1; k++)
		{
			LineSeg lsMillThis (ptToMill[k], ptToMill[k+1]);
			
			int nMachineTool=nToolingIndexRebate;
			if (ppAllBm.pointInProfile(lsMillThis.ptStart())==_kPointInProfile || ppAllBm.pointInProfile(lsMillThis.ptEnd())==_kPointInProfile || ppAllBm.pointInProfile(lsMillThis.ptMid())==_kPointInProfile)
				nMachineTool=nToolingIndex;
			
			if (nHasToJoint==FALSE)
			{
				plToMill=PLine(vz);
				plToMill.addVertex(lsMillThis.ptStart());
				plToMill.addVertex(lsMillThis.ptEnd());
			}
			else
			{
				plToMill.addVertex(lsMillThis.ptEnd());
			}
			
			if (k<ptToMill.length()-2)
			{
				int nNextMachineTool=nToolingIndexRebate;
				LineSeg lsMillNext (ptToMill[k+1], ptToMill[k+2]);
				if (ppAllBm.pointInProfile(lsMillNext.ptStart())==_kPointInProfile || ppAllBm.pointInProfile(lsMillNext.ptEnd())==_kPointInProfile || ppAllBm.pointInProfile(lsMillNext.ptMid())==_kPointInProfile)
					nNextMachineTool=nToolingIndex;
				
				if (nMachineTool==nNextMachineTool)
					nHasToJoint=TRUE;
				else
					nHasToJoint=FALSE;
			}
			else
				nHasToJoint=FALSE;
			
			if (nHasToJoint==FALSE)
			{
				ElemMill elemMill(nZone, plToMill, dDepth, nMachineTool, nSide, nTurn, nOShoot);
				elemMill.setVacuum(nVacuum);
				el.addTool(elemMill);
			}
		}
	}
	
int nMaster=FALSE;

if (mpMill.hasInt("nMaster"))
	nMaster=mpMill.getInt("nMaster");


	Map mp;

	for(int j=0; j<arPlMillOpening.length(); j++)
	{
		PLine pl = arPlMillOpening[j];
		pl.setNormal(vz);

		//Point and line over the bottom plate
		Point3d ptReference=ptBLBm+vy*(dBmWidth);
		Line lnTopBottomPlate(ptReference, vx);
		
		//Move all the milling linea of the opening that are crossing the bottom plate to a location over the bottom plate
		Point3d ptVertexOp[]=pl.vertexPoints(TRUE);
		for (int n=0; n<ptVertexOp.length(); n++)
		{
			if (vy.dotProduct(ptVertexOp[n]-ptReference)<0)
			{
				ptVertexOp[n]=lnTopBottomPlate.closestPointTo(ptVertexOp[n]);
				
			}
		}
		PLine plOpNew(vz);
		for (int n=0; n<ptVertexOp.length(); n++)
		{
			ptVertexOp[n]=plnZ.closestPointTo(ptVertexOp[n]);
			plOpNew.addVertex(ptVertexOp[n]);
		}

		plOpNew.close();
		
		
		Point3d arPt[]=plOpNew.vertexPoints(FALSE);

		Point3d ptCent;
		ptCent.setToAverage(arPt);
		int nSumPos=0;
		//Check if the PLine is clockwise or anti clockwise
		for(int k=0; k<arPt.length()-1;k++)
		{
			Point3d ptThis = arPt[k]; //ptThis.vis(k+1);
			Point3d ptNext = arPt[k+1]; //ptNext.vis(k+2);
			Vector3d vLine = ptNext - ptThis;
			vLine.normalize(); vLine.vis(ptThis,1);
			
			Vector3d vCentDir(ptCent-ptNext);
			vCentDir.normalize(); //vCentDir.vis(ptThis,1);
			Vector3d vNormalSeg=vLine.crossProduct(vz);
			vNormalSeg.normalize();
			
			if (vNormalSeg.dotProduct(vCentDir)>0) //Clockwise
			{
				nSumPos-=1;
			}
			else //AntiClockWise
			{
				nSumPos+=1;
			}
		}
		
		if (nSumPos>=0)
		{
			//reportNotice("\n Anti Clockwise");
			plOpNew.reverse();
		}

		plOpNew.vis(1);

		ElemMill millOp(nZone, plOpNew, dDepth, nToolingIndex, nSideOpening, nTurn, nOShoot);
		millOp.setVacuum(nVacuum);
		el.addTool(millOp);

		mp.appendPLine("plOp", plOpNew);
	}

Point3d ptSplitLeft[0];
Point3d ptSplitRight[0];
Point3d ptSplitTop[0];


//Mill between single elements
if (nMaster==FALSE)
{
	PlaneProfile ppBigerEl(csEl);
	ppBigerEl=ppSh;
	ppBigerEl.shrink(-U(2));
	
	PLine elBig[]=ppBigerEl.allRings();
	int nIsOn[]=ppBigerEl.ringIsOpening();
	
	Line lnLeft(ptLeft, vy);
	Line lnRight(ptRight, vy);
	
	if (elBig.length()<=0)
		return;
	
	Point3d ptMillLeft[]=elBig[0].intersectPoints(lnLeft);
	Point3d ptMillRight[]=elBig[0].intersectPoints(lnRight);
	
	ptMillLeft=lnLeft.orderPoints(ptMillLeft, U(1));
	ptMillRight=lnLeft.orderPoints(ptMillRight, U(1));
	
	Point3d ptMillLeftEl[0];
	Point3d ptMillRightEl[0];
	
	//Declare the segments of the milling
	LineSeg lsMillLeft (ptMillLeft[0], ptMillLeft[ptMillLeft.length()-1]);
	ptMillLeftEl.append(lsMillLeft.ptStart());
	ptMillLeftEl.append(lsMillLeft.ptEnd());
	
	LineSeg lsMillRight (ptMillRight[ptMillRight.length()-1], ptMillRight[0]);
	ptMillRightEl.append(lsMillRight.ptStart());
	ptMillRightEl.append(lsMillRight.ptEnd());
	
	//Find the type of tool for that segment
	int nToolLeft=nToolingIndexRebate;
	if (ppAllBm.pointInProfile(lsMillLeft.ptStart())==_kPointInProfile || ppAllBm.pointInProfile(lsMillLeft.ptEnd())==_kPointInProfile || ppAllBm.pointInProfile(lsMillLeft.ptMid())==_kPointInProfile)
		nToolLeft=nToolingIndex;
		
	int nToolRight=nToolingIndexRebate;
	if (ppAllBm.pointInProfile(lsMillRight.ptStart())==_kPointInProfile || ppAllBm.pointInProfile(lsMillRight.ptEnd())==_kPointInProfile || ppAllBm.pointInProfile(lsMillRight.ptMid())==_kPointInProfile)
		nToolRight=nToolingIndex;

	//Export the information for the map, so the milling will be aplied only when it's a master panel
	Map mpMillSideLeft;
	mpMillSideLeft.setPoint3dArray("ptMill", ptMillLeftEl);
	mpMillSideLeft.setInt("nToolIndex", nToolLeft);
	mp.appendMap("mpMillSide", mpMillSideLeft);
	
	Map mpMillSideRight;
	mpMillSideRight.setPoint3dArray("ptMill", ptMillRightEl);
	mpMillSideRight.setInt("nToolIndex", nToolRight);
	mp.appendMap("mpMillSide", mpMillSideRight);
}
else
{
	Point3d ptPrev;
	int nPrevTool=-1;
	
	int nToolArr[0];
	Point3d ptBottomArr[0];
	Point3d ptTopArr[0];
	
	for( int j=0; j<mpMill.length(); j++ )
	{
		String str=mpMill.keyAt(j);
		if (mpMill.keyAt(j)=="mpMillSide")
		{
			Map mpMillSide=mpMill.getMap(j);
			
			Point3d ptArMill[0];
			ptArMill.append(mpMillSide.getPoint3dArray("ptMill"));
			int nTool=mpMillSide.getInt("nToolIndex");
			ptBottomArr.append(ptArMill[0]);
			ptTopArr.append(ptArMill[1]);
			nToolArr.append(nTool);
			mp.appendMap("mpMillSide", mpMillSide);
		}
	}
	for (int i=0; i<ptBottomArr.length()-1; i++)
	{
		for (int j=i+1; j<ptBottomArr.length(); j++)
		{
			if (vx.dotProduct(ptBL-ptBottomArr[i]) > vx.dotProduct(ptBL-ptBottomArr[j]))
			{
				Point3d ptBottomAux=ptBottomArr[i];
				Point3d ptTopAux=ptTopArr[i];
				int nToolAux=nToolArr[i];
				ptBottomArr[i]=ptBottomArr[j];
				ptTopArr[i]=ptTopArr[j];
				nToolArr[i]=nToolArr[j];
				ptBottomArr[j]=ptBottomAux;
				ptTopArr[j]=ptTopAux;
				nToolArr[j]=nToolAux;
			}
		}
	}
	for (int i=0; i<ptBottomArr.length()-1; i++)
	{
		//mp.appendPoint3dArray("ptMillLeft", ptArSplitLeft);
		if (abs(vx.dotProduct(ptTL-ptBottomArr[i]))>U(2) && abs(vx.dotProduct(ptTR-ptBottomArr[i]))>U(2))
		{
			if (nPrevTool!=nToolArr[i] || abs(vx.dotProduct(ptPrev-ptBottomArr[i]))>U(90.05))
			{
				PLine plSplit (vz);
				ptPrev=ptBottomArr[i];
				nPrevTool=nToolArr[i];
				plSplit.addVertex(ptBottomArr[i]);
				plSplit.addVertex(ptTopArr[i]);

				ElemMill elemMill(nZone, plSplit, dDepth, nToolArr[i], nSide, nTurn, nOShoot);
				elemMill.setVacuum(nVacuum);
				el.addTool(elemMill);
			}
			
		}
	}
}


mp.setInt("nZone", nZone);

if (nMaster==TRUE)
	mp.setInt("nMaster", TRUE);
else
	mp.setInt("nMaster", FALSE);

_Map.setMap("mpMill", mp);


assignToElementGroup(el,TRUE,1,'E');




#End
#BeginThumbnail

#End
