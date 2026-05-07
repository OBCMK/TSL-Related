#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
22.04.2008  -  version 1.1

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords Concrete Sheet Distribution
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
* date: 21.04.2008
* version 1.0: Release Version
*
* date: 22.04.2008
* version 1.1: BugFix when the arrow was fliped
*/

Unit(1,"mm"); // script uses mm

double dBeamCenters=U(400);
double  dSheetThickness=U(25);

double dSheetLength=U(2800);
double dSheetWidth=U(1200);
double dSheetMinWidth=U(200);
double dMinDistanceToWindow=U(20);

if(_bOnInsert)
{
	if (insertCycleCount()>1) { eraseInstance(); return; }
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
	
	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX, vecUcsY, lstBeams, lstEnts, lstPoints, lstPropInt, lstPropDouble, lstPropString);
	}
	eraseInstance();
	return;
}//End On Insert

if (_Element.length()<1)
{
	eraseInstance();
	return;
}

ElementWallSF el= (ElementWallSF) _Element[0];

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

//dBeamCenters=el.spacingBeam();
dBeamCenters=U(400);

CoordSys cs=el.coordSys();
Vector3d vx=cs.vecX();
Vector3d vy=cs.vecY();
Vector3d vz=cs.vecZ();
_Pt0=cs.ptOrg();

Line lnX (_Pt0, vx);
Line lnY (_Pt0, vy);

Beam bmAll[]=el.beam();
if (bmAll.length()<1)
	return;

Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
if (bmVer.length()<1)
	return;
	
double dBmHeight=bmVer[0].dD(vz);

Beam bmStart=bmVer[0];
Beam bmEnd=bmVer[bmVer.length()-1];

Point3d ptStart=bmStart.ptCen();
Point3d ptEnd=bmEnd.ptCen();

Sheet shZ1[]=el.sheet(1);
Sheet shZ6[]=el.sheet(-1);

double dSheetLen1;
double dSheetLen6;

Point3d ptAllZ1[0];
Point3d ptH1[0];
for (int i=0; i<shZ1.length(); i++)
{
	Sheet sh=shZ1[i];
	String strMaterial=sh.material();
	strMaterial.makeUpper();
	if (strMaterial=="CEMENT BOARD")
	{
		PLine plEnvel=sh.plEnvelope();
		Point3d ptAll[]=plEnvel.vertexPoints(TRUE);
		ptAllZ1.append(ptAll);
	}
}
int nColor1=shZ1[0].color();
ptH1=ptAllZ1;
ptH1=lnY.orderPoints(ptH1);
ptH1=lnY.projectPoints(ptH1);
ptAllZ1=lnX.orderPoints(ptAllZ1);
ptAllZ1=lnX.projectPoints(ptAllZ1);

Point3d ptAllZ6[0];
Point3d ptH6[0];
for (int i=0; i<shZ6.length(); i++)
{
	Sheet sh=shZ6[i];
	String strMaterial=sh.material();
	strMaterial.makeUpper();
	if (strMaterial=="CEMENT BOARD")
	{
		PLine plEnvel=sh.plEnvelope();
		Point3d ptAll[]=plEnvel.vertexPoints(TRUE);
		ptAllZ6.append(ptAll);
	}
}

int nColor6=shZ6[0].color();
ptH6=ptAllZ6;
ptH6=lnY.projectPoints(ptH6);
ptH6=lnY.orderPoints(ptH6);
ptAllZ6=lnX.orderPoints(ptAllZ6);
ptAllZ6=lnX.projectPoints(ptAllZ6);

if (ptAllZ1.length()<1 || ptAllZ6.length()<1) return;

dSheetLen1=abs(vy.dotProduct(ptH1[0]-ptH1[ptH1.length()-1]));
dSheetLen6=abs(vy.dotProduct(ptH6[0]-ptH6[ptH6.length()-1]));

PLine plOut=el.plOutlineWall();
plOut.vis(1);

LineSeg lsStart=el.segStartOutline();
LineSeg lsEnd=el.segEndOutline();
Point3d ptStr=el.ptStartOutline();
Point3d ptEd=el.ptEndOutline();

if (abs(vx.dotProduct(_Pt0-ptStr))>abs(vx.dotProduct(_Pt0-ptEd)))
{
	ptStr=el.ptEndOutline();
	ptEd=el.ptStartOutline();
	lsStart=el.segEndOutline();
	lsEnd=el.segStartOutline();

}


LineSeg lsEl (ptStr, ptEd);
Point3d ptCenter=lsEl.ptMid();

double dElWidth=abs(vz.dotProduct(lsStart.ptStart()-lsStart.ptEnd()));
	
Line lnFront (ptStr+vz*(dElWidth*0.5), vx);
Line lnBack (ptStr-vz*(dElWidth*0.5), vx);

Body bdEl (plOut, vy*U(50), 0);
bdEl.vis();



Point3d ptStartDistBm;
double d1=abs(vx.dotProduct(ptAllZ1[0]-ptCenter));
double d2=abs(vx.dotProduct(ptAllZ6[0]-ptCenter));
if (abs(vx.dotProduct(ptAllZ1[0]-ptCenter))>abs(vx.dotProduct(ptAllZ6[0]-ptCenter)))
{
	ptStartDistBm=ptAllZ6[0];
}
else
{
	ptStartDistBm=ptAllZ1[0];
}

