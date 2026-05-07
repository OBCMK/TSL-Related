#Version 8
#BeginDescription
Modified by: Alberto Jena (aj@hsb-cad.com)
11.03.2010  -  version 1.1









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------------
*  Copyright (C) 2010 by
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
* date: 10.02.2010
* version 1.0: Release Version
*
* date: 11.03.2010
* version 1.1: Fix the Information that was set on the headbinder and add sequence number
*/

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                      Properties

_ThisInst.setSequenceNumber(20);

Unit(1,"mm"); // script uses mm

int nDouble=0;
int nString=0;
int nInt=0;

String sArNY[] = {T("No"), T("Yes")};

PropString sNameSP(nString,"SolePlate","Name Soleplate");nString++;
sNameSP.setDescription("");

PropString sMaterialSP(nString,"","Material Soleplate");nString++;
sMaterialSP.setDescription("");

PropString sGradeSP(nString,"","Grade Soleplate");nString++;
sGradeSP.setDescription("");

PropString sInformationSP(nString,"","Information Soleplate");nString++;
sInformationSP.setDescription("");

//PropString sLabel(4,"SP","Label");
PropString sSublabelSP(nString,"","Sublabel Soleplate");nString++;
sSublabelSP.setDescription("");

PropString sSublabel2SP(nString,"","Sublabel 2 Soleplate");nString++;
sSublabel2SP.setDescription("");

//PropString sGrpNm0(7, "House Level", T("House Level group name"));
PropString sGrpNm1SP(nString, "01_GF Soleplates", T("House Level group name Soleplate"));nString++;
sGrpNm1SP.setDescription("");
PropString sGrpNm2SP(nString, "Soleplate", T("Floor Level group name Soleplate"));nString++;
sGrpNm2SP.setDescription("");

PropString sLine(nString, "-----", "---------");nString++;
sLine.setReadOnly(TRUE);
sLine.setDescription("");

PropString sNameHB(nString, "Headbinder", "Name Headbinder");nString++;
sNameHB.setDescription("");

PropString sMaterialHB(nString, "", "Material Headbinder");nString++;
sMaterialHB.setDescription("");

PropString sGradeHB(nString, "", "Grade Headbinder");nString++;
sGradeHB.setDescription("");

PropString sInformationHB(nString, "", "Information Headbinder");nString++;
sInformationHB.setDescription("");

PropString sLabelHB(nString, "", "Label Headbinder");nString++;
sLabelHB.setDescription("");

PropString sSublabelHB(nString, "", "Sublabel Headbinder");nString++;
sSublabelHB.setDescription("");

PropString sSublabel2HB(nString, "", "Sublabel 2 Headbinder");nString++;
sSublabel2HB.setDescription("");

//PropString sGrpNm0(7, "House Level", T("House Level group name"));
PropString sGrpNm1HB(nString, "03_GF Headbinder", T("House Level group name Headbinder"));nString++;
PropString sGrpNm2HB(nString, "Headbinder", T("Floor Level group name Headbinder"));nString++;

// Load the values from the catalog
if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//int bPrecut = sArNY.find(sPrecut,0);

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert


if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();

	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	return;
}

if( _Element.length()==0 ){
	eraseInstance();
	return;
}

//-----------------------------------------------------------------------------------------------------------------------------------
//                                      Loop over all elements.

ElementWall elWall[0];
String strWallNames[0];

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (el.bIsValid())
	{
		elWall.append(el);
		strWallNames.append(el.code()+el.number());
	}
}

_Pt0=elWall[0].ptOrg();

String strLevelNameSP=sGrpNm2SP;
Group grpSolePlate(sGrpNm1SP + "\\" + strLevelNameSP );
grpSolePlate.setBIsDeliverableContainer(TRUE);

String strLevelNameHB=sGrpNm2HB;
Group grpHeadBinder(sGrpNm1HB + "\\" + strLevelNameHB );
grpHeadBinder.setBIsDeliverableContainer(TRUE);


int nNumberofLevels=0;

