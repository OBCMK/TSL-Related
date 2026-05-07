#Version 8
#BeginDescription
Use to Mill around Window and Door Openings
Select an Element and select the zone for Milling
This will also place milling lines on the edges of an element.





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 17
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
* date: 03.06.2008
* version 1.0: Release Version
*
* date: 05.06.2008
* version 1.1: Review the toolindex and order of milling
*
* date: 17.06.2008
* version 1.2: Add Support for Master Panels
*
* date: 17.06.2008
* version 1.3: Fixing the qty of milling lines and points
*
* date: 24.06.2008
* version 1.4: Change the milling on the bottom of a Door to avoid cut the Bottom Plate
*
* date: 07.07.2008
* version 1.5: Return when no beams and change the direction of the opening milling
*
* date: 31.07.2008
* version 1.6: Support for Angle Panels and Create a fix direction for the milling of the openings
*
* date: 1.08.2008
* version 1.8: BugFix
*
* date: 2.10.2008
* version 1.9: Allow different height of elements
*
* date: 3.10.2008
* version 1.10: BugFix
*
* date: 3.10.2008
* version 1.11: 	Change the way that the outline of the element was mill.
*					Add the milling of Poinload in Masterpanels
*					Avoid Duplicated milling lines in the masterpanel when the is a connection of 2 panels
*					Keep interaction with Split Walls TSL
*
* date: 21.04.2009
* version 1.12: 	Redesign the TSL so will apply the milling in a continues way
*					Bugfix with the tool Index
*					Analize the gap between the 2 panels and aply only 1 mill if it's the case.
*
* date: 23.11.2009
* version 1.13: 	Fix the issue with other panel types
*
* date: 23.11.2009
* version 1.14: 	Fix the issue with the name of the base plate
*
* date: 14.05.2010
* version 1.15: 	Fix issue with wall type filters
*
* date: 05.10.2010
* version 1.16: 	Remove 2mm from mill to split the panels
*
* date: 12.10.2010
* version 1.17: 	Remove extra grip points on the milling lines
*/


Unit(1,"mm");
double dEps = U(0.1);

int arNZone[] = { -5, -4, -3, -2, -1, 1, 2, 3, 4, 5};
PropInt nZone(0, arNZone, T("Zone"), 5);

PropString sExternalWalls (1, "AA;AB;AC;AD;AG;BH;BG;DH;EA;EB ", T("Wall Types To Filter"));
sExternalWalls.setDescription("Please set the wall types that you want to be Mill, use ; to insert more than 1");

if(_bOnInsert)
{
	if (_kExecuteKey=="")
		showDialogOnce();
}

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
	//lstPropInt.append(nToolingIndex);
	double lstPropDouble[0];
	
	String lstPropString[0];
	lstPropString.append(sExternalWalls);
	
	for( int e=0;e<_Element.length();e++ ){
		String sCode = _Element[e].code();
		if( arSCodeExternalWalls.find(sCode, -1) == -1 ) continue;
		Element el = _Element[e];
		lstElements.setLength(0);	
		lstElements.append(el);
		
		TslInst arTslAttached[] = el.tslInst();
		for( int i=0;i<arTslAttached.length();i++ ){
			TslInst tslAttached = arTslAttached[i];
			if( tslAttached.scriptName() == strScriptName ){
				tslAttached.dbErase();
			}
		}
		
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
	String str=bmAll[i].name();
	str.trimLeft();
	str.trimRight();
	str.makeUpper();
	if (str=="BASEPLATE" || str=="BASE PLATE")
	{
		dBmWidth=bmAll[i].dD(vy);
	}	
	PlaneProfile ppBm=bmAll[i].realBody().shadowProfile(plnZ);
	ppBm.transformBy(U(0.01)*vx.rotateBy(i*123.456, vz));
	ppBm.vis(31);
	PLine plOutAllBm[]=ppBm.allRings();
	ppBm.shrink(-U(3));
	if (str!="SPLINE")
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
		OpeningSF opSF= (OpeningSF) op[j];
		if (!opSF.bIsValid())
			continue;
		
		//Get the shape of the opening as a poly line
		PLine plOp = opSF.plShape();
		double dOpGapTop=opSF.dGapTop();
		double dOpGapBottom=opSF.dGapBottom();
		double dOpGapSides=opSF.dGapSide();
		PlaneProfile ppOp (csEl);
		ppOp.joinRing(plOp, FALSE);
		
		PlaneProfile ppNew = ppOp;
		ppNew.transformBy(vx*dOpGapSides);
		ppOp.unionWith(ppNew);
		ppNew=ppOp;
		ppNew.transformBy(-vx*dOpGapSides);
		ppOp.unionWith(ppNew);
		ppNew=ppOp;
		ppNew.transformBy(vy*dOpGapTop);
		ppOp.unionWith(ppNew);
		ppNew=ppOp;
		ppNew.transformBy(-vy*dOpGapBottom);
		ppOp.unionWith(ppNew);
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
		
		PLine plOutlineElement(vz);
		Point3d arPtAll[] = plNewOnlyOut.vertexPoints(FALSE);
		if( arPtAll.length() > 2 )
		{
			plOutlineElement.addVertex(arPtAll[0]);
			for (int i=1; i<arPtAll.length()-1; i++)
			{
				//Analyze initial point with last point and next point
				Vector3d v1(arPtAll[i-1] - arPtAll[i]);
				v1.normalize();
				Vector3d v2(arPtAll[i] - arPtAll[i+1]);
				v2.normalize();
			
				if( abs(v1.dotProduct(v2)) <0.99 ) 
				{
					plOutlineElement.addVertex(arPtAll[i]);
				}
			}
		}
		plOutlineElement.close();
		
		plOutlineElement.transformBy(-vz*U(5));

		plOutlineElement.vis(3);
		
		Point3d ptToMill[0];
		
		//Tool Index
		//int nToolingIndexRebate=1; //Left, Right, Bottom
		//int nToolingIndex=2; //All Other Milling
		
		ptToMill=plOutlineElement.vertexPoints(FALSE);
		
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
	ppBigerEl.shrink(-U(3));
	ppBigerEl.shrink(U(3));
	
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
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
,4`%%%%`!1110!__9
`






#End
