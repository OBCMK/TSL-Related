#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
24.03.2008  -  version 0.15



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 15
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2008 by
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
* date: 29.02.2008
* version 0.1: Pilot version
*
* date: 03.03.2008
* version 0.2: Insert the Profile Tool TSL
*
* date: 07.03.2008
* version 0.3: Insert the Profile Tool TSL
*
* date: 20.03.2008
* version 0.4: Send the Filling to the Profile Tool
*
* date: 22.03.2008
* version 0.5: Add the display of the Filling
* version 0.6: Reinsert the Profile Tool when one property change
* version 0.7: Add the section view 
*
* date: 23.03.2008
* version 0.8: Scale the section view
* version 0.9: Strech the filling to the profile
* version 0.10: Gap Between Beam and Filling
*
* date: 24.03.2008
* version 0.11: Fix Dinamic Behavour
* version 0.12: Solid Hatch on Section View
* version 0.13: Set the filling offset as a Property
* version 0.14: Add the section side view
* version 0.15: Create the Profile Tool on Execution mode 0 with the information on the beam
*/

//Sript uses mm
Unit (1, "mm");

//Execution modes:
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = ...

//TSL Names
String strProfileTool="Hsb_Op-ProfileTool";

//Read the information of the profiles from the map
String sArCodeFill[0];
String sArNameFill[0];
String sArDescriptionFill[0];
double dArThicknessFill[0];
Map mpAllFill[0];

Map mpReadFill;
mpReadFill.readFromXmlFile(_kPathHsbCompany+"\\hsbOpening\\FillingCatalog.xml");

String sFilter=""; // Filter that can be use to show only the valid profiles for that filling


for (int i=0; i<mpReadFill.length(); i++)
{
	if (mpReadFill.hasMap(i))
	{
		Map mpFill=mpReadFill.getMap(i);
		if (mpFill.hasString("Code") && mpFill.hasString("Name"))
		{
			String strNameInMap=mpFill.getString("Code");
			//if (sFilter==strNameInMap)
			{
				sArCodeFill.append(strNameInMap);
				sArNameFill.append(mpFill.getString("Name"));
				sArDescriptionFill.append(mpFill.getString("Desccription"));
				dArThicknessFill.append(mpFill.getDouble("Thickness"));
				mpAllFill.append(mpFill);
			}
		}
	}
}


//Properties
PropString sDimStyle(0, _DimStyles, T("Dimstyle"));

PropString sFilling (1, sArNameFill, T("Filling Type"));
int nFilling = sArNameFill.find(sFilling,0);

//PropString sProfile (1, sArNameProfile, T("Filling Type"));
//int nProfile = sArNameProfile.find(sProfile,0);

PropInt nColor (0, 1, T("Color"));

String sArYesNo[] = {T("No"), T("Yes")};
PropString sYesNo (2,sArYesNo,T("Show Section View"),0);
int nDrawSection = sArYesNo.find(sYesNo, 0);

