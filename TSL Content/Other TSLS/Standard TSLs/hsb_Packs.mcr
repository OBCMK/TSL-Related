#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
19.11.2010  -  version 1.3





#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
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
* date: 06.08.2008
* version 1.1: Release Version
*
* date: 11.08.2010
* version 1.2: Add plate Height as a property
*
* date: 19.11.2010
* version 1.3: Add the beams to the group of the main beam and also add the option to select ultiple beams in one go
*/

Unit (1, "mm");

String sInsertionMode[] = {T("Single Instance"), T("Multiple Instance")};
PropString sMode(4, sInsertionMode, T("Insertion Mode"), 0);

PropDouble dPlateWidth (0, U(80), T("Backer Block Width"));
PropDouble dPlateHeight (1, U(150), T("Backer Block Height"));
PropDouble dBackerThickness (2, U(15), T("Backer Block Thickness"));
PropDouble dPlateThickness (3, U(15), T("Squeeze Block Thickness"));

String sAllShape[] = {T("Left"), T("Right"), T("Both")};
PropString sShape(0, sAllShape, T("Location"), 1);

String sAllBeams[] = {T("Backer Block"), T("Squeeze Block"), T("Both")};
PropString sBeams(1, sAllBeams, T("Type"), 1);

PropString sNameBacker (2, "Backer Block", T("Beam Name Backer Block"));
PropString sNameSqueeze (3, "Squeeze Block", T("Beam Name Squeeze Block"));

PropInt nColor (0, -1, T("Color"));


if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnInsert)
{
	if (_kExecuteKey=="")
		showDialogOnce();
}

int bShape= sAllShape.find(sShape,0);
int bType= sAllBeams.find(sBeams,0);
int nMode= sInsertionMode.find(sMode,0);
sMode.setReadOnly(TRUE);

if (_bOnInsert)
{
	if (nMode==0)//Single Instance
	{
		_Beam.append(getBeam(T("Select Male Beam")));
		_Pt0=getPoint(T("Please select a point where you need the Packers"));
	}
	else if(nMode==1)//Multiple Instance
	{
		PrEntity ssE("\nSelect a set of beams", Beam());
		if(ssE.go()){
			_Beam.append(ssE.beamSet());
		}
		_Pt0=getPoint(T("Please select a point that define the side of the beam to inser the packs"));
		
		// declare tsl props
		TslInst tsl;
		String strScriptName=scriptName();
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Element lstElements[0];
		Beam lstBeams[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		lstPropString.append(sShape);
		lstPropString.append(sBeams);
		lstPropString.append(sNameBacker);
		lstPropString.append(sNameSqueeze);
		lstPropString.append(sMode);
		lstPropInt.append(nColor);
		lstPropDouble.append(dPlateWidth);
		lstPropDouble.append(dPlateHeight);
		lstPropDouble.append(dBackerThickness);
		lstPropDouble.append(dPlateThickness);
		lstPoints.append(_Pt0);
		for( int b=0; b<_Beam.length(); b++ )
		{
			lstBeams.setLength(0);
			lstBeams.append(_Beam[b]);
	
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);

		}
		eraseInstance();
		return;
	}
	
	return;
}

if (_Beam.length()<1)
{
	eraseInstance();
	return;
}

Beam bm=_Beam0;

if (_Map.hasEntity("bm"))
{
	Entity ent=_Map.getEntity("bm");
	ent.dbErase();
}
if (_Map.hasEntity("bm2"))
{
	Entity ent=_Map.getEntity("bm2");
	ent.dbErase();
}
if (_Map.hasEntity("bm3"))
{
	Entity ent=_Map.getEntity("bm3");
	ent.dbErase();
}
if (_Map.hasEntity("bm4"))
{
	Entity ent=_Map.getEntity("bm4");
	ent.dbErase();
}

Display dp(nColor);

_Z1.vis(_Pt0, 1);

Line lnBm0 (bm.ptCen(), _X0);
_Pt0=lnBm0.closestPointTo(_Pt0);

if(nMode==1)//Multiple Instance
{
	Point3d ptCenBm=bm.ptCenSolid();
	double dAux=bm.solidLength();
	Point3d ptLeft=ptCenBm+bm.vecX()*(dAux*0.5);
	Point3d ptRight=ptCenBm-bm.vecX()*(dAux*0.5);
	if ((ptLeft-_Pt0).length() < (ptRight-_Pt0).length())
		_Pt0=ptLeft;
	else
		_Pt0=ptRight;
}

Point3d ptIntersect=_Pt0;



//ptInteriorProfile.vis(2);
Vector3d vx=bm.vecX();
Vector3d vy=bm.vecY();;
Vector3d vz=bm.vecZ();;
if (vx.dotProduct(_X0)<1)
	vx=-vx;

