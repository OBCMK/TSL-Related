#Version 8
#BeginDescription
Last modified by: 
Alberto Jena (aj@hsb-cad.com)
16.09.2008  -  version 1.1

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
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
* date: 16.09.2008
* version 1.0: Release Version
*
* date: 16.09.2008
* version 1.1: Add the basic Properties of the beams that are created
*/

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                      Properties

//String arSCodeExternalWalls[]={	"A", "B", "C", "D"}; //Add more External Walls codes as you request
//String arSCodePartyWalls[]={	"F", "G"}; //Add more External Walls codes as you request

Unit(1,"mm"); // script uses mm


//Basic Properties of the Beams

String sName="";
String sGrade="";
String sInformation="";
String sLabel="";
String sSublabel="";
String sSublabel2="";

int nColor=32;
int nBeamType=_kSFPacker;




//String sArNY[] = {T("No"), T("Yes")};


//PropString sName(0,"SolePlate","Name");
//sName.setDescription("");


//PropDouble dExtraPercent (12, 10, T("Extra Percent for Materials"));
//dExtraPercent.setDescription("");


//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	//if (_kExecuteKey=="")
	//	showDialogOnce();
	
	PrEntity ssE("\n"+T("Select 2 Elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);


if( _Element.length()==0 || _Element.length()!=2){
	eraseInstance();
	return;
}

//-----------------------------------------------------------------------------------------------------------------------------------
//                                      Loop over all elements.

//Reference Elemen
ElementWall el = (ElementWall) _Element[0];
if (!el.bIsValid())
{
	eraseInstance();
	return;
}

//Connected Element
ElementWall elC = (ElementWall) _Element[1];
if (!elC.bIsValid())
{
	eraseInstance();
	return;
}


Beam bmAll[]=el.beam();
Beam bmAllC[]=elC.beam();

if (bmAll.length()==0 || bmAllC.length()==0)
{
	return;
}

double dBmWidth=el.dBeamWidth(); //38
double dBmHeight=el.dBeamHeight(); //89   140


CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();
Point3d ptOrgEl=cs.ptOrg();

Line lnX (ptOrgEl, vx);
Line lnXBack (ptOrgEl-vz*dBmWidth, el.vecX());

int nValidConnection=FALSE;

Element elCon[] = el.getConnectedElements();
for (int i=0; i<elCon.length(); i++)
{
	if (elCon[i].handle()==elC.handle())
	{
		nValidConnection=TRUE;
		break;
	}
}

if (nValidConnection)
{
	CoordSys csC=elC.coordSys();
	Vector3d vxC=csC.vecX();
	Vector3d vyC=csC.vecY();
	Vector3d vzC=csC.vecZ();
	Point3d ptOrgC=csC.ptOrg();
	
	double dBmWidthC=elC.dBeamWidth(); //38
	double dBmHeightC=elC.dBeamHeight(); //89   140

	Line lnXC (ptOrgC, vxC);
	Line lnXBackC (ptOrgC-vzC*dBmWidthC, vxC);
	
	Point3d ptIntFront=lnX.closestPointTo(lnXC);
	Point3d ptIntBack=lnXBack.closestPointTo(lnXBackC);
	
	PLine plOut=el.plOutlineWall();
	PLine plOutC=elC.plOutlineWall();
	
	Point3d ptCenter;
	ptCenter.setToAverage(plOut.vertexPoints(TRUE));
	
	Point3d ptCenterC;
	ptCenterC.setToAverage(plOutC.vertexPoints(TRUE));
	
	Point3d ptInterior;
	Point3d ptExterior;
	
	if (abs(vx.dotProduct(ptIntFront-ptCenter))>abs(vx.dotProduct(ptIntBack-ptCenter)))
	{
		ptInterior=ptIntBack;
		ptExterior=ptIntFront;
	}
	else
	{
		ptInterior=ptIntFront;
		ptExterior=ptIntBack;
	}
	
	ptInterior.vis();
	ptExterior.vis();
	_Pt0=ptExterior;
	
	Vector3d vxConnection=vx;
	Vector3d vzConnection=ptExterior-ptInterior;
	vzConnection.normalize();
	
	Vector3d vCut=vy.crossProduct(vzConnection);
	
	Vector3d vecAux=(ptInterior-ptCenter);
	vecAux.normalize();
	
	if (vecAux.dotProduct(vx)<0) vxConnection=-vxConnection;
	
	Vector3d vxConnectionC=vxC;
	Vector3d vecAuxC=(ptInterior-ptCenterC);
	vecAuxC.normalize();
	if (vecAuxC.dotProduct(vxC)<0) vxConnectionC=-vxConnectionC;

	
	if (vCut.dotProduct(vxConnection)<0) vCut=-vCut;

	
	Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAll);
	Beam bmHorC[]=vyC.filterBeamsPerpendicularSort(bmAllC);
	
	Body bdInterior (ptInterior, vy, vx, -vz, U(10000), U(25), U(25), 0, 0, 0);
	bdInterior.vis();
	
	Cut ct (ptInterior, vCut);
	Cut ctC (ptInterior, -vCut);
	vCut.vis(_Pt0, 1);
	
	if (bmHor.length()<1)
		return;
	if (bmHorC.length()<1)
		return;
	
	double dSize=abs(vx.dotProduct(ptInterior-ptExterior));
	Vector3d vzBm=vy.crossProduct(vxConnection);
	Vector3d vzBmC=vyC.crossProduct(vxConnectionC);
	
	int nOrientation;
	if (vzBm.dotProduct(vzConnection)<0)
		nOrientation=-1;
	else
		nOrientation=1;
	
	Beam bmNew;
	bmNew.dbCreate (ptInterior+vy*U(200), vy, vxConnection, vy.crossProduct(vxConnection), U(50), dSize, dBmWidth, 0, 1, nOrientation);
	bmNew.stretchDynamicTo(bmHor[0]);
	bmNew.stretchDynamicTo(bmHor[bmHor.length()-1]);
	bmNew.addToolStatic(ct);
	
	bmNew.setName(sName);
	bmNew.setGrade(sGrade);
	bmNew.setInformation(sInformation);
	bmNew.setLabel(sLabel);
	bmNew.setSubLabel(sSublabel);
	bmNew.setSubLabel2(sSublabel2);
	bmNew.setColor(nColor);
	bmNew.setType(nBeamType);
	bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
	
	Beam bmNewC;
	bmNewC.dbCreate (ptInterior+vyC*U(200), vyC, vxConnectionC, vyC.crossProduct(vxConnectionC), U(50), dSize, dBmWidth, 0, 1, -nOrientation);
	bmNewC.stretchDynamicTo(bmHorC[0]);
	bmNewC.stretchDynamicTo(bmHorC[bmHorC.length()-1]);
	bmNewC.addToolStatic(ctC);
	
	bmNewC.setName(sName);
	bmNewC.setGrade(sGrade);
	bmNewC.setInformation(sInformation);
	bmNewC.setLabel(sLabel);
	bmNewC.setSubLabel(sSublabel);
	bmNewC.setSubLabel2(sSublabel2);
	bmNewC.setColor(nColor);
	bmNewC.setType(nBeamType);
	bmNewC.assignToElementGroup(elC, TRUE, 0, 'Z');
	
	for (int i=0; i<bmHor.length(); i++)
	{
		if (bmHor[i].realBody().hasIntersection(bdInterior))
		{
			bmHor[i].addToolStatic(ct, 1);
		}
	}
	for (int i=0; i<bmHorC.length(); i++)
	{
		if (bmHorC[i].realBody().hasIntersection(bdInterior))
		{
			bmHorC[i].addToolStatic(ctC, 1);
		}
	}
	
}
else
{
	eraseInstance();
	return;
}


eraseInstance();

#End
#BeginThumbnail

#End
