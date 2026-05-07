#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
15.02.2008  -  version 1.0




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
* date: 15.04.2008
* version 1.0: Release Version
*
*/

//Eps used for rounding issues
double dEps = Unit(.1,"mm");
//Type of shape				
String arSTypeOfShape[0];
arSTypeOfShape.append(T("00"));
arSTypeOfShape.append(T("12"));
arSTypeOfShape.append(T("21"));
arSTypeOfShape.append(T("51"));
String sBarGeometry[0];
sBarGeometry.append("NF");//Near Face
sBarGeometry.append("FF");//Center
sBarGeometry.append("CF");//Far Face
sBarGeometry.append("NF & FF");//Near and Far Face

PropString sTypeOfShape(0, arSTypeOfShape, T("Type of shape"));
int eTypeOfShape = arSTypeOfShape.find(sTypeOfShape,0);
//Material								//Corresponding specific mass
String arSMaterial[0];						double arDSpecificMass[0];
arSMaterial.append("Steel B500A");		arDSpecificMass.append(U(7894));//kg/m^3

PropString sMaterial(1, arSMaterial, T("Material"));
double dSpecificMass = arDSpecificMass[arSMaterial.find(sMaterial,0)];
//Centre Spacing

PropDouble dCentreSpacing(0, U(250), T("Centre Spacing"));
//Quantity
PropInt nQuantity(0, 1, T("Quantity"));
nQuantity.setReadOnly(TRUE);
//Bar Diameter						//Corresponding bending radius
double arDBarDiameter[0];		double arDBendingRadius[0];
arDBarDiameter.append(U(6));	arDBendingRadius.append(U(12));
arDBarDiameter.append(U(8));	arDBendingRadius.append(U(16));
arDBarDiameter.append(U(10));	arDBendingRadius.append(U(20));
arDBarDiameter.append(U(12));	arDBendingRadius.append(U(24));
arDBarDiameter.append(U(16));	arDBendingRadius.append(U(32));
arDBarDiameter.append(U(20));	arDBendingRadius.append(U(70));
arDBarDiameter.append(U(25));	arDBendingRadius.append(U(87));
arDBarDiameter.append(U(32));	arDBendingRadius.append(U(112));
arDBarDiameter.append(U(40));	arDBendingRadius.append(U(140));
arDBarDiameter.append(U(50));	arDBendingRadius.append(U(175));

PropDouble dBarDiameter(1, arDBarDiameter, T("Diameter of bar"));
//Bending radius
double dBendingRadius = arDBendingRadius[arDBarDiameter.find(dBarDiameter,0)];


String arSYesNo[] = {T("No"), T("Yes")};

PropString sFlip(2,arSYesNo,T("Flip"),0);
int nFlip= arSYesNo.find(sFlip,0);

//PropInt nFlip(1, 1, T("Flip"));
//Length of variable A

PropDouble dVarA(2, U(400), T("Variable A"));
//Length of variable A

PropDouble dVarB(3, U(400), T("Variable B"));
//Length of variable A

PropDouble dVarC(4, U(400), T("Variable C"));
//Length of variable A

PropDouble dVarD(5, U(400), T("Variable D"));

PropString sGeo (3, sBarGeometry, T("Face Location"));
int nGeo = sBarGeometry.find(sGeo,0);
//Offset to wall
PropDouble dRotation(6, 0, T("Rotation"));

PropDouble dOffsetFace(7, U(30), T("Offset from Face"));

PropDouble dOffsetLocation(8, U(0), T("Offset Bar from Reference Line"));

PropDouble dOffText(9, U(150), T("Offset Text"));


//Dimension style

PropString sDimStyle(4, _DimStyles, T("Dimension style"));
//PropString sDimStyle2(3, _DimStyles, T("Dimension style Lines"));

//double dOffset2=U(30);

