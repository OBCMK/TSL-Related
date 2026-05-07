#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
28.01.2011  -  version 1.1
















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
*  Copyright (C) 2011 by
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
* date: 28.01.2011
* version 1.1: Release Version
*
*/

_ThisInst.setSequenceNumber(-80);

PropDouble dMaxLength (0, U(5400), T("Maximum length"));

Unit(1,"mm"); // script uses mm

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	//showDialogOnce();
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	if (_kExecuteKey=="")
		showDialogOnce();
	
	PrEntity ssE("\n"+T("Select a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}


int nErase=FALSE;

for (int e=0; e<_Element.length(); e++)
{
	Element el=_Element[e];
	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0=csEl.ptOrg();

	Beam bmAll[]=el.beam();
	Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
	Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAll);
	
	Beam bmHeader[0];

	for (int i=0; i<bmHor.length(); i++)
	{
		Beam bm=bmHor[i];
		if (bm.beamCode().token(0)=="H")
		{
			bmHeader.append(bm);
		}
	}
	
	if (bmVer.length()<1)	
	{
		continue;
	}
	else
	{
		nErase=TRUE;
	}

	if (bmHeader.length()<1)
	{
		continue;
	}

	Beam bmValidVer[0];
	for (int i=0; i<bmVer.length(); i++)
	{
		Beam bm=bmVer[i];
		int nType=bm.type();
		if ( nType==_kKingStud || nType==_kSFSupportingBeam || nType==_kSFStudLeft || nType==_kSFStudRight)
		{
			continue; 
		}
		else
		{
			bmValidVer.append(bm);
			//reportNotice("\n"+bm.handle());
		}
	}
	
	Opening opAll[]=el.opening();
	
	Plane pln (el.ptOrg(), vy);
	
	PlaneProfile ppOpAll(pln);
	for (int i=0; i<opAll.length(); i++)
	{
		Opening op=opAll[i];
		PLine pl=op.plShape();
		PlaneProfile ppShapeOp(pl);
		LineSeg ls=ppShapeOp.extentInDir(vx);
		PLine plOpening(vy);
		LineSeg lsNew(ls.ptStart()+vz*U(200), ls.ptEnd()-vz*U(200));
		plOpening.createRectangle(lsNew, vx, vz);
		plOpening.vis(2);
		int a = ppOpAll.joinRing(plOpening, false);
	}
	
	ppOpAll.vis(3);
	
	Point3d ptAllStuds[0];
	Beam bmTop=bmHeader[0];
	
	Beam bmValidStuds[]=bmTop.filterBeamsCapsuleIntersect(bmValidVer);
	bmValidStuds=vx.filterBeamsPerpendicularSort(bmValidStuds);
	
	for (int i=0; i<bmValidStuds.length(); i++)
	{
		Point3d ptCenter=bmValidStuds[i].ptCen();
		if (ppOpAll.pointInProfile(ptCenter)!=_kPointInProfile)
		{
			ptAllStuds.append(ptCenter);
		}
	}
	
	for (int b=0; b<bmHeader.length(); b++)
	{
		
		Beam bm=bmHeader[b];
		
		Vector3d vecDirection=vx;
			
		Point3d ptLeft, ptRight;
		int nTimes=0;
		
		Beam bmToSplit=bm;	
		
		do
		{
			nTimes++;
			
			Body bdBm=bmToSplit.realBody();
			Point3d ptExt[]=bdBm.extremeVertices(vecDirection);
			if (ptExt.length()<1)	continue;
			
			ptLeft=ptExt[0];
			ptRight=ptExt[ptExt.length()-1];
			ptLeft.vis(2);
			ptRight.vis(3);
			
			Point3d ptElOrg=ptLeft;
			vecDirection.vis(ptElOrg, 1);
			
			Line lnX (ptElOrg, vecDirection);
			Line lnY (ptElOrg, vy);
			Plane plnBottom (ptElOrg, vy);
			Plane plnFront (ptElOrg, vz);
			
			Point3d ptSplit=ptLeft;


			ptSplit=plnBottom.closestPointTo(ptSplit);
			ptSplit=ptSplit+vecDirection*U(dMaxLength);
			int bTryAgain=TRUE;
			
			if (vecDirection.dotProduct(ptRight-ptSplit)<0)
			{
				break;
			}

			int nIndex=-1;
			double dMinDist=U(1000000);
			for (int  i=0; i< ptAllStuds.length(); i++)
			{
				double dDist=vx.dotProduct(ptSplit-ptAllStuds[i]);
				if (dDist<dMinDist && dDist>-U(1))
				{
					nIndex=i;
				}
			}
			
			if (nIndex!=-1)
			{
				if (abs(vx.dotProduct(ptLeft-ptAllStuds[nIndex]))>dMaxLength)
				{
					//reportMessage("There is no a valid split location for beam "+bmToSplit.handle());
					nIndex=-1;
				}
				else
				{
					if (vx.dotProduct(ptAllStuds[nIndex]-ptLeft)>U(38))
					{
						Point3d ptNewSplit=ptAllStuds[nIndex];
						if (bmToSplit.solidLength()>100)
						{
							Beam bmRes=bmToSplit.dbSplit(ptNewSplit, ptNewSplit);
							ptAllStuds.removeAt(nIndex);
							if(vx.dotProduct(bmRes.ptCen()-ptLeft)>vx.dotProduct(bmToSplit.ptCen()-ptLeft))
								bmToSplit=bmRes;
						}
					}
				}
			}
			
			if (nTimes==19)
			{
				reportNotice("\n"+"There is no a valid split location for beam "+bmToSplit.handle() +" in element "+ el.number());
			}
		}while(bmToSplit.solidLength()>dMaxLength && nTimes<20);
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