ElementWallSF elLeft[0];
ElementWallSF elRight[0];
ElementWallSF elLeftExtra[0];
ElementWallSF elRightExtra[0];

String strNameEl=el.code()+el.number();

Element elCon[]=el.getConnectedElements();

for (int e=0; e<elCon.length(); e++)
{
	ElementWallSF elC = (ElementWallSF) elCon[e];
	if (!elC.bIsValid())
		continue;
	
	CoordSys csC=elC.coordSys();
	Vector3d vxC=csC.vecX();
	Vector3d vyC=csC.vecY();
	Vector3d vzC=csC.vecZ();
	Point3d ptOrgC=csC.ptOrg();
	String strNameElC=elC.code()+elC.number();
	
	Point3d ptStrC=elC.ptStartOutline();
	Point3d ptAux=ptStrC+vzC*(dElWidth*0.4);
	Line lnFrontC (ptAux, vxC);
	ptAux=ptStrC-vzC*(dElWidth*0.4);
	Line lnBackC (ptAux, vxC);
	Point3d ptInContact[0];
	
	PLine plOutC=elC.plOutlineWall();
	plOutC.vis(e+3);
	
	Point3d ptAllC[]=plOutC.vertexPoints(TRUE);
	Point3d ptAll[]=plOut.vertexPoints(TRUE);
	for (int i=0; i<ptAllC.length(); i++)
	{
		if (plOut.isOn(ptAllC[i]))
		{
			ptInContact.append(ptAllC[i]);
		}
	}
	for (int i=0; i<ptAll.length(); i++)
	{
		if (plOutC.isOn(ptAll[i]))
		{
			ptInContact.append(ptAll[i]);
		}
	}
	for (int i=0; i<ptInContact.length()-1; i++)
		for (int j=i+1; j<ptInContact.length(); j++)
			if ((ptInContact[i]-ptInContact[j]).length()<U(2))
			{
				ptInContact.removeAt(j);
				j--;
			}
		
	if(ptInContact.length()>0)
	{
		Point3d ptF[]=bdEl.intersectPoints(lnFrontC);
		Point3d ptB[]=bdEl.intersectPoints(lnBackC);
		
		if (ptF.length()>0 || ptB.length()>0)
		{
			if (abs(vx.dotProduct(_Pt0-ptCenter))<abs(vx.dotProduct(_Pt0-ptInContact[0])))
			{
				//Rigth
				elRight.append(elC);
				_Map.setPoint3dArray(strNameElC, ptInContact);
			}
			else
			{
				elLeft.append(elC);
				_Map.setPoint3dArray(strNameElC, ptInContact);
			}
		}
		else
		{
			if (abs(vx.dotProduct(_Pt0-ptCenter))<abs(vx.dotProduct(_Pt0-ptInContact[0])))
			{
				//Rigth
				elRightExtra.append(elC);
				_Map.setPoint3dArray(strNameElC, ptInContact);
			}
			else
			{
				elLeftExtra.append(elC);
				_Map.setPoint3dArray(strNameElC, ptInContact);
			}
		}
		
	}
	else
	{
		reportError("\n"+"No intersection points on wall "+strNameElC);
	}
}

Point3d ptFirstBm;
int bMoveFirstBm=FALSE;
Point3d ptStartDistSheet1;
Point3d ptStartDistSheet6;
Point3d ptFirstSheet1;
Point3d ptFirstSheet6;
int bRemoveCornerLeft=FALSE;

Point3d ptEndDistBm;
Point3d ptLastBm;
int bMoveLastBm=FALSE;
Point3d ptEndDistSheet1;
Point3d ptEndDistSheet6;
Point3d ptLastSheet1;
Point3d ptLastSheet6;
int bRemoveCornerRight=FALSE;