//Insert
if( _bOnInsert ){
	showDialogOnce();
	
	_Element.append(getElement(T("Select an Element")));
	_Pt0 = getPoint(T("Pick Start Point"));
	_PtG.append(getPoint(T("Pick End Point")));
	
	Element el=_Element[0];
	
	if (!el.bIsValid())
	{
		eraseInstance();
		return;
	}
	
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	
	
	Vector3d vecXShape=_Pt0-_PtG[0];//_Map.setVector3d
	vecXShape.normalize();
	if (abs(vecXShape.dotProduct(vx))>abs(vecXShape.dotProduct(vy)))
	{
		if (vx.dotProduct(vecXShape) < -0.001)
		{
			vecXShape=-vecXShape;
			Point3d ptAux=_Pt0;
			_Pt0=_PtG[0];
			_PtG.setLength(0);
			_PtG.append(ptAux);
			//_Map.setVector3d("vecX", vecXShape);
		}
	}
	else
	{
		if (vy.dotProduct(vecXShape) < -0.001)
		{
			vecXShape=-vecXShape;
			Point3d ptAux=_Pt0;
			_Pt0=_PtG[0];
			_PtG.setLength(0);
			_PtG.append(ptAux);
			//_Map.setVector3d("vecX", vecXShape);
		}
	}
	return;
}

//Vector3d vecXShape;
Element el=_Element[0];
//Check length of _Entity
if( _Element.length()==0 ){
	eraseInstance();
	return;
}

if (!el.bIsValid())
{
	eraseInstance();
	return;
}

//Erase the tsl on element deleted.
if( _bOnElementDeleted ){
	eraseInstance();
	return;
}

//Coordsys
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

Vector3d vText;
Point3d ptOrg=csEl.ptOrg();

Vector3d vecXShape=_Pt0-_PtG[0];//_Map.setVector3d
vecXShape.normalize();
if (abs(vecXShape.dotProduct(vx))>abs(vecXShape.dotProduct(vy)))
{
	if (vx.dotProduct(vecXShape) < -0.001)
	{
		vecXShape=-vecXShape;
		Point3d ptAux=_Pt0;
		_Pt0=_PtG[0];
		_PtG.setLength(0);
		_PtG.append(ptAux);
		vText=vy;
		//_Map.setVector3d("vecX", vecXShape);
	}
}
else
{
	if (vy.dotProduct(vecXShape) < -0.001)
	{
		vecXShape=-vecXShape;
		Point3d ptAux=_Pt0;
		_Pt0=_PtG[0];
		_PtG.setLength(0);
		_PtG.append(ptAux);
		vText=vx;
		//_Map.setVector3d("vecX", vecXShape);
	}
}

//if (_Map.hasVector3d("vecX"))
//	vecXShape=_Map.getVector3d("vecX");

Point3d ptElOrg=csEl.ptOrg();

Beam bmAll[]=el.beam();
if (bmAll.length()<1)
	return;

Beam bmVer[]=vx.filterBeamsPerpendicularSort(bmAll);
if (bmVer.length()<1)
	return;

double dBmHeight=bmVer[0].dD(vz);

Plane plnFront(ptElOrg-vz*(dOffsetFace), vz);
Plane plnBack(ptElOrg-vz*(dBmHeight)+vz*(dOffsetFace), vz);
Plane plnCenter(bmVer[0].ptCen()+vz*(dOffsetFace), vz);

if (nGeo==0 || nGeo==3) //Near Face or Both
{
	_Pt0=plnFront.closestPointTo(_Pt0);
	_PtG[0]=plnFront.closestPointTo(_PtG[0]);
}else if (nGeo==1) //Fare Face
{
	_Pt0=plnBack.closestPointTo(_Pt0);
	_PtG[0]=plnBack.closestPointTo(_PtG[0]);
}else if (nGeo==2) //Center Face
{
	_Pt0=plnCenter.closestPointTo(_Pt0);
	_PtG[0]=plnCenter.closestPointTo(_PtG[0]);
}


Point3d ptSt=_Pt0;
Point3d ptEd=_PtG[0];

int nQ=(ptSt-ptEd).length()/dCentreSpacing;
nQuantity.set(nQ);
nQuantity.setReadOnly(TRUE);
//reportNotice(nQ);

Point3d ptMiddle;
LineSeg ls (ptSt, ptEd);
ptMiddle=ls.ptMid();



ptMiddle.vis(1);

//UCS of shape
CoordSys csShape(ptMiddle, vecXShape, vz.crossProduct(vecXShape), vz);
Vector3d vxShape = csShape.vecX();
Vector3d vyShape = csShape.vecY();
Vector3d vzShape = csShape.vecZ();
csShape.vis();

