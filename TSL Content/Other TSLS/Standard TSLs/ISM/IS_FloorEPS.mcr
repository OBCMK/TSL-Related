#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
17.05.2010  -  version 1.0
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
* date: 17.05.2010
* version 1.0: Release Version
*
*/

Unit(1,"mm"); // script uses mm

PropDouble dWidth (0, U(1200), T("Sheet Width"));
PropDouble dLength (1, U(2500), T("Sheet Length"));
PropDouble dTolerance (2, U(1), T("Tolerance"));

//double dTolerance=100;

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
}



if(_bOnInsert)
{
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

 	if (_Element.length()== 0)eraseInstance();
		
	
	//Clonning TSL 
	TslInst tsl;
	String sScriptName = scriptName(); // name of the script
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
				
	lstPropDouble.append(dWidth);
	lstPropDouble.append(dLength);
	lstPropDouble.append(dTolerance);
	
	for (int i=0; i<_Element.length(); i++)
	{
		String sCode = _Element[i].code();
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble,lstPropString);
	}
	eraseInstance();
	return;
}//End On Insert

if (_bOnElementConstructed)
{
	_Map.setInt("nExecutionMode", 1);
}

if (_Element.length()<1)
{
	eraseInstance();
	return;
}

Element el= (Element) _Element[0];

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

//Element Coordsys
CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();
Point3d ptElOrg=cs.ptOrg();
_Pt0=cs.ptOrg();

//_Pt0.vis(3);

//
Plane pn(ptElOrg-vz*U(1), vz);

Beam bmAll[]=el.beam();
if (bmAll.length()<1)
	return;

double dOffsetLeft=el.dBeamHeight();
double dOffsetRight=el.dBeamHeight();

Point3d ptHor[0];
Point3d ptVer[0];

for (int i=0; i<bmAll.length(); i++)
{
	Beam bm=bmAll[i];
	if (abs(bm.vecX().dotProduct(vx))<0.98)
		continue;
	Body bdBm=bm.realBody();
	Point3d ptVertex[]=bdBm.extremeVertices(vx);
	ptHor.append(ptVertex);
	ptVer.append(ptVertex);
}

ptHor=Line(ptElOrg, vx).orderPoints(ptHor);
ptVer=Line(ptElOrg, vy).orderPoints(ptVer);

Point3d ptLeft=ptHor[0];
Point3d ptRight=ptHor[ptHor.length()-1];
Point3d ptBottom=ptVer[0];

Point3d ptBLBm=Line(ptBottom, vx).closestPointTo(ptLeft);
Point3d ptBRBm=ptBLBm+vx*(abs(vx.dotProduct(ptLeft-ptRight)));
LineSeg lsCrossBms(ptBLBm, ptBRBm+vy*U(7000));
PLine plBms(vz);
plBms.createRectangle(lsCrossBms, vx, vy);
PlaneProfile ppOutlineBeams(cs);
ppOutlineBeams.joinRing(plBms, FALSE);
//ppOutlineBeams.vis(4);
// get PP
	PlaneProfile ppValidArea(pn);
	PlaneProfile ppContour(pn);
	PlaneProfile ppAllBm[0];
	ppValidArea=el.profNetto(0);
	for (int i = 0 ; i < bmAll.length(); i++)
	{
		PlaneProfile ppBm = bmAll[i].realBody().extractContactFaceInPlane(pn, U(50));
		//ppAllBm.append(ppBm);
		//PlaneProfile ppBmContour= bm[i].realBody().extractContactFaceInPlane(pn, U(1));
		ppBm.shrink(-U(5));
		ppValidArea.subtractProfile(ppBm);
	}
	
	ppValidArea.shrink(-U(5));
	//ppValidArea.vis(2);

	PlaneProfile ppAux=ppValidArea;
	ppAux.shrink(-U(50));
	
	PlaneProfile ppOutLine(pn);
	ppOutLine.unionWith(ppAux);
	ppOutLine.shrink(U(50));
	//ppOutLine.vis(2);
	ppOutLine.intersectWith(ppOutlineBeams);
	//ppOutLine.vis(1);
	//
	
	PLine plOutline;
	
	PLine plAllRings[]=ppOutLine.allRings();
	int nIsOp[]=ppOutLine.ringIsOpening();

	for (int i=0; i<plAllRings.length(); i++)
	{
		if (nIsOp[i]==FALSE)
		{
			if (plAllRings[i].area()>plOutline.area())
			{
				plOutline=plAllRings[i];
			}
		}
	}
	//plOutline.vis(3);
	//ppValidArea.vis();