if (elLeft.length()<1) //No elements conected
{
	//Beam Distribution start at the begining of sheet zone 1
	ptStartDistBm=ptStartDistBm;
	ptFirstBm=ptStr;
	bMoveFirstBm=FALSE;
	ptStartDistSheet1=ptStartDistBm;
	ptStartDistSheet6=ptStartDistBm;
	ptFirstSheet1=ptStartDistBm;
	ptFirstSheet6=ptStartDistBm;
	if (elLeftExtra.length()>1)
		bRemoveCornerLeft=TRUE;
	else
		bRemoveCornerLeft=FALSE;
	
}else if (elLeft.length()==1) //Only one conected
{
	ElementWallSF elWall=elLeft[0];
	String strWallName=elWall.code()+elWall.number();
	double dAngle=abs(elWall.vecX().dotProduct(vx));
	Point3d ptIntersection[]=_Map.getPoint3dArray(strWallName);
	
	if (dAngle>0.02 && dAngle<0.98) //Angle Conection
	{
		Point3d ptEndThisSide;
		if (elWall.vecZ().dotProduct(vz)<0)
			if (abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptStartOutline()))>abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptEndOutline())))
				ptEndThisSide=elWall.ptEndOutline();
			else
				ptEndThisSide=elWall.ptStartOutline();
		else
			if (abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptStartOutline()))>abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptEndOutline())))
				ptEndThisSide=elWall.ptEndOutline();
			else
				ptEndThisSide=elWall.ptEndOutline();

		LineSeg lsInBet(ptStr, ptEndThisSide);
		Vector3d vecDirCon=ptEndThisSide-ptIntersection[0];
		vecDirCon.normalize();
		Vector3d vecDir=ptStr-ptIntersection[0];
		vecDir.normalize();
		Line lnXCon (ptEndThisSide+vecDirCon*dBmHeight*.5, elWall.vecX());
		Line lnXMe (ptStr+vecDir*dBmHeight*.5, vx);
		Point3d ptSheet=lnXCon.closestPointTo(lnXMe);
		ptSheet.vis();
		
		ptStartDistBm=ptIntersection[0];
		ptFirstBm=ptStr+vx*(bmStart.dW()*0.5);
		bMoveFirstBm=TRUE;

		if (vecDir.dotProduct(vz)>0)
		{
			ptFirstSheet1=ptSheet;
			ptStartDistSheet1=ptFirstBm;
			
			ptFirstSheet6=ptIntersection[0];
			ptStartDistSheet6=ptIntersection[0];
		}
		else
		{
			ptFirstSheet1=ptIntersection[0];
			ptStartDistSheet1=ptIntersection[0];;

			ptFirstSheet6=ptSheet;
			ptStartDistSheet6=ptFirstBm;
		}
		bRemoveCornerLeft=TRUE;
	}
	else if (dAngle<=0.02) //90 Degrees
	{
		//Set Later.. Means, This wall is Female with a Perpendicular Wall conected and one extra wall in some place with only one point in comun
		ptStartDistBm=ptStartDistBm;
		ptFirstBm=bmStart.ptCen();
		bMoveFirstBm=FALSE;
		ptStartDistSheet1=ptStartDistBm;
		ptStartDistSheet6=ptStartDistBm;
		ptFirstSheet1=ptStartDistBm;
		ptFirstSheet6=ptStartDistBm;
		bRemoveCornerLeft=FALSE;
	}
	else if (dAngle>=0.98) // Line Conection
	{
		if (elLeftExtra.length()>=1)
		{
			ptStartDistBm=ptStr-vx*dSheetThickness;
			ptFirstBm=ptStr-vx*dSheetThickness;
			bMoveFirstBm=TRUE;
			ptStartDistSheet1=ptStr-vx*dSheetThickness;
			ptStartDistSheet6=ptStr-vx*dSheetThickness;
			ptFirstSheet1=ptStr-vx*dSheetThickness;
			ptFirstSheet6=ptStr-vx*dSheetThickness;
			bRemoveCornerLeft=TRUE;
			for (int i=0; i<elLeftExtra.length(); i++)
			{
				Point3d ptAllVertex[]=elLeftExtra[i].plOutlineWall().vertexPoints(TRUE);
				Point3d ptCenExtra;
				ptCenExtra.setToAverage(ptAllVertex);
				if (vz.dotProduct(ptCenExtra-ptStr)>0)
				{
					
					//ptFirstSheet1=ptFirstSheet1-vx*dSheetThickness;
					//ptStartDistSheet1=ptStartDistSheet1-vx*dSheetThickness;
				}
				else
				{
					//ptFirstSheet6=ptFirstSheet6-vx*dSheetThickness;
					//ptStartDistSheet6=ptStartDistSheet6-vx*dSheetThickness;
				}
			}
		}
		else
		{
			ptStartDistBm=bmStart.ptCen();
			ptFirstBm=bmStart.ptCen();
			bMoveFirstBm=FALSE;
			ptStartDistSheet1=bmStart.ptCen();
			ptStartDistSheet6=bmStart.ptCen();
			ptFirstSheet1=bmStart.ptCen();
			ptFirstSheet6=bmStart.ptCen();
			bRemoveCornerLeft=TRUE;
		}
	}
}else if (elLeft.length()>=2)
{
	ElementWallSF elPar[0];
	ElementWallSF elPerp[0];
	for (int i=0; i<elLeft.length(); i++)
	{
		if (abs(elLeft[i].vecX().dotProduct(vx)>0.98))
		{
			elPar.append(elLeft[i]);
		} else if(abs(elLeft[i].vecX().dotProduct(vx)<0.02))
		{
			elPerp.append(elLeft[i]);
		}
	}

	Element elLast;
	double dMin=0;
	for (int i=0; i< elPerp.length(); i++)
	{
		
		if (abs(vx.dotProduct(_Pt0-elPerp[i].ptOrg()))>dMin )
		{
			elLast=elPerp[i];
			dMin=abs(vx.dotProduct(_Pt0-elPerp[i].ptOrg()));
		}
	}
	//Get the intersection Points
	String strWallName=elLast.code()+elLast.number();
	Point3d ptIntersection[]=_Map.getPoint3dArray(strWallName);
	ptIntersection=lnFront.projectPoints(ptIntersection);
	ptIntersection=lnFront.orderPoints(ptIntersection);
	Point3d ptAux=ptIntersection[ptIntersection.length()-1]-vx*dSheetThickness;
	ptStartDistBm=ptAux;
	ptFirstBm=ptAux;
	if (elLeftExtra.length()>0)
	{
		for (int i=0; i<elLeftExtra.length(); i++)
		{
			Point3d ptAllVertex[]=elLeftExtra[i].plOutlineWall().vertexPoints(TRUE);
			Point3d ptCenExtra;
			ptCenExtra.setToAverage(ptAllVertex);
			if (vz.dotProduct(ptCenExtra-ptStr)>0)
			{
				ptFirstSheet1=ptStr-vx*dSheetThickness;
				ptStartDistSheet1=ptAux;
				
				ptFirstSheet6=ptAux;
				ptStartDistSheet6=ptAux;
			}
			else
			{
				ptFirstSheet1=ptAux;
				ptStartDistSheet1=ptAux;
				
				ptFirstSheet6=ptStr-vx*dSheetThickness;
				ptStartDistSheet6=ptAux;
			}
		}

		bMoveFirstBm=TRUE;
	}
	else
	{
		if (elPar.length()>0 && elPerp.length()>0)
		{
			Point3d ptAllVertex[]=elPerp[0].plOutlineWall().vertexPoints(TRUE);
			Point3d ptCenExtra;
			ptCenExtra.setToAverage(ptAllVertex);
			if (vz.dotProduct(ptCenExtra-ptStr)>0)
			{
				ptFirstSheet1=ptAux;
				ptStartDistSheet1=ptAux;
				
				ptFirstSheet6=ptStr-vx*dSheetThickness;
				ptStartDistSheet6=ptAux;
			}
			else
			{
				ptFirstSheet1=ptStr+vx*dSheetThickness;
				ptStartDistSheet1=ptAux;
				
				ptFirstSheet6=ptAux;
				ptStartDistSheet6=ptAux;
			}
			bMoveFirstBm=FALSE;
		}
		else
		{
			bMoveFirstBm=FALSE;
			ptStartDistSheet1=ptAux;
			ptStartDistSheet6=ptAux;
			ptFirstSheet1=ptAux;
			ptFirstSheet6=ptAux;
		}
	}


	if (elPar.length()==0)
	{
		bRemoveCornerLeft=FALSE;
	}
	else
	{
		bRemoveCornerLeft=TRUE;
	}
	if ((elPerp.length()+elPar.length())!=elLeft.length())
		reportWarning("Please review the Left Conection of Wall "+ strNameEl);
}



