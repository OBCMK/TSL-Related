#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
18.09.2009  -  version 1.0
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
* date: 18.09.2008
* version 1.0: Release Version
*
*/

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//-----------------------------------------------------------------------------------------------------------------------------------
//                                                                           Insert

if(_bOnInsert){
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialogOnce();
		
	PrEntity ssE("\n"+T("Select 2 Walls Connected"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	if (_Element.length()!=2)
	{
		eraseInstance();
		return;
	}
	
	//ExecutionMode set to Insert
	_Map.setInt("ExecutionMode",0);
	
	return;
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_bOnElementConstructed)
{
	_Map.setInt("ExecutionMode",0);
}

if( _Element.length()<1 ){
	eraseInstance();
	return;
}

String strChangeEntity = T("Reapply Wall Connection");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity)
{
	_Map.setInt("ExecutionMode", 0);
}

//Execution modes:
	//0 = Insert
	//1 = Recalc (default)
	//2 = Edit
	//3 = Delete
	//4 = ...
int nExecutionMode = 1;
if( _Map.hasInt("ExecutionMode") )
{
	nExecutionMode = _Map.getInt("ExecutionMode");
}

_Map.setInt("ExecutionMode", 1);

//-----------------------------------------------------------------------------------------------------------------------------------
//                                      Loop over all elements.

int nColor=32;

ElementWall elWall[0];
String strWallNames[0];

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (el.bIsValid())
	{
		elWall.append(el);
	}
}


double dHeightAr[]={600, 1200, 1800};

String sValidElements[]={"G","H"};
//
ElementWall elM;
ElementWall elF;
for (int j=0; j<elWall.length(); j++)
{
	ElementWall el=elWall[j];
	Element elCon[] = el.getConnectedElements();
	String strNameThis=el.code()+el.number();
	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	Beam bmAll[]=el.beam();
	Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
	Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAll);
	if (bmVer.length()<1)	
	{
		return;
	}
	double dBeamWidth=bmVer[0].dD(vx);
	double dBeamHeight=bmVer[0].dD(vz);

	for (int c=0; c<elCon.length(); c++)
	{
		//Element elC=elCon[i];//dPosZOutlineFront
		ElementWall elC = (ElementWall) elCon[c];
		if (elC.bIsValid())
		{
			if (sValidElements.find(elC.code(),-1)==-1)
				continue;

				PLine plOutline=elC.plOutlineWall();
				Line lnEl(el.ptOrg()-el.vecZ()*U(dBeamHeight*0.5),el.vecX());
				Line lnElC(elC.ptOrg()-elC.vecZ()*U(45),elC.vecX());
				//Point3d ptArr[]=el.plOutlineWall().vertexPoints(TRUE);
				//int nIntersection=FALSE;
				
				Point3d ptInter = lnEl.closestPointTo(lnElC);
				
				for (int c=0; c<dHeightAr.length(); c++)
				{
					Point3d ptBlock=ptInter+vy*dHeightAr[c];

					Beam bmFullBlock;
					bmFullBlock.dbCreate(ptBlock, vx, vy, vz, U(10), dBeamWidth, dBeamHeight, 0, 0, 0);
					bmFullBlock.setGrade(bmAll[0].grade());
					bmFullBlock.setMaterial(bmAll[0].material());
					bmFullBlock.setType(_kSFBlocking);
					bmFullBlock.setName("BLOCKING");
					bmFullBlock.setColor(32);
					bmFullBlock.assignToElementGroup(el, TRUE, 0, 'Z');
					Beam bmAux[0];
					bmAux=Beam().filterBeamsHalfLineIntersectSort(bmVer, ptBlock, vx);
					if (bmAux.length()>0)
						bmFullBlock.stretchStaticTo(bmAux[0], TRUE);
						
					bmAux.setLength(0);
					bmAux=Beam().filterBeamsHalfLineIntersectSort(bmVer, ptBlock, -vx);
					if (bmAux.length()>0)
						bmFullBlock.stretchStaticTo(bmAux[0], TRUE);

				}				

		}
	}
}


eraseInstance();
return;

assignToElementGroup(elF, TRUE, 0, 'I');
_Map.setInt("nExecutionMode", 1);
/*
Display dp(nColorDisp);
//Display something
double dSize = Unit(25, "mm");
//Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
PLine pl4(_ZW);
PLine pl5(_ZW);
Point3d ptDraw=_Pt0;
ptDraw=ptDraw+vx*U(10)+vy*U(10)-vz*U(45);
pl1.addVertex(ptDraw+vx*dSize);
pl1.addVertex(ptDraw-vx*dSize);
pl2.addVertex(ptDraw-vy*dSize);
pl2.addVertex(ptDraw+vy*dSize);
pl3.addVertex(ptDraw-vz*dSize);
pl3.addVertex(ptDraw+vz*dSize);
pl4.addVertex(ptDraw+vx*dSize);
pl4.addVertex(ptDraw+vz*dSize);
pl5.addVertex(ptDraw-vx*dSize);
pl5.addVertex(ptDraw-vz*dSize);

dp.draw(pl1);
dp.draw(pl2);
dp.draw(pl3);
dp.draw(pl4);
dp.draw(pl5);


*/













#End
#BeginThumbnail


#End