int nExecutionMode=0;
if (_Map.hasInt("nExecutionMode"))
{
	nExecutionMode=_Map.getInt("nExecutionMode");
}

Sheet shAll[]=el.sheet(-5);
for (int i=0; i<shAll.length(); i++)
{
	shAll[i].dbErase();
}

double dStdLength;
double dStdWidth;

//Standard size of sheeting

//if (el.bIsKindOf(ElementWall()))
{
	dStdLength=dWidth;
	dStdWidth=dLength;
}
//else
//{
//	dStdLength=dLength;
//	dStdWidth=dWidth;
//}



Point3d ptStartEl=ptLeft;
Point3d ptEndEl=ptRight;

String strElCode=el.code();
String strMaterial="EPS";

Beam bmTop;
Beam bmBottom;
Beam bmLeft;
Beam bmRight;

Beam bmOp[0];

Beam bmPointLoad[0];

for (int i=0; i< bmAll.length(); i++)
{
	
	String Name=bmAll[i].name();
	String Code=bmAll[i].beamCode();
	int nType=bmAll[i].type();
	Name.makeUpper();
	//if (bmAll[i].type()==_kSFBottomPlate)
	if (Name=="BASEPLATE" || nType==_kSFBottomPlate)
		bmBottom=bmAll[i];
	//if (bmAll[i].type()==_kSFTopPlate)
	if (Name=="HEADPLATE" || nType==_kSFTopPlate)
		bmTop=bmAll[i];
	if (Name=="WRAP" || Name=="DOORWRAP" || nType==_kHeader || nType==_kKingStud || nType==_kSill || nType==_kSFSupportingBeam)
		bmOp.append(bmAll[i]);
	if (Code=="3")
		bmPointLoad.append(bmAll[i]);
}

PlaneProfile ppPointLoads(pn);

for (int i = 0 ; i < bmPointLoad.length(); i++)
{
	PlaneProfile ppBm = bmPointLoad[i].realBody().shadowProfile(pn);
	ppBm.shrink(-U(5));
	ppPointLoads.unionWith(ppBm);
}

ppPointLoads.shrink(U(5));
//ppPointLoads.vis(2);

PLine plAllRings1[]=ppPointLoads.allRings();
int nIsOp1[]=ppPointLoads.ringIsOpening();

PLine plOutPointLoad[0];

for (int i=0; i<plAllRings1.length(); i++)
{
	if (nIsOp1[i]==TRUE)
	{
		plAllRings1.removeAt(i);
		nIsOp1.removeAt(i);
		i--;
	}
}


double dDistAroundWindow=0;
bmOp=vx.filterBeamsPerpendicularSort(bmOp);
if (bmOp.length()>0)
{
	//dDistAroundWindow=bmOp[0].dD(vx);
}


Point3d ptBottomPlate=ptBLBm;//_Pt0...Chage v1.15
if (bmBottom.bIsValid())
{
	ptBottomPlate=bmBottom.ptCen()+vy*(bmBottom.dD(vy)*0.5);
}

double dBeamHeight=bmBottom.dD(vy);

Line lnTopBP (ptBottomPlate, vx);
Line lnLeft (_Pt0+vx*dOffsetLeft, vy);

//Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
//if (bmVer.length()<1)
//	return;

TslInst tlsAll[]=el.tslInstAttached();
for (int i=0; i<tlsAll.length(); i++)
{
	String sName = tlsAll[i].scriptName();
	if (sName == scriptName() && tlsAll[i].handle()!= _ThisInst.handle())
	{
		tlsAll[i].dbErase();
	}
}

