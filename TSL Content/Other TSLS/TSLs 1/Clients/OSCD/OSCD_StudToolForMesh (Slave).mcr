#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
23.10.2009  -  version 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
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
* date: 14.04.2008
* version 1.0: Release Version
*
* date: 23.10.2009
* version 1.1: Add diferent diameter for diferent sizes of beams
*/

Unit (1, "mm");

PropDouble dCutFromBottom (0, U(50), T("Cut From Bottom"));

if(_bOnInsert)
{
	showDialogOnce();
	if (insertCycleCount()>1) { eraseInstance(); return; }
	
	//_Pt0=getPoint("Pick a Point");
	
	Element elSe=getElement("Select an Element");
	Element el= (Element) elSe;
	if (el.bIsValid())
	{
		_Element.append(el);
	}


 	if (_Element.length()== 0)eraseInstance();
	return;
	
}//End On Insert

double dMeshRad=U(4);
double dOffsetBtwDrills=U(200);
double dDrillRad=U(60);

//double dWindowDrillOffset=dDrillOffset+dDrillRad; //So the drill is going to be in the bottom 

double dDistanceDrillNotch=U(100);

if (_Map.hasDouble("dMeshRad"))
{
	dMeshRad=_Map.getDouble("dMeshRad");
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



CoordSys cs=el.coordSys();
Vector3d vX=cs.vecX();
Vector3d vY=cs.vecY();
Vector3d vZ=cs.vecZ();
_Pt0=cs.ptOrg();

//Find the height of the element
Line lnX (_Pt0, vX);
PLine plOutlineWall=el.plOutlineWall();
Point3d ptAllVertex[]=plOutlineWall.vertexPoints(TRUE);
ptAllVertex=lnX.projectPoints(ptAllVertex);
ptAllVertex=lnX.orderPoints(ptAllVertex);
double dElLength=abs(vX.dotProduct(ptAllVertex[0]-ptAllVertex[ptAllVertex.length()-1]));

//Find the length of the element
Line lnY(_Pt0, vY);
PLine plEnvelope=el.plEnvelope();
plEnvelope.vis(1);
Point3d ptAllVertexEnv[]=plEnvelope.vertexPoints(TRUE);
ptAllVertexEnv=lnY.projectPoints(ptAllVertexEnv);
ptAllVertexEnv=lnY.orderPoints(ptAllVertexEnv);
double dElHeight=abs(vY.dotProduct(ptAllVertexEnv[0]-ptAllVertexEnv[ptAllVertexEnv.length()-1]));

Point3d ptHi=_Pt0;
if(_Map.hasPoint3d("ptBase"))
	ptHi=_Map.getPoint3d("ptBase");
else
{
	eraseInstance();
	return;
}



//ptHi=ptHi+vY*(dDistanceDrillNotch*0.5+(U(20)-dMeshRad));
ptHi=ptHi+vY*((U(20)-dMeshRad));
Beam bmAll[]=el.beam();
if (bmAll.length()<1)
	return;

ptHi.vis();

Beam bmVer[]=vX.filterBeamsPerpendicularSort(bmAll);
if (bmVer.length()<1)
	return;

Beam bmToTool[0];
bmToTool.append(bmVer[0]);
bmToTool.append(bmVer[bmVer.length()-1]);


//PLine with the shape of the cut
Vector3d A_MP_PL_VEC = _ZU;
PLine A_MP_PL( A_MP_PL_VEC);
Point3d A_MP_PL_PT = _Pt0 + U(-2.1471273)*_XU + U(18.59144)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT);
Point3d A_MP_PL_PT0 = A_MP_PL_PT + U(42.147127)*_XU + U(3.0517784e-005)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT0);
Point3d A_MP_PL_PT1 = A_MP_PL_PT0 + U(5)*_XU + U(-5)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT1, -0.41421401);
Point3d A_MP_PL_PT2 = A_MP_PL_PT1 + U(-30)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT2, 3.8147231e-007);
Point3d A_MP_PL_PT3 = A_MP_PL_PT2 + U(-5)*_XU + U(-5)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT3, -0.41421401);
Point3d A_MP_PL_PT4 = A_MP_PL_PT3 + U(-11.492217)*_XU;
A_MP_PL.addVertex( A_MP_PL_PT4, 3.8147238e-007);
Point3d A_MP_PL_PT5 = A_MP_PL_PT4 + U(-6.2469551)*_XU + U(2.1913156)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT5, -0.17030417);
Point3d A_MP_PL_PT6 = A_MP_PL_PT5 + U(-12.260828)*_XU + U(9.8086746)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT6, 3.8147222e-007);
Point3d A_MP_PL_PT7 = A_MP_PL_PT6 + U(9.408539)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT7);
Point3d A_MP_PL_PT8 = A_MP_PL_PT7 + U(-12.147127)*_XU;
A_MP_PL.addVertex( A_MP_PL_PT8);
Point3d A_MP_PL_PT9 = A_MP_PL_PT8 + U(18.59144)*_YU;
A_MP_PL.addVertex( A_MP_PL_PT9);