//Right

if (elRight.length()<1)
{
	ptEndDistBm=bmEnd.ptCen();
	ptLastBm=bmEnd.ptCen();
	bMoveLastBm=FALSE;
	ptEndDistSheet1=ptEd;
	ptEndDistSheet6=ptEd;
	ptLastSheet1=ptEd;
	ptLastSheet6=ptEd;
	if (elRightExtra.length()>1)
		bRemoveCornerRight=TRUE;
	else
		bRemoveCornerRight=FALSE;
	//bRemoveCornerRight=FALSE;
	//Beam Distribution start at the begining of sheet zone 1
}else if (elRight.length()==1)
{
	ElementWallSF elWall=elRight[0];
	String strWallName=elWall.code()+elWall.number();
	double dAngle=abs(elWall.vecX().dotProduct(vx));
	Point3d ptIntersection[]=_Map.getPoint3dArray(strWallName);
	
	if (dAngle>0.01 && dAngle<0.98) //Angle Conection
	{
		Point3d ptEndThisSide;
		if (elWall.vecZ().dotProduct(vz)<0)
			if (abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptStartOutline()))>abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptEndOutline())))
				ptEndThisSide=elWall.ptStartOutline();
			else
				ptEndThisSide=elWall.ptEndOutline();
		else
			if (abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptStartOutline()))>abs(elWall.vecX().dotProduct(elWall.ptOrg()-elWall.ptEndOutline())))
				ptEndThisSide=elWall.ptEndOutline();
			else
				ptEndThisSide=elWall.ptStartOutline();

		LineSeg lsInBet(ptStr, ptEndThisSide);
		Vector3d vecDirCon=ptEndThisSide-ptIntersection[0];
		vecDirCon.normalize();
		
		Vector3d vecDir=ptEd-ptIntersection[0];
		vecDir.normalize();
		Line lnXCon (ptEndThisSide+vecDirCon*dBmHeight*.5, elWall.vecX());
		Line lnXMe (ptEd+vecDir*dBmHeight*.5, vx);
		Point3d ptSheet=lnXCon.closestPointTo(lnXMe);
		ptSheet.vis();
		
		ptEndDistBm=ptIntersection[0];
		ptLastBm=ptEd-vx*(bmEnd.dW()*0.5);
		bMoveLastBm=TRUE;

		if (vecDir.dotProduct(vz)>0)
		{
			ptLastSheet1=ptSheet;
			ptEndDistSheet1=ptLastBm;
			
			ptLastSheet6=ptIntersection[0];
			ptEndDistSheet6=ptIntersection[0];
		}
		else
		{
			ptLastSheet1=ptIntersection[0];
			ptEndDistSheet1=ptIntersection[0];
			
			ptLastSheet6=ptSheet;
			ptEndDistSheet6=ptLastBm;

		}

		bRemoveCornerRight=TRUE;
	}
	else if (dAngle<=0.01) //90 Degrees
	{
		ptEndDistBm=bmEnd.ptCen();
		ptLastBm=bmEnd.ptCen();
		bMoveLastBm=FALSE;
		ptEndDistSheet1=ptEd;
		ptEndDistSheet6=ptEd;
		ptLastSheet1=ptEd;
		ptLastSheet6=ptEd;
		bRemoveCornerRight=FALSE;
	
		//See the same on Left
	}
	else if (dAngle>=0.98) // Line Conection
	{
		if (elRightExtra.length()>=1)
		{
			ptEndDistBm=ptEd+vx*dSheetThickness;
			ptLastBm=ptEd+vx*dSheetThickness;
			bMoveLastBm=TRUE;
			ptEndDistSheet1=ptEd+vx*dSheetThickness;
			ptEndDistSheet6=ptEd+vx*dSheetThickness;
			ptLastSheet1=ptEd+vx*dSheetThickness;
			ptLastSheet6=ptEd+vx*dSheetThickness;
			bRemoveCornerRight=TRUE;
			for (int i=0; i<elRightExtra.length(); i++)
			{
				Point3d ptAllVertex[]=elRightExtra[i].plOutlineWall().vertexPoints(TRUE);
				Point3d ptCenExtra;
				ptCenExtra.setToAverage(ptAllVertex);
				if (vz.dotProduct(ptCenExtra-ptEd)>0)
				{
					//ptLastSheet1=ptLastSheet1+vx*dSheetThickness;
					//ptEndDistSheet1=ptEndDistSheet1+vx*dSheetThickness;
				}
				else
				{
					//ptLastSheet6=ptLastSheet6+vx*dSheetThickness;
					//ptEndDistSheet6=ptEndDistSheet6+vx*dSheetThickness;
				}
				
			}
			
		}
		else
		{
			ptEndDistBm=bmEnd.ptCen();
			ptLastBm=bmEnd.ptCen();
			bMoveLastBm=FALSE;
			ptEndDistSheet1=bmEnd.ptCen();
			ptEndDistSheet6=bmEnd.ptCen();
			ptLastSheet1=bmEnd.ptCen();
			ptLastSheet6=bmEnd.ptCen();
			bRemoveCornerRight=TRUE;
		}

	}
}else if (elRight.length()>=2)
{
	ElementWallSF elPar[0];
	ElementWallSF elPerp[0];
	for (int i=0; i<elRight.length(); i++)
	{
		if (abs(elRight[i].vecX().dotProduct(vx)>0.98))
		{
			elPar.append(elRight[i]);
		} else if(abs(elRight[i].vecX().dotProduct(vx)<0.02))
		{
			elPerp.append(elRight[i]);
		}
	}
	Element elLast;
	double dMin=100000;
	for (int i=0; i< elPerp.length(); i++)
	{
		
		if (abs(vx.dotProduct(_Pt0-elPerp[i].ptOrg()))<dMin )
		{
			elLast=elPerp[i];
			dMin=abs(vx.dotProduct(_Pt0-elPerp[i].ptOrg()));
		}
	}
	//Get the intersection Points
	String strWallName=elLast.code()+elLast.number();
	Point3d ptIntersection[]=_Map.getPoint3dArray(strWallName);
	ptIntersection=lnFront.projectPoints(ptIntersection);
	ptIntersection=lnFront.orderPoints(ptIntersection);
	Point3d ptAux=ptIntersection[0]+vx*dSheetThickness;
	ptEndDistBm=ptAux;
	ptLastBm=ptAux;
	if (elRightExtra.length()>0)
	{
		for (int i=0; i<elRightExtra.length(); i++)
		{
			Point3d ptAllVertex[]=elRightExtra[i].plOutlineWall().vertexPoints(TRUE);
			Point3d ptCenExtra;
			ptCenExtra.setToAverage(ptAllVertex);
			if (vz.dotProduct(ptCenExtra-ptEd)>0)
			{
				ptLastSheet1=ptEd+vx*dSheetThickness;
				ptEndDistSheet1=ptAux;
				
				ptLastSheet6=ptAux;
				ptEndDistSheet6=ptAux;
			}
			else
			{
				ptLastSheet1=ptAux;
				ptEndDistSheet1=ptAux;

				ptLastSheet6=ptEd+vx*dSheetThickness;
				ptEndDistSheet6=ptAux;
			}
		}
		
		bMoveLastBm=TRUE;
	}
	else
	{
		if (elPar.length()>0 && elPerp.length()>0)
		{
			Point3d ptAllVertex[]=elPerp[0].plOutlineWall().vertexPoints(TRUE);
			Point3d ptCenExtra;
			ptCenExtra.setToAverage(ptAllVertex);
			if (vz.dotProduct(ptCenExtra-ptStr)>0)
			{
				ptLastSheet1=ptAux;
				ptEndDistSheet1=ptAux;
				
				ptLastSheet6=ptEd-vx*dSheetThickness;
				ptEndDistSheet6=ptAux;
			}
			else
			{
				ptLastSheet1=ptEd-vx*dSheetThickness;
				ptEndDistSheet1=ptAux;
				
				ptLastSheet6=ptAux;
				ptEndDistSheet6=ptAux;
			}
			bMoveLastBm=FALSE;
		}
		else
		{
			bMoveLastBm=FALSE;
		
			ptEndDistSheet1=ptAux;
			ptEndDistSheet6=ptAux;
			ptLastSheet1=ptAux;
			ptLastSheet6=ptAux;
		}
	}
	if (elPar.length()==0)
	{
		bRemoveCornerRight=FALSE;
	}
	else
	{
		bRemoveCornerRight=TRUE;
	}
	if ((elPerp.length()+elPar.length())!=elRight.length())
		reportWarning("Please review the Right Conection of Wall "+ strNameEl);
}

