#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
18.09.2009  -  version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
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
* date: 18.09.2009
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

if(_bOnInsert)
{
	if( insertCycleCount()>1 ){
		eraseInstance();
		return;
	}

	//if (_kExecuteKey=="")
	//	showDialogOnce();

	//_Map.setInt("nExecutionMode", 1);
	//showDialogOnce();
	//if (insertCycleCount()>1) { eraseInstance(); return; }
	PrEntity ssE(T("Please select Elements"),Element());
 	if (ssE.go())
	{
 		Entity ents[0];
 		ents = ssE.set();
 		for (int i = 0; i < ents.length(); i++ )
		 {
 			Element el = (Element) ents[i];
 			_Element.append(el);
 		 }
 	}
}

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

for (int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	if (!el.bIsValid())
		continue;
	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	
	Beam bmAll[]=el.beam();
	if (bmAll.length()<1)	
	{
		return;
	}
	
	Beam bmBlocking[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		if (bmAll[i].type()==_kSFBlocking)
		{
			bmBlocking.append(bmAll[i]);
		}
	}
	
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		Beam bmThisBmBlocks[0];
		Beam bmBlockLeft[0];
		Beam bmBlockRight[0];
		if (bm.hsbId()=="26")
		{
			double dWidth=bm.dD(vx);
			
			bmThisBmBlocks=bm.filterBeamsCapsuleIntersect(bmBlocking);
			for (int j=0; j<bmThisBmBlocks.length(); j++)
			{
				Vector3d vDir=bm.ptCen()-bmThisBmBlocks[j].ptCen();
				vDir.normalize();
				if (vDir.dotProduct(vx)>0)
					bmBlockLeft.append(bmThisBmBlocks[j]);
				else
					bmBlockRight.append(bmThisBmBlocks[j]);
			}
			Cut ctLeft (bm.ptCen()-vx*dWidth, vx);
			Cut ctRight (bm.ptCen()+vx*dWidth, -vx);
			for (int j=0; j<bmBlockLeft.length(); j++)
			{
				bmBlockLeft[j].addToolStatic(ctLeft, TRUE);
			}
			for (int j=0; j<bmBlockRight.length(); j++)
			{
				bmBlockRight[j].addToolStatic(ctRight, TRUE);
			}
			
			Beam bmNew=bm.dbCopy();
			bm.transformBy(-vx*(dWidth*0.5));
			bmNew.transformBy(vx*(dWidth*0.5));
			
			Beam bmAux[0];
			bmAux=Beam().filterBeamsHalfLineIntersectSort(bmAll, bmNew.ptCen(), vy);
			if (bmAux.length()>0)
				bmNew.stretchStaticTo(bmAux[0], TRUE);

			bmAux.setLength(0);
			bmAux=Beam().filterBeamsHalfLineIntersectSort(bmAll, bm.ptCen(), vy);
			if (bmAux.length()>0)
				bm.stretchStaticTo(bmAux[0], TRUE);

		}
	}
}

eraseInstance();
return;

















#End
#BeginThumbnail

#End
