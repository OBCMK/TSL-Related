#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
23.10.2009  -  version 1.1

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

int nInt=0;
int nDouble=0;
int nString=0;

PropString sDimStyle(nString,_DimStyles,T("Dimstyle"));nString++;
PropDouble dCutFromBottom (nDouble, U(50), T("Cut From Bottom"));nDouble++;
PropDouble dOpHeight (nDouble, U(2100), T("Opening Standart Height"));nDouble++;
PropDouble dDrillOffset (nDouble, U(83.4), T("Offset First Drill from Op."));nDouble++;


if(_bOnInsert)
{
	showDialogOnce();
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
				
	lstPropString.append(sDimStyle);
	
	lstPropDouble.append(dCutFromBottom);
	lstPropDouble.append(dOpHeight);
	lstPropDouble.append(dDrillOffset);
	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}		
	eraseInstance();
	return;
}//End On Insert

if (_bOnElementConstructed)
{
	_Map.setInt("nExecutionMode", 1);
}

int nExecutionMode=0;
if (_Map.hasInt("nExecutionMode"))
{
	nExecutionMode=_Map.getInt("nExecutionMode");
}

double dOffsetBtwDrills=U(200);
double dDrillRad=U(60);

double dWindowDrillOffset=dDrillOffset+dDrillRad; //So the drill is going to be in the bottom 

double dDistanceDrillNotch=U(100);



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
cs.vis();
//Find the length of the element
Line lnX (_Pt0, vX);
PLine plEnvelope=el.plEnvelope();
Point3d ptAllVertex[]=plEnvelope.vertexPoints(TRUE);
ptAllVertex=lnX.projectPoints(ptAllVertex);
ptAllVertex=lnX.orderPoints(ptAllVertex);
double dElLength=abs(vX.dotProduct(ptAllVertex[0]-ptAllVertex[ptAllVertex.length()-1]));

//Find the height of the element
Line lnY(_Pt0, vY);
Point3d ptAllVertexEnv[]=plEnvelope.vertexPoints(TRUE);
ptAllVertexEnv=lnY.projectPoints(ptAllVertexEnv);
ptAllVertexEnv=lnY.orderPoints(ptAllVertexEnv);
double dElHeight=abs(vY.dotProduct(ptAllVertexEnv[0]-ptAllVertexEnv[ptAllVertexEnv.length()-1]));