Line lnX (_Pt0, vx);
Line lnY (_Pt0, vy);
Line lnBm0 (ptStartEl, vy);
Line lnBmN (ptEndEl-vx*(dOffsetRight), vy);

Point3d ptBL;
Point3d ptBR;
Point3d ptTL;
Point3d ptTR;

//Find the height of the element

PLine plEnv=plOutline;
plEnv.vis(3);
Point3d ptAllVertical[]=plEnv.vertexPoints(TRUE);
Point3d ptAllHorizontal[0];
ptAllHorizontal.append(ptAllVertical);
ptAllVertical=lnY.projectPoints(ptAllVertical);
ptAllVertical=lnY.orderPoints(ptAllVertical);
ptAllHorizontal=lnX.projectPoints(ptAllHorizontal);
ptAllHorizontal=lnX.orderPoints(ptAllHorizontal);

if (ptAllVertical.length()<1 || ptAllHorizontal.length()<1)
{
	//reportNotice("\n No Points");
	eraseInstance();
	return;
}

double dElLength=abs(vx.dotProduct(ptAllHorizontal[0]-ptAllHorizontal[ptAllHorizontal.length()-1]));
double dElHeight=abs(vy.dotProduct(ptAllVertical[0]-ptAllVertical[ptAllVertical.length()-1]));

Point3d ptElUp=_Pt0+vy*(dElHeight+U(100));
Point3d ptElRight=lnBmN.closestPointTo(lnX);

Point3d ptTopPlate=ptElUp;

Line lnTop (ptElUp, vx);

ptBL=lnLeft.closestPointTo(lnTopBP);

Point3d ptStartSheet=ptBL;

int nFlag=TRUE;
int nCount=0;
Point3d ptStart=ptBL;
Body bdAll[0];
double dLengthNextSheet=dStdLength;

Opening opAll[]=el.opening();
OpeningSF op[0];

for (int i=0; i<opAll.length(); i++)
{
	OpeningSF opAux= (OpeningSF) opAll[i];
	if (opAux.bIsValid())
	{
		op.append(opAux);
	}
}
PLine plAllOp[0];

Plane plnZ(_Pt0, vz);
Beam bmVer[0];

for (int o=0; o< op.length(); o++)
{
	PlaneProfile ppOp=op[o].plShape();
	ppOp.shrink(-(op[o].dGapSide()+U(2)));
	bmVer=vx.filterBeamsPerpendicularSort(bmAll);
	//bmVer=bmAll;
	if (bmVer.length()>0)
	{
	
		Point3d ptVertexOp[]=op[o].plShape().vertexPoints(TRUE);
		Point3d ptCenterOp;
		ptCenterOp.setToAverage(ptVertexOp);
		Line lnXOp(ptCenterOp, vx);
		ptVertexOp=lnY.projectPoints(ptVertexOp);
		ptVertexOp=lnY.orderPoints(ptVertexOp);
		
		Point3d ptOpLeft=ptVertexOp[0];//QWE
		Point3d ptOpTop=ptVertexOp[ptVertexOp.length()-1];
		
		for (int i=0; i<bmVer.length(); i++)
		{
			if (i<0) i=0;

			PlaneProfile ppBm=bmVer[i].envelopeBody(TRUE, TRUE).shadowProfile(plnZ);

			ppBm.shrink(-U(1));
			PlaneProfile ppAux=ppBm;
			
			ppAux.intersectWith(ppOp);
			if (ppAux.area() > U(1)*U(1))
			{
				double a=ppOp.unionWith(ppBm);
				bmVer.removeAt(i);
				
				i-=2;
			}
		}
		
		//if (!nInternal)
		{
			PLine plToSubBottom (vz);
			plToSubBottom.addVertex(ptOpLeft-vx*U(10000));
			plToSubBottom.addVertex(ptOpLeft+vx*U(10000));
			plToSubBottom.addVertex(ptOpLeft+vx*U(10000)-vy*U(10000));
			plToSubBottom.addVertex(ptOpLeft-vx*U(10000)-vy*U(10000));
			plToSubBottom.close();
			plToSubBottom.vis(2);
			ppOp.joinRing(plToSubBottom, TRUE);
			PLine plToSubTop (vz);
			plToSubTop.addVertex(ptOpTop-vx*U(10000));
			plToSubTop.addVertex(ptOpTop+vx*U(10000));
			plToSubTop.addVertex(ptOpTop+vx*U(10000)+vy*U(10000));
			plToSubTop.addVertex(ptOpTop-vx*U(10000)+vy*U(10000));
			plToSubTop.close();
			plToSubTop.vis(2);
			ppOp.joinRing(plToSubTop, TRUE);
			ppOp.shrink(U(1));
			ppOp.vis();
		
		
		PLine plAllRings[]=ppOp.allRings();
		if (plAllRings.length()<1)
			return;
		
		plAllOp.append(plAllRings[0]);
		}
	}
	else
	{
		plAllOp.append(op[o].plShape());
	}
}