Display dpDimLine(-1);
dpDimLine.dimStyle(sDimStyle);
//Text and point for text
String sTxt;
Point3d ptTxt = _Pt0;

//Length
double dLength;
double dBarRad=dBarDiameter*0.5;
PLine plStandardShape(vz);
Body bdBar;
Point3d ptBody=ptMiddle +vyShape * dOffsetLocation;

CoordSys csSRot;
csSRot.setToRotation(dRotation, vyShape,  ptBody);

if( eTypeOfShape == 0 ){
	//Straight Bar
	//ptMiddle += vxShape * dOffsetFace * nWall;
	bdBar=Body (ptBody - vyShape * .5 * dVarA, ptBody + vyShape * .5 * dVarA, dBarRad);
	//plStandardShape.addVertex(ptMiddle - vyShape * .5 * dVarA);
	//plStandardShape.addVertex(ptMiddle + vyShape * .5 * dVarA);
	dLength = dVarA;
	
	sTxt = nQuantity + " T"+dBarDiameter;
	//ptTxt = ptMiddle - vxShape * .5 * dVarA + vyShape * 4 * dOffset2;
}
else if( eTypeOfShape == 1 ){
	//Bended Bar
	//ptMiddle += vxShape * dOffsetFace;
	Body bd1(ptBody + vyShape * .5 * dVarA, ptBody - vyShape * .5 * dVarA, dBarRad);
	bdBar.addPart(bd1);
	//plStandardShape.addVertex(ptMiddle + vyShape * .5 * dVarA);
	//plStandardShape.addVertex(ptMiddle - vyShape * .5 * dVarA);
	if (nFlip)
	{
		Body bd2(ptBody - vyShape * .5 * dVarA + vyShape * dBarRad, ptBody - vyShape * .5 * dVarA + vxShape * (dVarB-dBarRad) + vyShape * dBarRad, dBarRad);
		bdBar.addPart(bd2);
		//plStandardShape.addVertex(ptMiddle - vyShape * .5 * dVarA + vxShape * dVarB);
	}
	else
	{
		Body bd2(ptBody + vyShape * .5 * dVarA - vyShape * dBarRad, ptBody + vyShape * .5 * dVarA + vxShape * (dVarB-dBarRad) - vyShape * dBarRad, dBarRad);
		bdBar.addPart(bd2);
		//plStandardShape.addVertex(ptMiddle + vyShape * .5 * dVarA + vxShape * dVarB);
	}

	dLength = dVarA + dVarB;	

	sTxt = nQuantity + " T"+dBarDiameter;
	//ptTxt = ptMiddle - vyShape * .5 * dVarA + vxShape * 4 * dOffset2;
}
else if( eTypeOfShape == 2 || eTypeOfShape == 3 ){
	//U Bar
	Body bd1(ptBody - vyShape * .5 * dVarA + vxShape * .5 * dVarB - vxShape*dBarRad, ptBody + vyShape * .5 * dVarA + vxShape * .5 * dVarB - vxShape*dBarRad, dBarRad);
	bdBar.addPart(bd1);
	if (nFlip)
	{
		Body bd2(ptBody - vyShape * .5 * dVarA + vxShape * .5 * (dVarB-dBarRad) + vyShape*dBarRad, ptBody - vyShape * .5 * dVarA - vxShape * .5 * (dVarB-dBarRad) + vyShape*dBarRad, dBarRad);
		bdBar.addPart(bd2);
	}
	else
	{
		Body bd2(ptBody + vyShape * .5 * dVarA - vxShape * .5 * (dVarB-dBarRad) - vyShape*dBarRad, ptBody + vyShape * .5 * dVarA + vxShape * .5 * (dVarB-dBarRad) - vyShape*dBarRad, dBarRad);
		bdBar.addPart(bd2);
	}
	Body bd3(ptBody - vyShape * .5 * dVarA - vxShape * .5 * dVarB +vxShape*dBarRad, ptBody + vyShape * .5 * dVarA - vxShape * .5 * dVarB + vxShape*dBarRad, dBarRad);
	bdBar.addPart(bd3);

	//plStandardShape.addVertex(ptMiddle - vxShape * .5 * dVarB + vyShape * dVarA);
	//plStandardShape.addVertex(ptMiddle - vxShape * .5 * dVarB);
	//plStandardShape.addVertex(ptMiddle + vxShape * .5 * dVarB);
	//plStandardShape.addVertex(ptMiddle + vxShape * .5 * dVarB + vyShape * dVarA);
	dLength = 2 * dVarA + dVarB;	
	if( eTypeOfShape == 3 ){
		Body bd4(ptBody + vyShape * .5 * dVarA - vxShape * .5 * dVarB - vyShape*dBarRad, ptBody + vyShape * .5 * dVarA + vxShape * .5 * dVarB - vyShape*dBarRad, dBarRad);
		bdBar.addPart(bd4);
		dLength += dVarB;
		//plStandardShape.close();
	}
	
	
	
	//double dDOpening = dOpWidth;
	//if( abs(dVShapeX) > abs(dVShapeY) ){//horizontal (left or right side)
	//	dDOpening = dOpHeight;
	//}

	//nQuantity.set(int(dDOpening/dCentreSpacing));
	sTxt = "U bars T"+dBarDiameter+" @ "+dCentreSpacing;
	
	if( eTypeOfShape == 3 )
		sTxt = "Links T"+dBarDiameter+" @ "+dCentreSpacing;
	
	//ptTxt = ptMiddle - vyShape * .5 * dVarA + vxShape * 4 * dOffset2;

}
else{
	reportWarning(T("\nThis type is not implemented yet!"));
	//not implemented
}