PropDouble dOffsetFill (0, U(2), T("Filling Offset"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	showDialogOnce();
	//Create CoordSys
	_Map.setPoint3d("PtOrigin", _Pt0, _kAbsolute);
	_Map.setVector3d("VecX", _XU);
	_Map.setVector3d("VecY", _YU);
	_Map.setVector3d("VecZ", _ZU);
	CoordSys csOp(_Pt0, _XU, _YU, _ZU);
	
	//Select a set of beams used as boudary for the opening
	PrEntity ssE(T("Select a set of beams used as boundary for the opening"), Beam());
	Beam arSelectedBm[0];
	if( ssE.go() ){
		arSelectedBm.append(ssE.beamSet());
	}
	PlaneProfile ppOpening(csOp);
	for( int i=0;i<arSelectedBm.length();i++ ){
		Beam bm = arSelectedBm[i];
		
		//Body of beam
		Body bdBm = bm.envelopeBody();
		ppOpening.unionWith(bdBm.shadowProfile(Plane(_Pt0, _ZU)));
	}
	//Stretch and shrink the opening
	ppOpening.shrink(-U(5));
	ppOpening.shrink(U(5));
	
	//Insert a tsl for each opening
	PLine arPlOpening[] = ppOpening.allRings();
	int arBRingIsOpening[] = ppOpening.ringIsOpening();
	for( int i=0;i<arPlOpening.length();i++ ){
		int bIsOpening = arBRingIsOpening[i];
		if( bIsOpening ){
			PLine plOpening = arPlOpening[i];
			_Map.setPLine("PLine", plOpening);
			break;
		}
	}
	
	//Add selected beams to _Beam
	_Beam.append(arSelectedBm);
	//Set the execution mode
	_Map.setInt("ExecutionMode",0);
	
	return;
}

//Check if there are beams selected
if( _Beam.length()==0 ){
	eraseInstance();
	return;
}

//Set the execution mode
//See top of tsl for enum meaning
int nExecutionMode = 1;
if( _Map.hasInt("ExecutionMode") ){
	nExecutionMode = _Map.getInt("ExecutionMode");
}

//if (_kNameLastChangedProp=="Dimstyle" || _kNameLastChangedProp=="Filling Type" || _kNameLastChangedProp=="Color")
if (_kNameLastChangedProp=="Filling Type")
{
	nExecutionMode=0;
}

//CoordSys
if( !(_Map.hasPoint3d("PtOrigin") && _Map.hasVector3d("VecX") && _Map.hasVector3d("VecY") && _Map.hasVector3d("VecZ")) ){
	reportWarning("\nNo coordinate system set!");
}
_Pt0 = _Map.getPoint3d("PtOrigin");
CoordSys csOp(_Pt0, _Map.getVector3d("VecX"), _Map.getVector3d("VecY"), _Map.getVector3d("VecZ"));

//Get PLine out of map
PLine plOpening(csOp.vecZ());
if( _Map.hasPLine("PLine") ){
	plOpening = _Map.getPLine("PLine");
}
else{
	reportWarning("No describing polyline for the opening found!");
	//Delete tsl
	nExecutionMode = 3;
}

Map mpFilling=mpAllFill[nFilling];

Display dp(-1);
//dp.draw(plOpening);

Beam bm[0];
bm=_Beam;
Point3d ptAll[]=plOpening.vertexPoints(TRUE);
Point3d ptCenterOp;
ptCenterOp.setToAverage(ptAll);

//Get the Hatch Map


//Get the DefaultProfile
int nDefaultProfileIndex=0;
String sProfileCode;
double dFillingDepth;
if (mpFilling.hasInt("DefaultProfileIndex"))
	nDefaultProfileIndex=mpFilling.getInt("DefaultProfileIndex");

Map mpValidProfiles;

if (mpFilling.hasMap("Profile[]"))
{
	Map mpAllProfile=mpFilling.getMap("Profile[]");
	
	for (int i=0; i<mpAllProfile.length(); i++)
	{
		if (mpAllProfile.hasMap(i))
		{
			Map mpProfile=mpAllProfile.getMap(i);
			if (mpProfile.hasString("CODE") && mpProfile.hasDouble("FILLINGDEPTH"))
			{
				mpValidProfiles.appendString("Code", mpProfile.getString("CODE"));
				if (i==nDefaultProfileIndex)
				{
					sProfileCode=mpProfile.getString("CODE");
					dFillingDepth=mpProfile.getDouble("FILLINGDEPTH");
				}
			}
			else
			{
				reportWarning("No Valid Information about the Profile for this Filling");
				nExecutionMode=3;
			}
		}
	}
}
else
{
	reportWarning("No Valid Information about the Profile for this Filling");
	nExecutionMode=3;
}

//PLine that define the front face of the filling
PLine plFront=plOpening;
plFront.transformBy(csOp.vecZ()*dFillingDepth);

//Body with the size of the filling
Body bd (plFront, -csOp.vecZ()*dArThicknessFill[nFilling], 1);
Point3d ptCenterFilling=bd.ptCen();


//Recalculate the plOpening with the Beams and the location of the filling
Body bdAll[0];
for (int i=0; i<bm.length(); i++)
{
	Vector3d vecNormalBeam=bm[i].vecD(Vector3d(bm[i].ptCen()-ptCenterOp));
	Line ln(ptCenterFilling, vecNormalBeam);
	Point3d ptAllInter[]=	bm[i].realBody().intersectPoints(ln);
	if (ptAllInter.length()<1)
		break;
	Body bdBeam(ptAllInter[0]-vecNormalBeam*dOffsetFill, bm[i].vecX(), vecNormalBeam, bm[i].vecX().crossProduct(vecNormalBeam), bm[i].dL()*5, U(67), U(114), 0, 1, 0);
	bdAll.append(bdBeam);
}
PlaneProfile ppOpening(csOp);
for( int i=0;i<bdAll.length();i++ ){		
	//Body of beam
	Body bdBm = bdAll[i];
	ppOpening.unionWith(bdBm.shadowProfile(Plane(_Pt0, csOp.vecZ())));
}

//Stretch and shrink the opening
ppOpening.shrink(-U(5));
ppOpening.shrink(U(5));

//Set the new plOpening
PLine arPlOpening[] = ppOpening.allRings();
int arBRingIsOpening[] = ppOpening.ringIsOpening();
for( int i=0;i<arPlOpening.length();i++ ){
	int bIsOpening = arBRingIsOpening[i];
	if( bIsOpening ){
		PLine plNewOpening = arPlOpening[i];
		_Map.setPLine("PLine", plNewOpening);
		break;
	}
}


//Get PLine out of map
if( _Map.hasPLine("PLine") ){
	plOpening = _Map.getPLine("PLine");
}
else{
	reportWarning("No describing polyline for the opening found!");
	//Delete tsl
	nExecutionMode = 3;
}

ptAll.setLength(0);
ptAll=plOpening.vertexPoints(TRUE);
ptCenterOp.setToAverage(ptAll);

//Find the Height and the Width of the Opening
Line lnX (_Pt0, csOp.vecX());
Line lnY (_Pt0, csOp.vecY());

Point3d ptAllVer[0];
ptAllVer=ptAll;
Point3d ptAllHor[0];
ptAllHor=ptAll;

//ptAllVer=lnX.projectPoints(ptAllVer);
ptAllVer=lnY.orderPoints(ptAllVer);
lnX=Line(ptAllVer[0], csOp.vecX());
//ptAllHor=lnX.projectPoints(ptAllHor);
ptAllHor=lnX.orderPoints(ptAllHor);
lnY=Line(ptAllHor[0], csOp.vecY());

_Pt0=lnX.closestPointTo(lnY);
_Map.setPoint3d("PtOrigin", _Pt0, _kAbsolute);

lnX.vis(1);
lnY.vis(1);
//Location of the Point to show the section view

Point3d ptCenVer=lnY.closestPointTo(ptCenterOp);
ptCenVer=ptCenVer+csOp.vecX()*U(150)+csOp.vecY()*U(50);
Point3d ptCenHor=lnX.closestPointTo(ptCenterOp);
ptCenHor=ptCenHor+csOp.vecY()*U(150)+csOp.vecX()*U(50);

//Redefine the plFront with the new plOpening
//PLine that define the front face of the filling
plFront=plOpening;
plFront.transformBy(csOp.vecZ()*dFillingDepth);

//Body with the size of the filling
bd=Body (plFront, -csOp.vecZ()*dArThicknessFill[nFilling], 1);
ptCenterFilling=bd.ptCen();




//Get the Information about the hatch
String sHatchPattern;
double dHatchScale;
int dHatchColor;

if (mpFilling.hasMap("Hatch"))
{
	Map mphatch=mpFilling.getMap("Hatch");
	if (mphatch.hasString("Pattern") && mphatch.hasDouble("Scale"))
	{
		sHatchPattern=mphatch.getString("Pattern");
		dHatchScale=mphatch.getDouble("Scale");
		dHatchColor=mphatch.getDouble("Color");
	}
	else
	{
		reportWarning("No Valid Information about the Hatch for this Filling");
		nExecutionMode=3;
	}
}
else
{
	reportWarning("No Valid Information about the Hatch for this Filling");
	nExecutionMode=3;
}

//Create the planes to draw the Hatch
PlaneProfile ppFront(plFront);
PLine plBack=plOpening;
plBack.transformBy(-csOp.vecZ()*dArThicknessFill[nFilling]+csOp.vecZ()*dFillingDepth);
PlaneProfile ppBack(plBack);


Hatch hatch(sHatchPattern, dHatchScale);

//Display the hatch
Display dpFilling(dHatchColor);
//dpFilling.draw(bd);
dpFilling.draw(ppFront, hatch);
dpFilling.draw(ppBack, hatch);
dpFilling.draw(plFront);
dpFilling.draw(plBack);

//Get the color to draw the beams on the section view
Display dpSection(_Beam[0].color());

//Draw the Section View
if (nDrawSection)
{
	//Horizontal
	Body bdCenter(ptCenterOp, csOp.vecX(), csOp.vecY(), csOp.vecZ(),U(10000), U(10), U(10));
	Beam bmSection[]=bdCenter.filterGenBeamsIntersect(bm);
	Plane plnYOp(ptCenterOp, csOp.vecY());
	PlaneProfile ppSectionBm(plnYOp);
	for (int i=0; i<bmSection.length(); i++)
	{
		PlaneProfile pp=bmSection[i].realBody().getSlice(plnYOp);
		PLine plAllPp[]=pp.allRings();
		if (plAllPp.length()>0)
		{
			ppSectionBm.joinRing(plAllPp[0], FALSE);
		}
	}
	PlaneProfile ppSectionFill(plnYOp);
	PlaneProfile pp=bd.getSlice(plnYOp);
	PLine plAllPp[]=pp.allRings();
	if (plAllPp.length()>0)
	{
		ppSectionFill.joinRing(plAllPp[0], FALSE);
	}
	ptCenVer.vis();
	ptCenHor.vis();
	CoordSys csRotation;
	csRotation.setToAlignCoordSys(ptCenterOp, csOp.vecX(), csOp.vecY(), csOp.vecZ(), ptCenHor+csOp.vecZ()*U(114), csOp.vecX()*0.7, csOp.vecZ()*0.7, -csOp.vecY()*0.7);
	ppSectionBm.transformBy(csRotation);
	ppSectionFill.transformBy(csRotation);

	Hatch hatchSolid("SOLID", U(1));
	dpSection.draw(ppSectionBm, hatchSolid);
	dpFilling.draw(ppSectionFill);
	
	//Vertical
	Body bdCenterVer(ptCenterOp, csOp.vecY(), csOp.vecZ(), csOp.vecX(),U(10000), U(10), U(10));
	Beam bmSectionVer[]=bdCenterVer.filterGenBeamsIntersect(bm);
	Plane plnXOp(ptCenterOp, csOp.vecX());
	PlaneProfile ppSectionBmVer(plnXOp);
	for (int i=0; i<bmSectionVer.length(); i++)
	{
		PlaneProfile pp=bmSectionVer[i].realBody().getSlice(plnXOp);
		PLine plAllPp[]=pp.allRings();
		if (plAllPp.length()>0)
		{
			ppSectionBmVer.joinRing(plAllPp[0], FALSE);
		}
	}
	PlaneProfile ppSectionFillVer(plnXOp);
	PlaneProfile ppVer=bd.getSlice(plnXOp);
	PLine plAllPpVer[]=ppVer.allRings();
	if (plAllPpVer.length()>0)
	{
		ppSectionFillVer.joinRing(plAllPpVer[0], FALSE);
	}
	//plAllPpVer[0].vis(1);
	CoordSys csRotationVer;
	csRotationVer.setToAlignCoordSys(ptCenterOp, csOp.vecX(), csOp.vecY(), csOp.vecZ(), ptCenVer+csOp.vecZ()*U(114), csOp.vecZ()*0.7, csOp.vecY()*0.7, -csOp.vecX()*0.7);
	ppSectionBmVer.transformBy(csRotationVer);
	ppSectionFillVer.transformBy(csRotationVer);

	//Hatch hatchSolid("SOLID", U(1));
	dpSection.draw(ppSectionBmVer, hatchSolid);
	dpFilling.draw(ppSectionFillVer);

}	


//Execution Mode 0
if (nExecutionMode == 0)
{
	Group gr;
	Entity ents[0];
	ents = gr.collectEntities(TRUE, TslInst(), _kModelSpace);
		
	for (int i = 0; i < ents.length();i++)
	{
		TslInst tsl = (TslInst)ents[i];
		String sName = tsl.scriptName();
		if (sName == strProfileTool)
		{
			Map mapTsl = tsl.map();
			if (mapTsl.hasString("MasterHandle"))
			{
				String strHandle=mapTsl.getString("MasterHandle");
				if (strHandle==_ThisInst.handle())
					tsl.dbErase();
			}
		}	
	}		

	String strScriptName = strProfileTool;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Beam lstBeams[0];
	Entity lstEntity[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	
	for (int i=0; i<bm.length(); i++)
	{
		lstPropInt.setLength(0);
		lstPropString.setLength(0);
		lstPropString.append(sDimStyle);
		
		lstPropInt.append(nColor);
		if (nExecutionMode == 0)
		{
			lstPropString.append(sProfileCode);
			lstPropInt.append(nColor);
		}
		else
		{
			Map mpToolInfo=bm[i].subMap("mpToolInfo");
			if (mpToolInfo.hasString("Profile"))
				lstPropString.append(mpToolInfo.getString("Profile"));
			else
				lstPropString.append(sProfileCode);
			if (mpToolInfo.hasInt("Color"))
				lstPropInt.append(mpToolInfo.getInt("Color"));
			else
				lstPropInt.append(nColor);
		}
		//Create Profile Tool tsl's
		lstBeams.setLength(0);
		lstEntity.setLength(0);
		lstPoints.setLength(0);
		
		lstEntity.append(_ThisInst);
		
		lstBeams.append(bm[i]);
		
		lstPoints.append(bm[i].ptCen());
		lstPoints.append(bm[i].ptCen()-bm[i].vecX()*bm[i].dL()*0.6);
		lstPoints.append(bm[i].ptCen()+bm[i].vecX()*bm[i].dL()*0.6);
		
		
		Vector3d vecNormalTool=bm[i].vecD(Vector3d(ptCenterOp-bm[i].ptCen()));
		Map mpToClone;
		mpToClone.setPoint3d("ptOrigin", bm[i].ptCen(), _kAbsolute);
		mpToClone.setVector3d("VecX", csOp.vecX());
		mpToClone.setVector3d("VecY", csOp.vecY());
		mpToClone.setVector3d("VecZ", csOp.vecZ());
		mpToClone.setVector3d("VecNormalTool", vecNormalTool);
		mpToClone.setString("Filling", sFilling);
		mpToClone.setMap("ValidProfiles", mpValidProfiles);
		mpToClone.setString("MasterHandle", _ThisInst.handle());
		TslInst tslProfileTool;
		tslProfileTool.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstEntity, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone);
		tslProfileTool.transformBy(_XW*0);
	}
	setExecutionLoops(2);
}	

//Recalculate the Opening PLine
Body bdAllNew[0];
for (int i=0; i<bm.length(); i++)
{
	Vector3d vecNormalBeam=bm[i].vecD(Vector3d(bm[i].ptCen()-ptCenterOp));
	Line ln(ptCenterFilling, vecNormalBeam);
	Point3d ptAllInter[]=	bm[i].realBody().intersectPoints(ln);
	if (ptAllInter.length()<1)
		break;
	Body bdBeam(ptAllInter[0]-vecNormalBeam*dOffsetFill, bm[i].vecX(), vecNormalBeam, bm[i].vecX().crossProduct(vecNormalBeam), bm[i].dL(), U(67), U(114), 0, 1, 0);
	bdAllNew.append(bdBeam);
}

PlaneProfile ppOpeningNew(csOp);
for( int i=0;i<bdAllNew.length();i++ ){		
	//Body of beam
	Body bdBm = bdAllNew[i];
	ppOpeningNew.unionWith(bdBm.shadowProfile(Plane(_Pt0, csOp.vecZ())));
}
//Stretch and shrink the opening
ppOpeningNew.shrink(-U(5));
ppOpeningNew.shrink(U(5));

//Insert a tsl for each opening
PLine arPlOpeningNew[] = ppOpeningNew.allRings();
int arBRingIsOpeningNew[] = ppOpeningNew.ringIsOpening();
for( int i=0;i<arPlOpeningNew.length();i++ ){
	int bIsOpening = arBRingIsOpeningNew[i];
	if( bIsOpening ){
		PLine plOpeningNew = arPlOpeningNew[i];
		_Map.setPLine("PLine", plOpeningNew);
		break;
	}
}

//Delete?
if( nExecutionMode == 3 ){//Delete mode
	eraseInstance();
}

//ExecutionModes for tsl
//0 = Insert
//1 = Recalc (default)
//2 = Edit
//3 = Delete
//4 = ...
_Map.setInt("ExecutionMode",1);

#End
#BeginThumbnail


#End
