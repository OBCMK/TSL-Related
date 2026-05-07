#Version 8
#BeginDescription
Created by: Alberto Jena (aj@hsb-cad.com)
date: 23.02.2011
version: 1.3





#End
#Type O
#NumBeamsReq 0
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

* REVISION HISTORY
* -------------------------
*
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 09.02.2011
* version 1.0: Release Version
*
* date: 10.02.2011
* version 1.1: Change color to 81
*
* date: 10.02.2011
* version 1.2: Fix issue with opening assembly
*
* date: 23.02.2011
* version 1.3: Add the label N to the beams that are notch
*/

_ThisInst.setSequenceNumber(-60);

Unit(1,"mm"); // script uses mm

int nColor=81;

if(_bOnInsert) {
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	PrEntity ssE (T("Please select Openings"),Opening());
	
	Opening opAll[0];
	
	if (ssE.go())
	{
		Entity ents[0];
		ents = ssE.set();
		for (int i = 0; i < ents.length(); i++ )
		{
 			Opening op = (Opening) ents[i];
			if (op.bIsValid())
			{
 				opAll.append(op);
			}
 		}
	}
	
	//Insert the TSL again for each Element
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];

	Map mpToClone;
	mpToClone.setInt("ExecutionMode",0);
	
	for (int i = 0; i < opAll.length(); i++ )	
	{
		Opening op=opAll[i];
		Element el=op.element();
		lstEnts.setLength(0);
		lstEnts.append(el);
		lstEnts.append(op);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString, TRUE, mpToClone);
	}
	eraseInstance();
	return;
}

if (_bOnDbCreated || _bOnInsert){	setPropValuesFromCatalog(_kExecuteKey);}

Element el=(Element) _Entity[0];
if (!el.bIsValid())
{
	eraseInstance();
	return;
}

OpeningSF op=(OpeningSF) _Entity[1];
if (!op.bIsValid())
{
	eraseInstance();
	return;
}

String strChangeEntity = T("Recreate Secondary Header");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity )
{
	_Map.setInt("ExecutionMode", 0);
}

if (_bOnElementConstructed)
{
	_Map.setInt("ExecutionMode",0);
}

int nExecutionMode = 1;
if (_Map.hasInt("ExecutionMode"))
{
	nExecutionMode = _Map.getInt("ExecutionMode");
}

CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
_Pt0=csEl.ptOrg();

Beam bmAll[]=el.beam();
if (bmAll.length()<1)
	return;

Point3d ptFrontEl=csEl.ptOrg();
double dA=el.dBeamWidth();
Point3d ptBackEl=ptFrontEl-vz*el.dBeamWidth();

Beam bmHeader[0];
Beam bmVertical[0];

bmVertical=vx.filterBeamsPerpendicularSort(bmAll);

for (int i=0; i<bmAll.length(); i++)
{
	Beam bm=bmAll[i];
	if (bm.beamCode().token(0)=="H")
	{
		bmHeader.append(bm);
	}
}

PLine plOpShape=op.plShape();
Point3d ptOpCen;
ptOpCen.setToAverage(plOpShape.vertexPoints(true));

Plane plnOp (ptOpCen, vx);

//Find the Module information for that opening
String sThisModule="";
for (int i=0; i<bmVertical.length(); i++)
{
	Beam bm=bmVertical[i];
	if (vx.dotProduct(bm.ptCen()-ptOpCen)>0)
	{
		sThisModule=bm.module();
		_Map.setString("sModule", sThisModule);
		break;
	}
}

TslInst tlsAll[]=el.tslInstAttached();
for (int i=0; i<tlsAll.length(); i++)
{
	String sName = tlsAll[i].scriptName();
	if (sName == scriptName() && tlsAll[i].handle()!= _ThisInst.handle())
	{
		Map mp=tlsAll[i].map();
		if (mp.hasString("sModule"))
		{
			String sModule=mp.getString("sModule");
			if (sModule==sThisModule)
			{
				if (_Map.hasEntity("bm"))
				{
					Entity ent=_Map.getEntity("bm");
					ent.dbErase();
				}
				eraseInstance();
				return;
			}
		}
	}
}



//Find the Beam that are part of that module
Beam bmThisOp[0];
for (int i=0; i<bmVertical.length(); i++)
{
	Beam bm=bmVertical[i];
	String sMod=bm.module();
	if (sMod==sThisModule)
	{
		bmThisOp.append(bm);
	}
}

if(bmThisOp.length()<2)
{
	return;
}

//Find the most left and right beams of the opening
Beam bmLeft=bmThisOp[0];
Beam bmRight=bmThisOp[bmThisOp.length()-1];