plAllOp.append(plAllRings1);

for (int i=0; i< plAllOp.length()-1; i++)
{
	for (int j=i+1; j< plAllOp.length(); j++)
	{
		if (vx.dotProduct(plAllOp[i].ptStart()-_Pt0)>vx.dotProduct(plAllOp[j].ptStart()-_Pt0))
		{
			PLine plAux=plAllOp[i];
			plAllOp[i]=plAllOp[j];
			plAllOp[j]=plAux;
		}
	}
}


Beam bmVerAll[]=vx.filterBeamsPerpendicularSort(bmAll);

do
{
	int nEndOp=FALSE;
	if (abs(vx.dotProduct(ptBL-ptStartSheet))<abs(vx.dotProduct(ptElRight-ptStartSheet)) && abs(vy.dotProduct(ptStart-ptStartSheet))<abs(vy.dotProduct(ptElUp-ptStartSheet)))
	{
		int nEnd=FALSE;
		ptBR=ptBL+vx*dLengthNextSheet;
		//ptBL.vis();
		//ptBR.vis();
		ptTL=ptBL+vy*dStdWidth;
		ptTR=ptBL+vx*dLengthNextSheet+vy*dStdWidth;

		if (abs(vx.dotProduct(ptBR-ptStartSheet))>abs(vx.dotProduct(ptElRight-ptStartSheet)))	
		{
			ptBR=lnBmN.closestPointTo(ptBR);
			ptTR=lnBmN.closestPointTo(ptTR);
			nEnd=TRUE;
		}

		if (abs(vy.dotProduct(ptTL-ptStartSheet))>abs(vy.dotProduct(ptElUp-ptStartSheet)))
		{
			ptTL=lnTop.closestPointTo(ptTL);
			ptTR=lnTop.closestPointTo(ptTR);
		}

		if (abs(vx.dotProduct(ptBL-ptTR))>U(1))
		{
			//Here I need to create the EPS
			
			double dBmHeight=bmAll[0].dD(vz);

			Plane plnFront(ptElOrg, vz);
			Plane plnBack(ptElOrg-vz*(dBmHeight), vz);
			
			ptBL=plnFront.closestPointTo(ptBL);
			ptTR=plnFront.closestPointTo(ptTR);
			
			Point3d ptBL2=plnBack.closestPointTo(ptBL);
			Point3d ptTR2=plnBack.closestPointTo(ptTR);
			
			double dThick=abs(vz.dotProduct(ptBL-ptTR2));
			
			double dDistVer=abs(vy.dotProduct(ptBL-ptTR));
			double dDistHor=abs(vx.dotProduct(ptBL-ptTR));//AJ
			
			//Body dbSheet (ptBL2, vx, vy, vz, dDistHor+dDistAroundWindow , dDistVer, dThick, 1, 1, 1);//AJ
			Body dbSheet (ptBL2, vx, vy, vz, dDistHor, dDistVer, dThick, 1, 1, 1);//AJ
			dbSheet.vis();
			for (int o=0; o< plAllOp.length(); o++)
			{
				PLine plOp=plAllOp[o];
				PlaneProfile ppSheetShape(plOp);
				ppSheetShape.shrink(-U(dDistAroundWindow ));
				PLine plAll[]=ppSheetShape.allRings();
				plOp=plAll[0];
				
				Body bdOpening(plOp, vz*U(200), 0);
				Body bdAux=bdOpening;
				bdAux.transformBy(vy*U(500));
				bdOpening+=bdAux;
				bdOpening.vis(4);
				
				Point3d ptVertexOp[]=plOp.vertexPoints(TRUE);
				ptVertexOp=lnX.projectPoints(ptVertexOp);
				ptVertexOp=lnX.orderPoints(ptVertexOp);

				Point3d ptOpLeft=ptVertexOp[0];//QWE
				
				if (dbSheet.hasIntersection(bdOpening))
				{
					ptTR=ptTR-vx*(abs(vx.dotProduct(ptOpLeft-ptTR)));
					ptBL=plnFront.closestPointTo(ptBL);
					
					ptTR=plnFront.closestPointTo(ptTR);
					ptTR.vis();
					Point3d ptBL2=plnBack.closestPointTo(ptBL);
					Point3d ptTR2=plnBack.closestPointTo(ptBL);
					
					double dThick=abs(vz.dotProduct(ptBL-ptTR2));
					
					double dDistVer=abs(vy.dotProduct(ptBL-ptTR));
					double dDistHor=abs(vx.dotProduct(ptBL-ptTR));
					
					dLengthNextSheet=dLengthNextSheet-dDistHor;
					
					if (dLengthNextSheet<U(50))
						dLengthNextSheet=dStdLength;
					
					dbSheet=Body (ptBL2, vx, vy, vz, dDistHor, dDistVer, dThick, 1, 1, 1);
					
					ptBL=ptBR+vx*(vx.dotProduct(ptVertexOp[ptVertexOp.length()-1]-ptBR));//QWE
					ptBL.vis(2);
					nEndOp=TRUE;
					nEnd=FALSE;
					break;
				}

				
			}		
			dbSheet.vis(1);
			//if the body have intersection with vertical timber then needs to adjust the width of the sheeting
			{
				int nNumberVer=0;
				for (int n=0; n<bmVerAll.length(); n++)
				{
					if (bmVerAll[n].realBody().hasIntersection(dbSheet))
					{
						nNumberVer++;
					}
				}
				dLengthNextSheet+=nNumberVer*(el.dBeamHeight());
			}
			
			bdAll.append(dbSheet);

		}
		
		if (nEnd)
		{
			ptBL=ptStart+vy*(dStdWidth);

			ptStart=ptStart+vy*dStdWidth;
		}
		else
		{
			if (dLengthNextSheet<U(100))
				dLengthNextSheet=dStdLength;
			if (nEndOp==FALSE)
			{
				ptBL=ptBR;
				dLengthNextSheet=dStdLength;
			}
		}
	}
	else
	{
		nFlag=FALSE;
	}
	
	nCount++;
	if (nCount>20)
		nFlag=FALSE;

}while (nFlag);