/*
ptStartDistBm=ptIntersection[0];
ptFirstBm=ptStr;
bMoveFirstBm=TRUE;
ptStartDistSheet=ptIntersection[0];
ptFirstSheet1=ptIntersection[0];
ptFirstSheet6=ptSheet;
bRemoveCornerLeft=TRUE;
*/

if (bMoveFirstBm)
{
	double dDistToMove=vx.dotProduct(ptFirstBm-bmStart.ptCen());
	bmStart.transformBy(vx * dDistToMove);
}

if (bMoveLastBm)
{
	double dDistToMove=vx.dotProduct(ptLastBm-bmEnd.ptCen());
	bmEnd.transformBy(vx * dDistToMove);
}

Sheet shAll[]=el.sheet();

if (bRemoveCornerLeft)
{
	
	Body bdLeft (ptStr, vx, vy, vz, U(300), U(300), U(300), 0, 1, 0);
	bdLeft.vis();
	for (int i=0; i<shAll.length(); i++)
	{
		if (shAll[i].envelopeBody().hasIntersection(bdLeft))
			shAll[i].dbErase();
	}
}

if (bRemoveCornerRight)
{
	Body bdRight (ptEd, vx, vy, vz, U(300), U(300), U(300), 0, 1, 0);
	bdRight.vis();
	for (int i=0; i<shAll.length(); i++)
	{
		if (shAll[i].envelopeBody().hasIntersection(bdRight))
			shAll[i].dbErase();
	}
}


