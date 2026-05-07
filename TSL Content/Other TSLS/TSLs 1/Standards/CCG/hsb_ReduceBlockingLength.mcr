#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
18.05.2010  -  version 1.2

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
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
*/

_ThisInst.setSequenceNumber(50);

Unit (1,"mm");

//Properties
PropDouble dReduceDist (0, U(1), "Size to Reduce");
dReduceDist.setDescription(T("This Size will be reduce on each side of the blocking"));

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

int arNBmTypesToReduce[] = { _kSFBlocking, _kBlocking};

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
			if (!mp.hasInt("nReduce"))
				bmToReduce.append(bm);
		}
	}
//	reportNotice(bmToReduce.length());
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
				ptCutLeft=ptCutLeft-vxBm*dReduceDist;
				Cut ctLeft (ptCutLeft, vxBm);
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
				ptCutRight=ptCutRight+vxBm*dReduceDist;
				Cut ctRight (ptCutRight, -vxBm);
				bm.addToolStatic(ctRight);
			}
		}
		Map mp;
		mp.setInt("nReduce", TRUE);
		bm.setSubMap("mpReduce", mp);
//		reportNotice("reduce"+i);
		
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
