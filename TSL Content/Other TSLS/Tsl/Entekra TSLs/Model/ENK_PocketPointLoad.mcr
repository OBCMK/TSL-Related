#Version 8
#BeginDescription
Creates studs for pockets or point loads over multiple stories.

Modified by: Ronald van Wijngaarden
Date: 22.02.2021 - version 3.2
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 2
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
*
* Create by: Alberto Jena (aj@hsb-cad.com)
* date: 16.06.2011
* version 1.0: Release Version
*
* date: 22.07.2011
* version 2.0: Release Version
*
* date: 29.11.2011
* version 2.1: If only one beam is created then it wont add any module
*
* date: 02.12.2011
* version 2.2: Make the module codes unique in diferent elements
*
* date: 20.01.2012
* version 2.3: Add properties to specify the code of the beams that are created
*
* date: 26.01.2012
* version 2.4: Bugfix when the beam half intersect the bottom plate
*
* date: 30.01.2012
* version 2.5: Add Tolerance to Beams with Code H 3mm if it's one or 5mm if more
*
* date: 11.07.2012
* version 2.7: Add the area of the pocket as a no valid area for the insulation
*
* date: 03.02.2014
* version 2.9: Recalculate Nailing and Frame nailing after this TSL is recalculated. Valid only since version 18.2.26
*
* date: 03.02.2014
* version 2.13: Add Usage value inside of the MapX of the beams created, so other TSL can know that those beams are part of a pointload
*
* date: 18.10.2018
* version 3.0: Changes to ensure that all timbers are defined as Critical Studs
*
* date: 22.02.2021
* version 3.1: Add option to set the height of the pointload stud, add the option to choose the side, and add a display for the pointload studs shadowprofile when element is not generated yet.
*
* date: 22.02.2021
* version 3.2: Draw cross when element is not generated yet
*/


Unit(1,"mm"); // script uses mm

String sArNY[] = {T("No"), T("Yes")};

double dTolerance=U(1);

String sPath= _kPathHsbCompany+"\\Abbund\\Materials.xml";

String sFind=findFile(sPath);

if (sFind=="")
{
	reportNotice("\n Materials not been set, please run hsbMaterial Utility or contact SupportDesk");
	eraseInstance();
	return;
}

Map mp;
mp.readFromXmlFile(sPath);

String sMaterials[0];

if (mp.hasMap("MATERIAL[]"))
{
	Map mpMaterials=mp.getMap("MATERIAL[]");
	for(int i=0; i<mpMaterials.length(); i++)
	{
		Map mpMaterial=mpMaterials.getMap(i);
		if (mpMaterial.getString("MATERIAL")!="DEFAULT")
			sMaterials.append(mpMaterial.getString("MATERIAL"));
	}
}

PropInt nBmQty(0,3,T("Number of beams")); //Valid for pointload, will be calculated for the pocket

PropDouble dBmWidth(0,U(0),T("Timber width, 0=auto"));
PropDouble dBmHeight(7, U(0), T("|Timber height, 0=autofill element|"));

//Placement
String arPlacement[] = {"Front", "Back"};
PropString sBmPlacement(19, arPlacement, T("|Placement|"));

//Alignment
String arSAlign[] = {"Left", "Center", "Right"};
int arNAlign[] = {0, 1, 2};
PropString sAlign(0, arSAlign, T("Alignment"),1);

//Pocket Properties
PropDouble dPocketBaseHeight(4, U(1500), T("Pocket Base Height"));
dPocketBaseHeight.setCategory(T("Pocket Options"));
PropDouble dPocketWidth(5, U(0), T("Pocket Width, 0=none"));
dPocketWidth.setCategory(T("Pocket Options"));
PropDouble dPocketHeight(6, U(250), T("Pocket Height"));
dPocketHeight.setCategory(T("Pocket Options"));

PropDouble dSillWidth(1,U(0),T("Pocket Sill Width, 0=none"));
dSillWidth.setCategory(T("Pocket Options"));
PropDouble dTransomWidth(2,U(0),T("Pocket Transom Width, 0=none"));
dTransomWidth.setCategory(T("Pocket Options"));
PropDouble dTransomGap(3,U(0),T("Transom Top Gap"));
dTransomGap.setCategory(T("Pocket Options"));

PropString sTransferLoad(1, sArNY, T("Transfer Load with Cripples"),0);

PropString sSplitTopPlate(2, sArNY, T("Split Top Plate"),0);

PropString sSplitBottomPlate(3, sArNY, T("Split Bottom Plate"),0);

PropString sCreateModule(5, sArNY, T("Create Beams as Modules"),0);

String sCncCatalogues[]={"None"};
String cncScriptName = "hsbCNC";
String hsbCncCatalogues[] = TslInst().getListOfCatalogNames(cncScriptName);
sCncCatalogues.append(hsbCncCatalogues);
PropString sCncCatalogue(18, sCncCatalogues, T("|Apply cnc tool|"), 0);

PropString sDimStyle(4, _DimStyles, T("Select Dim Style"));


PropString sNameStud (6, "STUD", T("Name Studs"));
sNameStud.setCategory(T("Beam Properties Studs"));
PropString sMaterialStud (7, sMaterials, T("Material Studs"));
sMaterialStud.setCategory(T("Beam Properties Studs"));
PropString sGradeStud (8, "C16", T("Grade Studs"));
sGradeStud.setCategory(T("Beam Properties Studs"));
PropString sCodeStud (15, "", T("Beam Code Studs"),0);
sCodeStud.setCategory(T("Beam Properties Studs"));

PropString sNameSill (9, "SILL", T("Name Pocket Sill"));
sNameSill.setCategory(T("Beam Properties Pocket Sill"));
PropString sMaterialSill (10, sMaterials, T("Material Pocket Sill"));
sMaterialSill.setCategory(T("Beam Properties Pocket Sill")); 
PropString sGradeSill (11, "C16", T("Grade Pocket Sill"));
sGradeSill.setCategory(T("Beam Properties Pocket Sill"));
PropString sCodeSill (16, "", T("Beam Code Sill"),0);
sCodeSill.setCategory(T("Beam Properties Pocket Sill"));

PropString sNameTransom (12, "TRANSOM", T("Name Pocket Transom"));
sNameTransom.setCategory(T("Beam Properties Pocket Transom"));
PropString sMaterialTransom (13, sMaterials, T("Material Pocket Transom"));
sMaterialTransom.setCategory(T("Beam Properties Pocket Transom"));
PropString sGradeTransom (14, "C16", T("Grade Pocket Transom"));
sGradeTransom.setCategory(T("Beam Properties Pocket Transom"));
PropString sCodeTransom (17, "", T("Beam Code Transom"),0);
sCodeTransom.setCategory(T("Beam Properties Pocket Transom"));

PropInt nColor(1, 3, T("Beam Color"));


// Load the values from the catalog
if (_bOnDbCreated || _bOnInsert) setPropValuesFromCatalog(_kExecuteKey);

int nAlign = arNAlign[arSAlign.find(sAlign,1)];
int bTransferLoad = sArNY.find(sTransferLoad,0);
int bTopPlate = sArNY.find(sSplitTopPlate,0);
int bBottomPlate = sArNY.find(sSplitBottomPlate,0);
int bModule = sArNY.find(sCreateModule,0);
int bPlacement = arPlacement.find(sBmPlacement, 0);

if (_bOnInsert) {
	//Getting walls	
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE(T("Please select Elements"),ElementWall());
 	if (ssE.go())
	{
 		Element ents[0];
 		ents = ssE.elementSet();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			ElementWall el = (ElementWall) ents[i];
 			_Element.append(el);
 		 }
 	}

	if(_Element.length()==0){
		eraseInstance();
		return;
	}
	
	PrEntity ssE2(T("Select a beam, enter to pick a point"), Beam());
 	if (ssE2.go())
	{
 		Beam ents[0];
 		ents = ssE2.beamSet();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Beam bm = (Beam) ents[i];
 			_Beam.append(bm);
			_Pt0=bm.ptCen();
			//break;
 		 }
 	}
	
	if(_Beam.length()==0)
	{
		_Pt0=getPoint(T("Pick a reference point to create Pocket/Pointload"));
	}
	
	return;
}	