Point3d ptDim[0];
ptDim.append(_Pt0);
ptDim.append(_PtG[0]);
//Draw dimLine
DimLine dimLine(_Pt0, vxShape, vyShape);
Dim dim(dimLine, ptDim, "", "", _kDimPar, _kDimNone);
dpDimLine.draw(dim);

//Draw leader
Display dpLeader(-1);
dpLeader.lineType("DASHED");
dpLeader.draw(PLine(_Pt0, _Pt0+vxShape*U(dOffText)));

//Draw shape
Display dpShape(-1);
dpShape.dimStyle(sDimStyle);
bdBar.transformBy(csSRot);
dpShape.draw(bdBar);

int nOrientation=_kModel;
if (el.bIsKindOf(ElementRoof()))
{
	nOrientation=_kDeviceX;
}
//dpDimLine.draw(sTxt, ptTxt, vx, vy, dFlagX, dFlagY, _kDeviceX);
dpDimLine.draw(sTxt, _Pt0+vxShape*U(dOffText), vxShape, vyShape, 1, 0, nOrientation);

Map mapBOM;
mapBOM.setString("Material", sMaterial);
mapBOM.setString("Type", "T"+dBarDiameter);
mapBOM.setDouble("Length", nQuantity * dLength);
mapBOM.setDouble("Mass",nQuantity*_kPi/4*(dBarDiameter* dBarDiameter/1000000)*dLength/1000*dSpecificMass);

_Map.setMap("BOM", mapBOM);

assignToElementGroup(el, TRUE, 0, 'I');


