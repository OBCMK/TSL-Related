#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
14.04.2008  -  version 1.0 Release
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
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
* date: 14.04.2008
* version 1.0: Release Version
*
*/

Unit (1,"mm");

PropDouble dDimOffX(0,U(30),T("|Offset X|"));
PropDouble dDimOffY(1,U(30),T("|Offset Y|"));
PropDouble dDimBetweenLines(2,U(250),T("|Offset Between Dim|"));

PropInt nColor(0,3,T("|Color|"));


//PropInt nViewOffX(1,U(0),T("|Offset View X|"));
//PropInt nViewOffY(2,U(0),T("|Offset View Y|"));
PropString sDimFormat(0,_DimStyles,T("|Dimension style|"));

//Used to set the dimension style
String sArDimStyle[] =	{	T("|Delta perpendicular|"),
							T("|Delta parallel|"),
							T("|Cummulative perpendicular|"),
							T("|Cummalative parallel|"),
							T("|Both perpendicular|"),
							T("|Both parallel|"),
							T("|Delta parallel, Cummalative perpendicular|"),
							T("|Delta perpendicular, Cummalative parallel|")
						};
PropString sDimStyle(1,sArDimStyle,T("|Dimension Location|"),1);
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

if (_bOnInsert) {  
	showDialogOnce();	
	_Pt0 = getPoint(); // first select the insertion point  	

	Entity ent= getEntity("|Select a Stair|");  	

	TslInst tsl = (TslInst) ent; // cast the entity to a element  	
	_Entity.append(tsl);  	

	if (_Entity.length()<1)
	{
		eraseInstance();
		return;
	}
	return;
}

TslInst tsl= (TslInst) _Entity[0];
if (!tsl.bIsValid())
{
	eraseInstance();
	return;
}

setDependencyOnEntity(tsl);

Map mapTsl=tsl.map();
if (mapTsl.hasMap("ShopDrawing")==FALSE)
{
	reportNotice("|This Metal Part can not be dimensioned|");
	eraseInstance();
	return;
}

Map mapMain=mapTsl.getMap("ShopDrawing");

Map mapViews[0];
Map mapPoints[0];

for (int i=0; i< mapMain.length()-2; i++)
{
	if (mapMain.hasMap("View"+i))
	{
		mapViews.append(mapMain.getMap("View"+i));
	}
	if (mapMain.hasMap("Points"+i))
	{
		mapPoints.append(mapMain.getMap("Points"+i));
	}
}

Point3d ptOriginMP = mapMain.getPoint3d("pt");
Vector3d vx=mapMain.getVector3d("vx");
Vector3d vy=mapMain.getVector3d("vy");
Vector3d vz=mapMain.getVector3d("vz");

Vector3d vxView[0];
Vector3d vyView[0];
int nOffsetX[0];
int nOffsetY[0];

int nIndex[0];
PLine pl[0];
Point3d ptToDim[0];
Vector3d vecOrPtDim[0];
Vector3d vecOrPtDimOff[0];
Display dp(-1);
//dp.dimStyle(sDimStyle);

Display dpDim(-1);
dpDim.dimStyle(sDimFormat);
//dpDim.

int a=mapViews.length();

