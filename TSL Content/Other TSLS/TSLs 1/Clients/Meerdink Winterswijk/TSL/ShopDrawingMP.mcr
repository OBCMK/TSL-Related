#Version 8
#BeginDescription
v: 1.0 initial version  Date: 15/Aug/2007  Author: Alberto Jena (aj@hsb-cad.com)

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"mm");

PropDouble dDimOffX(0,U(30),T("|Offset X|"));
PropDouble dDimOffY(1,U(30),T("|Offset Y|"));
PropDouble dDimBetweenLines(2,U(30),T("|Offset Between Dim|"));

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
PropString sDimStyle(1,sArDimStyle,T("|Dimension Location|"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

if (_bOnInsert) {  	
	_Pt0 = getPoint(); // first select the insertion point  	

	Entity ent= getEntity("|Select a Metal Part|");  	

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


for (int i=0; i< mapMain.length()-2; i++)
{
	if (mapMain.hasMap("View"+i))
	{
		mapViews.append(mapMain.getMap("View"+i));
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

Display dp(-1);
//dp.dimStyle(sDimStyle);

Display dpDim(-1);
dpDim.dimStyle(sDimFormat);

int a=mapViews.length();

for (int i=0; i< mapViews.length(); i++)
{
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
			nIndex.append(mapPLines.getInt("nIndex"));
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
	}
}


#End
#BeginThumbnail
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
M_P`:?MJ7\R^\?UBC_.OO1=HJE_;&E_\`02L_^_Z_XT?VQI?_`$$K/_O^O^-'
MMJ7\R^\/K%'^=?>B[15+^V-+_P"@E9_]_P!?\:/[8TO_`*"5G_W_`%_QH]M2
M_F7WA]8H_P`Z^]!I7_'I)_U\S_\`HUZNU0T=UDL&=&#(UQ.593D$>:_(J_10
M_A1]$&&=Z,/1?D%%%%:FP5C^)/\`A)/[.C_X1?\`LK[=YHW_`-I^9Y?EX.<>
M7SNSM]L9K8HH`Y?P?]L^U^(_[1\C[=_:$/VC[/GR_,^PVN[9GG;G.,\XJQXA
M_P"0YX3_`.PK)_Z1758>A^,O#-MKOBQ;K7]-M7_MC9LNKE86)2V@C;"N02`Z
M.,]#M.,U7UWX@>$)O%/ABTB\1Z:[PWKW,LBSJ8DC^RW"9:7[@.YE&TG/(XYH
M`D^*'A7^U/#VL:O_`&]KEG]ETJ;_`$*TO/+MIMJ.W[Q,'=G.#SR`!7H%>?\`
MCKQUX3?P#X@BB\2:5/--I\\,<4%VDKN[H54!5))Y([<=3@`FN@L/'7A/4_LP
ML_$FE2276P0P_:T$C%L;5V$[@QR!M(SGC&:`.@HHHH`****`"BBB@`HHHH`*
M***`"BBB@`JEJO\`QZ1_]?,'_HU*NUSIUE=0MK??/ID",\4K!K[+J`RM@KM'
M/&.M<^)JPA!QD]6G8Y,76A"#A)ZR3M_7S-72O^/23_KYG_\`1KU=JAH[K)8,
MZ,&1KB<JRG((\U^15^KH?PH^B-<,[T8>B_(****U-@HHHH`****`"BBB@`J,
M00K</<+%&)W14>0*-S*I)4$]2`68@=MQ]:DHH`****`(X8(;9"D$4<2%V<JB
MA069BS'CN6))/<DFI***`"BBB@`HHHH`****`"BBB@`HHHH`****`(XX(87F
M>**-'F??*RJ`7;:%RWJ=JJ,GL`.U1S6%G<7EM>36D$EU:[OL\SQ@O%N&&VL>
M5R.#CK5BB@".>"&ZMY;>XBCF@E0I)'(H974C!!!X((XQ4E%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!_
"_]E%
`

#End
