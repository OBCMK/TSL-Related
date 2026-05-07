#Version 8
#BeginDescription
Reduces the length of blockings on either side by a defined distance

Modified by: Mick Kelly (mick.kelly@entekra.com)
Date: 01.05.2019  -  version 2.2



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 2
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
* --------------------------------
*
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 07.04.2010
* version 1.0: Release Version.
*
* date: 22.04.2010
* version 1.1: Add a Map on the beams so it can not be reduce twice by mistake
*
* date: 18.05.2010
* version 1.2: Fix with Sequence and erase Instance
*
* date: 02.02.2012
* version 1.3: Add a property so the beams can be reduce multiple times
*
* date: 25.04.2019
* version 1.5: RP: change vector for angled blocking
*
* date: 25.04.2019
* version 2.1: MK: Change of versioning or i port into Entekra Design
*
* date: 01.05.2019
* version 2.2: MK: change of sequence number 
*/

_ThisInst.setSequenceNumber(5000);

Unit (1,"mm");

//Properties
PropDouble dReduceDist (0, U(1), "Size to Reduce");
dReduceDist.setDescription(T("This Size will be reduce on each side of the blocking"));

String sArYesNo[] = {T("No"), T("Yes")};
PropString sReduce(0, sArYesNo, T("Allow to reduce multiple times"), 0);
sReduce.setDescription(T("If this option is set to yes it will reduce the size of hte blocking/dwans even if it was done before"));

int bReduce= sArYesNo.find(sReduce);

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

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _Element.length()==0 ){
	eraseInstance();
	return;
}

int arNBmTypesToReduce[] = { _kSFBlocking, _kBlocking, _kCantileverBlock};

int nErase=false;

for( int e=0; e<_Element.length(); e++ )
{
	
	Element el=_Element[e];
	if (!el.bIsValid())
		continue;

	CoordSys cs=el.coordSys();
	Vector3d vx=cs.vecX();
	Vector3d vy=cs.vecY();
	Vector3d vz=cs.vecZ();
	Point3d ptOrgEl=cs.ptOrg();
	
	Beam bmToReduce[0];
	Beam bmAll[]=el.beam();
	
	Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
	
	for (int i=0; i<bmAll.length(); i++)
	{
		Beam bm=bmAll[i];
		int nType=bm.type();
		
		if( arNBmTypesToReduce.find(nType) != -1)
		{
			Map mp=bm.subMap("mpReduce");
			if (!mp.hasInt("nReduce") || bReduce)
			{
				bmToReduce.append(bm);
			}
		}
	}

	for (int i=0; i<bmToReduce.length(); i++)
	{
		Beam bm=bmToReduce[i];
		Vector3d vxBm=bm.vecX();
		Beam bmToStretchLeft[]=Beam().filterBeamsHalfLineIntersectSort(bmVer, bm.ptCen(), vxBm);
		if (bmToStretchLeft.length()>0)
		{
			Point3d ptAllLeft[]=bmToStretchLeft[0].envelopeBody(FALSE, TRUE).intersectPoints(Line (bm.ptCen(), vxBm));
			if (ptAllLeft.length()>0)
			{
				Point3d ptCutLeft=ptAllLeft[0];
				Vector3d cutVecLeft = bmToStretchLeft[0].vecX().crossProduct(bmToStretchLeft[0].vecD(el.vecZ()));
				if (cutVecLeft.dotProduct(vxBm) < 0)
				{
					cutVecLeft *= -1;
				}
				ptCutLeft=ptCutLeft-cutVecLeft*dReduceDist;
				Cut ctLeft (ptCutLeft, cutVecLeft);
				bm.addToolStatic(ctLeft);
				
			}
		}
		
		Beam bmToStretchRight[]=Beam().filterBeamsHalfLineIntersectSort(bmVer, bm.ptCen(), -vxBm);
		if (bmToStretchRight.length()>0)
		{
			Point3d ptAllRight[]=bmToStretchRight[0].envelopeBody(FALSE, TRUE).intersectPoints(Line (bm.ptCen(), -vxBm));
			if (ptAllRight.length()>0)
			{
				Point3d ptCutRight=ptAllRight[0];
				Vector3d cutVecRight = bmToStretchLeft[0].vecX().crossProduct(bmToStretchLeft[0].vecD(el.vecZ()));
				if (cutVecRight.dotProduct(vxBm) > 0)
				{
					cutVecRight *= -1;
				}
				ptCutRight=ptCutRight - cutVecRight*dReduceDist;
				Cut ctRight (ptCutRight, cutVecRight);
				bm.addToolStatic(ctRight);
			}
		}
		Map mp;
		mp.setInt("nReduce", TRUE);
		bm.setSubMap("mpReduce", mp);
		nErase=true;
	}
	
}

if (_bOnElementConstructed || nErase)
{
	eraseInstance();
	return;
}









#End
#BeginThumbnail














#End