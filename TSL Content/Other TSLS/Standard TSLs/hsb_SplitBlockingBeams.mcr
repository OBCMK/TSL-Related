#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
13.08.2010  -  version 1.4









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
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
* date: 10.09.2009
* version 1.0: Release Version
*
* date: 16.09.2009
* version 1.1: Bugfix
*
* date: 18.05.2010
* version 1.2: Fix with Sequence and erase Instance
*
* date: 10.06.2010
* version 1.3: Remove a report notice
*
* date: 13.08.2010
* version 1.4: Copy the beam code of the parent beam to all the Dwangs Created
*
*/

_ThisInst.setSequenceNumber(-100);

Unit(1,"mm"); // script uses mm

int nBmType[0];
String sBmName[0];

nBmType.append(_kSFJackOverOpening);			sBmName.append("JACKS");
nBmType.append(_kSFJackUnderOpening);			sBmName.append("JACKS");
nBmType.append(_kCrippleStud);					sBmName.append("CRIPPLE");
nBmType.append(_kSFTransom);						sBmName.append("TRANSOM");
nBmType.append(_kKingStud);						sBmName.append("STUD");
nBmType.append(_kSill);								sBmName.append("SILL");
nBmType.append(_kSFAngledTPLeft);				sBmName.append("TOPPLATE");
nBmType.append(_kSFAngledTPRight);				sBmName.append("TOPPLATE");
nBmType.append(_kSFBlocking);						sBmName.append("BLOCKING");
nBmType.append(_kSFSupportingBeam);			sBmName.append("CRIPPLE");
nBmType.append(_kStud);							sBmName.append("STUD");

double dMinLength=U(50);


if(_bOnInsert)
{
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
	return;
}

if (_Element.length()==0)
{
	eraseInstance();
	return;
}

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
	if (bmVer.length()<1)	
	{
		return;
	}
	
	Beam bmToSplit[0];
	
	Beam bmNoBlocking[0];
	for (int i=0; i<bmAll.length(); i++)
	{
		if (bmAll[i].beamCode().token(0)=="D")
		{
			bmAll[i].setType(_kSFBlocking);
			bmAll[i].setName("BLOCKING");
			bmToSplit.append(bmAll[i]);
		}
		else
		{
			bmNoBlocking.append(bmAll[i]);
		}
	}
	
	double dBeamWidth=bmVer[0].dD(vx);
	double dBeamHeight=bmVer[0].dD(vz);

	PlaneProfile ppShapeBeams(csEl);
	Plane plnZ (csEl.ptOrg(), vz);
	
	for (int i=0; i<bmHor.length(); i++)
	{
		Beam bm=bmHor[i];
		if (bm.beamCode().token(0)!="D")
		{
			PlaneProfile ppBm(csEl);
			ppBm = bm.realBody().extractContactFaceInPlane(plnZ, U(dBeamHeight));
			
			ppBm .transformBy(U(0.01)*vy.rotateBy(i*123.456,vz));
			ppBm.shrink(-U(2));
			ppShapeBeams.unionWith(ppBm);
		}
	}
	ppShapeBeams.shrink(U(2));
	ppShapeBeams.vis(1);

	
	Point3d ptCentPointBeams[0];
	for (int i=0; i<bmToSplit.length(); i++)
	{
		Point3d ptToSplit[0];
		//central line in the split beam
		//Vector3d vxBm=bmToSplit[i].vecX();
		Vector3d vxBm=vx;
		Line lnSplitBm(bmToSplit[i].ptCen(),vx); 
		Beam bm=bmToSplit[i];
		double dBmH=bm.dD(bm.vecY());
		double dBmW=bm.dD(bm.vecZ());
		//find the points where the beams have intersection
		for(int j=0; j<bmVer.length(); j++)
		{
			
			Point3d ptIntersection[0];
			Body bdAll=bmVer[j].envelopeBody(TRUE, TRUE);
			ptIntersection.append(bdAll.intersectPoints(lnSplitBm));
			//Beam arBeamHit[] = Beam().filterBeamsHalfLineIntersectSort(arElementBeams, ptBm ,vecBm );

			if (j==0)
			{
				if (ptIntersection.length()>=1)
					ptToSplit.append(ptIntersection[ptIntersection.length()-1]);
			}
			else if (j==bmVer.length()-1)
			{
				if (ptIntersection.length()>=1)
					ptToSplit.append(ptIntersection[0]);
			}
			else if (ptIntersection.length()>1)
			{
				ptToSplit.append(ptIntersection[0]);
				ptToSplit.append(ptIntersection[ptIntersection.length()-1]);
				//LineSeg ls1 (ptIntersection[0], ptIntersection[ptIntersection.length()-1]);
				
				//ls1.ptMid().vis();
				//Beam bmLeft[]=Beam().filterBeamsHalfLineIntersectSort(bmVer, bmToSplit[i].ptCen(), vxBm);
				
					
			}
		}


		//ptToSplit.removeAt(0);
		//ptToSplit.removeAt(ptToSplit.length()-1);
		
		Beam bmAllBlocking[0];
		for(int j=0; j<ptToSplit.length(); j+=2)
		{
			//take the points where the nwe beam will be located
			ptToSplit[j].vis(2);
			//ptToSplit[j+1].vis(2);
			
			LineSeg ls(ptToSplit[j], ptToSplit[j+1]);
			double dNewLength=(ptToSplit[j]-ptToSplit[j+1]).length();
			if (dNewLength>dMinLength)
			{
				Beam bmBlock;
				bmBlock.dbCreate(ls.ptMid(), bm.vecX(), bm.vecY(), bm.vecZ(), dNewLength, dBmH, dBmW , 0, 0, 0);
				bmBlock.setType(_kSFBlocking);
				bmBlock.setName("BLOCKING");
				bmBlock.setMaterial(bm.material());
				bmBlock.setGrade(bm.grade());
				bmBlock.setColor(bm.color());
				bmBlock.setBeamCode(bm.beamCode());
				bmBlock.assignToElementGroup(el, TRUE, 0, 'Z');
				bmAllBlocking.append(bmBlock);
			}
		}
		
		for (int b = 0 ; b < bmAllBlocking.length(); b++)
		{
			Beam bm=	bmAllBlocking[b];
			PlaneProfile ppBm = bm.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(plnZ, dBeamHeight);
			ppBm.intersectWith(ppShapeBeams);
			if (ppBm.area()/(U(1)*U(1)) > U(10))
				bm.dbErase();
		}
	}
	for (int i=0; i<bmToSplit.length(); i++)
	{
		bmToSplit[i].dbErase();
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