ptStart=ptStartDistBm;
Point3d ptBeam=ptStart;
ptBeam+=vx * dBeamCenters;
//int nNumber=1;

//Relocate & Remove the Beams
//Remove
for (int i=1; i<bmVer.length()-1; i++)
{
	if (vx.dotProduct(bmVer[i].ptCen()-ptStartDistBm)>U(5) && vx.dotProduct(bmVer[i].ptCen()-ptEndDistBm)<0)
		bmVer[i].dbErase();
}
//Relocate acording to the distribution
Beam bmErase[]=el.beam();
bmErase=vx.filterBeamsPerpendicularSort(bmErase);
if (bmErase.length()<1)
	return;

bmEnd=bmErase[1];

while (vx.dotProduct(ptBeam-ptEndDistBm)<0)
{
	Beam bmNew=bmStart.dbCopy();
	double dDistToMove=abs(vx.dotProduct(bmNew.ptCen()-ptBeam));
	bmNew.transformBy(vx * dDistToMove);
	//nNumber++;
	if (Body(bmNew.quader()).hasIntersection(Body(bmEnd.quader())))
	{
		bmNew.dbErase();
		break;
	}
	ptBeam+=vx * dBeamCenters;
}

//Erase all the Sheet
for (int i=0; i<shZ1.length(); i++)
{
	String strMaterial=shZ1[i].material();
	strMaterial.makeUpper();
	if (strMaterial=="CEMENT BOARD")
	{
		shZ1[i].dbErase();
	}
}

for (int i=0; i<shZ6.length(); i++)
{
	String strMaterial=shZ6[i].material();
	strMaterial.makeUpper();
	if (strMaterial=="CEMENT BOARD")
	{
		shZ6[i].dbErase();
	}
}

Plane plFloor (_Pt0+vy*U(5), vy);
Plane plnZ1 (_Pt0, vz);
Plane plnZ6 (_Pt0-vz*(bmVer[0].dD(vz)), vz);

//Create the small pieces of sheet at the start and end of zone 1
//Start	
ptFirstSheet1=plFloor.closestPointTo(ptFirstSheet1);
ptFirstSheet1=plnZ1.closestPointTo(ptFirstSheet1);
ptLastSheet1=plFloor.closestPointTo(ptLastSheet1);
ptLastSheet1=plnZ1.closestPointTo(ptLastSheet1);

if (abs(vx.dotProduct(ptStartDistSheet1-ptFirstSheet1))>U(10))
{
	double dLength=abs(vx.dotProduct(ptStartDistSheet1-ptFirstSheet1));
	Sheet sh;
	sh.dbCreate(ptFirstSheet1, vx, vy, vz, dLength, dSheetLen1, dSheetThickness, 1, 1, 1);
	sh.setMaterial("Corner Sheet");
	sh.setColor(nColor1);
	sh.assignToElementGroup(el, TRUE, 1, 'Z');
	
}
//End
if (abs(vx.dotProduct(ptEndDistSheet1-ptLastSheet1))>U(10))
{
	double dLength=abs(vx.dotProduct(ptEndDistSheet1-ptLastSheet1));
	Sheet sh;
	sh.dbCreate(ptLastSheet1, vx, vy, vz, dLength, dSheetLen1, dSheetThickness, -1, 1, 1);
	sh.setMaterial("Corner Sheet");
	sh.setColor(nColor1);
	sh.assignToElementGroup(el, TRUE, 1, 'Z');
	sh.setColor(nColor1);
}

//Create the small pieces of sheet at the start and end of zone 6
//Start
ptFirstSheet6=plFloor.closestPointTo(ptFirstSheet6);
ptFirstSheet6=plnZ6.closestPointTo(ptFirstSheet6);
ptLastSheet6=plFloor.closestPointTo(ptLastSheet6);
ptLastSheet6=plnZ6.closestPointTo(ptLastSheet6);
if (abs(vx.dotProduct(ptStartDistSheet6-ptFirstSheet6))>U(10))
{
	double dLength=abs(vx.dotProduct(ptStartDistSheet6-ptFirstSheet6));
	Sheet sh;
	sh.dbCreate(ptFirstSheet6, vx, vy, vz, dLength, dSheetLen6, dSheetThickness, 1, 1, -1);
	sh.setMaterial("Corner Sheet");
	sh.setColor(nColor6);
	sh.assignToElementGroup(el, TRUE, -1, 'Z');
}
//End
if (abs(vx.dotProduct(ptEndDistSheet6-ptLastSheet6))>U(10))
{
	double dLength=abs(vx.dotProduct(ptEndDistSheet6-ptLastSheet6));
	Sheet sh;
	sh.dbCreate(ptLastSheet6, vx, vy, vz, dLength, dSheetLen6, dSheetThickness, -1, 1, -1);
	sh.setMaterial("Corner Sheet");
	sh.setColor(nColor6);
	sh.assignToElementGroup(el, TRUE, -1, 'Z');
	
}