for( int e=0; e<elWall.length(); e++ )
{
	ElementWallSF el = (ElementWallSF) elWall[e];
	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrgEl=cs.ptOrg();
	
	String strNameEl=el.code()+el.number();
	
	Beam bmAllSolePlates[0];
	int nSolePlateLevel[0];
	double dTransform;
	
	nNumberofLevels=0;
	
	Beam bmAll[]=el.beam();
	
	Beam bmSolePlate[0];
	Beam bmHeadBinder[0];
	
	//String strLevelName=sGrpNm2SP+"_1";
	//Group grpSolePlate(sGrpNm1SP + "\\" + strLevelName );
	//grpSolePlate.setBIsDeliverableContainer(TRUE);
	Group grpSP=Group();
	grpSP.setNamePart(0, sGrpNm1SP);

	Group grpHB=Group();
	grpHB.setNamePart(0, sGrpNm1HB);

	Entity ent[]=grpSP.collectEntities(TRUE, Beam(), _kModelSpace);
	
	ent.append(grpHB.collectEntities(TRUE, Beam(), _kModelSpace));
	
	for (int i=0; i<ent.length(); i++)
	{
		Beam bm=(Beam) ent[i];
		if (!bm.bIsValid()) continue;
		Map mp=bm.subMap("BmToErase");
		if (mp.hasString("Wall"))
		{
			String sWallNumber=mp.getString("Wall");
			if (sWallNumber==strNameEl)
				bm.dbErase();
		}
	}
	
	
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		String sCode=bm.beamCode();
		sCode=sCode.token(0);
		int nSolePlate=FALSE;
		int nHeadBinder=FALSE;
		int nLevel;
		if (sCode=="B" || sCode=="C")
		{
			//Level 1
			nLevel=1;
			nSolePlate=TRUE;
			
		}else if (sCode=="D" || sCode=="E")
		{
			//Level 2
			nLevel=2;
			nSolePlate=TRUE;
		}else if (sCode=="F" || sCode=="G")
		{	//Level 3
			nLevel=3;
			nSolePlate=TRUE;
		}else if (sCode=="H" || sCode=="I")
		{	//Level 4
			nLevel=4;
			nSolePlate=TRUE;
		}else if (sCode=="J" || sCode=="K")
		{
			//HeadBinder
			nLevel=1;
			nHeadBinder=TRUE;
		}
		if (nSolePlate)
		{
			String strLevelName=sGrpNm2SP+"_Level "+nLevel;
			bm.setColor(1);
			bm.setType(_kSFSolePlate);
			bm.setName(sNameSP);
			bm.setMaterial(sMaterialSP);
			bm.setGrade(sGradeSP);
			bm.setInformation(sInformationSP);
			bm.setSubLabel(sSublabelSP);
			bm.setSubLabel2(sSublabel2SP);

			grpSolePlate.setNamePart(1, strLevelName);
			grpSolePlate.setBIsDeliverableContainer(TRUE);

			grpSolePlate.addEntity(bm, TRUE);
			
			

			Map mpBeam;
			mpBeam.setString("Wall", strNameEl);
			bm.setSubMap("BmToErase", mpBeam);
		}
		
		if (nHeadBinder)
		{
			//String strLevelName=sGrpNm2HB+"_Level "+nLevel;
			
			bm.setType(_kPanelSplineLumber);
			bm.setName(sNameHB);
			bm.setMaterial(sMaterialHB);
			bm.setGrade(sGradeHB);
			bm.setInformation(sInformationHB);
			bm.setSubLabel(sSublabelHB);
			bm.setSubLabel2(sSublabel2HB);
			
			//grpHeadBinder.setNamePart(1, strLevelName);
			grpHeadBinder.setBIsDeliverableContainer(TRUE);
		
			grpHeadBinder.addEntity(bm, TRUE);
			
			Map mpBeam;
			mpBeam.setString("Wall", strNameEl);
			bm.setSubMap("BmToErase", mpBeam);
		}
	}
}
if (_bOnElementConstructed)
{
	eraseInstance();
	return;
}


#End
#BeginThumbnail


#End