//Finf the closest point of the headers to the front of the pannel
Point3d ptHeaders[0];
for (int i=0; i<bmHeader.length(); i++)
{
	Beam bm=bmHeader[i];
	ptHeaders.append(bm.ptCen());
}

ptHeaders=plnOp.projectPoints(ptHeaders);

if (ptHeaders.length()<1)
{
	return;
}

//Find the closes point to one side of the element
double dMinDist=U(10000);
Vector3d vDir=vz;
Point3d ptClosest;
for (int i=0; i<ptHeaders.length(); i++)
{
	
	Point3d pt=ptHeaders[i];pt.vis();
	if (abs(vz.dotProduct(pt-ptFrontEl))<dMinDist)
	{
		Vector3d vAux=pt-ptFrontEl;
		ptClosest=ptBackEl;
		if(vDir.dotProduct(vAux)<0)
			vDir=-vDir;
		dMinDist=abs(vz.dotProduct(pt-ptFrontEl));
	}
	if (abs(vz.dotProduct(pt-ptBackEl))<dMinDist)
	{
		Vector3d vAux=pt-ptBackEl;
		ptClosest=ptFrontEl;
		if(vDir.dotProduct(vAux)<0)
			vDir=-vDir;
		dMinDist=abs(vz.dotProduct(pt-ptBackEl));
	}
}

Line ln(ptHeaders[0], -vDir);
ptHeaders=ln.orderPoints(ptHeaders, 0);

//Find the point to create the new header and if there is space to do it
double dWidthHeader=bmHeader[0].dD(vz);
double dHeightHeader=bmHeader[0].dD(vy);
Point3d ptForNewHeader=ptHeaders[0]+vDir*dWidthHeader;

double dAux=abs(vz.dotProduct(ptForNewHeader-ptClosest));

ptClosest.vis();

if(abs(vz.dotProduct(ptForNewHeader-ptClosest))<dWidthHeader)
{
	reportMessage("There is no space available to add a new Header");
	eraseInstance();
	return;
}

//Create a Display of the TSL
//Line lnX(ptHeaders[0], vx);
Line lnCenterHeader(ptForNewHeader, vx);
Point3d ptLeftDisp=lnCenterHeader.closestPointTo(bmLeft.ptCen());
Point3d ptRightDisp=lnCenterHeader.closestPointTo(bmRight.ptCen());

LineSeg ls(ptLeftDisp, ptRightDisp);

Display dp (-1);
dp.draw(ls);


//Find the length of the new header
double dLengthHeader=abs(vx.dotProduct(ptLeftDisp-ptRightDisp));
dLengthHeader=dLengthHeader+(bmLeft.dD(vx)*0.5)+(bmRight.dD(vx)*0.5);

if (nExecutionMode==0)
{
	if (_Map.hasEntity("bm"))
	{
		Entity ent=_Map.getEntity("bm");
		ent.dbErase();
	}
	
	Beam bmNewHeader;
	bmNewHeader.dbCreate(ls.ptMid(), vx, vy, vz, dLengthHeader, dHeightHeader, dWidthHeader);
	bmNewHeader.setName(bmHeader[0].name());
	bmNewHeader.setMaterial(bmHeader[0].material());
	bmNewHeader.setGrade(bmHeader[0].grade());
	bmNewHeader.setInformation(bmHeader[0].information());
	bmNewHeader.setSubLabel(bmHeader[0].subLabel());
	bmNewHeader.setModule(bmLeft.module());
	bmNewHeader.setType(_kHeader);
	bmNewHeader.setColor(nColor);
	bmNewHeader.assignToElementGroup(el, true, 0, 'Z');
	
	Beam bm=bmNewHeader;
	
	_Map.setEntity("bm", bmNewHeader);
	
	Body bdCut=bm.realBody();
	
	Point3d ptShiftedCentre=bm.ptCen()-vDir*U(5)+vy*U(5);
	BeamCut bmCut(ptShiftedCentre, bm.vecX(), bm.vecY(), bm.vecZ(), U(10000), (bm.dD(bm.vecY())+U(10)), (bm.dD(bm.vecZ())+U(10)));
	
	for(int j=0; j<bmThisOp.length(); j++)
	{
		Beam bm=bmThisOp[j];
		Body bdThisBm=bm.envelopeBody(false, false);
		if (bdThisBm.hasIntersection(bdCut))
		{
			bm.addToolStatic(bmCut);
			bm.setLabel("N");

		}
	}
	_Map.setInt("ExecutionMode",1);
}

_ThisInst.assignToElementGroup(el, true, 0, 'T');







#End
#BeginThumbnail







#End