if (vx.dotProduct(bm.ptCen()-_Pt0)>0)
	vx=-vx;

double dWidth=bm.dW();
double dHeight=bm.dH();

Point3d ptUp=_Pt0+vz*(dHeight*0.5);
Point3d ptDown=_Pt0-vz*(dHeight*0.5);

Point3d ptUpFemale=_Pt0+vz*(dHeight*0.5);
Point3d ptDownFemale=_Pt0-vz*(dHeight*0.5);

Body bd;
Body bd2;
Body bd3;
Body bd4;

Vector3d vecXBd;
Vector3d vecYBd;
Vector3d vecZBd;
Point3d ptPlate;
Point3d ptPlate2;

double dWBm=bm.dD(vy);
double dHBm=bm.dD(vz);

ptPlate=_Pt0;
//ptPlate.vis();
ptPlate=_Pt0+vy*(dWBm*0.5);
ptPlate2=_Pt0-vy*(dWBm*0.5);

ptPlate.vis();
if (bShape==0 || bShape==2)
{
	if (bType==0 || bType==2)
		bd = Body (ptPlate, vx, vz, vy, dPlateWidth, dPlateHeight, dBackerThickness, -1, 0, -1);
	if (bType==1 || bType==2)
		bd3 = Body (ptPlate, vx, vz, vy, dPlateWidth, dHBm, dPlateThickness, -1, 0, 1);
}

if (bShape==1 || bShape==2)
{
	if (bType==0 || bType==2)
		bd2 = Body  (ptPlate2, vx, vz, vy, dPlateWidth, dPlateHeight, dBackerThickness, -1, 0, 1);
	if (bType==1 || bType==2)
		bd4 =  Body (ptPlate2, vx, vz, vy, dPlateWidth, dHBm, dPlateThickness, -1, 0, -1);
}

vecXBd=vy;
vecYBd=vz;
vecZBd=_X0;


vecXBd.vis(_Pt0);
vecYBd.vis(_Pt0);
vecZBd.vis(_Pt0);

Element el=bm.element();
Group gr;
if (el.bIsValid())
{
	gr=el.elementGroup();
}

if (bShape==0 || bShape==2)
{
	if (bType==0 || bType==2)
	{
		Beam bmPlate;
		bmPlate.dbCreate(bd);
		bmPlate.setColor(nColor);
		bmPlate.setName(sNameBacker);
		bmPlate.setSubLabel2(bm.subLabel2());
		_Map.setEntity("bm", bmPlate);
		if (gr.name()!="")
			gr.addEntity(bmPlate, TRUE);
	}	
	if (bType==1 || bType==2)
	{
		Beam bmPlate3;
		bmPlate3.dbCreate(bd3);
		bmPlate3.setColor(nColor);
		bmPlate3.setName(sNameSqueeze);
		bmPlate3.setSubLabel2(bm.subLabel2());
		_Map.setEntity("bm3", bmPlate3);
		if (gr.name()!="")
			gr.addEntity(bmPlate3, TRUE);
	}
}

if (bShape==1 || bShape==2)
{
	if (bType==0 || bType==2)
	{
		Beam bmPlate2;
		bmPlate2.dbCreate(bd2);
		bmPlate2.setColor(nColor);
		bmPlate2.setName(sNameBacker);
		bmPlate2.setSubLabel2(bm.subLabel2());
		_Map.setEntity("bm2", bmPlate2);
		if (gr.name()!="")
			gr.addEntity(bmPlate2, TRUE);
	}

	if (bType==0 || bType==2)
	{
		Beam bmPlate4;
		bmPlate4.dbCreate(bd4);
		bmPlate4.setColor(nColor);
		bmPlate4.setName(sNameSqueeze);
		bmPlate4.setSubLabel2(bm.subLabel2());
		_Map.setEntity("bm4", bmPlate4);
		if (gr.name()!="")
			gr.addEntity(bmPlate4, TRUE);
	}
}




dp.draw(bd);
dp.draw(bd2);
dp.draw(bd3);
dp.draw(bd4);



//Display dp(-1);
//Display something
double dSize = Unit(12, "mm");
//Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
Point3d ptDraw=_Pt0;
pl1.addVertex(ptDraw+vx*dSize);
pl1.addVertex(ptDraw-vx*dSize);
pl2.addVertex(ptDraw-vy*dSize);
pl2.addVertex(ptDraw+vy*dSize);
pl3.addVertex(ptDraw-vz*dSize);
pl3.addVertex(ptDraw+vz*dSize);
	
dp.draw(pl1);
dp.draw(pl2);
dp.draw(pl3);

#End
#BeginThumbnail






#End