//Create the sheets under the opening
for (int o=0; o < plAllOp.length(); o++)
{
	//PLine plOp=op[o].plShape();
	PLine plOp=plAllOp[o];
	Body bdOpening(plOp, vz*U(200), 0);
	bdOpening.vis(3);
	
	Point3d ptVertexOp[]=plOp.vertexPoints(TRUE);
	Point3d ptVertexOpH[]=plOp.vertexPoints(TRUE);
	
	ptVertexOp=lnTopBP.projectPoints(ptVertexOp);
	ptVertexOp=lnTopBP.orderPoints(ptVertexOp);
	
	//Point3d ptOpLeft=ptVertexOp[0]-vx*(op[o].dGapSide()+dDistAroundWindow);ptOpLeft.vis();//QWE
	Point3d ptOpLeft=ptVertexOp[0]-vx*(dDistAroundWindow);ptOpLeft.vis();
	
	//Point3d ptOpRight=ptVertexOp[ptVertexOp.length()-1]+vx*(op[o].dGapSide()+dDistAroundWindow);ptOpRight.vis();//QWE
	Point3d ptOpRight=ptVertexOp[ptVertexOp.length()-1]+vx*(dDistAroundWindow);ptOpRight.vis();
	
	Line lnLeftOp (ptOpLeft, vy);
	Line lnRightOp (ptOpRight, vy);
	ptVertexOpH=lnLeftOp.projectPoints(ptVertexOpH);
	ptVertexOpH=lnLeftOp.orderPoints(ptVertexOpH);
	
	//Point3d ptUpOpening=ptVertexOpH[ptVertexOpH.length()-1]+vy*(op[o].dGapTop()+dBeamHeight);ptUpOpening.vis();//QWE
	//Point3d ptDownOpening=ptVertexOpH[0]-vy*(op[o].dGapBottom()+dBeamHeight);ptDownOpening.vis();//QWE
	Point3d ptUpOpening=ptVertexOpH[ptVertexOpH.length()-1]+vy*(dBeamHeight);ptUpOpening.vis();
	Point3d ptDownOpening=ptVertexOpH[0]-vy*(dBeamHeight);ptDownOpening.vis();

	
	Line lnTopOp (ptUpOpening, vx);
	Line lnBottomOp (ptDownOpening, vx);

	ptBL=ptOpLeft;
	//ptBL=ptDownOpening;
	
	ptStart=ptOpLeft;
	
	
	double dStdLengthOp=dStdLength;
	double dStdWidthOp=dStdWidth;

	if (vy.dotProduct(ptDownOpening-ptOpLeft)<dStdLength)
	{
		dStdLengthOp=dStdWidth;
		dStdWidthOp=dStdLength;
	}
	
	nFlag=TRUE;
	int nTopOpening=FALSE;
	do
	{
		int nEndOp=FALSE;
		if (abs(vx.dotProduct(ptBL-ptOpLeft))<abs(vx.dotProduct(ptOpRight-ptOpLeft)) && abs(vy.dotProduct(ptStart-ptOpLeft))<abs(vy.dotProduct(ptUpOpening-ptOpLeft)))
		{
			int nEnd=FALSE;
			ptBR=ptBL+vx*dStdLengthOp;
			ptTL=ptBL+vy*dStdWidthOp*2;
			ptTR=ptBL+vx*dStdLengthOp+vy*dStdWidthOp*2;
		
			if (abs(vx.dotProduct(ptBR-ptOpLeft))>abs(vx.dotProduct(ptOpRight-ptOpLeft)))	
			{
				ptBR=lnRightOp.closestPointTo(ptBR);
				ptTR=lnRightOp.closestPointTo(ptTR);
				nEnd=TRUE;
			}
		
			if (nTopOpening)
			{
				double dA=abs(vy.dotProduct(ptTL-ptOpLeft));
				double dB=abs(vy.dotProduct(ptElUp-ptOpLeft));
				if (abs(vy.dotProduct(ptTL-ptOpLeft))>abs(vy.dotProduct(ptElUp-ptOpLeft)))
				{
					ptTL=lnTop.closestPointTo(ptTL);
					ptTR=lnTop.closestPointTo(ptTR);
				}
			}
			else
			{
				double dA=abs(vy.dotProduct(ptTL-ptOpLeft));
				double dB=abs(vy.dotProduct(ptDownOpening-ptOpLeft));
				if (abs(vy.dotProduct(ptTL-ptOpLeft))>abs(vy.dotProduct(ptDownOpening-ptOpLeft)))
				{
					ptTL=lnBottomOp.closestPointTo(ptTL);
					ptTR=lnBottomOp.closestPointTo(ptTR);
				}

			}
			
			if (abs(vx.dotProduct(ptBL-ptTR))>U(1))
			{
				//Here I need to create the EPS
				
				double dBmHeight=bmAll[0].dD(vz);
	
				Plane plnFront(ptElOrg, vz);
				Plane plnBack(ptElOrg-vz*(dBmHeight), vz);
				
				ptBL=plnFront.closestPointTo(ptBL);
				ptTR=plnFront.closestPointTo(ptTR);
				
				Point3d ptBL2=plnBack.closestPointTo(ptBL);
				Point3d ptTR2=plnBack.closestPointTo(ptBL);
				
				double dThick=abs(vz.dotProduct(ptBL-ptTR2));
				
				double dDistVer=abs(vy.dotProduct(ptBL-ptTR));
				double dDistHor=abs(vx.dotProduct(ptBL-ptTR));
				if (dDistVer>1 && dDistHor>1)
				{
					Body dbSheet (ptBL2, vx, vy, vz, dDistHor, dDistVer, dThick, 1, 1, 1);
					if (!(bdOpening.hasIntersection(dbSheet)))
					{
						dbSheet.vis();
				
						bdAll.append(dbSheet);
					}
				}
	
			}
			
			if (nEnd)
			{
				nTopOpening=TRUE;
				ptBL=lnLeftOp.closestPointTo(ptUpOpening);
				ptStart =ptBL;
				ptDownOpening=ptElUp;
				ptUpOpening=ptElUp;
				//ptBL=ptStart+vy*dStdWidthOp;
				
				//ptStart=ptStart+vy*dStdWidthOp;
			}
			else
			{
				if (nEndOp==FALSE)
				{
					ptBL=ptBR;
				}
			}
		}
		else
		{
			nFlag=FALSE;
		}
		
		nCount++;
		if (nCount>20)
			nFlag=FALSE;
	
	}while (nFlag);
}