if (_Element.length() == 0)
{
	reportMessage(T("No selected walls. TSL will be deleted"));
	eraseInstance(); 
	return; 
}

if (_bOnElementListModified && (_Element.length()>1)) // at least 2 items in _Element array
{
	reportMessage("\n"+scriptName()+" bOnElementListModified value: "+_bOnElementListModified);
	// now find closest among these elements, for that project the point into the XY plane of each element
	
	int nIndexWinner = -1;
	double dDistWinner;
	
	for (int e=0; e<_Element.length(); e++)
	{
		Element elE = _Element[e];
		CoordSys csElE = elE.coordSys(_Pt0);
	
		Point3d ptE = csElE.ptOrg(); // project point into XY plane of elE
		PlaneProfile ppEn = PlaneProfile(elE.plEnvelope());
	
		// but if point is not inside the envelope, find the closest point on the envelope
		if (ppEn.pointInProfile(ptE)!=_kPointInProfile) ptE = ppEn.closestPointTo(ptE);
	
		double dDistE = Vector3d(ptE-_Pt0).length();
	
		if (nIndexWinner==-1 || dDistE<=dDistWinner)
		{
			nIndexWinner = e;
			dDistWinner = dDistE;
		}
	}
	
	if (nIndexWinner>0) // the new winner is has not index 0 (or -1)
	{
		Element elNew = _Element[nIndexWinner];
		Element elOld = _Element[0];
		reportMessage("\n"+scriptName()+" moved from "+elOld.number()+ " to "+elNew.number());
		_Element[0] = elNew; // overwrite 0 entry will replace the existing reference to elem0
	}
}

//Sort the elements from top to bottom
//Sorting elements from highest to lowest. Highest wall will set if lateral timbers are needed
for(int i=0;i<_Element.length()-1;i++)
	for(int j=i+1;j<_Element.length();j++)
		if(_Element[i].ptOrg().Z()<_Element[j].ptOrg().Z())
		{
			Element elTmp=_Element[j];
			_Element[j]=_Element[i];
			_Element[i]=elTmp;
		}

//Type 0=pocket 1=pointload
int nType=0;

//Get the vector of one element to use it as reference for the calculation of the area of the poinload
Element elRef = _Element[0];
CoordSys csElRef = elRef.coordSys();
Vector3d vxRef=csElRef.vecX();
Vector3d vyRef=csElRef.vecY();
Vector3d vzRef=csElRef.vecZ();

int bBeamSelected=false;
Body bdBm;
Vector3d vxBody;
Vector3d vyBody;

Plane plnRef(_Pt0, elRef.vecZ());
Plane plnPL(_Pt0, _ZW);
PlaneProfile ppBeamOrg (plnPL);
PlaneProfile ppAllBeams[0];
//double elRefThickness = abs(vzRef.dotProduct(elRef.segmentMinMax().ptStart() - elRef.segmentMinMax().ptEnd()));
double elRefThickness = abs(vzRef.dotProduct(elRef.ptOrg() - elRef.zone(-1).ptOrg()));

if (dBmWidth==0)
{
	if (elRef.dBeamWidth()>elRef.dBeamHeight())
	{
		dBmWidth.set(elRef.dBeamHeight());
	}
	else
	{
		dBmWidth.set(elRef.dBeamWidth());
	}
}

if (dBmHeight==0)
{
	if (elRef.dBeamWidth()>elRef.dBeamHeight())
	{
		dBmHeight.set(elRef.dBeamWidth());
	}
	else
	{
		dBmHeight.set(elRef.dBeamHeight());
	}	
}

Map mpForSubMapX;
mpForSubMapX.setString("Usage", "PointLoad");
Vector3d pointLoadSideVectorZ;
int flagSide;

if (_Beam.length() > 0) //Pocket with beam
{
	bBeamSelected=true;
	PlaneProfile ppBeams;
	Plane pln;
	double dLen;
	
	//Loop all the beams and get the shape to create a body that combine all the beams;
	for(int i=0; i<_Beam.length(); i++)
	{
		Beam bmThis = _Beam[i];
		bdBm=bmThis.envelopeBody(false, true);
		if (i==0)
		{
			pln = Plane (bmThis.ptCen(), bmThis.vecX());
			vxBody=bmThis.vecX();
			dLen=bmThis.solidLength();
			
			Vector3d vzBody=bmThis.vecD(_ZW);
			vyBody=vzBody.crossProduct(vxBody);

			ppBeams=bdBm.getSlice(pln);
		} 
		ppBeams.unionWith(bdBm.getSlice(pln));
		//PlaneProfile ppThisBm(pln);
	}
	
	ppBeams.shrink(-U(10));
	ppBeams.shrink(U(10));
	//ppBeams.vis(1);
	//Set the first ring to be the body for your pocket
	PLine plAllRings[]=ppBeams.allRings();
	//double dPLWidth;
	if (plAllRings.length()>0)
	{
		bdBm=Body(plAllRings[0], vxBody*dLen, 0);
		_Pt0 = bdBm.ptCen();
		//Set the no valid area for the insulation TSL
		PlaneProfile ppThisRing(pln);
		ppThisRing.joinRing(plAllRings[0], false);
		ppThisRing.shrink(-U(30));
		PLine plNoValidArea[]=ppThisRing.allRings();
		_Map.setPLine("noinsulation", plNoValidArea[0]);
	}
	else
	{
		reportNotice("\n"+T("The beam shape couldn't be created"));
	}
	
	ppBeamOrg=bdBm.shadowProfile(plnPL);
	ppAllBeams.append(ppBeamOrg);
}
else //Pocket without beam ot pointload
{
	double dWidthBeams=dBmWidth*nBmQty;
	if (dPocketWidth>U(1))//Pocket
	{
		dWidthBeams=dPocketWidth;
	}
	else//Pointload
	{
		dWidthBeams=dBmWidth*nBmQty;
		nType=1;
	}
	//Create a plan in the first element and project the selected point to that plane
	Line ln (elRef.ptOrg(), elRef.vecX());
	_Pt0=ln.closestPointTo(_Pt0);
	
	//Create a plane profile with the shape size of the pointload	
	Point3d ptLeft=_Pt0-(vxRef*dWidthBeams)*0.5;;
	Point3d ptRight=_Pt0+(vxRef*dWidthBeams)*0.5;
	int nSide=0;
	if (nAlign==0)//Left
	{
		ptLeft.transformBy(-vxRef*(dWidthBeams*0.5));
		ptRight.transformBy(-vxRef*(dWidthBeams*0.5));
		nSide=-1;
	}
	if (nAlign==2)//Right
	{
		ptLeft.transformBy(vxRef*(dWidthBeams*0.5));
		ptRight.transformBy(vxRef*(dWidthBeams*0.5));
		nSide=1;
	}

	//Check placement of beam at front or backside of wall
	flagSide = -1;
	pointLoadSideVectorZ = vzRef;
	if (bPlacement == 1)
	{
		ptLeft.transformBy(-vzRef * elRefThickness);
		ptLeft.vis();
		ptRight.transformBy(-vzRef * elRefThickness);		
		flagSide = 1;
		pointLoadSideVectorZ * - 1;
	}
	if (nType==1)//Pointload
	{
		bdBm=Body(ptLeft, vxRef, vyRef, vzRef, dBmWidth*nBmQty,U(20), dBmHeight, 1, 1, flagSide);
	}
	else//Pocket
	{
		ptLeft.transformBy(vyRef*dPocketBaseHeight);
		ptRight.transformBy(vyRef*dPocketBaseHeight);
		bdBm=Body(ptLeft, vzRef, vyRef, -vxRef, U(500), dPocketHeight, dPocketWidth, 0, 1, -1);
		
		//Set the no valid area for the insulation TSL
		PlaneProfile ppThisRing(plnRef);
		ppThisRing=bdBm.getSlice(plnRef);
		ppThisRing.shrink(-U(30));
		PLine plNoValidArea[]=ppThisRing.allRings();
		if(plNoValidArea.length() > 0)
		{
			_Map.setPLine("noinsulation", plNoValidArea[0]);
		}
	}
	
	int counter[nBmQty];
	Point3d pt0New = _Pt0;
	Point3d ptLeftTemp;
	Point3d ptRightTemp;

	LineSeg ls (ptLeft, (bPlacement != 1) ? ptRight-vzRef*dBmHeight : ptRight+vzRef*dBmHeight);
	PLine plPL(_ZW);
	plPL.createRectangle(ls, vxRef, -vzRef);
	plPL.vis(3);
	ppBeamOrg.joinRing(plPL, false);
	ppAllBeams.append(ppBeamOrg);
}

