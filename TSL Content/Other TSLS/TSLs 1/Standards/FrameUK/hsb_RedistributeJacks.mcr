#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
09.02.2011  -  version 1.4










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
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
* date: 12.01.2011
* version 1.0: Release Version
*
* date: 13.01.2011
* version 1.1: Change Jacks Distribution
*
* date: 18.01.2011
* version 1.3: Analise if the top beam it's not cover by a flat beam on top of the panel
*
* date: 09.02.2011
* version 1.4: Fix issue witn module information not going to some of the Jacks
*/

_ThisInst.setSequenceNumber(-110);

Unit(1,"mm"); // script uses mm

int nBmTypeBottom[0];
int nBmTypeTop[0];
//nBmTypeBottom.append(_kBrace);
nBmTypeBottom.append(_kSFJackUnderOpening);
nBmTypeTop.append(_kSFJackOverOpening);
//nBmTypeBottom.append(_kSill);

if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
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
	
	Plane pln (csEl.ptOrg(), vz);
	
	Opening opAll[]=el.opening();
	Opening opWindows[0];
	
	for (int i=0; i<opAll.length(); i++)
	{
		if (opAll[i].openingType()==_kWindow || opAll[i].openingType()==_kOpening)
			opWindows.append(opAll[i]);
	}
	
	if (opWindows.length()<1)
		continue;
	
	Beam bmAll[]=el.beam();
	Beam bmHor[]=vy.filterBeamsPerpendicularSort(bmAll);
	Beam bmToCheckBottom[0];
	Beam bmToCheckTop[0];
		
	for (int i=0; i<bmAll.length(); i++)
	{
		int nBeamType=bmAll[i].type();
		if (nBmTypeBottom.find(nBeamType, -1) != -1)
		{
			bmToCheckBottom.append(bmAll[i]);
		}else if (nBmTypeTop.find(nBeamType, -1) != -1)
		{
			bmToCheckTop.append(bmAll[i]);
		}
	}

	for (int i=0; i<bmHor.length(); i++)
	{
		if (bmHor[i].beamCode().token(0)=="H")
		{
			bmHor.removeAt(i);
			i--;
		}

	}
	
	Sheet shAll[]=el.sheet();

	for (int o=0; o<opWindows.length(); o++)
	{
		Opening op=opWindows[o];
		PLine plOp=op.plShape();
		PlaneProfile ppOp(csEl);
		ppOp.joinRing(plOp, FALSE);
		LineSeg ls=ppOp.extentInDir(vx);
		
		Point3d ptLeftOp=ls.ptStart();
		Point3d ptRightOp=ls.ptEnd();
		
		ppOp.transformBy(vy*U(-300));
		
		
		//Remove the Existing Jacks and replace them with the new rules
		int nFlag=false;
		Point3d ptCenter;
		double dWidthJ=0;
		double dHeightJ=0;
		String sModule="";
		for (int i=0; i<bmToCheckBottom.length(); i++)
		{
			Beam bm=bmToCheckBottom[i];
			PlaneProfile ppBm(csEl);
			ppBm=bm.realBody().shadowProfile(pln);
			double dArea=ppBm.area();
			dArea=dArea/(U(1)*U(1));
			int nResult=ppBm.intersectWith(ppOp);
			
			if (nResult)
			{
				double dAreaResult=ppBm.area();
				dAreaResult=dAreaResult/(U(1)*U(1));
				if (dAreaResult>(dArea*.1))
				{
					ptCenter=bm.ptCen();
					dWidthJ=bm.dW();
					dHeightJ=bm.dH();
					sModule=bm.module();
					bm.dbErase();
					nFlag=true;
				}
			}
		}
		if (nFlag)
		{
			Point3d ptNewJacks[0];
			Line ln(ptCenter, vx);
			ptLeftOp=ln.closestPointTo(ptLeftOp);
			ptLeftOp=ptLeftOp+vx*(dWidthJ*0.5);
			ptRightOp=ln.closestPointTo(ptRightOp);
			ptRightOp=ptRightOp-vx*(dWidthJ*0.5);
			double dDist=abs(vx.dotProduct(ptLeftOp-ptRightOp));
			LineSeg lsJacks(ptLeftOp, ptRightOp);
			if (dDist<=U(600))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptRightOp);
			}
			else if (dDist>U(600) && dDist<=U(1200))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptLeftOp+vx*U(600));
				ptNewJacks.append(ptRightOp);
			}
			else if (dDist>U(1200) && dDist<=U(1800))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptLeftOp+vx*U(600));
				ptNewJacks.append(ptLeftOp+vx*U(1200));
				ptNewJacks.append(ptRightOp);

			}
			else if (dDist>U(1800))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptLeftOp+vx*U(600));
				ptNewJacks.append(ptLeftOp+vx*U(1200));
				ptNewJacks.append(ptLeftOp+vx*U(1800));
				ptNewJacks.append(ptRightOp);
			}
			for (int j=0; j<ptNewJacks.length(); j++)
			{
				nErase=TRUE;

				Point3d pt=ptNewJacks[j];
				Beam bmNew; 
				bmNew.dbCreate(pt, vy, vx, -vz, U(10), dWidthJ, dHeightJ);
				bmNew.setType(_kSFJackUnderOpening);
				bmNew.setName("JACKS");
				bmNew.setMaterial(bmAll[0].material());
				bmNew.setGrade(bmAll[0].grade());
				bmNew.setColor(bmAll[0].color());
				bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
				bmNew.setModule(sModule);
				
				Beam bmAux1[0];
				bmAux1=Beam().filterBeamsHalfLineIntersectSort(bmHor, pt, vy);
				if (bmAux1.length()>0)
				{
					bmNew.stretchStaticTo(bmAux1[0], true);
					
				}
		
				Beam bmAux2[0];
				bmAux2=Beam().filterBeamsHalfLineIntersectSort(bmHor, pt, -vy);
				if (bmAux2.length()>0)
					bmNew.stretchStaticTo(bmAux2[0], true);

			}
		}
		
		//Jacks over opening
		ppOp.transformBy(vy*U(800));
		nFlag=false;
		for (int i=0; i<bmToCheckTop.length(); i++)
		{
			Beam bm=bmToCheckTop[i];
			PlaneProfile ppBm(csEl);
			ppBm=bm.realBody().shadowProfile(pln);
			double dArea=ppBm.area();
			dArea=dArea/(U(1)*U(1));
			int nResult=ppBm.intersectWith(ppOp);
			
			if (nResult)
			{
				double dAreaResult=ppBm.area();
				dAreaResult=dAreaResult/(U(1)*U(1));
				if (dAreaResult>(dArea*.1))
				{
					ptCenter=bm.ptCen();
					dWidthJ=bm.dW();
					dHeightJ=bm.dH();
					sModule=bm.module();
					bm.dbErase();
					nFlag=true;
				}
			}
		}
		if (nFlag)
		{
			Point3d ptNewJacks[0];
			Line ln(ptCenter, vx);
			ptLeftOp=ln.closestPointTo(ptLeftOp);
			ptRightOp=ln.closestPointTo(ptRightOp);
			double dDist=abs(vx.dotProduct(ptLeftOp-ptRightOp));
			LineSeg lsJacks(ptLeftOp, ptRightOp);
			if (dDist<=U(600))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptRightOp);
			}
			else if (dDist>U(600) && dDist<=U(1200))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptLeftOp+vx*U(600));
				ptNewJacks.append(ptRightOp);
			}
			else if (dDist>U(1200) && dDist<=U(1800))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptLeftOp+vx*U(600));
				ptNewJacks.append(ptLeftOp+vx*U(1200));
				ptNewJacks.append(ptRightOp);

			}
			else if (dDist>U(1800))
			{
				ptNewJacks.append(ptLeftOp);
				ptNewJacks.append(ptLeftOp+vx*U(600));
				ptNewJacks.append(ptLeftOp+vx*U(1200));
				ptNewJacks.append(ptLeftOp+vx*U(1800));
				ptNewJacks.append(ptRightOp);
			}
			for (int j=0; j<ptNewJacks.length(); j++)
			{
				nErase=TRUE;

				Point3d pt=ptNewJacks[j];
				Beam bmNew; 
				bmNew.dbCreate(pt, vy, vx, -vz, U(5), dWidthJ, dHeightJ);
				bmNew.setType(_kSFJackOverOpening);
				bmNew.setName("JACKS");
				bmNew.setMaterial(bmAll[0].material());
				bmNew.setGrade(bmAll[0].grade());
				bmNew.setColor(bmAll[0].color());
				bmNew.assignToElementGroup(el, TRUE, 0, 'Z');
				bmNew.setModule(sModule);
				Beam bmAux[0];
				bmAux=Beam().filterBeamsHalfLineIntersectSort(bmHor, pt-vz*((dHeightJ*0.5)-U(3)), vy);

				
				Beam bmAux1[0];
				bmAux1=Beam().filterBeamsHalfLineIntersectSort(bmHor, pt+vz*((dHeightJ*0.5)-U(3)), vy);
				
				if (bmAux.length()>0)
				{
					if (bmAux1.length()>0)
					{
						if (bmAux[0].ptCen().Z()>bmAux1[0].ptCen().Z())
						{
							bmNew.stretchStaticTo(bmAux[0], true);
						}
						else
						{
							bmNew.stretchStaticTo(bmAux1[0], true);
						}
					}
					else
					{
						bmNew.stretchStaticTo(bmAux[0], true);
					}
				}
				else
				{
					bmNew.stretchStaticTo(bmAux1[0], true);
				}
				
				

				Beam bmAux2[0];
				bmAux2=Beam().filterBeamsHalfLineIntersectSort(bmHor, pt, -vy);
				if (bmAux2.length()>0)
				{
					bmNew.stretchStaticTo(bmAux2[0], true);
					//bmNew.setModule(bmAux1[0].module());
				}
			}
		}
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
