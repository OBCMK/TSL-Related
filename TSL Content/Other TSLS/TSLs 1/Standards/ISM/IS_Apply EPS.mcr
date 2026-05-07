#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
06.10.2010  -  version 1.17

























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 17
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
* date: 20.05.2008
* version 1.0: Release Version
*
* date: 30.05.2008
* version 1.1: Fix the EPS around the openings
*
* date: 19.06.2008
* version 1.2: Create the list of Material acording to the Wall Code
*
* date: 23.06.2008
* version 1.3: BugFix with the sheetings around the openings
*
* date: 03.07.2008
* version 1.4: BugFix with one extra sheeting around the openings
*
* date: 25.07.2008
* version 1.5: EPS to work on angle walls
*
* date: 28.07.2008
* version 1.6: BugFix
*
* date: 31.07.2008
* version 1.7: Add the Tolerance property
*
* date: 12.08.2008
* version 1.9: BugFix when is a Small wall with a big opening
*
* date: 18.08.2008
* version 1.10: BugFix when the opening is close to the end of the wall
*
* date: 08.09.2008
* version 1.11: BugFix when tha opening have more that 1 beam around and cut when is an angle one
*
* date: 08.09.2008
* version 1.12: BugFix
*
* date: 30.09.2008
* version 1.13: Apply the EPS on Internal walls
*
* date: 22.10.2008
* version 1.14: BugFix
*
* date: 04.03.2009
* version 1.15: Bugfix with the posibility of have EPS bellow the bottom plate.
*
* date: 23.03.2010
* version 1.16: Add Wall Type Filter.
*
* date: 06.10.2010
* version 1.17: Fix issue with offset of the Sheeting when the wall is taller than the EPS.
*/

Unit(1,"mm"); // script uses mm

PropDouble dOffsetLeft (0, U(50), T("Offset Left"));
PropDouble dOffsetRight (1, U(50), T("Offset Right"));
PropDouble dWidth (2, U(1200), T("Sheet Width"));
PropDouble dLength (3, U(2500), T("Sheet Length"));
PropDouble dTolerance (4, U(1), T("Tolerance"));

String sNoYes[]={"No", "Yes"};
PropString sInternal(0, sNoYes, T("Standard Stick Frame Wall"));


PropString sExternalWalls (1, "AA;AB;AC;AD;DH", T("Wall Types To Filter"));
sExternalWalls.setDescription("Please set the wall types that you want to apply the EPS, use ; to insert more than 1");


String elCode[0];
String shMaterial[0];

elCode.append("AA");			shMaterial.append("EPS-LL");
elCode.append("AB");			shMaterial.append("EPS");
elCode.append("AC");			shMaterial.append("EPS-LL");
elCode.append("AD");			shMaterial.append("EPS");
elCode.append("AE");			shMaterial.append("EPS-LL");
elCode.append("AF");			shMaterial.append("EPS");
elCode.append("AG");			shMaterial.append("EPS-LL");
elCode.append("AH");			shMaterial.append("EPS");
elCode.append("AI");			shMaterial.append("EPS-LL");
elCode.append("AJ");			shMaterial.append("EPS");
elCode.append("BA");			shMaterial.append("EPS-LL");
elCode.append("BB");			shMaterial.append("EPS");
elCode.append("BC");			shMaterial.append("EPS-LL");
elCode.append("BD");			shMaterial.append("EPS");
elCode.append("BE");			shMaterial.append("EPS-LL");
elCode.append("BF");			shMaterial.append("EPS");
elCode.append("BG");			shMaterial.append("EPS-LL");
elCode.append("BH");			shMaterial.append("EPS");
elCode.append("BI");			shMaterial.append("EPS-LL");
elCode.append("BJ");			shMaterial.append("EPS");
elCode.append("CA");			shMaterial.append("EPS-LL");
elCode.append("CB");			shMaterial.append("EPS");
elCode.append("CC");			shMaterial.append("EPS-LL");
elCode.append("CD");			shMaterial.append("EPS");
elCode.append("CE");			shMaterial.append("EPS-LL");
elCode.append("CF");			shMaterial.append("EPS");
elCode.append("CG");			shMaterial.append("EPS");
elCode.append("CH");			shMaterial.append("EPS-LL");
elCode.append("CI");			shMaterial.append("EPS");
elCode.append("CJ");			shMaterial.append("EPS-LL");
elCode.append("DA");			shMaterial.append("EPS-LL");
elCode.append("DB");			shMaterial.append("EPS");
elCode.append("DC");			shMaterial.append("EPS-LL");
elCode.append("DD");			shMaterial.append("EPS");
elCode.append("DE");			shMaterial.append("EPS-LL");
elCode.append("DF");			shMaterial.append("EPS");
elCode.append("DG");			shMaterial.append("EPS-LL");
elCode.append("DH");			shMaterial.append("EPS");
elCode.append("DI");			shMaterial.append("EPS-LL");
elCode.append("DJ");			shMaterial.append("EPS");
elCode.append("EA");			shMaterial.append("EPS-LL");
elCode.append("EB");			shMaterial.append("EPS");
elCode.append("EC");			shMaterial.append("EPS-LL");
elCode.append("ED");			shMaterial.append("EPS");