double dSideTolerance=U(2);
double dPLWidth;

//Remove
Beam bmCreated[0];

for (int i=0; i<_Map.length(); i++)
{
	if(_Map.hasEntity("bm"+i))
	{
		Entity ent = _Map.getEntity("bm"+i);
		ent.dbErase();
	}
}

for(int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	
	CoordSys csEl = el.coordSys();
	Vector3d vx=csEl.vecX();
	Vector3d vy=csEl.vecY();
	Vector3d vz=csEl.vecZ();

	Display dp(1);
	dp.elemZone(el, 10, 'I');
	
	//Calculate the profile from top
	PlaneProfile ppEl(el.plOutlineWall());
	
	PlaneProfile ppDraw[0];
	PlaneProfile ppDrawPointLoad[0];
	
	double dBmW=el.dBeamWidth();
	double dBmH=el.dBeamHeight();

	if (dBmW > dBmH)
	{
		dBmW = el.dBeamHeight();
		dBmH = el.dBeamWidth();
		
		if (dBmHeight != 0)
		{
			dBmH = dBmHeight;
		}
	}
	
	//Get all the beam and calculate which ones can not be delete
	Beam bmAll[]=el.beam();
	if (bmAll.length() == 0)
	{
		for (int i = 0; i < ppAllBeams.length(); i++)
		{
			LineSeg ls = ppAllBeams[i].extentInDir(vz);
			PLine plDraw(_ZW);
			plDraw.createRectangle(ls, vx, vz);
			Point3d edgePoints[] = plDraw.vertexPoints(false);
			PLine plX1 (edgePoints[0], edgePoints[2]);
			PLine plX2 (edgePoints[1], edgePoints[3]);
			
			dp.draw(plDraw);
			dp.draw(plX1);
			dp.draw(plX2);
		}
		continue;
	}
	Sheet shZone1[]=el.sheet(1);
	Sheet shZone6[]=el.sheet(-1);
	
	Point3d ptExtremeSheets[0];
	//Zone1
	for(int i=0; i<shZone1.length(); i++)
	{
		PlaneProfile ppSh=shZone1[i].profShape();
		ptExtremeSheets.append(ppSh.getGripVertexPoints());
	}
	//Zone -1
	for(int i=0; i<shZone6.length(); i++)
	{
		PlaneProfile ppSh=shZone6[i].profShape();
		ptExtremeSheets.append(ppSh.getGripVertexPoints());
	}

	Plane plnY(el.ptOrg(), vy);
	Plane plnZ(el.ptOrg(), vz);
	
	Beam bmVer[]= vx.filterBeamsPerpendicularSort(bmAll);
	Beam bmFix[0];
	Beam bmTopPlate[0];
	Beam bmBottomPlate[0];
	Beam bmCripples[0];
	Beam bmBlocking[0];
	Beam bmToCheckDeletion[0];
	
	PlaneProfile ppTopPlate(plnZ);
	PlaneProfile ppBottomPlate(plnZ);
	
	
	//Check if there is any beam required to notch, indicated by Beamcode H in Token Position 0
	Beam bmWithTool[0];
		
	for(int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		int nBmType=bm.type();
		if (nBmType==_kSFTopPlate || nBmType==_kSFAngledTPLeft || nBmType==_kSFAngledTPRight || nBmType==_kSFVeryTopPlate) 
		{
			Body bd=bm.envelopeBody(false, true);
			bmTopPlate.append(bm);
			PlaneProfile ppAux=bd.shadowProfile(plnZ);
			ppTopPlate.unionWith(ppAux);
		}
		else if (nBmType==_kSFBottomPlate)
		{
			Body bd=bm.realBody();
			bmBottomPlate.append(bm);
			PlaneProfile ppAux=bd.shadowProfile(plnZ);
			ppBottomPlate.unionWith(ppAux);
		}
		else if (nBmType== _kSFSupportingBeam)
		{
			Body bd=bm.realBody();
			bmCripples.append(bm);
		}
		else if (nBmType== _kSFBlocking)
		{
			bmBlocking.append(bm);
		}
		
		//Check if there is any beam required to notch, indicated by Beamcode H in Token Position 0
		if (bm.beamCode().token(0)=="H")
		{
			bmWithTool.append(bm);
		}
	}
	

	PlaneProfile ppFix(plnY);
	PlaneProfile ppFixFront(plnZ);
	
	for(int i=0; i<bmVer.length(); i++)
	{
		Beam bm=bmVer[i];
		Point3d ptBmCen=bm.ptCen();
		int nEdge=false;
		int nBmType=bm.type();
		String sModule=bm.module();
		for(int j=0; j<ptExtremeSheets.length(); j++)
		{
			if (abs(vx.dotProduct(ptBmCen-ptExtremeSheets[j])) < ((bm.dD(vx)*0.5)+U(2)))
			{
				nEdge=true;
				break;
			}
		}
		if (nEdge || sModule!="" || nBmType==_kSFStudRight || nBmType==_kSFStudLeft) 
		{
			bmFix.append(bm);
			Body bd=bm.realBody();
			PlaneProfile ppAux=bd.shadowProfile(plnY);
			PlaneProfile ppAux2=bd.shadowProfile(plnZ);
			ppFix.unionWith(ppAux);
			ppFixFront.unionWith(ppAux2);
		}
		else
		{
			bmToCheckDeletion.append(bm);
		}
	}
	
	ppFix.intersectWith(ppEl);
	ppFix.shrink(-U(1));
	//ppFix.vis(2);
	//Create a plane profile array with the size  of all the modules that are openings and the supporting beams around
	Opening opAll[]=el.opening();
	
	PlaneProfile ppAllOpenings[0];
	PlaneProfile ppCrippleLeft[0];
	PlaneProfile ppCrippleRight[0];
	OpeningSF opSorted[0];
	Point3d ptCenterOp[0];
	for (int o=0; o<opAll.length(); o++)
	{
		OpeningSF op= (OpeningSF) opAll[o];
		if (!op.bIsValid()) continue;
		
		PLine plOp=op.plShape();
		Point3d ptOpCen;
		ptOpCen.setToAverage(plOp.vertexPoints(true));
		ptCenterOp.append(ptOpCen);
		Point3d ptLengthOp[]=plOp.intersectPoints(ptOpCen, vx);
		Point3d ptOpLeft=ptLengthOp[0];
		Point3d ptOpRight=ptLengthOp[ptLengthOp.length()-1];
		ptOpLeft=ptOpLeft-vx*(op.dGapSide()+((op.numBeamsSupport())*dBmW));
		ptOpRight=ptOpRight+vx*(op.dGapSide()+((op.numBeamsSupportRight())*dBmW));
		PLine plOpPlan(vy);
		plOpPlan.createRectangle(LineSeg(ptOpLeft+vz*U(300)-vx*(op.numBeamsNoSupport()*dBmW), ptOpRight-vz*U(300)+vx*(op.numBeamsNoSupport()*dBmW)), vx, -vz);
		PlaneProfile ppOpPlan(plOpPlan);
		ppOpPlan.intersectWith(ppEl);
		ppAllOpenings.append(ppOpPlan);
		//Cripple Left
		PLine plOpCrippleL(vy);
		plOpCrippleL.createRectangle(LineSeg(ptOpLeft+vz*U(100), ptOpLeft-vz*U(100)+vx*(dBmW*op.numBeamsSupport())), vx, -vz);
		PlaneProfile ppOpCrippleL(plOpCrippleL);
		ppOpCrippleL.intersectWith(ppEl);
		ppOpCrippleL.shrink(U(0.5));
		ppCrippleLeft.append(ppOpCrippleL);
		//Cripple Right
		PLine plOpCrippleR(vy);
		plOpCrippleR.createRectangle(LineSeg(ptOpRight+vz*U(100), ptOpRight-vz*U(100)-vx*(dBmW*op.numBeamsSupportRight())), vx, -vz);
		PlaneProfile ppOpCrippleR(plOpCrippleR);
		ppOpCrippleR.intersectWith(ppEl);
		ppOpCrippleR.shrink(U(0.5));
		ppCrippleRight.append(ppOpCrippleR);
		
		opSorted.append(op);
		//nCrippleLeft.append(op.numBeamsSupport());
		//nCrippleRight.append(op.numBeamsSupportRight());
	}
	
	PlaneProfile ppNewAreas[0];
	int nRemoveAtIndex[0];
	int pointLoad = true;
	
	for (int n=0; n<ppAllBeams.length(); n++)
	{
		Beam bmCreatedThisWall[0];
		
		PlaneProfile ppBeam=ppAllBeams[n];
//		ppBeam.vis(n);
		
		int nNewAlign=0;
		
		//Calculate the profile from top
		//PLine plEl=el.plOutlineWall();
		PlaneProfile ppEl(el.plOutlineWall());
		//ppEl.joinRing(plEl, false);
		ppEl.intersectWith(ppBeam);
		
		Point3d ptBmCen = bdBm.ptCen();
		Vector3d vBeamDir=el.ptOrg()-ptBmCen;
		vBeamDir.normalize();
		
		Point3d ptSideBeam=el.ptOrg();
		if (vBeamDir.dotProduct(vz)>0)
		{
			ptSideBeam=ptSideBeam-vz*dBmH;
		}
		
		PlaneProfile ppElFront=el.profNetto(0);
		ppElFront.subtractProfile(ppBottomPlate);
		
		
		PlaneProfile ppBmElevation=el.profNetto(0);
		Plane plnZ(ptSideBeam, vz);
		Plane plnFront(el.ptOrg(), vz);
		Plane plnBack(el.zone(-1).ptOrg(), vz);
		
		PlaneProfile ppBeamFront(plnZ);
	
		if (nType==0)//Pocket
		{
			ppBeamFront=bdBm.getSlice(plnZ);
		}
		
		//Define if it's a pocket or a pointload	
		//Type 0=pocket 1=pointload
		int nTypeThisWall=1;
		ppBmElevation.intersectWith(ppBeamFront);
		
		if (nType==0 && (ppBmElevation.area()/U(1)*U(1))>U(5))
		{
			nTypeThisWall=0;
			pointLoad = false;
		}
		
		double dTolerance=0;
		if (nTypeThisWall==0)
			dTolerance=dSideTolerance;
		
		LineSeg lsPL=ppEl.extentInDir(vx);
		lsPL.vis();
		LineSeg lsNew(lsPL.ptStart()-vx*dTolerance, lsPL.ptEnd()+vx*dTolerance);
	

	
		//Plane profile with the shape of the pocket
		PLine plAux(vy);
		plAux.createRectangle(lsNew, vx, vz);
		
		//Planeprofile with the size of the pocket or pointload
		PlaneProfile ppPLPlan(plAux);
		ppPLPlan.intersectWith(ppEl);
		
		//Check if there is any interference with the openings
		int nDrawX=false;
		Opening opInter[0];
		for (int o=0; o<ppAllOpenings.length(); o++)
		{
			PlaneProfile ppOp=ppAllOpenings[o];
			double dOriginalArea=(ppPLPlan.area()/U(1)*U(1));
			ppOp.intersectWith(ppPLPlan);
			//ppOp.vis(3);
			double dNewArea=(ppOp.area()/U(1)*U(1));
			if ( dNewArea > U(5))
			{
				if (abs(dNewArea-dOriginalArea)<U(2))//If all over the opening so thansfer both cripples
				{
					ppNewAreas.append(ppCrippleLeft[o]);
					ppNewAreas.append(ppCrippleRight[o]);
					opInter.append(opSorted[o]);
					nRemoveAtIndex.append(n);
					ppAllBeams.removeAt(n);
					nDrawX=true;
				}
				else //it's only over one side of the opening and not fully so only transfer the area that is needed
				{
					ppPLPlan.subtractProfile(ppAllOpenings[o]);
					if (vx.dotProduct(lsNew.ptMid()-ptCenterOp[o])<0)
					{
						PlaneProfile ppNewArea=ppPLPlan;
						ppNewArea.unionWith(ppCrippleLeft[o]);
						ppNewArea.shrink(-U(5));
						ppNewArea.shrink(U(5));
						ppNewAreas.append(ppNewArea);
						nNewAlign=-1;
						//reportNotice("\nLeft");
					}
					else
					{
						PlaneProfile ppNewArea=ppPLPlan;
						ppNewArea.unionWith(ppCrippleRight[o]);
						ppNewArea.shrink(-U(5+dBmW));
						ppNewArea.shrink(U(5+dBmW));
						ppNewAreas.append(ppNewArea);
						nNewAlign=1;
						//reportNotice("\nRight");
					}
				}
			}
		}
		
		int nRemoveBeams=false;
		
		//Check if the pointload have interference with the existing beams
		double dPLArea=ppPLPlan.area()/U(1)*U(1);
		PlaneProfile ppInterference=ppFix;
		ppInterference.intersectWith(ppPLPlan);
		ppInterference.vis(4);
		if ((ppInterference.area()/U(1)*U(1))>U(10))
		{
			//ppInterference.shrink(-U(1));
			PlaneProfile ppAux=ppPLPlan;
			ppAux.subtractProfile(ppInterference);
			//ppAux.vis(2);
			if (ppAux.numRings()>1)
			{
				nRemoveBeams=true;
			}
			else
			{
				ppPLPlan.subtractProfile(ppInterference);
				ppPLPlan.shrink(-U(1));
				LineSeg lsInter=ppInterference.extentInDir(vx);
				//lsInter.vis(2);
				LineSeg lsPLAux=ppPLPlan.extentInDir(vx);
				if (vx.dotProduct(lsPLAux.ptMid()-lsInter.ptMid())<0)
				{
					nNewAlign=-1;
				}
				else
				{
					nNewAlign=1;
				}
			}
		}

		
		LineSeg lsValidArea=ppPLPlan.extentInDir(vx);
		//Width of the pointload
		dPLWidth=abs(vx.dotProduct(lsValidArea.ptStart()-lsValidArea.ptEnd()));
		
		int nNumberBm=ceil((dPLWidth-U(1))/dBmWidth);//AJ
	
		ppPLPlan.vis(3);
		
		
		if (nDrawX)
		{
			///clone the TSL to draw the X		
			//Insert the TSL again for each Element
			TslInst tsl;
			String sScriptName = "hsb_DrawXonWindow"; // name of the script
			Vector3d vecUcsX = _XW;
			Vector3d vecUcsY = _YW;
			Entity lstEnts[0];
			Beam lstBeams[0];
			Point3d lstPoints[0];
			int lstPropInt[0];
			String lstPropString[0];
			double lstPropDouble[0];
			lstPropString.append(sDimStyle);
			
			for (int o=0; o<opInter.length(); o++)
			{
				lstEnts.setLength(0);
				lstEnts.append(opInter[o]);
				tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
			}
		}
		else
		{
			ppDraw.append(ppPLPlan);
			//Beams Creation
			if (nTypeThisWall==0)//Pocket
			{
				LineSeg lsBmFront=ppBmElevation.extentInDir(vx);
				LineSeg lsVer=ppBmElevation.extentInDir(vy);
				lsVer.vis();
				lsBmFront.vis(2);
				Point3d ptBelowBm=lsVer.ptStart();
				Point3d ptTopBm=lsVer.ptEnd();
				
				if ( dSillWidth>0 )
					ptBelowBm=ptBelowBm-vy*dSillWidth;
					
				if ( dTransomWidth>0 )
					ptTopBm=ptTopBm+vy*(dTransomWidth+dTransomGap);

				LineSeg ls=ppPLPlan.extentInDir(vx);
				Point3d ptToCreate;
				//Point3d ptLeftPocket;
				//Point3d ptRightPocket;
				if (nNewAlign==-1)
				{
					ptToCreate=ls.ptEnd();
//					ptLeftPocket=ls.ptStart();
//					ptRightPocket=ptToCreate;
				}
				if (nNewAlign==1)
				{
					ptToCreate=ls.ptStart();
//					ptLeftPocket=ptToCreate;
//					ptRightPocket=ls.ptEnd();
				}
				if (nNewAlign==0)
				{
					ptToCreate=ls.ptMid();

					if(nNumberBm < nBmQty)
					{
						nNumberBm=nBmQty;
					}
					
					double dDistToMove=(nNumberBm*0.5)*dBmWidth;//AJ
					ptToCreate=ptToCreate-vx*dDistToMove;
					nNewAlign=1;
					//ptLeftPocket=ptToCreate;
					//ptRightPocket=ls.ptEnd();
				}
				ptToCreate=plnFront.closestPointTo(ptToCreate);
				ptToCreate.vis();
				
				Line lnMidPocket (ptToCreate, vy);
				ptBelowBm=lnMidPocket.closestPointTo(ptBelowBm);
				ptTopBm=lnMidPocket.closestPointTo(ptTopBm);
				
				Point3d ptLeftPocket=ptToCreate;
				Point3d ptRightPocket=ptToCreate;
				
				Line lnBelowPocket (ptBelowBm, vx);
				Line lnTopPocket (ptTopBm, vx);
				
				ptLeftPocket=lnBelowPocket.closestPointTo(ptLeftPocket);
				ptRightPocket=lnBelowPocket.closestPointTo(ptRightPocket);

				Point3d ptLeftPocketUp=lnTopPocket.closestPointTo(ptLeftPocket);
				Point3d ptRightPocketUp=lnTopPocket.closestPointTo(ptRightPocket);
				
				ptRightPocket=ptRightPocket+vx*(nNewAlign*dBmWidth*nNumberBm);//AJ
				ptRightPocketUp=ptRightPocketUp+vx*(nNewAlign*dBmWidth*nNumberBm);//AJ
				
				if (vx.dotProduct(ptLeftPocket-ptRightPocket)>0)
				{
					Point3d ptAux1=ptLeftPocket;
					ptLeftPocket=ptRightPocket;
					ptRightPocket=ptAux1;
					
					Point3d ptAux2=ptLeftPocketUp;
					ptLeftPocketUp=ptRightPocketUp;
					ptRightPocketUp=ptAux2;
				}
				
				ptLeftPocketUp.vis();
				ptRightPocketUp.vis();
				ptLeftPocket.vis();
				ptRightPocket.vis();

				if(sCncCatalogues.find(sCncCatalogue,0) > 0)
				{
					if(_Map.hasEntity("Cnc"))
					{
						Entity ent = _Map.getEntity("Cnc");
						if(ent.bIsValid())
						{
							ent.dbErase();
						}
					}
				
					PLine plPocket;
					plPocket.createRectangle(LineSeg(ptLeftPocketUp, ptRightPocket),vx,vy);
		
					Vector3d vecUcsX(1,0,0);
					Vector3d vecUcsY(0,1,0);
					Beam lstBeams[0];
					Entity lstEntities[0];
					lstEntities.append(_Element[0]);
					
					Point3d lstPoints[0];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];
					TslInst tsl;
					Map mapTsl;
					mapTsl.setPLine("plCNC", plPocket);
					tsl.dbCreate(cncScriptName, vecUcsX,vecUcsY,lstBeams, lstEntities, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
					tsl.setPropValuesFromCatalog(sCncCatalogue);

					
					_Map.setEntity("Cnc", tsl);
				}
			
				//Check if there is any existing beam that needs to be split with the pointload beam
				PlaneProfile ppAuxA=ppBmElevation;
				ppAuxA.intersectWith(ppFixFront);
				if (ppAuxA.area()/U(1)*U(1) > U(2)*U(2))
				{
					Beam bmToAppend[0];
					LineSeg lsFullPocket(ptBelowBm, ptTopBm);
					double dCutLength=abs(vy.dotProduct(ptBelowBm-ptTopBm));
					Point3d ptCut=lsFullPocket.ptMid();
					for (int b=0; b<bmFix.length(); b++)
					{
						Beam bm=bmFix[b];
						Body bd=bm.realBody();
						
						PlaneProfile ppBm=bd.shadowProfile(plnZ);
						ppBm.intersectWith(ppBmElevation);
						if (ppBm.area()/U(1)*U(1) > U(2)*U(2))
						{
							ppBm=bd.shadowProfile(plnZ);
							ppBm.shrink(U(3));
							ppBm.subtractProfile(ppBmElevation);
							if (ppBm.numRings()>1)
							{
								Beam bmNew=bm.dbSplit(ptCut, ptCut);
								BeamCut bc(ptCut, vx, vy, vz, U(500),dCutLength, U(500), 0, 0, 0);
								bm.addToolStatic(bc);
								bmNew.addToolStatic(bc);
								bmToAppend.append(bmNew);
							}
							else
							{
								BeamCut bc(ptCut, vx, vy, vz, U(500), dCutLength, U(500), 0, 0, 0);
								bm.addToolStatic(bc);
							}
						}
					}
					bmFix.append(bmToAppend);
				}
				
				
				Cut ctBelowPocket (ptBelowBm, vy);
				//Vertical supporting Beams
				if (ppElFront.pointInProfile(ptBelowBm) == _kPointInProfile)
				{
					for( int b=0; b<nNumberBm; b++)
					{
						//ptRightPocket=ptRightPocket+vx*(nNewAlign*dBmW);
						//ptRightPocketUp=ptRightPocketUp+vx*(nNewAlign*dBmW);
						
						Beam bmNew;
						bmNew.dbCreate(ptToCreate+vy*U(200), vy, vx, -vz, U(50), dBmWidth, dBmH, 0, nNewAlign, 1);
						bmCreated.append(bmNew);
						bmCreatedThisWall.append(bmNew);
						ptToCreate=ptToCreate+vx*(nNewAlign*dBmWidth);//AJ
	
						//Beam bmNew;
						//bmNew=bm.dbCopy();
						bmNew.setName(sNameStud);
						bmNew.setMaterial(sMaterialStud);
						bmNew.setGrade(sGradeStud);
						bmNew.setBeamCode(sCodeStud+";");
						bmNew.setType(_kPost);
						bmNew.setSubMapX("UsageMap", mpForSubMapX);
						bmNew.setHsbId("114");
						
						bmNew.setColor(nColor);
						bmNew.assignToElementGroup(el, true, 0, 'Z');
						
						//bmNew.transformBy(vx*vx.dotProduct(ptNewBmCenter-bmNew.ptCen()));
						
						Beam bmAux2[0];
						bmAux2=Beam().filterBeamsHalfLineIntersectSort(bmBottomPlate, bmNew.ptCen(), -vy);
						if (bmAux2.length()>0)
							bmNew.stretchStaticTo(bmAux2[0], true);
						
						//bmNew.realBody().vis();
						
						bmNew.addToolStatic(ctBelowPocket, _kStretchOnInsert); 
					}
				}
				
				//Left KingBeam
				Point3d ptLeftKing=ptLeftPocket-vx*(dBmWidth*0.5);//AJ
				Point3d ptLeftKingUp=ptLeftPocketUp-vx*(dBmWidth*0.5);//AJ
				if ((ppElFront.pointInProfile(ptLeftKing) == _kPointInProfile || ppElFront.pointInProfile(ptLeftKingUp) == _kPointInProfile) && ppFixFront.pointInProfile(ptLeftKing) == _kPointOutsideProfile)
				{
					Beam bmNew;
					bmNew.dbCreate(ptLeftKing, vy, vx, -vz, U(50), dBmWidth, dBmH, 0, 0, 1);//AJ
					bmCreated.append(bmNew);
					bmCreatedThisWall.append(bmNew);
				
					bmNew.setName(sNameStud);
					bmNew.setMaterial(sMaterialStud);
					bmNew.setGrade(sGradeStud);
					bmNew.setBeamCode(sCodeStud+";");
					bmNew.setType(_kPost);
					bmNew.setSubMapX("UsageMap", mpForSubMapX);
					bmNew.setHsbId("114");
					bmNew.setColor(nColor);
					bmNew.assignToElementGroup(el, true, 0, 'Z');
					
					Beam bmAux1[0];
					bmAux1=Beam().filterBeamsHalfLineIntersectSort(bmTopPlate, bmNew.ptCen(), vy);
					if (bmAux1.length()>0)
						bmNew.stretchStaticTo(bmAux1[0], true);
					
					Beam bmAux2[0];
					bmAux2=Beam().filterBeamsHalfLineIntersectSort(bmBottomPlate, bmNew.ptCen(), -vy);
					if (bmAux2.length()>0)
						bmNew.stretchStaticTo(bmAux2[0], true);
					
					//bmNew.realBody().vis();
				}
				
				//Right KingBeam
				Point3d ptRightKing=ptRightPocket+vx*(dBmWidth*0.5);//AJ
				Point3d ptRightKingUp=ptRightPocketUp+vx*(dBmWidth*0.5);//AJ
				if ((ppElFront.pointInProfile(ptRightKing) == _kPointInProfile ||  ppElFront.pointInProfile(ptRightKingUp) == _kPointInProfile) && ppFixFront.pointInProfile(ptRightKing) == _kPointOutsideProfile)
				{
					Beam bmNew;
					bmNew.dbCreate(ptRightKing, vy, vx, -vz, U(50), dBmWidth, dBmH, 0, 0, 1);//AJ
					bmCreated.append(bmNew);
					bmCreatedThisWall.append(bmNew);
				
					bmNew.setName(sNameStud);
					bmNew.setMaterial(sMaterialStud);
					bmNew.setGrade(sGradeStud);
					bmNew.setBeamCode(sCodeStud+";");
					bmNew.setType(_kPost);
					bmNew.setHsbId("114");
					bmNew.setSubMapX("UsageMap", mpForSubMapX);
					bmNew.setColor(nColor);
					bmNew.assignToElementGroup(el, true, 0, 'Z');
					
					Beam bmAux1[0];
					bmAux1=Beam().filterBeamsHalfLineIntersectSort(bmTopPlate, bmNew.ptCen(), vy);
					if (bmAux1.length()>0)
						bmNew.stretchStaticTo(bmAux1[0], true);
					
					Beam bmAux2[0];
					bmAux2=Beam().filterBeamsHalfLineIntersectSort(bmBottomPlate, bmNew.ptCen(), -vy);
					if (bmAux2.length()>0)
						bmNew.stretchStaticTo(bmAux2[0], true);
					
					//bmNew.realBody().vis();
				}				
				
				//Sill Beam
				Point3d ptLeftSill=ptLeftPocket;
				Point3d ptRightSill=ptRightPocket;
				double dAx1=vx.dotProduct(ptLeftSill-lsBmFront.ptStart());
				double dAx2=vx.dotProduct(ptRightSill-lsBmFront.ptEnd());
				if (vx.dotProduct(ptLeftSill-lsBmFront.ptStart())>U(3))
				{
					ptLeftSill=lsBmFront.ptStart();
					ptLeftSill=lnBelowPocket.closestPointTo(ptLeftSill);
				}
				if (vx.dotProduct(ptRightSill-lsBmFront.ptEnd())<U(3))
				{
					ptRightSill=lsBmFront.ptEnd();
					ptRightSill=lnBelowPocket.closestPointTo(ptRightSill);
				}
				double dPocketLength=abs(vx.dotProduct(ptLeftSill-ptRightSill));
				Point3d ptSill=LineSeg(ptLeftSill,ptRightSill).ptMid();
				if ( (dSillWidth>1 && dPocketLength>1) && ppElFront.pointInProfile(ptSill) == _kPointInProfile)
				{
					Beam bmSill;
					bmSill.dbCreate(ptSill, vx, vy, vz, dPocketLength, dSillWidth, dBmH, 0, 1, -1);
					bmSill.setName(sNameSill);
					bmSill.setMaterial(sMaterialSill);
					bmSill.setGrade(sGradeSill);
					bmSill.setBeamCode(sCodeSill+";");
					bmSill.setType(_kSill);
					bmSill.setSubMapX("UsageMap", mpForSubMapX);
					bmSill.setColor(nColor);
					bmSill.assignToElementGroup(el, true, 0, 'Z');
					
					bmCreated.append(bmSill);
					bmCreatedThisWall.append(bmSill);
				}
				
				//Transom
				Point3d ptLeftTransom=ptLeftPocketUp;
				Point3d ptRightTransom=ptRightPocketUp;
				if (vx.dotProduct(ptLeftTransom-lsBmFront.ptStart())>U(3))
				{
					ptLeftTransom=lsBmFront.ptStart();
					ptLeftTransom=lnTopPocket.closestPointTo(ptLeftTransom);
				}
				if (vx.dotProduct(ptRightTransom-lsBmFront.ptEnd())<U(3))
				{
					ptRightTransom=lsBmFront.ptEnd();
					ptRightTransom=lnTopPocket.closestPointTo(ptRightTransom);
				}
				double dPocketLengthUp=abs(vx.dotProduct(ptLeftTransom-ptRightTransom));
				Point3d ptTransom=LineSeg(ptLeftTransom, ptRightTransom).ptMid();
				if ( (dTransomWidth>1 && dPocketLengthUp>1) && ppElFront.pointInProfile(ptTransom) == _kPointInProfile)
				{
					Beam bmTransom;
					bmTransom.dbCreate(ptTransom, vx, vy, vz, dPocketLengthUp, dTransomWidth, dBmH, 0, -1, -1);
					bmTransom.setName(sNameTransom);
					bmTransom.setMaterial(sMaterialTransom);
					bmTransom.setGrade(sGradeTransom);
					bmTransom.setColor(nColor);
					bmTransom.setBeamCode(sCodeTransom+";");
					bmTransom.setType(_kSFTransom);
					bmTransom.assignToElementGroup(el, true, 0, 'Z');
					bmTransom.setSubMapX("UsageMap", mpForSubMapX);

					
					bmCreated.append(bmTransom);
					bmCreatedThisWall.append(bmTransom);
				}
				
				//Split Top Plate
				if (bTopPlate)
				{

					double dCutLength=abs(vx.dotProduct(ptLeftPocket-ptRightPocket));
					Point3d ptCut=LineSeg(ptLeftPocket,ptRightPocket).ptMid();
					LineSeg lsTool (ptLeftPocket, ptRightPocket+vy*U(1000));
					PLine plTool(vy);
					plTool.createRectangle(lsTool, vx, vy);
					PlaneProfile ppTool(plTool);ppTool.vis(3);
					
					PlaneProfile ppAux=ppBmElevation;
					ppAux.intersectWith(ppTopPlate);
					if (ppAux.area()/U(1)*U(1) > U(5))
					{
						for (int b=0; b<bmTopPlate.length(); b++)
						{
							Beam bm=bmTopPlate[b];
							Body bd=bm.realBody();
							
							ptCut=Line(ptCut, vy).closestPointTo(Line(bm.ptCen(), bm.vecX()));
							ptCut.vis();
							
							PlaneProfile ppTP=bd.shadowProfile(plnZ);
							ppTP.intersectWith(ppTool);
							if (ppTP.area()/U(1)*U(1) > U(2)*U(2))
							{
								ppTP=bd.shadowProfile(plnZ);
								ppTP.subtractProfile(ppTool);
								if (ppTP.numRings()>1)
								{
									Point3d ptSplitLeft=Line(ptLeftPocket, vy).closestPointTo(Line(bm.ptCen(), bm.vecX()));
									Point3d ptSplitRight=Line(ptRightPocket, vy).closestPointTo(Line(bm.ptCen(), bm.vecX()));
									//bm.dbSplit(ptSplitRight, ptSplitLeft );
									Beam bmNew=bm.dbSplit(ptCut, ptCut);
									BeamCut bc(ptCut, vx, vy, vz, dCutLength, U(500), U(500), 0, 0, 0);
									bm.addToolStatic(bc);
									bmNew.addToolStatic(bc);
									//Check If the Result Beams are too small and intersect the original beam
									PlaneProfile ppBm1=bm.realBody().shadowProfile(plnZ);
									PlaneProfile ppBm2=bmNew.realBody().shadowProfile(plnZ);
									ppBm1.intersectWith(ppBmElevation);
									ppBm2.intersectWith(ppBmElevation);
									if (ppBm1.area()/U(1)*U(1) > U(2)*U(2))
									{
										bm.dbErase();
									}
									if (ppBm2.area()/U(1)*U(1) > U(2)*U(2))
									{
										bmNew.dbErase();
									}
								}
								else
								{
									BeamCut bc(ptCut, vx, vy, vz, dCutLength, U(500), U(500), 0, 0, 0);
									bm.addToolStatic(bc);
								}
							}
							
						}
					}
				}
				
				//Split Bottom Plate
				if (bBottomPlate)
				{
					double dCutLength=abs(vx.dotProduct(ptLeftPocket-ptRightPocket));
					Point3d ptCut=LineSeg(ptLeftPocket,ptRightPocket).ptMid();
					LineSeg lsTool (ptLeftPocket-vy*U(500), ptRightPocket+vy*U(1000));
					PLine plTool(vy);
					plTool.createRectangle(lsTool, vx, vy);
					PlaneProfile ppTool(plTool);ppTool.vis(3);
					
					PlaneProfile ppAux=ppBmElevation;
					ppAux.intersectWith(ppBottomPlate);
					if (ppAux.area()/U(1)*U(1) > U(5))
					{
						for (int b=0; b<bmBottomPlate.length(); b++)
						{
							Beam bm=bmBottomPlate[b];
							Body bd=bm.realBody();
							PlaneProfile ppTP=bd.shadowProfile(plnZ);
							ppTP.intersectWith(ppTool);
							if (ppTP.area()/U(1)*U(1) > U(5))
							{
								ppTP=bd.shadowProfile(plnZ);
								ppTP.subtractProfile(ppTool);
								if (ppTP.numRings()>1)
								{
									Point3d ptSplitLeft=Line(ptLeftPocket, vy).closestPointTo(Line(bm.ptCen(), bm.vecX()));
									Point3d ptSplitRight=Line(ptRightPocket, vy).closestPointTo(Line(bm.ptCen(), bm.vecX()));
									bm.dbSplit(ptSplitRight, ptSplitLeft );
								}
								else
								{
									BeamCut bc(ptCut, vx, vy, vz, dCutLength, U(500), U(500), 0, 1, 0);
									bm.addToolStatic(bc);
								}
							}
						}
					}
				}
			}
			else//Pointload
			{
				ppPLPlan.vis();
				
				LineSeg ls=ppPLPlan.extentInDir(vx);
				Point3d ptToCreate;
				if (nNewAlign==-1)
					ptToCreate=ls.ptEnd();
				if (nNewAlign==1)
					ptToCreate=ls.ptStart();
				if (nNewAlign==0)
				{
					ptToCreate=ls.ptMid();
					double dDistToMove=(nNumberBm*0.5)*dBmWidth;//AJ
					ptToCreate=ptToCreate-vx*dDistToMove;
					nNewAlign=1;
				}
				
				ptToCreate= (bPlacement != 1) ? plnFront.closestPointTo(ptToCreate) : plnBack.closestPointTo(ptToCreate);
				ptToCreate.vis();
				for( int b=0; b<nNumberBm; b++)
				{
					Beam bmNew;
					bmNew.dbCreate(ptToCreate+vy*U(300), vy, vx, pointLoadSideVectorZ, U(50), dBmWidth, dBmHeight, 0, nNewAlign, flagSide);//AJ
					bmNew.setName(sNameStud);
					bmNew.setMaterial(sMaterialStud);
					bmNew.setGrade(sGradeStud);
					bmNew.setBeamCode(sCodeStud+";");
					bmNew.setType(_kPost);
					bmNew.setHsbId("114");
					bmNew.setSubMapX("UsageMap", mpForSubMapX);
					bmCreated.append(bmNew);
					bmCreatedThisWall.append(bmNew);
					ptToCreate=ptToCreate+vx*(nNewAlign*dBmWidth);//AJ
					
					bmNew.setColor(nColor);
					bmNew.assignToElementGroup(el, true, 0, 'Z');
					
					PlaneProfile ppNewBeam = bmNew.realBody().shadowProfile(Plane (el.ptOrg(), vyRef));
					ppDrawPointLoad.append(ppNewBeam);
					//bmNew.transformBy(vx*vx.dotProduct(ptNewBmCenter-bmNew.ptCen()));
					
					Beam bmAux1[0];
					bmAux1=Beam().filterBeamsHalfLineIntersectSort(bmTopPlate, bmNew.ptCen(), vy);
					if (bmAux1.length()>0)
						bmNew.stretchStaticTo(bmAux1[0], true);
					
					Beam bmAux2[0];
					bmAux2=Beam().filterBeamsHalfLineIntersectSort(bmBottomPlate, bmNew.ptCen(), -vy);
					if (bmAux2.length()>0)
						bmNew.stretchStaticTo(bmAux2[0], true);
					
					//bmNew.realBody().vis();
				}
			}
		}
		
		PlaneProfile ppThisPLFront (plnZ);
		for (int i=0; i<bmCreatedThisWall.length(); i++)
		{
			PlaneProfile ppThisBm=bmCreatedThisWall[i].realBody().shadowProfile(plnZ);
			ppThisBm.shrink(-U(5));
			ppThisPLFront.unionWith(ppThisBm);
				
		}
		ppThisPLFront.shrink(U(5));
		//ppThisPLFront.vis(1);
		
		LineSeg lsLR=ppThisPLFront.extentInDir(vx);
		
		Point3d ptL=lsLR.ptStart();ptL.vis(1);
		Point3d ptR=lsLR.ptEnd();ptR.vis(2);
		Point3d ptM=lsLR.ptMid();
		
		//Check if a module Information should be set to the beams
		PlaneProfile ppAuxModule=ppThisPLFront;
		ppAuxModule.shrink(-U(2));
		String sModule="";
		int nColorMod=-1;
		for (int b=0; b<bmVer.length(); b++)
		{
			Beam bm=bmVer[b];
			Body bd=bm.realBody();
			
			PlaneProfile ppBm=bd.shadowProfile(plnZ);
			ppBm.intersectWith(ppAuxModule);
			if (ppBm.area()/U(1)*U(1) > U(2)*U(2))
			{
				if(bm.module() != "" )
				{
					sModule=bm.module();
					nColorMod=bm.color();
					break;
				}
			}
		}
		if (bModule)
		{
			if (sModule=="")
			{
				sModule=_ThisInst.handle()+el.handle();
			}
			for (int i=0; i<bmCreatedThisWall.length(); i++)
			{
				if (bmCreatedThisWall.length()>1)
				{
					bmCreatedThisWall[i].setModule(sModule);
					bmCreatedThisWall[i].setColor(nColorMod);
				}
			}
		}
		
		
		//Remove the fix beams in case they are completely over the pointload
		if (nRemoveBeams)
		{
			//Erase the vertical beams that have interference with the element
			for (int i=0; i<bmFix.length(); i++)
			{
				Beam bm=bmFix[i];
				PlaneProfile ppThisBm=bm.realBody().shadowProfile(plnZ);
				ppThisBm.intersectWith(ppThisPLFront);
				if (ppThisBm.area()/U(1)*U(1) > U(2)*U(2))
				{
					bm.dbErase();
				}
			}
		}
		//Check interference with beams that can be removed
		for (int i=0; i<bmToCheckDeletion.length(); i++)
		{
			Beam bm=bmToCheckDeletion[i];
			PlaneProfile ppThisBm=bm.realBody().shadowProfile(plnZ);
			ppThisBm.intersectWith(ppThisPLFront);
			if (ppThisBm.area()/U(1)*U(1) > U(2)*U(2))
			{
				bm.dbErase();
			}
		}
		
		//Plane profile with the shape of the pocket
		LineSeg lsAllPL=ppThisPLFront.extentInDir(vx);
		PLine plAllAux(vz);
		plAllAux.createRectangle(lsAllPL, vx, vy);
		
		//Planeprofile with the size of the pocket or pointload
		PlaneProfile ppAllPLFront(plAllAux);
		//ppAllPLFront.intersectWith(ppEl);
		ppAllPLFront.vis(1);
		//Check Interference with Blocking
		for (int i=0; i<bmBlocking.length(); i++)
		{
			Beam bm=bmBlocking[i];
			PlaneProfile ppBlocking=bm.realBody().shadowProfile(plnZ);
			double dBlockingArea=ppBlocking.area()/U(1)*U(1);
			PlaneProfile ppThisBlocking=ppBlocking;
			ppBlocking.intersectWith(ppAllPLFront);
			if (ppBlocking.area()/U(1)*U(1) > U(2)*U(2))
			{
				//reportNotice("\nBlocking");
				if (dBlockingArea-ppBlocking.area()/U(1)*U(1) < U(3)*U(3))//Its almost fully cover by the pointload
				{
					//reportNotice("\nErase");
					bm.dbErase();
				}
				ppThisBlocking.subtractProfile(ppAllPLFront);
				ppThisBlocking.vis(2);
				if (ppThisBlocking.numRings()==1)//It's partially cover
				{
					
					Point3d ptRef=LineSeg(ppThisBlocking.extentInDir(vx)).ptMid();ptRef.vis(3);
					Plane plnCut;
					if (vx.dotProduct(ptL-ptRef)<0)
					{
						plnCut=Plane(ptR, vx);
					}
					else
					{
						plnCut=Plane(ptL, -vx);
					}
					
					Cut ctBlock(plnCut, ptRef, -1);
					bm.addToolStatic(ctBlock, _kStretchOnInsert);
					//reportNotice("\nOne Ring");
				}
				else if(ppThisBlocking.numRings()==2)
				{
					if (bm.vecX().dotProduct(vx)>0)
						bm.dbSplit(ptR, ptL);
					else
						bm.dbSplit(ptL, ptR);
					//reportNotice("\nSplit");
				}
			}
		}
		
		//Check if there is any beam required to notch, indicated by Beamcode H in Token Position 0
		
		//Collect the number of headers that are in the panel
		double dExtraOffset=U(3);
		Point3d ptAllCenters[0];
		for (int i=0; i<bmWithTool.length(); i++)
		{
			ptAllCenters.append(bmWithTool[i].ptCen());
		}
		
		if(ptAllCenters.length()>0)
		{
			Line ln1(ptAllCenters[0], vz);
			ptAllCenters=ln1.projectPoints(ptAllCenters);
			ptAllCenters=ln1.orderPoints(ptAllCenters, U(2));
			if (ptAllCenters.length()==1)
			{
				dExtraOffset=U(3);
			}
			else
			{
				dExtraOffset=U(5);
			}
		}
		
		for (int i=0; i<bmWithTool.length(); i++)
		{
			Beam bm=bmWithTool[i];
			Body bdCut=bm.realBody();
		
			Point3d ptShiftedCentre=bm.ptCen()+(U(5)*bm.vecY())+(U(5)*bm.vecZ());
			BeamCut bmCut(ptShiftedCentre, bm.vecX(), bm.vecY(), bm.vecZ(), U(10000), (bm.dD(bm.vecY())+U(10)+(dExtraOffset*2)), (bm.dD(bm.vecZ())+U(10))); 
			for(int j=0; j<bmCreatedThisWall.length(); j++)
			{
				bmCreatedThisWall[j].addToolStatic(bmCut);
				bmCreatedThisWall[j].setLabel("N");
			}
		}

		
		
	}
		
	if(pointLoad = true)
	{
		ppDraw = ppDrawPointLoad;
	}
	
	for (int i=0; i<ppDraw.length(); i++)
	{
		LineSeg ls=ppDraw[i].extentInDir(vz);
		PLine plDraw(_ZW);
		plDraw.createRectangle(ls, vx, vz);
		
		//Collect the extreme point to dimension top, bottom, left and right
		Point3d ptAllVertex[]=plDraw.vertexPoints(true);
		Point3d ptCenterPline;
		ptCenterPline.setToAverage(ptAllVertex);
		
		Point3d ptMostLeft=ptCenterPline;
		Point3d ptMostRight=ptCenterPline;
		Point3d ptMostUp=ptCenterPline;
		Point3d ptMostDown=ptCenterPline;
	
		for (int i=0; i<ptAllVertex.length(); i++)
		{
			 Point3d pt=ptAllVertex[i];
			 if (vx.dotProduct(ptMostLeft-pt)>0)
			  ptMostLeft=pt;
			 if (vx.dotProduct(ptMostRight-pt)<0)
			  ptMostRight=pt;
			 if (vz.dotProduct(ptMostUp-pt)<0)
			  ptMostUp=pt;
			 if (vz.dotProduct(ptMostDown-pt)>0)
			  ptMostDown=pt;
		}
		
		Line lnVX(csEl.ptOrg(),vx);
		Line lnVZ(csEl.ptOrg(),-vz);
		Point3d ptVZOrd[]=lnVZ.orderPoints(ptAllVertex);
		Point3d ptVXOrd[]=lnVX.orderPoints(ptVZOrd);
		
		double dPlWidth=abs((vx.dotProduct(ptMostLeft-ptMostRight)));
		double dPlHeight=abs((vz.dotProduct(ptMostUp-ptMostDown)));
		PLine plCross1;
		PLine plCross2;
		if(ptVXOrd.length()>0)
		{
			plCross1=PLine(ptVXOrd[0],ptVXOrd[0]+(vx*dPlWidth)-(vz*dPlHeight));
			plCross2=PLine(ptVXOrd[0]-(vz*dPlHeight),ptVXOrd[0]+(vx*dPlWidth));
		}
	
		dp.draw(plDraw);
		dp.draw(plCross1);
		dp.draw(plCross2);
		
		Map mpPL;
		mpPL.setPLine("plPointLoad", plDraw);
		_Map.setMap("mpPL", mpPL);
		
	}
	
	//Append the new areas so they will be available to the next element
	if(bTransferLoad)
	{
		for (int i=0; i<ppNewAreas.length(); i++)
		{
			ppAllBeams.append(ppNewAreas[i]);
		}
	}
	
	assignToElementGroup(el, false, 0, 'E');
	
	TslInst tslAll[]=el.tslInstAttached();
	for (int t=0; t<tslAll.length(); t++)
	{
		TslInst tslNew=tslAll[t];
		if (!tslNew.bIsValid()) continue;
		if ( tslNew.scriptName() == "hsb_Apply Naillines to Elements")
		{
			tslNew.recalcNow("Reapply NailLines");
		}
		if ( tslNew.scriptName() == "hsb_FrameNailing")
		{
			tslNew.recalcNow("Reapply Frame Nails");
		}
	}
}

//Store all the beams that are been created to the map
for (int n=0; n<bmCreated.length(); n++)
{
	_Map.setEntity("bm"+n, bmCreated[n]);
}

//eraseInstance();
//return;












#End
#BeginThumbnail

















#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Draw cross when element is not generated yet" />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="2/22/2021 5:05:12 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Add option to set the height of the pointload stud, add the option to choose the side, and add a display for the pointload studs shadowprofile when element is not generated yet." />
      <int nm="MAJORVERSION" vl="3" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="2/22/2021 3:06:41 PM" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End