for (int i=0; i< mapViews.length(); i++)
{
	ptToDim.setLength(0);
	vecOrPtDim.setLength(0);
	vecOrPtDimOff.setLength(0);

	pl.setLength(0);
	nIndex.setLength(0);
	
	//if (nViewOffX!=0)
		//nOffsetX.append(nViewOffX);
	//else
		nOffsetX.append(mapViews[i].getInt("nOffsetX"));

	//if (nViewOffY!=0)
		//nOffsetY.append(nViewOffX);
	//else
		nOffsetY.append(mapViews[i].getInt("nOffsetY"));


	vxView.append(mapViews[i].getVector3d("vx"));	
	vyView.append(mapViews[i].getVector3d("vy"));
	
	int nQtyViews=mapViews[i].length()-3;
	for (int j=0; j< nQtyViews; j++)
	{
		if (mapViews[i].hasMap("pl"+j))
		{
			Map thisMapViews = mapViews[i];
			Map mapPLines = thisMapViews.getMap("pl"+j);
			pl.append(mapPLines.getPLine("pl"));
			PLine pl1=mapPLines.getPLine("pl");
			pl1.vis();
			nIndex.append(mapPLines.getInt("nIndex"));
		}
		
		if (mapPoints[i].hasMap("mappt"+j)) //Points
		{
			Map thisMapPoints = mapPoints[i];
			Map mapPoints = thisMapPoints.getMap("mappt"+j);
			ptToDim.append(mapPoints.getPoint3dArray("pt"));
			vecOrPtDim.append(mapPoints.getVector3d("vec"));
			vecOrPtDim.append(mapPoints.getVector3d("vec"));
			vecOrPtDimOff.append(mapPoints.getVector3d("vecOff"));
			vecOrPtDimOff.append(mapPoints.getVector3d("vecOff"));


		}
	}
	
	int nX = nOffsetX[i];
	int nY = nOffsetY[i];
	Point3d ptView = ptOriginMP;
	Vector3d xView = vxView[i];
	Vector3d yView = vyView[i];
	Vector3d zView = xView.crossProduct(yView);
	//Coorsys of tthi view
	CoordSys csView(ptView, xView, yView, zView);
	csView.setToAlignCoordSys(ptView, xView, yView, zView,_Pt0 + _XU * nX + _YU * nY, _XU, _YU, _ZU);


	////////////////////////Dim the Points
	for (int n=0; n<ptToDim.length(); n+=2)
	{
		Point3d ptArr[0];
		ptArr.append(ptToDim[n]);
		ptArr.append(ptToDim[n+1]);
		ptArr=csView.transformPoints(ptArr);
		vecOrPtDim[n].transformBy(csView);
		vecOrPtDimOff[n].transformBy(csView);
		
		Vector3d vecYText=_ZW.crossProduct(vecOrPtDim[n]);
		DimLine dlPts (ptArr[0]+vecOrPtDimOff[n]*dDimBetweenLines, vecOrPtDim[n], vecYText);
		Dim dmPts (dlPts, ptArr, "<>", "<>", nDimStyleDelta, nDimStyleCum);
		dpDim.draw (dmPts);
	}




	//Find the left high point
	Point3d ptAll[0];
	for (int k=0; k<pl.length(); k++)
	{
		//Tranformation of the Poliline to the new Coorsys
		pl[k].transformBy(csView);
		ptAll.append(pl[k].vertexPoints(TRUE));
	}
	Point3d ptAux[0];
	Line lnX (ptView, _XU);
	Line lnY (ptView, -_YU);
	
	ptAll=lnX.orderPoints(ptAll);
	//if (ptAll.length()<1)
		//continue;
	Point3d ptLeft=ptAll[0];
	Point3d ptRight=ptAll[ptAll.length()-1];
	ptAll=lnY.orderPoints(ptAll);
	Point3d ptH=ptAll[0];
	Point3d ptLow=ptAll[ptAll.length()-1];
	Line lnAuxX (ptLeft, _YU);
	Line lnAuxY (ptH, _XU);
	Point3d ptLeftH=lnAuxX.closestPointTo(lnAuxY);
	
	Point3d ptDim=ptLeftH;
	
	ptDim+=_YU*dDimOffY;
	ptDim-=_XU*dDimOffX;
	//ptDim.vis(1);
	
	//Dimlines for this view
	DimLine dl1 (ptDim, _XU, _YU);
	DimLine dl2 (ptDim, _YU, -_XU);
	Point3d ptToDim1[0];
	Point3d ptToDim2[0];
	
	Map mapPoints;
	for (int k=0; k<pl.length(); k++)
	{
		ptToDim1.setLength(0);
		ptToDim2.setLength(0);
		PLine plThis = pl[k];
		dp.color(nColor);
		dp.draw (plThis);
		
		if (nIndex[k]==0) continue;
		
		//Find the
		if (mapPoints.hasPoint3dArray("ptArr"+nIndex[k]))
		{
			ptToDim1=mapPoints.getPoint3dArray("ptArr"+nIndex[k]);
			ptToDim1.append(dl1.collectDimPoints(plThis, _kLeftAndRight));
			mapPoints.setPoint3dArray("ptArr"+nIndex[k], ptToDim1);
			
			ptToDim2=mapPoints.getPoint3dArray("ptArrB"+nIndex[k]);
			ptToDim2.append(dl2.collectDimPoints(plThis, _kLeftAndRight));
			mapPoints.setPoint3dArray("ptArrB"+nIndex[k], ptToDim2);
			
		}
		else
		{
			ptToDim1=dl1.collectDimPoints(plThis, _kLeftAndRight);
			mapPoints.setPoint3dArray("ptArr"+nIndex[k], ptToDim1);
			
			ptToDim2=dl2.collectDimPoints(plThis, _kLeftAndRight);
			mapPoints.setPoint3dArray("ptArrB"+nIndex[k], ptToDim2);
		}
	}
	int nCounterX=0;
	int nCounterY=0;
	/*
	for (int i=0; i<mapPoints.length(); i+=2)
	{
		ptToDim1.setLength(0);
		ptToDim2.setLength(0);
		if (mapPoints.hasPoint3dArray(i))
		{
			ptToDim1=mapPoints.getPoint3dArray(i);
		}
		if (mapPoints.hasPoint3dArray(i+1))
		{
			ptToDim2=mapPoints.getPoint3dArray(i+1);
		}
		if (ptToDim1.length()>0)
		{
			ptToDim1.append(ptLeft);
			ptToDim1.append(ptRight);
			Line ln (ptDim-_YU*U(20), _XU);
			ptToDim1=ln.projectPoints(ptToDim1);
			ptToDim1=ln.orderPoints(ptToDim1, U(0.1));

			DimLine dlXn (ptDim+_YU*dDimBetweenLines*nCounterX, _XU, _YU);
			Dim dm1 (dlXn, ptToDim1, "<>", "<>", nDimStyleDelta, nDimStyleCum);
			dpDim.draw (dm1);
			nCounterX++;
		}
		if (ptToDim2.length()>0)
		{
			ptToDim2.append(ptH);
			ptToDim2.append(ptLow);
			Line ln2 (ptDim+_XU*U(20), _YU);
			ptToDim2=ln2.projectPoints(ptToDim2);
			ptToDim2=ln2.orderPoints(ptToDim2, U(0.1));
			
			DimLine dlYn (ptDim-_XU*dDimBetweenLines*nCounterY, _YU, -_XU);
			Dim dm2 (dlYn, ptToDim2, "<>", "<>", nDimStyleDelta, nDimStyleCum);
			dm2.setReadDirection(-_XW + _YW);
			dpDim.draw (dm2);
			nCounterY++;
		}
	}*/
}