//double dTolerance=100;
double dMinSize=U(100);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if(_bOnInsert)
{
	//_Map.setInt("nExecutionMode", 1);
	if (insertCycleCount()>1) { eraseInstance(); return; }
	if (_kExecuteKey=="")
		showDialogOnce();
}

String arSCodeExternalWalls[0];

String s = sExternalWalls+ ";";
int nIndex = 0;
int sIndex = 0;
while(sIndex < s.length()-1){
  String sToken = s.token(nIndex);
  nIndex++;
  if(sToken.length()==0){
    sIndex++;
    continue;
  }
  sIndex = s.find(sToken,0);

  arSCodeExternalWalls.append(sToken);
}

int nInternal=sNoYes.find(sInternal, 0);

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
			if (!el.bIsValid()) continue;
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
				
	lstPropDouble.append(dOffsetLeft);
	lstPropDouble.append(dOffsetRight);
	lstPropDouble.append(dWidth);
	lstPropDouble.append(dLength);
	lstPropDouble.append(dTolerance);
	lstPropString.append(sInternal);
	lstPropString.append(sExternalWalls);
	
	for (int i=0; i<_Element.length(); i++)
	{
		String sCode = _Element[i].code();
		if( arSCodeExternalWalls.find(sCode, -1) == -1 ) continue;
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

ElementWall el= (ElementWall) _Element[0];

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
	plOutline.vis(3);
	ppValidArea.vis();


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

if (el.bIsKindOf(ElementWall()))
{
	dStdLength=dWidth;
	dStdWidth=dLength;
}
else
{
	dStdLength=dLength;
	dStdWidth=dWidth;
}



Point3d ptStartEl;
Point3d ptEndEl;

if (abs(vx.dotProduct(_Pt0-el.ptStartOutline()))>abs(vx.dotProduct(_Pt0-el.ptEndOutline())))
{
	ptStartEl=el.ptEndOutline();
	ptEndEl=el.ptStartOutline();
}
else
{
	ptStartEl=el.ptStartOutline();
	ptEndEl=el.ptEndOutline();
}
//ptStartEl.vis();


String strElCode=el.code();
String strMaterial;
int nLocation=elCode.find(strElCode, -1);

if (nLocation==-1)
	strMaterial="EPS";
else
	strMaterial=shMaterial[nLocation];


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
	//ppAllBm.append(ppBm);
	//PlaneProfile ppBmContour= bm[i].realBody().extractContactFaceInPlane(pn, U(1));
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
//if (bmTop.bIsValid())
//{
//	ptTopPlate=bmTop.ptCen()-vy*(bmTop.dD(vy)*0.5);
//	ptElUp=ptTopPlate;
//}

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
		//Point3d ptOpLeft=ptVertexOp[0]-vx*(op[o].dGapSide()+dBeamHeight);
		//Point3d ptOpLeft=ptVertexOp[0]-vx*(op[o].dGapSide()+dDistAroundWindow);//Good
		
		//Point3d ptOpLeft=ptVertexOp[0]-vx*(op[o].dGapSide());//QWE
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
		//ppOp.vis(1);//ppBm.vis();
		if (!nInternal)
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
			dbSheet.vis(1);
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
				//Point3d ptOpLeft=ptVertexOp[0]-vx*(op[o].dGapSide()+dBeamHeight);
				//Point3d ptOpLeft=ptVertexOp[0]-vx*(op[o].dGapSide()+dDistAroundWindow);//Good
				
				//Point3d ptOpLeft=ptVertexOp[0]-vx*(op[o].dGapSide());//QWE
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
					
					
					//ptBL=ptBR+vx*(vx.dotProduct(ptVertexOp[ptVertexOp.length()-1]-ptBR)+(op[o].dGapSide()+dBeamHeight) );//AJ
					//ptBL=ptBR+vx*(vx.dotProduct(ptVertexOp[ptVertexOp.length()-1]-ptBR)+(op[o].dGapSide()+dDistAroundWindow) );//AJ Good
					
					//ptBL=ptBR+vx*(vx.dotProduct(ptVertexOp[ptVertexOp.length()-1]-ptBR)+(op[o].dGapSide()) );//QWE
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
			dLengthNextSheet=dStdLength;
		}
		else
		{
			if (dLengthNextSheet<dMinSize)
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
	//pp.transformBy(_ZW*U(dTolerance));
	//pp.unionWith(ppNew);
	//ppNew=pp;
	//ppNew.transformBy(-_ZW*U(dTolerance));
	//pp.unionWith(ppNew);
	//pp.shrink(-U(10));
	//pp.shrink(U(10));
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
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
MN]/V1[S-:@\P.>`.<[3_``GG/'?J#TK,HIQDXNZW*C*4'S1=F=G+XHTS^SXB
ML=RTP=B8<!<9"_Q\\=<''..@KG]2U^_U,%)9%CA(`\F$;5(&,9[MTSR3CM69
M16E2O4J*TF:U<35JJTY7"BBBLC`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
3"BBB@`HHHH`****`"BBB@#__V:*`
`






#End