if (nExecutionMode==1)
{
	//Look for the openings and set the heightest point
	Opening op[]=el.opening();
	Point3d ptHi=_Pt0;
	
	if (op.length()<1)
	{
		ptHi=_Pt0+vY*dOpHeight;
		//eraseInstance();
		//return;
	}
	else
	{
		for (int i=0; i<op.length(); i++)
		{
			PLine plOp=op[i].plShape();
			Point3d ptAllOp[]=plOp.vertexPoints(TRUE);
			if (ptAllOp.length()<1)
				continue;
			ptAllOp=lnY.projectPoints(ptAllOp);
			ptAllOp=lnY.orderPoints(ptAllOp);
			ptHi=ptAllOp[ptAllOp.length()-1];
			break;
		}
	}
	
	ptHi=ptHi+vY*dWindowDrillOffset;
	
	Beam bmAll[]=el.beam();
	if (bmAll.length()<1)
		return;
	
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
		dOffsetBtwDrills=U(45);
	}
	
	Plane plnFront(_Pt0, vZ);
	Plane plnBack(_Pt0-vZ*(dBmHeight), vZ);
	
	Point3d ptAllDrills[0];
	Point3d ptDrill=lnXBm.closestPointTo(ptHi);
	ptAllDrills.append(ptDrill);
	
	Point3d ptValidFront[0];
	Point3d ptValidBack[0];
	
	Point3d ptHeight=_Pt0+vY*dElHeight;
	
	for (int i=1;i<100; i++)
	{
		Point3d ptAux=ptDrill+vY*(i*dOffsetBtwDrills);
		if (abs(vY.dotProduct(_Pt0-ptAux))<abs(vY.dotProduct(_Pt0-ptHeight)))
		{
			ptAllDrills.append(ptAux);
		}
		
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
				//PLine plAuxBack=A_MP_PL;
				//CoordSys csBack;
				//csBack.setToAlignCoordSys(_Pt0, _XU, _YU, _ZU, ptBmB, vZ, vY, -vX );
				//plAuxBack.transformBy(csBack);
				//SolidSubtract sosuB(Body(plAuxBack, vX*U(100), 0));
				//bmVer[j].addToolStatic(sosuB);
	
				//PLine plAuxFront=A_MP_PL;
				//CoordSys csFront;
				//csFront.setToAlignCoordSys(_Pt0, _XU, _YU, _ZU, ptBmF, -vZ, vY, vX );
				//plAuxFront.transformBy(csFront);
				//SolidSubtract sosuF(Body(plAuxFront, vX*U(100), 0));
				//bmVer[j].addToolStatic(sosuF);
	
	
				//BeamCut bcFront(ptBmF, vX, vY, vZ, U(120), U(20), U(90), 0, 1, 0);
				//bmVer[j].addToolStatic(bcFront);
				//BeamCut bcFront2(ptBmF-vZ*U(11), vX, vY, vZ, U(120), U(20), U(34), 0, -1, -1);
				//bmVer[j].addToolStatic(bcFront2);
	
				//BeamCut bcBack(ptBmB, vX, vY, vZ, U(120), U(20), U(90), 0, 1, 0);
				//bmVer[j].addToolStatic(bcBack);
				//BeamCut bcBack2(ptBmB+vZ*U(11), vX, vY, vZ, U(120), U(20), U(34), 0, -1, 1);
				//bmVer[j].addToolStatic(bcBack2);
	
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
}

assignToElementGroup(el, TRUE, 0, 'E');
_Map.setInt("nExecutionMode", 0);

Display dp(-1);
//Display something
double dSize = Unit(25, "mm");
Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
PLine pl3(_ZW);
Point3d ptDraw=_Pt0;
ptDraw=ptDraw-vX*U(5)-vY*U(5)+vZ*U(5);
pl1.addVertex(ptDraw+vX*dSize);
pl1.addVertex(ptDraw-vX*dSize);
pl2.addVertex(ptDraw-vY*dSize);
pl2.addVertex(ptDraw+vY*dSize);
pl3.addVertex(ptDraw-vZ*dSize);
pl3.addVertex(ptDraw+vZ*dSize);

dp.draw(pl1);
dp.draw(pl2);
dp.draw(pl3);


#End
#BeginThumbnail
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
MG)UC7]1\1$+(%2WA.[RTX1<M@,Y/'\07)P.>V3G&DODMXWBM1F0N#]IZ'`P0
M$'5?F!^;J1C[OS`]&"RR-+WI:O\`+_/^K&>.S-S7*MOS_P`OZO<F+V]BLAN$
M6:Y!V+;L2%3@99R"/7`4'.0<XQALN::2XE:65MSMU.,?0`=AVQVIE%>PDD>#
M.I*;NPHHHID!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`&GH&MS:!JJ7L,:2#&R2-OXT/4`]CP.?YC(/MMI>P7UG#=VKB6&4`J
MR_U],<Y^F.M?/]='I_B:\M?#[:;'?/;^66VC:"'1B,J#C*D')SGD$\C`#>9F
M&7K%<LEHU^1ZN69B\*W![/\`/_@_Y'>:_P",[+3[9$L7BO+IP2"C92/J-Q([
MYZ#T[],^=3/<74/VV_NI&C4B-7E8NS'.2J`]<;BQY`&>2"PS#(8+.-_.^>Z#
MA1!R`N,$ES_X[M!SG.2,8;.FFDN)6EE;<[=3C'T`'8=L=JWPV$A1C:).*QTJ
MDB>XOGFC,"#R[;?O$8YR<8!8_P`1QGV&YL`9-5:**[#S6VW=A1110(****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
5**`"BBB@`HHHH`****`"BBB@#__9
`


#End