double dBmHeight=bmVer[0].dD(vZ);
Point3d ptCenBm=bmVer[0].ptCen();
Line lnXBm(ptCenBm, vY);

if (dBmHeight<U(180) && dBmHeight>U(120))
{
	dDrillRad=U(45);
} else if (dBmHeight<U(120) && dBmHeight>U(100))
{
	dDrillRad=U(28);
}else if (dBmHeight<U(100))
{
	dDrillRad=U(15);
}

Plane plnFront(_Pt0, vZ);
Plane plnBack(_Pt0-vZ*(dBmHeight), vZ);

Point3d ptAllDrills[0];
Point3d ptDrill=lnXBm.closestPointTo(ptHi);
ptAllDrills.append(ptDrill);

Point3d ptValidFront[0];
Point3d ptValidBack[0];

Point3d ptHeight=_Pt0+vY*dElHeight;

for (int i=1;i<20; i++)
{
	Point3d ptAux=ptDrill+vY*(i*dOffsetBtwDrills);
	if (abs(vY.dotProduct(_Pt0-ptAux))<abs(vY.dotProduct(_Pt0-ptHeight)))
		ptAllDrills.append(ptAux);
	
	ptAux=ptDrill-vY*(i*dOffsetBtwDrills);
	if (vY.dotProduct(ptAux-_Pt0)>0)
		ptAllDrills.append(ptAux);
}

ptAllDrills=lnXBm.projectPoints(ptAllDrills);
ptAllDrills=lnXBm.orderPoints(ptAllDrills, U(1));

//reportNotice(ptAllDrills.length());

for (int i=0;i<ptAllDrills.length(); i++)
{
	int bStore=TRUE;

	Body bdDrill(ptAllDrills[i]-vX*U(1000), vX, vY, vZ, dElLength+U(1000), U(10), U(10), 1, 0, 0);

	Point3d ptBmCutFront=ptAllDrills[i]-vX*U(1000)+vY*(dDistanceDrillNotch);
	ptBmCutFront=plnFront.closestPointTo(ptBmCutFront);

	Point3d ptBmCutBack=plnBack.closestPointTo(ptBmCutFront);
	
	for (int j=0; j<bmToTool.length(); j++)
	{
		Quader qdr=bmToTool[j].quader();
		Body bdBm (qdr);
		if (bdBm.hasIntersection(bdDrill))
		{
			Line ln(bmToTool[j].ptCen(), vY);
			Plane pl (bmToTool[j].ptCen(), vX);
			Point3d ptDrl=ln.closestPointTo(ptAllDrills[i]);
			Drill drl1(ptDrl-vX*U(80), ptDrl+vX*U(80), dDrillRad);

			bmToTool[j].addToolStatic(drl1);
			
			Point3d ptBmF=pl.closestPointTo(ptBmCutFront);
			Point3d ptBmB=pl.closestPointTo(ptBmCutBack);
			if (bStore)
			{
				ptValidFront.append(ptBmF);
				ptValidBack.append(ptBmB);
				bStore=FALSE;
			}
			PLine plAuxBack=A_MP_PL;
			CoordSys csBack;
			csBack.setToAlignCoordSys(_Pt0, _XU, _YU, _ZU, ptBmB, vZ, vY, -vX );
			plAuxBack.transformBy(csBack);
			SolidSubtract sosuB(Body(plAuxBack, vX*U(100), 0));
			bmToTool[j].addToolStatic(sosuB);

			PLine plAuxFront=A_MP_PL;
			CoordSys csFront;
			csFront.setToAlignCoordSys(_Pt0, _XU, _YU, _ZU, ptBmF, -vZ, vY, vX );
			plAuxFront.transformBy(csFront);
			SolidSubtract sosuF(Body(plAuxFront, vX*U(100), 0));
			bmToTool[j].addToolStatic(sosuF);


			//BeamCut bcFront(ptBmF, vX, vY, vZ, U(120), U(20), U(90), 0, 1, 0);
			//bmToTool[j].addToolStatic(bcFront);
			//BeamCut bcFront2(ptBmF-vZ*U(11), vX, vY, vZ, U(120), U(20), U(34), 0, -1, -1);
			//bmToTool[j].addToolStatic(bcFront2);

			//BeamCut bcBack(ptBmB, vX, vY, vZ, U(120), U(20), U(90), 0, 1, 0);
			//bmToTool[j].addToolStatic(bcBack);
			//BeamCut bcBack2(ptBmB+vZ*U(11), vX, vY, vZ, U(120), U(20), U(34), 0, -1, 1);
			//bmToTool[j].addToolStatic(bcBack2);
		}
	}
}


//Map mp;
//mp.setPoint3dArray("ptValidFront", ptValidFront);
//mp.setPoint3dArray("ptValidBack", ptValidBack);

//bmVer[0].setSubMap("mpPoints", mp);
if (el.bIsKindOf(ElementWall()))
{
	Cut ctBottom (_Pt0+vY*(dCutFromBottom), -vY);
	
	for (int i=0;i<bmVer.length(); i++)
	{
		bmVer[i].addToolStatic(ctBottom);
	}
}

eraseInstance();








#End
#BeginThumbnail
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
D4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!__9
`


#End