//ptFirstSheet1.vis();
//ptFirstSheet6.vis();

//Data to Redistribute Sheets
Beam bmToSheet[]=el.beam();
Opening op[]=el.opening();
Point3d ptOpenings[0];
PLine plOutAllOp[0];
for (int i=0; i<op.length(); i++)
{
	PLine plOp=op[i].plShape();
	PlaneProfile ppOp (plOp);
	ppOp.shrink(-dSheetThickness);
	PLine plWithGap[]=ppOp.allRings();
	plOutAllOp.append(plWithGap[0]);
	Point3d ptVertexOp[]=plOp.vertexPoints(TRUE);
	ptVertexOp=lnX.projectPoints(ptVertexOp);
	ptVertexOp=lnX.orderPoints(ptVertexOp);
	if (ptVertexOp.length()>1)
	{
		ptOpenings.append(ptVertexOp[0]);
		ptOpenings.append(ptVertexOp[ptVertexOp.length()-1]);
	}
}

Point3d ptOfSheets[0];
//Redistribute Sheets zone 1

Sheet shAroundOp[]=el.sheet();

Sheet shAllNew[0];
ptStartDistSheet1.vis(2);
ptEndDistSheet1.vis(2);
{//Zone 1
	for (int i=0; i<bmToSheet.length(); i++)
	{
		if (vx.dotProduct(bmToSheet[i].ptCen()-ptStartDistSheet1)>=0 && vx.dotProduct(bmToSheet[i].ptCen()-ptEndDistSheet1)<=0)
			ptOfSheets.append(bmToSheet[i].ptCen());
	}
	ptOfSheets.append(ptStartDistSheet1);
	ptOfSheets.append(ptEndDistSheet1);
	
	ptOpenings=lnX.projectPoints(ptOpenings);
	ptOpenings=lnX.orderPoints(ptOpenings);
	ptOfSheets=lnX.projectPoints(ptOfSheets);
	ptOfSheets=lnX.orderPoints(ptOfSheets);
	
	ptOfSheets=plFloor.projectPoints(ptOfSheets);
	ptOfSheets=plnZ1.projectPoints(ptOfSheets);
	ptOpenings=plFloor.projectPoints(ptOpenings);
	ptOpenings=plnZ1.projectPoints(ptOpenings);
	
	for (int i=0; i<ptOfSheets.length(); i++)
	{
		for (int j=0; j<ptOpenings.length(); j++)
		{
			if (abs(vx.dotProduct(ptOfSheets[i]-ptOpenings[j]))<=dMinDistanceToWindow)
			{
				ptOfSheets.removeAt(i);
				i--;
				break;
			}
		}
	}
	
	Point3d ptToCreateSheet[0];
	ptToCreateSheet.append(ptOfSheets[0]);
	Point3d ptSHStart=ptOfSheets[0];
	Point3d ptSHEnd;
	int n=0;
	for (int i=1; i<ptOfSheets.length(); i++)
	{
		n++;
		ptSHEnd=ptOfSheets[i-1];
		double dAus=abs(vx.dotProduct(ptSHStart-ptOfSheets[i]));
		if (abs(vx.dotProduct(ptSHStart-ptOfSheets[i]))>dSheetWidth)
		{
			ptToCreateSheet.append(ptSHEnd);
			ptSHStart=ptSHEnd;
			i--;
		}
		if (i==ptOfSheets.length()-1)
		{
			if (abs(vx.dotProduct(ptSHStart-ptOfSheets[i]))>dSheetMinWidth)
				ptToCreateSheet.append(ptOfSheets[i]);
			else
			{
				ptOfSheets.removeAt(i-1);
				i=0;
				ptToCreateSheet.setLength(0);
				ptSHStart=ptOfSheets[0];
				ptToCreateSheet.append(ptSHStart);
			}
			
		}
		if (n>100)
			break;
	}
	
	for (int i=0; i<ptToCreateSheet.length()-1; i++)
	{
		ptToCreateSheet[i].vis(2);
		double dLength=abs(vx.dotProduct(ptToCreateSheet[i]-ptToCreateSheet[i+1]));
		Sheet sh;
		sh.dbCreate(ptToCreateSheet[i], vx, vy, vz, dLength, dSheetLen1, dSheetThickness, 1, 1, 1);
		sh.setMaterial("Cement Board");
		sh.setColor(nColor1);
		sh.assignToElementGroup(el, TRUE, 1, 'Z');
		shAllNew.append(sh);
		
	}
}//End Zone 1