Display dp(1);

double dThickSheet=bmBottom.dD(vz);
if (dThickSheet<0.01)
	dThickSheet=el.dBeamWidth();
	
for (int j=0; j<bdAll.length(); j++)
{
	PlaneProfile pp=bdAll[j].shadowProfile(plnZ);
	
	PlaneProfile ppNew=pp;

	pp.intersectWith(ppValidArea);pp.shrink(dTolerance);
	pp.vis(3);
	
	PLine plAll[]=pp.allRings();
	if (plAll.length()<1)
		continue;
	for (int e=0; e<plAll.length(); e++)
	{
		
		PLine plSheet=plAll[e];
		Point3d ptVertex[]=plSheet.vertexPoints(FALSE);
		Point3d ptCut;
		int bCut=FALSE;
	
		PlaneProfile ppSheet(plnZ);
		ppSheet.joinRing(plSheet, false);
		//PlaneProfile ppSheet(plSheet);
	
		for (int i=0; i<ptVertex.length()-1; i++)
		{
			Vector3d vSide(ptVertex[i]-ptVertex[i+1]);
			vSide.normalize();
			if (abs(vx.dotProduct(vSide))>0.01 && abs(vx.dotProduct(vSide))<0.99)
			{
				if (ptVertex[i].Z()<ptVertex[i+1].Z())
				{
					ptCut=ptVertex[i];
				}
				else
				{
					ptCut=ptVertex[i+1];
				}
				bCut=TRUE;
				break;
			}
		}
	
		
		if (ppSheet.area()>U(5))
		{
			Sheet shNew;
			shNew.dbCreate (ppSheet, dThickSheet, -1);
			shNew.setMaterial(strMaterial);
			shNew.assignToElementGroup(el, TRUE, -5, 'Z');
			if (bCut)
			{
				Plane plnCut (ptCut, vy);
				shNew.dbSplit(plnCut, dTolerance);
				
			}
		}
	}
}


assignToElementGroup(el, TRUE, 0, 'I');
_Map.setInt("nExecutionMode", 0);

//Display dp(-1);
//Display something
double dSize = Unit(25, "mm");
//Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
Point3d ptDraw=_Pt0;
ptDraw=ptDraw-vx*U(5)-vy*U(5)+vz*U(5);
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