#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`'?`]`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#Y_HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HK<^R^%?^@SK/\`X*8O_DFC[+X5_P"@SK/_`(*8O_DFL/K$.S_\
M!E_D.QAT5N?9?"O_`$&=9_\`!3%_\DT?9?"O_09UG_P4Q?\`R31]8AV?_@,O
M\@L8=%;GV7PK_P!!G6?_``4Q?_)-'V7PK_T&=9_\%,7_`,DT?6(=G_X#+_(+
M&'16Y]E\*_\`09UG_P`%,7_R31]E\*_]!G6?_!3%_P#)-'UB'9_^`R_R"QAT
M5N?9?"O_`$&=9_\`!3%_\DT?9?"O_09UG_P4Q?\`R31]8AV?_@,O\@L8=%;G
MV7PK_P!!G6?_``4Q?_)-'V7PK_T&=9_\%,7_`,DT?6(=G_X#+_(+&'16Y]E\
M*_\`09UG_P`%,7_R31]E\*_]!G6?_!3%_P#)-'UB'9_^`R_R"QAT5N?9?"O_
M`$&=9_\`!3%_\DT?9?"O_09UG_P4Q?\`R31]8AV?_@,O\@L8=%;GV7PK_P!!
MG6?_``4Q?_)-'V7PK_T&=9_\%,7_`,DT?6(=G_X#+_(+&'173Z=HOAK4[EX(
M=;U972":<E]*C`VQ1M(PXN.N$./?'2JGV7PK_P!!G6?_``4Q?_)-+ZU3ORZW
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
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%;GA/\`Y#%Q_P!@S4/_`$DFK#K<
M\)_\ABX_[!FH?^DDU88K^!/T?Y#CNC#HHHK<04444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`;GBS_D,6__`&#-/_\`22&L.MSQ9_R&
M+?\`[!FG_P#I)#6'6&%_@0]%^0Y;A1116X@HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`
M****`"BBB@#<\)_\ABX_[!FH?^DDU8=;GA/_`)#%Q_V#-0_]))JPZPC_`!Y>
MD?SD/H%%%%;B"BBB@`HHHH`****`"BBB@#V#]G'_`)*'J'_8*D_]&Q5Y_P".
M_P#DH?B7_L*W7_HUJ]`_9Q_Y*'J'_8*D_P#1L5>?^._^2A^)?^PK=?\`HUJ`
M.?HHHH`****`/I_]H[_DGFG_`/85C_\`14M?,%?3_P"T=_R3S3_^PK'_`.BI
M:^8*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K<\)_\ABX_P"P
M9J'_`*235AUN>$_^0Q<?]@S4/_22:L,5_`GZ/\AQW1AT445N(****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`-SQ9_R&+?_`+!FG_\`
MI)#6'6YXL_Y#%O\`]@S3_P#TDAK#K#"_P(>B_(<MPHHHK<04444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110!N>$_^0Q<?]@S4/_22:L.MSPG_`,ABX_[!FH?^
MDDU8=81_CR](_G(?0****W$%%%%`!1110`4444`%%%%`'L'[./\`R4/4/^P5
M)_Z-BKS_`,=_\E#\2_\`85NO_1K5Z!^SC_R4/4/^P5)_Z-BKS_QW_P`E#\2_
M]A6Z_P#1K4`<_1110`4444`?3_[1W_)/-/\`^PK'_P"BI:^8*^G_`-H[_DGF
MG_\`85C_`/14M?,%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5
MN>$_^0Q<?]@S4/\`TDFK#K<\)_\`(8N/^P9J'_I)-6&*_@3]'^0X[HPZ***W
M$%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`&YXL_Y
M#%O_`-@S3_\`TDAK#K<\6?\`(8M_^P9I_P#Z20UAUAA?X$/1?D.6X4445N(*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`W/"?_`"&+C_L&:A_Z235AUN>$
M_P#D,7'_`&#-0_\`22:L.L(_QY>D?SD/H%%%%;B"BBB@`HHHH`****`"BBB@
M#V#]G'_DH>H?]@J3_P!&Q5Y_X[_Y*'XE_P"PK=?^C6KT#]G'_DH>H?\`8*D_
M]&Q5Y_X[_P"2A^)?^PK=?^C6H`Y^BBB@`HHHH`^G_P!H[_DGFG_]A6/_`-%2
MU\P5]/\`[1W_`"3S3_\`L*Q_^BI:^8*`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`K<\)_\ABX_[!FH?^DDU8=;GA/_`)#%Q_V#-0_]))JPQ7\"
M?H_R''=&'1116X@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`W/%G_(8M_P#L&:?_`.DD-8=;GBS_`)#%O_V#-/\`_22&L.L,+_`A
MZ+\ARW"BBBMQ!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`&A-IGE>'K+5O.S]INY[;RMOW?*2%MV<\Y\[&,<;>^>,^
MN@O/^2>:-_V%;_\`]%6E<_0`4444`%%%%`!1110`4444`%%%%`&YX3_Y#%Q_
MV#-0_P#22:L.MSPG_P`ABX_[!FH?^DDU8=81_CR](_G(?0****W$%%%%`!11
M10`4444`%%%%`'L'[./_`"4/4/\`L%2?^C8J\_\`'?\`R4/Q+_V%;K_T:U>@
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
)HHH`****`/_9
`

#End