#End
#BeginThumbnail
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
M30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'
M_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T
M/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]
MC\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P
M30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'
M_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T
M/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]
MC\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P
M30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'
M_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T
M/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]
MC\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P
M30__`"51]C\'_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'
M_P#0=US_`,$T/_R57/T4`=!]C\'_`/0=US_P30__`"51]C\'_P#0=US_`,$T
M/_R57/T4`=!]C\'_`/0=US_P30__`"56G:GPI-);H/$&L1W<?R1W,FD0A63:
M1Y;YN2".B@MP`2&^7&WC**F<%):D3@IJS.NNM(\(M]HGBU77(!"^V:V.D1EX
M#P"2#<YV[L@=2.`QR06H_8_!_P#T'=<_\$T/_P`E54L[PSM$K3+%>Q+L@N'Q
MM=<8\J3/!7'`)X`^5OEP4BO+,%9;BWA:(Q-MN;5L[K=LX[\E,\9/(/RMS@MG
M";B^67]?U_P'KOE"HXODG_7]='\GKOH?8_!__0=US_P30_\`R54^K3Z?<Z'=
MRZ?-=2(L]E"?M$"Q'$<$B`\.W7;G';ID]:YBM.#_`)%B_P#^OVV_]`GI5HWM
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
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
A44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`'__9
`

#End