{//Zone 6
	for (int i=0; i<bmToSheet.length(); i++)
	{
		if (vx.dotProduct(bmToSheet[i].ptCen()-ptStartDistSheet6)>=0 && vx.dotProduct(bmToSheet[i].ptCen()-ptEndDistSheet6)<=0)
			ptOfSheets.append(bmToSheet[i].ptCen());
	}
	ptOfSheets.append(ptStartDistSheet6);
	ptOfSheets.append(ptEndDistSheet6);
	
	ptOpenings=lnX.projectPoints(ptOpenings);
	ptOpenings=lnX.orderPoints(ptOpenings);
	ptOfSheets=lnX.projectPoints(ptOfSheets);
	ptOfSheets=lnX.orderPoints(ptOfSheets);
	
	ptOfSheets=plFloor.projectPoints(ptOfSheets);
	ptOfSheets=plnZ6.projectPoints(ptOfSheets);
	ptOpenings=plFloor.projectPoints(ptOpenings);
	ptOpenings=plnZ6.projectPoints(ptOpenings);
	
	for (int i=0; i<ptOfSheets.length(); i++)
	{
		for (int j=0; j<ptOpenings.length(); j++)
		{
			if (abs(vx.dotProduct(ptOfSheets[i]-ptOpenings[j]))<=dMinDistanceToWindow)
			{
				ptOfSheets.removeAt(i);
				i--;
				break;
			}
		}
	}
	
	Point3d ptToCreateSheet[0];
	ptToCreateSheet.append(ptOfSheets[0]);
	Point3d ptSHStart=ptOfSheets[0];
	Point3d ptSHEnd;
	int n=0;
	for (int i=1; i<ptOfSheets.length(); i++)
	{
		n++;
		ptSHEnd=ptOfSheets[i-1];
		double dAus=abs(vx.dotProduct(ptSHStart-ptOfSheets[i]));
		if (abs(vx.dotProduct(ptSHStart-ptOfSheets[i]))>dSheetWidth)
		{
			ptToCreateSheet.append(ptSHEnd);
			ptSHStart=ptSHEnd;
			i--;
		}
		if (i==ptOfSheets.length()-1)
		{
			if (abs(vx.dotProduct(ptSHStart-ptOfSheets[i]))>dSheetMinWidth)
				ptToCreateSheet.append(ptOfSheets[i]);
			else
			{
				ptOfSheets.removeAt(i-1);
				i=0;
				ptToCreateSheet.setLength(0);
				ptSHStart=ptOfSheets[0];
				ptToCreateSheet.append(ptSHStart);
			}
			
		}
		if (n>100)
			break;
	}
	
	for (int i=0; i<ptToCreateSheet.length()-1; i++)
	{
		ptToCreateSheet[i].vis(2);
		double dLength=abs(vx.dotProduct(ptToCreateSheet[i]-ptToCreateSheet[i+1]));
		Sheet sh;
		sh.dbCreate(ptToCreateSheet[i], vx, vy, vz, dLength, dSheetLen1, dSheetThickness, 1, 1, -1);
		sh.setMaterial("Cement Board");
		sh.setColor(nColor6);
		sh.assignToElementGroup(el, TRUE, -1, 'Z');
		shAllNew.append(sh);
	}
}//End Zone 6

for (int i=0; i<plOutAllOp.length(); i++)
{
	Body bdOp (plOutAllOp[i], vz*U(800), 0);
	for (int j=0; j<shAllNew.length(); j++)
	{
		if (shAllNew[j].envelopeBody().hasIntersection(bdOp))
		{
			shAllNew[j].joinRing(plOutAllOp[i], TRUE);
		}
	}
	Sheet shThisOp[0];
	for (int j=0; j<shAroundOp.length(); j++)
	{
		String strShMaterial=shAroundOp[j].material();
		strShMaterial.makeUpper();
		if (shAroundOp[j].envelopeBody().hasIntersection(bdOp) && strShMaterial=="WINDOW BOARD")
			shThisOp.append(shAroundOp[j]);
	}
	double dMin=100000;
	double dMax=0;
	Sheet shTop;
	Sheet shBottom;
	for(int j=0; j<shThisOp.length(); j++)
	{
		if (abs(vy.dotProduct(_Pt0-shThisOp[j].ptCen()))<dMin)
		{
			dMin=abs(vy.dotProduct(_Pt0-shThisOp[j].ptCen()));
			shBottom=shThisOp[j];
		}
		if (abs(vy.dotProduct(_Pt0-shThisOp[j].ptCen()))>dMax)
		{
			dMax=abs(vy.dotProduct(_Pt0-shThisOp[j].ptCen()));
			shTop=shThisOp[j];
		}
	}
	if (shTop.bIsValid())
	{
		PlaneProfile ppShape=shTop.profShape();
		PlaneProfile ppAux=ppShape;
		ppAux.transformBy(vx*(dSheetThickness));
		ppShape.unionWith(ppAux);
		ppAux=ppShape;
		ppAux.transformBy(-vx*(dSheetThickness));
		ppShape.unionWith(ppAux);
		PLine plAll[]=ppShape.allRings();
		shTop.joinRing(plAll[0], FALSE);
	}
	if (shBottom.bIsValid())
	{
		PlaneProfile ppShape=shBottom.profShape();
		PlaneProfile ppAux=ppShape;
		ppAux.transformBy(vx*(dSheetThickness));
		ppShape.unionWith(ppAux);
		ppAux=ppShape;
		ppAux.transformBy(-vx*(dSheetThickness));
		ppShape.unionWith(ppAux);
		PLine plAll[]=ppShape.allRings();
		shBottom.joinRing(plAll[0], FALSE);
	}

}

eraseInstance();
#End
#BeginThumbnail

#End
