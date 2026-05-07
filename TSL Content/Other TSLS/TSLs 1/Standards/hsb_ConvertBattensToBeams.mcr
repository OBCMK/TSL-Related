#Version 8
#BeginDescription
* Created by: Alberto Jena (aj@hsb-cad.com)
* date: 02.12.2010
* version 1.0: Release Version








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
*  Copyright (C) 2009 by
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
* date: 12.06.2009
* version 1.0: Release Version
*
* date: 12.08.2009
* version 1.1: 	Offset the horizontal battens 5mm on openings
*				Fix the interference of vertical batens above and bellow the openings with the horizontal ones.
*/

Unit(1,"mm"); // script uses mm

int nValidZones[]={1,2,3,4,5,6,7,8,9,10};
int nRealZones[]={1,2,3,4,5,-1,-2,-3,-4,-5};
PropInt nZones (0, nValidZones, T("Zone to Convert the Battens"));

PropString sName(0, " ", T("Beam Name"),1);
sName.setDescription(T("Set the name of the battens"));

PropString sMaterial(1, " ", T("Beam Material"),1);
sMaterial.setDescription(T("Set the material of the battens"));

PropString sGrade(2, " ", T("Beam Grade"),1);
sGrade.setDescription(T("Set the grade of the battens"));

PropInt nColor (0, -1, T("Beam Color"));
nColor.setDescription("Set the color of the battens");

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

int nZone=nRealZones[nValidZones.find(nZones, 0)];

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

int nErase=FALSE;

for( int e=0; e<_Element.length(); e++ )
{
	ElementWall el = (ElementWall) _Element[e];
	if (!el.bIsValid()) continue;

	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrgEl=cs.ptOrg();
	_Pt0=ptOrgEl;

	//Some values and point needed after
	Point3d ptFront=el.zone(nZone).coordSys().ptOrg(); ptFront.vis(1);
	
	Plane plnFront (ptFront, vz);
	
	PlaneProfile ppAllOpenings[0];
	Point3d ptCentArr[0];
	
	Sheet shAll[]=el.sheet(nZone);
	ElemZone ez=el.zone(nZone);
	
	Beam bmAll[0];	
	Beam bmToCheck[0];
	
	double dBattenWidth=ez.dVar("width");
	double dBattenHeight=ez.dH();

	//reportNotice ("\n"+ bmToCheck.length());
	for (int n=0; n<shAll.length(); n++)
	{
		
		shAll[n].setDH(ez.dH());
		Body bdSheet=shAll[n].realBody();
		Beam bm;
		bm.dbCreate(bdSheet);
		bm.setName(sName);
		bm.setMaterial(sMaterial);
		bm.setGrade(sGrade);
		bm.setType(_kBeam);
		if (nColor>-1)
			bm.setColor(nColor);
		bm.assignToElementGroup(el, TRUE, nZone, 'Z');
		bmAll.append(bm);
		//if (shAll[n].dW()>shAll[n].dL()) //12/08/2009
		{
			bmToCheck.append(bm);
		}
	}
	
	for (int n=0; n<shAll.length(); n++)
	{
		shAll[n].dbErase();
	}
	
	if (bmToCheck.length()>0)
		nErase=TRUE;
	
	/*
	for (int n=0; n<bmToCheck.length(); n++)
	{
		
		//if (abs(bmToCheck[n].dD(vy)-ez.dH())>U(0.1)) //12/08/2009
		{
			Beam bm=bmToCheck[n];

			bm.setD(vz, ez.dH());
			PlaneProfile ppSheet(cs);
			ppSheet=bm.realBody().shadowProfile(plnFront);
			
			int bNeedFix=TRUE;
			for (int i=0; i<ppAllOpenings.length(); i++)
			{
				PlaneProfile ppSh=ppSheet;
				ppSh.intersectWith(ppAllOpenings[i]);
				if ((ppSh.area()/U(1)*U(1))>U(5))
				{

					double dDistToMove=bm.dD(vy)-ez.dVar("width");
					dDistToMove=dDistToMove*0.5;
					Vector3d vzSh(bm.ptCen()-ptCentArr[i]);
					vzSh.normalize();
					
					if (vy.dotProduct(vzSh)>0)
					{
						dDistToMove=-dDistToMove;
					}
					
					bm.setD(vy, ez.dVar("width"));
					bm.transformBy(vy*dDistToMove);

					bNeedFix=FALSE;

					break;
				}
			}
			if (bNeedFix)
			{
				//Top or bottom of the element
				double dDistToMove=bm.dD(vy)-ez.dVar("width");
				dDistToMove=dDistToMove*0.5;
				
				if (vy.dotProduct(bm.ptCen()-el.ptOrg())<U(100))
				{
					dDistToMove=-dDistToMove;
				}
					
				bm.setD(vy, ez.dVar("width"));
				bm.transformBy(vy*dDistToMove);
			}
			
			bm.realBody().vis(1);
			Beam bmAllNoThis[]=bm.filterGenBeamsNotThis(bmAll);
			Beam bmPosibleToCut[]=bm.filterBeamsCapsuleIntersect(bmAllNoThis);
			for (int i=0; i<bmPosibleToCut.length(); i++)
			{
				if (bmPosibleToCut[i].hasTConnection(bm, U(50), TRUE));
				{
					bmPosibleToCut[i].realBody().vis(2);
					Vector3d vDirBm=bm.ptCen()-bmPosibleToCut[i].ptCen();
					vDirBm.normalize();
					Vector3d vxBm=bmPosibleToCut[i].vecX();
					if (vxBm.dotProduct(vDirBm)<U(0))
						vxBm=-vxBm;
					
					Line ln(bmPosibleToCut[i].ptCen(), vxBm);
					Point3d ptToCut[]=bm.envelopeBody(FALSE, TRUE).intersectPoints(ln);
					if (ptToCut.length()>0)
					{
						//reportNotice("yes");
						Cut ct (ptToCut[0]-vxBm*U(3), vxBm);
						bmPosibleToCut[i].addToolStatic(ct);
					}
				}
			}
		}
	}*/
}

if (nErase)
{
	eraseInstance();
	return;
}









#End
#BeginThumbnail







#End
