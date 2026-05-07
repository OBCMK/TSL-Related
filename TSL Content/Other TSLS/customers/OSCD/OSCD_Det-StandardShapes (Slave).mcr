#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
23.10.2008  -  version 1.1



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
*  hsbSOFT N.V.
*  THE NETHERLANDS
*
*  The program may be used and/or copied only with the written
*  permission from hsbSOFT N.V., or in accordance with
*  the terms and conditions stipulated in the agreement/contract
*  under which the program has been supplied.
*
*  All rights reserved.
*
* REVISION HISTORY
* -------------------------
*
* Created by: Anno Sportel (as@hsb-cad.com)
* date: 14.02.2008
* version 0.1: Pilot version
* date: 15.02.2008
* version 0.2: Add comments
* version 0.3: Add all shapes to this tsl, instead of making seperate ones
* version 0.4: Add text to shapes
* version 0.5: Add material to properties
* version 0.6: Add mapBOM
*
* Modified by: Alberto Jena (aj@hsb-cad.com)
* date: 15.04.2008
* version 1.0: Release Version
*
* date: 23.10.2008
* version 1.1: Fix the orientation of the text around the element
*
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
PropString sTypeOfShape(0, arSTypeOfShape, T("Type of shape"));
int eTypeOfShape = arSTypeOfShape.find(sTypeOfShape,0);
//Material									//Corresponding specific mass
String arSMaterial[0];						double arDSpecificMass[0];
arSMaterial.append("Steel B500A");		arDSpecificMass.append(U(7894));//kg/m^3
PropString sMaterial(1, arSMaterial, T("Material"));
double dSpecificMass = arDSpecificMass[arSMaterial.find(sMaterial,0)];
//Centre Spacing
PropDouble dCentreSpacing(0, U(250), T("Centre Spacing"));
//Quantity
PropInt nQuantity(0, 1, T("Quantity"));
//Bar Diameter					//Corresponding bending radius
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
//Length of variable A
PropDouble dVarA(2, U(400), T("Variable A"));
//Length of variable A
PropDouble dVarB(3, U(400), T("Variable B"));
//Length of variable A
PropDouble dVarC(4, U(400), T("Variable C"));
//Length of variable A
PropDouble dVarD(5, U(400), T("Variable D"));
//Offset to wall
PropDouble dOffset(6, U(25), T("Offset"));
//Dimension style
PropString sDimStyle(2, _DimStyles, T("Dimension style"));
//PropString sDimStyle2(3, _DimStyles, T("Dimension style Lines"));

double dOffset2=U(30);

//Insert
if( _bOnInsert ){
	_Entity.append(getEntity(T("Select an opening or Element")));
	
	_Pt0 = getPoint(T("Pick a Point"));

	showDialogOnce();
	return;
}

//Check length of _Entity
if( _Entity.length()==0 ){
	eraseInstance();
	return;
}

//Erase the tsl on element deleted.
if( _bOnElementDeleted ){
	eraseInstance();
}

//Opening as entity
Entity opEnt = _Entity[0];
Opening op = (Opening)opEnt;
Element el= (Element)opEnt;
int nFlag=-1; //0=Opening 1=Element

if( !op.bIsValid() ){
	if (!el.bIsValid())
	{
		//eraseInstance();
		return;
	}
	else
	{
		nFlag=1;//Element
	}
}
else
{
	nFlag=0; //Opening
}

if (nFlag==-1)
{
	//eraseInstance();
	return;
}

if (nFlag==0)
{
	el=op.element();
}

if (!el.bIsValid())
{
	//eraseInstance();
	return;
}

if (nFlag==1)
{
	dOffset2=-dOffset2;
	dOffset=-dOffset;
}

int nWallEdge=FALSE;
if (_Map.hasInt("WallEdge"))
	nWallEdge=_Map.getInt("WallEdge");

//Coordsys
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
Point3d ptOrg=csEl.ptOrg();

//Centre of opening
PLine plOpShape;
if (nFlag==1)
{
	plOpShape=el.plEnvelope();
}
else
{
	plOpShape=op.plShape();
}
Point3d arPtPl[] = plOpShape.vertexPoints(TRUE);
Point3d ptOpCen;
ptOpCen.setToAverage(arPtPl);

//PlaneProfile of opening, offsetted with dOffset
PlaneProfile ppOpening(plOpShape);
ppOpening.shrink(-dOffset);

Line lnX (ptOrg, vx);
Line lnY (ptOrg, vy);

PLine plEnv=el.plEnvelope();
plEnv.vis(2);
Point3d ptAllVertical[]=plEnv.vertexPoints(TRUE);
Point3d ptAllHorizontal[0];
ptAllHorizontal.append(ptAllVertical);
ptAllVertical=lnY.projectPoints(ptAllVertical);
ptAllVertical=lnY.orderPoints(ptAllVertical);
ptAllHorizontal=lnX.projectPoints(ptAllHorizontal);
ptAllHorizontal=lnX.orderPoints(ptAllHorizontal);

double dElLength=abs(vx.dotProduct(ptAllHorizontal[0]-ptAllHorizontal[ptAllHorizontal.length()-1]));
double dElHeight=abs(vy.dotProduct(ptAllVertical[0]-ptAllVertical[ptAllVertical.length()-1]));

double dOpHeight;
double dOpWidth;
if (nFlag==1)
{
	//Element sizes
	dOpHeight = dElHeight;
	dOpWidth = dElLength;
}
else
{
	dOpHeight = op.height();
	dOpWidth = op.width();
}

//Opening sizes
//double dOpHeight = op.height();
//double dOpWidth = op.width();

//Project _Pt0 to edge of opening with offset applied
_Pt0 = ppOpening.closestPointTo(_Pt0);

//Vector of shape
Vector3d vShape(_Pt0 - ptOpCen);
vShape.normalize();

	
//Length in main directions
double dVShapeX = vx.dotProduct(vShape);
double dVShapeY = vy.dotProduct(vShape);
//Points on top, bottom, left and right
Point3d ptTop = ptOpCen + vy * .5 * dOpHeight; ptTop.vis();
Point3d ptBottom = ptOpCen - vy * .5 * dOpHeight; ptBottom.vis();
Point3d ptLeft = ptOpCen - vx * .5 * dOpWidth; ptLeft.vis();
Point3d ptRight = ptOpCen + vx * .5 * dOpWidth; ptRight.vis();

Point3d ptMiddle;
//Align it with one of the vectors
if( abs(dVShapeX) > abs(dVShapeY) ){//horizontal (left or right side)
	//Right side
	ptMiddle = ptRight;
	vShape = vx;
	if( dVShapeX < 0 ){
		//Left side
		ptMiddle = ptLeft;
		vShape = -vx;
	}
}
else{//Vertical (top or bottom side)
	//Top side
	ptMiddle = ptTop;
	vShape = vy;
	if( dVShapeY < 0 ){
		//Bottom side
		ptMiddle = ptBottom;
		vShape = -vy;
	}
}

int nWall=1;
if (nFlag==1)
{
	vShape = -vShape;
	nWall=-1;
}

ptMiddle.vis(1);

//UCS of shape
CoordSys csShape(_Pt0, vShape, vz.crossProduct(vShape), vz);
Vector3d vxShape = csShape.vecX();
Vector3d vyShape = csShape.vecY();
Vector3d vzShape = csShape.vecZ();

Display dpDimLine(-1);

dpDimLine.dimStyle(sDimStyle);
//Text and point for text
String sTxt;
Point3d ptTxt = _Pt0;

//Length
double dLength;

PLine plStandardShape(vz);
if( eTypeOfShape == 0 ){
	//Straight Bar
	ptMiddle += vxShape * dOffset * nWall;
	plStandardShape.addVertex(ptMiddle - vyShape * .5 * dVarA);
	plStandardShape.addVertex(ptMiddle + vyShape * .5 * dVarA);
	dLength = dVarA;
	
	sTxt = nQuantity + " T"+dBarDiameter;
	ptTxt = ptMiddle - vyShape * .5 * dVarA + vxShape * 4 * dOffset2;
}
else if( eTypeOfShape == 1 ){
	//Bended Bar
	ptMiddle += vxShape * dOffset;
	plStandardShape.addVertex(ptMiddle + vyShape * .5 * dVarA);
	plStandardShape.addVertex(ptMiddle - vyShape * .5 * dVarA);
	plStandardShape.addVertex(ptMiddle - vyShape * .5 * dVarA + vxShape * dVarB);
	dLength = dVarA + dVarB;	

	sTxt = nQuantity + " T"+dBarDiameter;
	ptTxt = ptMiddle - vyShape * .5 * dVarA + vxShape * 4 * dOffset2;
}
else if( eTypeOfShape == 2 || eTypeOfShape == 3 ){
	//U Bar
	plStandardShape.addVertex(_Pt0 - vyShape * .5 * dVarB + vxShape * dVarA);
	plStandardShape.addVertex(_Pt0 - vyShape * .5 * dVarB);
	plStandardShape.addVertex(_Pt0 + vyShape * .5 * dVarB);
	plStandardShape.addVertex(_Pt0 + vyShape * .5 * dVarB + vxShape * dVarA);
	dLength = 2 * dVarA + dVarB;	
	if( eTypeOfShape == 3 ){
		dLength += dVarB;
		plStandardShape.close();
	}
	
	//Draw leader
	Display dpLeader(-1);
	dpLeader.lineType("DASHED");
	dpLeader.draw(PLine(_Pt0 + vxShape * dOffset2 * nWall, _Pt0 - vxShape * 5 * dOffset2 * nWall));
	
	Vector3d vxDimLine=vxShape;
	if (nWallEdge)
		vxDimLine=-vxDimLine;
	
	//Draw dimLine
	DimLine dimLine(_Pt0 - vxShape * 4 * dOffset2, vyShape, vxDimLine);
	Dim dim(dimLine, plOpShape.vertexPoints(TRUE), "", "", _kDimPar, _kDimNone);
	dpDimLine.draw(dim);
	
	double dDOpening = dOpWidth;
	if( abs(dVShapeX) > abs(dVShapeY) ){//horizontal (left or right side)
		dDOpening = dOpHeight;
	}

	nQuantity.set(int(dDOpening/dCentreSpacing));
	sTxt = "U bars T"+dBarDiameter+" @ "+dCentreSpacing;
	if( eTypeOfShape == 3 )sTxt = "Links T"+dBarDiameter+" @ "+dCentreSpacing;
	ptTxt = _Pt0 - vxShape * 5 * dOffset2 * nWall;
}
else{
	reportWarning(T("\nThis type is not implemented yet!"));
	//not implemented
}

//Draw shape
Display dpShape(-1);
 
dpShape.dimStyle(sDimStyle);
dpShape.draw(plStandardShape);

//Draw Text
//Flags
double dFlagX = 1;
double dFlagY = 1;
if( vx.dotProduct(vxShape) > .5 ){
	dFlagX = -1;
}
if( vy.dotProduct(vxShape) > .5 ){
	dFlagY = -1;
}
//dpDimLine.draw(sTxt, ptTxt, vx, vy, dFlagX, dFlagY, _kDeviceX);
dpDimLine.draw(sTxt, ptTxt, vx, vy, dFlagX, dFlagY);

Map mapBOM;
mapBOM.setString("Material", sMaterial);
mapBOM.setString("Type", "T"+dBarDiameter);
mapBOM.setDouble("Length", nQuantity * dLength);
mapBOM.setDouble("Mass",nQuantity*_kPi/4*(dBarDiameter* dBarDiameter/1000000)*dLength/1000*dSpecificMass);

_Map.setMap("BOM", mapBOM);

assignToElementGroup(el, TRUE, 0, 'T');

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`&4`K@#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#Y_HHHH`*W
M/&G_`"/?B'_L)W/_`*-:L.MSQI_R/?B'_L)W/_HUJPE_'CZ2_.(^AAT445N(
M****`-SQ9_R&+?\`[!FG_P#I)#6'6YXL_P"0Q;_]@S3_`/TDAK#K#"_P(>B_
M(<MPHHHK<059NO\`CWLO^N)_]&/5:K-U_P`>]E_UQ/\`Z,>IENOZZ&]'X*GI
M_P"W1*U%%%48!1110!N77_(B:3_V$[W_`-%6M8=;EU_R(FD_]A.]_P#15K6'
M6&'^!^LO_2F-[A1116X@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`W->_P"0/X8_[!C_`/I7<UAUN:]_R!_#'_8,?_TKN:PZ
MPP_P/UE_Z4QO<****W$%69/^07!_UVD_]!2JU69/^07!_P!=I/\`T%*F6Z_K
MH;T?@J>G_MT2M6YX+_Y'OP]_V$[;_P!&K6'6YX+_`.1[\/?]A.V_]&K66*_@
M3]'^1C'=&'1116XC<U[_`)`_AC_L&/\`^E=S6'6YKW_('\,?]@Q__2NYK#K#
M#_`_67_I3&]PHHHK<04444`%%%%`!1110`4444`%%%%`!70>+H6G\?\`B)$,
M8(U"[?YY%085W8\L0,X'`ZDX`R2!7/UN>-/^1[\0_P#83N?_`$:U82_CQ])?
MG$?0PZ***W$%20PM.Y1#&"$9_GD5!A5+'EB!G`X'4G`&20*CHH`W/%G_`"&+
M?_L&:?\`^DD-8=;GBS_D,6__`&#-/_\`22&L.L,+_`AZ+\ARW"I((6N;B*!#
M&'D<(IDD5%!)QRS$!1[D@#O4=%;B"K-U_P`>]E_UQ/\`Z,>JU6;K_CWLO^N)
M_P#1CU,MU_70WH_!4]/_`&Z)6J2"%KFXB@0QAY'"*9)%102<<LQ`4>Y(`[U'
M15&`4444`;EU_P`B)I/_`&$[W_T5:UCP0M<W$4"&,/(X13)(J*"3CEF("CW)
M`'>MBZ_Y$32?^PG>_P#HJUK#K##_``/UE_Z4QO<****W$%200M<W$4"&,/(X
M13)(J*"3CEF("CW)`'>HZ*`"BBB@`HHHH`DGA:VN)8',9>-RC&.174D''#*2
M&'N"0>U1T44`%%%%`$D\+6UQ+`YC+QN48QR*ZD@XX920P]P2#VJ.BB@`HHHH
M`DGA:VN)8',9>-RC&.174D''#*2&'N"0>U1T44`%%%%`$DT+0.$<QDE%?Y)%
M<890PY4D9P>1U!R#@@BHZ**`"BBB@"2:%H'".8R2BO\`)(KC#*&'*DC.#R.H
M.0<$$5'110`4444`230M`X1S&245_DD5QAE##E21G!Y'4'(.""*CHHH`****
M`))H6@<(YC)**_R2*XPRAARI(S@\CJ#D'!!%1T44`%%%%`$DD+1)"[&,B5-Z
M[9%8@;BOS`'*G*G@X.,'H03'110`4444`220M$D+L8R)4WKMD5B!N*_,`<J<
MJ>#@XP>A!,=%%`!1110!))"T20NQC(E3>NV16(&XK\P!RIRIX.#C!Z$$QT44
M`;FO?\@?PQ_V#'_]*[FL.MS7O^0/X8_[!C_^E=S6'6&'^!^LO_2F-[DDD+1)
M"[&,B5-Z[9%8@;BOS`'*G*G@X.,'H03'116X@JS)_P`@N#_KM)_Z"E5JLR?\
M@N#_`*[2?^@I4RW7]=#>C\%3T_\`;HD1A9;=)R8]CNR`"12V5`)RN<@?,,$C
M!YQG!QL>"_\`D>_#W_83MO\`T:M8=;G@O_D>_#W_`&$[;_T:M98K^!/T?Y&,
M=T8=%%%;B.@U^%E\/>%9R8]CZ?*@`D4ME;N<G*YR!\PP2,'G&<''/UN:]_R!
M_#'_`&#'_P#2NYK#K##_``/UE_Z4QO<****W$2&%EMTG)CV.[(`)%+94`G*Y
MR!\PP2,'G&<'$=%%`!1110!((6:W><&/8CJA!D4-E@2,+G)'RG)`P.,XR,QT
M44`%%%%`!1110`5N>-/^1[\0_P#83N?_`$:U8=;GC3_D>_$/_83N?_1K5A+^
M/'TE^<1]##HHHK<04444`;GBS_D,6_\`V#-/_P#22&L.MSQ9_P`ABW_[!FG_
M`/I)#6'6&%_@0]%^0Y;A1116X@JS=?\`'O9?]<3_`.C'JM5FZ_X][+_KB?\`
MT8]3+=?UT-Z/P5/3_P!NB5J***HP"BBB@#<NO^1$TG_L)WO_`**M:PZW+K_D
M1-)_["=[_P"BK6L.L,/\#]9?^E,;W"BBBMQ!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%:F@:;#JNHRV\[2*B65W<`H0#NBMY)5'(/&Y`#[9Z=
M:RZZ#P;_`,ARY_[!6I?^D4U`'/T444`%%%%`&IX:TV'6?%6D:7<-(L%[>PV\
MC1D!@KN%)&01G!]#6770>!/^2A^&O^PK:_\`HU:Y^@`HHHH`****`"BBB@`H
MHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`W->_Y`_AC_L&/_Z5W-8=;FO?
M\@?PQ_V#'_\`2NYK#K##_`_67_I3&]PHHHK<059D_P"07!_UVD_]!2JU69/^
M07!_UVD_]!2IENOZZ&]'X*GI_P"W1*U;G@O_`)'OP]_V$[;_`-&K6'6YX+_Y
M'OP]_P!A.V_]&K66*_@3]'^1C'=&'1116XC<U[_D#^&/^P8__I7<UAUN:]_R
M!_#'_8,?_P!*[FL.L,/\#]9?^E,;W"BBBMQ!1110`4444`%%%%`!1110`5)#
M!-<N4@BDE<(SE44L0JJ68\=@H))[`$U'10`5N>-/^1[\0_\`83N?_1K5AUN>
M-/\`D>_$/_83N?\`T:U82_CQ])?G$?0PZDA@FN7*0122N$9RJ*6(55+,>.P4
M$D]@":CHK<04444`;GBS_D,6_P#V#-/_`/22&L>&":Y<I!%)*X1G*HI8A54L
MQX[!023V`)K8\6?\ABW_`.P9I_\`Z20UAUAA?X$/1?D.6X4445N(*NO!-=?V
M;;V\4DT\L>R..-2S.QD<``#DDGC%4JLW7_'O9?\`7$_^C'J9;K^NAO1^"IZ?
M^W1*U%%%48!4D$$UU<16]O%)-/*X2..-2S.Q.``!R23QBHZ*`-RZ_P"1$TG_
M`+"=[_Z*M:PZW+K_`)$32?\`L)WO_HJUK#K##_`_67_I3&]PJ2"":ZN(K>WB
MDFGE<)''&I9G8G```Y))XQ4=%;B"BBB@`HHHH`DG@FM;B6WN(I(9XG*21R*5
M9&!P00>00>,5'110`4444`23P36MQ+;W$4D,\3E)(Y%*LC`X((/((/&*CHHH
M`****`))X)K6XEM[B*2&>)RDD<BE61@<$$'D$'C%1T44`%%%%`$D\$UK<2V]
MQ%)#/$Y22.12K(P.""#R"#QBMSP;_P`ARY_[!6I?^D4U<_70>#?^0Y<_]@K4
MO_2*:@#GZ***`))H)K9PD\4D3E%<*ZE2590RGGL5((/<$&HZ**`.@\"?\E#\
M-?\`85M?_1JUS]=!X$_Y*'X:_P"PK:_^C5KGZ`))H)K9PD\4D3E%<*ZE2590
MRGGL5((/<$&HZ**`"BBB@"2:":V<)/%)$Y17"NI4E64,IY[%2"#W!!J.BB@`
MHHHH`DF@FMG"3Q21.45PKJ5)5E#*>>Q4@@]P0:CHHH`****`))()H4A>6*1$
MF3?$S*0'7<5ROJ-RL,CN".U1T44`%%%%`$DD$T*0O+%(B3)OB9E(#KN*Y7U&
MY6&1W!':HZ**`"BBB@#<U[_D#^&/^P8__I7<UAUN:]_R!_#'_8,?_P!*[FL.
ML,/\#]9?^E,;W"BBBMQ$A@F6W2X:*00.[(DA4[690"P!Z$@,I([;AZU+)_R"
MX/\`KM)_Z"E5JLR?\@N#_KM)_P"@I4RW7]=#>C\%3T_]NB5JW/!?_(]^'O\`
ML)VW_HU:PZW/!?\`R/?A[_L)VW_HU:RQ7\"?H_R,8[HQS!,MNEPT4@@=V1)"
MIVLR@%@#T)`921VW#UJ.BBMQ&YKW_('\,?\`8,?_`-*[FL.MS7O^0/X8_P"P
M8_\`Z5W-8=88?X'ZR_\`2F-[DA@F6W2X:*00.[(DA4[690"P!Z$@,I([;AZU
M'116X@HHHH`D,$RVZ7#12"!W9$D*G:S*`6`/0D!E)';</6HZ**`"BBB@"003
M-;O<+%(8$=4>0*=JLP)4$]`2%8@=]I]**CHH`****`"MSQI_R/?B'_L)W/\`
MZ-:L.MSQI_R/?B'_`+"=S_Z-:L)?QX^DOSB/H8=%%%;B"BBB@#<\6?\`(8M_
M^P9I_P#Z20UAUN>+/^0Q;_\`8,T__P!)(:PZPPO\"'HOR'+<****W$%6;K_C
MWLO^N)_]&/5:K-U_Q[V7_7$_^C'J9;K^NAO1^"IZ?^W1*U%%%48!1110!N77
M_(B:3_V$[W_T5:UAUN77_(B:3_V$[W_T5:UAUAA_@?K+_P!*8WN%%%%;B"BB
MB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*Z#P;_R'+G_L%:E_Z135
MS]=!X-_Y#ES_`-@K4O\`TBFH`Y^BBB@`HHHH`Z#P)_R4/PU_V%;7_P!&K7/U
MT'@3_DH?AK_L*VO_`*-6N?H`****`"BBB@`HHHH`****`"BBB@`HHHH`****
M`"BBB@`HHHH`****`-S7O^0/X8_[!C_^E=S6'6YKW_('\,?]@Q__`$KN:PZP
MP_P/UE_Z4QO<****W$%69/\`D%P?]=I/_04JM5F3_D%P?]=I/_04J9;K^NAO
M1^"IZ?\`MT2M6YX+_P"1[\/?]A.V_P#1JUAUN>"_^1[\/?\`83MO_1JUEBOX
M$_1_D8QW1AT445N(W->_Y`_AC_L&/_Z5W-8=;FO?\@?PQ_V#'_\`2NYK#K##
M_`_67_I3&]PHHHK<04444`%%%%`!1110`4444`%%%%`!70>+H)KGQ_XB2"*2
M5QJ%VY5%+$*KNS'CL%!)/8`FN?K<\:?\CWXA_P"PG<_^C6K"7\>/I+\XCZ&'
M1116X@J2&":Y<I!%)*X1G*HI8A54LQX[!023V`)J.B@#<\6?\ABW_P"P9I__
M`*20UAUN>+/^0Q;_`/8,T_\`])(:PZPPO\"'HOR'+<*D@@FNKB*WMXI)IY7"
M1QQJ69V)P``.22>,5'16X@JS=?\`'O9?]<3_`.C'JM5FZ_X][+_KB?\`T8]3
M+=?UT-Z/P5/3_P!NB5JD@@FNKB*WMXI)IY7"1QQJ69V)P``.22>,5'15&`44
M44`;EU_R(FD_]A.]_P#15K6/!!-=7$5O;Q233RN$CCC4LSL3@``<DD\8K8NO
M^1$TG_L)WO\`Z*M:PZPP_P`#]9?^E,;W"BBBMQ!4D$$UU<16]O%)-/*X2..-
M2S.Q.``!R23QBHZ*`"BBB@`HHHH`DG@FM;B6WN(I(9XG*21R*59&!P00>00>
M,5'110`4444`23P36MQ+;W$4D,\3E)(Y%*LC`X((/((/&*CHHH`****`))X)
MK6XEM[B*2&>)RDD<BE61@<$$'D$'C%1T44`%=!X-_P"0Y<_]@K4O_2*:N?KH
M/!O_`"'+G_L%:E_Z134`8<T$ULX2>*2)RBN%=2I*LH93SV*D$'N"#4=%%`!1
M110!TG@J":V^(WAA)XI(G.IV;A74J2K2(RGGL5((/<$&N;KH/`G_`"4/PU_V
M%;7_`-&K7/T`%%%%`$DT$ULX2>*2)RBN%=2I*LH93SV*D$'N"#4=%%`!1110
M!)-!-;.$GBDB<HKA74J2K*&4\]BI!![@@U'110`4444`22030I"\L4B),F^)
MF4@.NXKE?4;E89'<$=JCHHH`****`))()H4A>6*1$F3?$S*0'7<5ROJ-RL,C
MN".U1T44`%%%%`$DD$T*0O+%(B3)OB9E(#KN*Y7U&Y6&1W!':HZ**`-S7O\`
MD#^&/^P8_P#Z5W-8=;FO?\@?PQ_V#'_]*[FL.L,/\#]9?^E,;W))()H4A>6*
M1$F3?$S*0'7<5ROJ-RL,CN".U1T45N(*LR?\@N#_`*[2?^@I5:K,G_(+@_Z[
M2?\`H*5,MU_70WH_!4]/_;HD1@F6W2X:*00.[(DA4[690"P!Z$@,I([;AZUL
M>"_^1[\/?]A.V_\`1JUAUN>"_P#D>_#W_83MO_1JUEBOX$_1_D8QW1AT445N
M(Z#7X)E\/>%;AHI!`^GRHDA4[69;N<L`>A(#*2.VX>M<_6YKW_('\,?]@Q__
M`$KN:PZPP_P/UE_Z4QO<****W$2&"9;=+AHI!`[LB2%3M9E`+`'H2`RDCMN'
MK4=%%`!1110!(()FMWN%BD,".J/(%.U68$J">@)"L0.^T^E1T44`%%%%`!11
M10`5N>-/^1[\0_\`83N?_1K5AUN>-/\`D>_$/_83N?\`T:U82_CQ])?G$?0P
MZ***W$%%%%`&YXL_Y#%O_P!@S3__`$DAK#K<\6?\ABW_`.P9I_\`Z20UAUAA
M?X$/1?D.6X4445N(*LW7_'O9?]<3_P"C'JM5FZ_X][+_`*XG_P!&/4RW7]=#
M>C\%3T_]NB5J***HP"BBB@#<NO\`D1-)_P"PG>_^BK6L.MRZ_P"1$TG_`+"=
M[_Z*M:PZPP_P/UE_Z4QO<****W$%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`5T'@W_`)#ES_V"M2_](IJY^N@\&_\`(<N?^P5J7_I%-0!S]%%%
M`!1110!T'@3_`)*'X:_["MK_`.C5KGZZ#P)_R4/PU_V%;7_T:M<_0`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`;FO?\@?PQ_P!@
MQ_\`TKN:PZW->_Y`_AC_`+!C_P#I7<UAUAA_@?K+_P!*8WN%%%%;B"K,G_(+
M@_Z[2?\`H*56JS)_R"X/^NTG_H*5,MU_70WH_!4]/_;HE:MSP7_R/?A[_L)V
MW_HU:PZW/!?_`"/?A[_L)VW_`*-6LL5_`GZ/\C&.Z,.BBBMQ&]KZ[=%\*G/W
MM+<_^3ER/Z5@UT'B'_D!^$_^P5)_Z6W5<_4QBHJR_J^H!1115`%%%%`!1110
M`4444`%%%%`!4D,$URY2"*25PC.512Q"JI9CQV"@DGL`34=%`!6YXT_Y'OQ#
M_P!A.Y_]&M6'6YXT_P"1[\0_]A.Y_P#1K5A+^/'TE^<1]##J2&":Y<I!%)*X
M1G*HI8A54LQX[!023V`)J.BMQ!1110!N>+/^0Q;_`/8,T_\`])(:QX8)KERD
M$4DKA&<JBEB%52S'CL%!)/8`FMCQ9_R&+?\`[!FG_P#I)#6'6&%_@0]%^0Y;
MA1116X@JZ\$UU_9MO;Q233RQ[(XXU+,[&1P``.22>,52JS=?\>]E_P!<3_Z,
M>IENOZZ&]'X*GI_[=$K44451@%200375Q%;V\4DT\KA(XXU+,[$X``'))/&*
MCHH`W+K_`)$32?\`L)WO_HJUK#K<NO\`D1-)_P"PG>_^BK6L.L,/\#]9?^E,
M;W"I(()KJXBM[>*2:>5PD<<:EF=B<``#DDGC%1T5N(****`"BBB@"2>":UN)
M;>XBDAGB<I)'(I5D8'!!!Y!!XQ4=%%`!1110!)/!-:W$MO<120SQ.4DCD4JR
M,#@@@\@@\8J.BB@`HHHH`DG@FM;B6WN(I(9XG*21R*59&!P00>00>,5'110`
M4444`23P36MQ+;W$4D,\3E)(Y%*LC`X((/((/&*W/!O_`"'+G_L%:E_Z135S
M]=!X-_Y#ES_V"M2_](IJ`.?HHHH`DF@FMG"3Q21.45PKJ5)5E#*>>Q4@@]P0
M:CHHH`Z#P)_R4/PU_P!A6U_]&K7/UT'@3_DH?AK_`+"MK_Z-6N?H`DF@FMG"
M3Q21.45PKJ5)5E#*>>Q4@@]P0:CHHH`****`))H)K9PD\4D3E%<*ZE2590RG
MGL5((/<$&HZ**`"BBB@"2:":V<)/%)$Y17"NI4E64,IY[%2"#W!!J.BB@`HH
MHH`DD@FA2%Y8I$29-\3,I`==Q7*^HW*PR.X([5'110`4444`22030I"\L4B)
M,F^)F4@.NXKE?4;E89'<$=JCHHH`****`-S7O^0/X8_[!C_^E=S6'6YKW_('
M\,?]@Q__`$KN:PZPP_P/UE_Z4QO<****W$2&"9;=+AHI!`[LB2%3M9E`+`'H
M2`RDCMN'K4LG_(+@_P"NTG_H*56JS)_R"X/^NTG_`*"E3+=?UT-Z/P5/3_VZ
M)6K<\%_\CWX>_P"PG;?^C5K#K<\%_P#(]^'O^PG;?^C5K+%?P)^C_(QCNC',
M$RVZ7#12"!W9$D*G:S*`6`/0D!E)';</6HZ**W$=!XA_Y`?A/_L%2?\`I;=5
MS]=!XA_Y`?A/_L%2?^EMU7/T`2&"9;=+AHI!`[LB2%3M9E`+`'H2`RDCMN'K
M4=%%`!1110!(8)EMTN&BD$#NR)(5.UF4`L`>A(#*2.VX>M1T44`%%%%`$@@F
M:W>X6*0P(ZH\@4[59@2H)Z`D*Q`[[3Z45'10`4444`%;GC3_`)'OQ#_V$[G_
M`-&M6'6YXT_Y'OQ#_P!A.Y_]&M6$OX\?27YQ'T,.BBBMQ!1110!N>+/^0Q;_
M`/8,T_\`])(:PZW/%G_(8M_^P9I__I)#6'6&%_@0]%^0Y;A1116X@JS=?\>]
ME_UQ/_HQZK59NO\`CWLO^N)_]&/4RW7]=#>C\%3T_P#;HE:BBBJ,`HHHH`W+
MK_D1-)_["=[_`.BK6L.MRZ_Y$32?^PG>_P#HJUK#K##_``/UE_Z4QO<****W
M$%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5T'@W_D.7/\`V"M2
M_P#2*:N?KH/!O_(<N?\`L%:E_P"D4U`'/T444`%%%%`'0>!/^2A^&O\`L*VO
M_HU:Y^N@\"?\E#\-?]A6U_\`1JUS]`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110!N:]_R!_#'_8,?_TKN:PZW->_Y`_AC_L&/_Z5
MW-8=88?X'ZR_]*8WN%%%%;B"K,G_`""X/^NTG_H*56JS)_R"X/\`KM)_Z"E3
M+=?UT-Z/P5/3_P!NB5JW/!?_`"/?A[_L)VW_`*-6L.MSP7_R/?A[_L)VW_HU
M:RQ7\"?H_P`C&.Z,.BBBMQ'0>(?^0'X3_P"P5)_Z6W5<_70>(?\`D!^$_P#L
M%2?^EMU7/T`%%%%`!1110`4444`%%%%`!1110`4444`%=!XN@FN?'_B)((I)
M7&H7;E44L0JN[,>.P4$D]@":Y^MSQI_R/?B'_L)W/_HUJPE_'CZ2_.(^AAT4
M45N(*DA@FN7*0122N$9RJ*6(55+,>.P4$D]@":CHH`W/%G_(8M_^P9I__I)#
M6'6YXL_Y#%O_`-@S3_\`TDAK#K#"_P`"'HOR'+<*D@@FNKB*WMXI)IY7"1QQ
MJ69V)P``.22>,5'16X@JS=?\>]E_UQ/_`*,>JU6;K_CWLO\`KB?_`$8]3+=?
MUT-Z/P5/3_VZ)6J2"":ZN(K>WBDFGE<)''&I9G8G```Y))XQ4=%48!1110!N
M77_(B:3_`-A.]_\`15K6/!!-=7$5O;Q233RN$CCC4LSL3@``<DD\8K8NO^1$
MTG_L)WO_`**M:PZPP_P/UE_Z4QO<****W$%200375Q%;V\4DT\KA(XXU+,[$
MX``'))/&*CHH`****`"BBB@"2>":UN);>XBDAGB<I)'(I5D8'!!!Y!!XQ4=%
M%`!1110!)/!-:W$MO<120SQ.4DCD4JR,#@@@\@@\8J.BB@`HHHH`DG@FM;B6
MWN(I(9XG*21R*59&!P00>00>,5'110`5T'@W_D.7/_8*U+_TBFKGZZ#P;_R'
M+G_L%:E_Z134`8<T$ULX2>*2)RBN%=2I*LH93SV*D$'N"#4=%%`!1110!TG@
MJ":V^(WAA)XI(G.IV;A74J2K2(RGGL5((/<$&N;KH/`G_)0_#7_85M?_`$:M
M<_0`4444`23036SA)XI(G**X5U*DJRAE//8J00>X(-1T44`%%%%`$DT$ULX2
M>*2)RBN%=2I*LH93SV*D$'N"#4=%%`!1110!))!-"D+RQ2(DR;XF92`Z[BN5
M]1N5AD=P1VJ.BB@`HHHH`DD@FA2%Y8I$29-\3,I`==Q7*^HW*PR.X([5'110
M`4444`22030I"\L4B),F^)F4@.NXKE?4;E89'<$=JCHHH`W->_Y`_AC_`+!C
M_P#I7<UAUN:]_P`@?PQ_V#'_`/2NYK#K##_`_67_`*4QO<DD@FA2%Y8I$29-
M\3,I`==Q7*^HW*PR.X([5'116X@JS)_R"X/^NTG_`*"E5JLR?\@N#_KM)_Z"
ME3+=?UT-Z/P5/3_VZ)$8)EMTN&BD$#NR)(5.UF4`L`>A(#*2.VX>M;'@O_D>
M_#W_`&$[;_T:M8=;G@O_`)'OP]_V$[;_`-&K66*_@3]'^1C'=&'1116XCI/$
M<$R^&_"%PT4@@?3)420J=K,MY<%@#T)`921VW#UKFZZ#Q#_R`_"?_8*D_P#2
MVZKGZ`"BBB@"0P3+;I<-%(('=D20J=K,H!8`]"0&4D=MP]:CHHH`****`)!!
M,UN]PL4A@1U1Y`IVJS`E03T!(5B!WVGTJ.BB@`HHHH`****`"MSQI_R/?B'_
M`+"=S_Z-:L.MSQI_R/?B'_L)W/\`Z-:L)?QX^DOSB/H8=%%%;B"BBB@#<\6?
M\ABW_P"P9I__`*20UAUN>+/^0Q;_`/8,T_\`])(:PZPPO\"'HOR'+<****W$
M%6;K_CWLO^N)_P#1CU6JS=?\>]E_UQ/_`*,>IENOZZ&]'X*GI_[=$K44451@
M%%%%`&Y=?\B)I/\`V$[W_P!%6M8=;EU_R(FD_P#83O?_`$5:UAUAA_@?K+_T
MIC>X4445N(****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KH/!O\`
MR'+G_L%:E_Z135S]=!X-_P"0Y<_]@K4O_2*:@#GZ***`"BBB@#H/`G_)0_#7
M_85M?_1JUS]=!X$_Y*'X:_["MK_Z-6N?H`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`-S7O^0/X8_P"P8_\`Z5W-8=;FO?\`('\,
M?]@Q_P#TKN:PZPP_P/UE_P"E,;W"BBBMQ!5F3_D%P?\`7:3_`-!2JU69/^07
M!_UVD_\`04J9;K^NAO1^"IZ?^W1*U;G@O_D>_#W_`&$[;_T:M8=;G@O_`)'O
MP]_V$[;_`-&K66*_@3]'^1C'=&'1116XCH/$/_(#\)_]@J3_`-+;JN?KH/$/
M_(#\)_\`8*D_]+;JN?H`****`"BBB@`HHHH`****`"BBB@`HHJ2&>:V<O!+)
M$Y1D+(Q4E64JPX[%201W!(H`CK<\:?\`(]^(?^PG<_\`HUJPZW/&G_(]^(?^
MPG<_^C6K"7\>/I+\XCZ&'114D,\ULY>"62)RC(61BI*LI5AQV*D@CN"16XB.
MBBB@#<\6?\ABW_[!FG_^DD-8=;GBS_D,6_\`V#-/_P#22&L>&>:V<O!+)$Y1
MD+(Q4E64JPX[%201W!(K#"_P(>B_(<MR.BBBMQ!5FZ_X][+_`*XG_P!&/5:K
MKSS6O]FW%O+)#/%'OCDC8JR,)'(((Y!!YS4RW7]=#>C\%3T_]NB4J***HP"B
MBI()YK6XBN+>62&>)P\<D;%61@<@@CD$'G-`&Q=?\B)I/_83O?\`T5:UAUN7
M7_(B:3_V$[W_`-%6M8=88?X'ZR_]*8WN%%%203S6MQ%<6\LD,\3AXY(V*LC`
MY!!'((/.:W$1T444`%%%%`!14D\\UU<2W%Q+)-/*Y>221BS.Q.223R23SFHZ
M`"BBB@`HJ2>>:ZN);BXEDFGE<O))(Q9G8G)))Y))YS4=`!1110`45)//-=7$
MMQ<2R33RN7DDD8LSL3DDD\DD\YJ.@`HHHH`*Z#P;_P`ARY_[!6I?^D4U8<\\
MUU<2W%Q+)-/*Y>221BS.Q.223R23SFMSP;_R'+G_`+!6I?\`I%-0!S]%%%`!
M14DT\URX>>625PBH&=BQ"JH51SV"@`#L`!4=`'0>!/\`DH?AK_L*VO\`Z-6N
M?KH/`G_)0_#7_85M?_1JUS]`!14DT\URX>>625PBH&=BQ"JH51SV"@`#L`!4
M=`!1110`45)-/-<N'GEDE<(J!G8L0JJ%4<]@H``[``5'0`4444`%%233S7+A
MYY9)7"*@9V+$*JA5'/8*``.P`%1T`%%%%`!14DD\TR0I++(Z0ILB5F)"+N+8
M7T&YF.!W)/>HZ`"BBB@`HJ22>:9(4EED=(4V1*S$A%W%L+Z#<S'`[DGO4=`!
M1110!N:]_P`@?PQ_V#'_`/2NYK#K<U[_`)`_AC_L&/\`^E=S6'6&'^!^LO\`
MTIC>X4445N(*LR?\@N#_`*[2?^@I41GF:W2W:60P([.D98[59@`Q`Z`D*H)[
M[1Z5+)_R"X/^NTG_`*"E3+=?UT-Z/P5/3_VZ)6K<\%_\CWX>_P"PG;?^C5K#
MK<\%_P#(]^'O^PG;?^C5K+%?P)^C_(QCNC#HJ0SS-;I;M+(8$=G2,L=JLP`8
M@=`2%4$]]H]*CK<1T'B'_D!^$_\`L%2?^EMU7/UT'B'_`)`?A/\`[!4G_I;=
M5S]`!14AGF:W2W:60P([.D98[59@`Q`Z`D*H)[[1Z5'0`4444`%%2&>9K=+=
MI9#`CLZ1ECM5F`#$#H"0J@GOM'I4=`!1110`45()YEMWMUED$#NKO&&.UF4$
M*2.A(#,`>VX^M%`$=%%%`!6YXT_Y'OQ#_P!A.Y_]&M6'6YXT_P"1[\0_]A.Y
M_P#1K5A+^/'TE^<1]##HHHK<04444`;GBS_D,6__`&#-/_\`22&L.MSQ9_R&
M+?\`[!FG_P#I)#6'6&%_@0]%^0Y;A1116X@JS=?\>]E_UQ/_`*,>JU6;K_CW
MLO\`KB?_`$8]3+=?UT-Z/P5/3_VZ)6HHHJC`****`-RZ_P"1$TG_`+"=[_Z*
MM:PZW+K_`)$32?\`L)WO_HJUK#K##_`_67_I3&]PHHHK<04444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!70>#?\`D.7/_8*U+_TBFKGZZ#P;_P`A
MRY_[!6I?^D4U`'/T444`%%%%`'0>!/\`DH?AK_L*VO\`Z-6N?KH/`G_)0_#7
M_85M?_1JUS]`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110!N:]_R!_#'_`&#'_P#2NYK#K<U[_D#^&/\`L&/_`.E=S6'6&'^!^LO_
M`$IC>X4445N(*LR?\@N#_KM)_P"@I5:K,G_(+@_Z[2?^@I4RW7]=#>C\%3T_
M]NB5JW/!?_(]^'O^PG;?^C5K#K<\%_\`(]^'O^PG;?\`HU:RQ7\"?H_R,8[H
MPZ***W$=!XA_Y`?A/_L%2?\`I;=5S]=!XA_Y`?A/_L%2?^EMU7/T`%%%%`!1
M110`4444`%%%%`!1110`4444`%;GC3_D>_$/_83N?_1K5AUT'BZ>:V\?^(G@
MEDB<ZA=H61BI*L[JPX[%201W!(K"7\>/I+\XCZ'/T445N(***DAGFMG+P2R1
M.49"R,5)5E*L..Q4D$=P2*`-CQ9_R&+?_L&:?_Z20UAUN>+/^0Q;_P#8,T__
M`-)(:PZPPO\``AZ+\ARW"BBI()YK6XBN+>62&>)P\<D;%61@<@@CD$'G-;B(
MZLW7_'O9?]<3_P"C'JM5FZ_X][+_`*XG_P!&/4RW7]=#>C\%3T_]NB5J**D@
MGFM;B*XMY9(9XG#QR1L59&!R"".00><U1@1T444`;EU_R(FD_P#83O?_`$5:
MUAUN77_(B:3_`-A.]_\`15K6/!/-:W$5Q;RR0SQ.'CDC8JR,#D$$<@@\YK##
M_`_67_I3&]R.BBBMQ!114D$\UK<17%O+)#/$X>.2-BK(P.001R"#SF@".BBB
M@`HHHH`**DGGFNKB6XN)9)IY7+R22,69V)R22>22><U'0`4444`%%23SS75Q
M+<7$LDT\KEY))&+,[$Y))/))/.:CH`****`"BI)YYKJXEN+B62:>5R\DDC%F
M=B<DDGDDGG-1T`%=!X-_Y#ES_P!@K4O_`$BFKGZZ#P;_`,ARY_[!6I?^D4U`
M'/T5)-/-<N'GEDE<(J!G8L0JJ%4<]@H``[``5'0`4444`=!X$_Y*'X:_["MK
M_P"C5KGZZ3P5/-<_$;PP\\LDKC4[-`SL6(59$51SV"@`#L`!7-T`%%%%`!14
MDT\URX>>625PBH&=BQ"JH51SV"@`#L`!4=`!1110`45)-/-<N'GEDE<(J!G8
ML0JJ%4<]@H``[``5'0`4444`%%223S3)"DLLCI"FR)68D(NXMA?0;F8X'<D]
MZCH`****`"BI))YIDA2661TA39$K,2$7<6POH-S,<#N2>]1T`%%%%`!14DD\
MTR0I++(Z0ILB5F)"+N+87T&YF.!W)/>HZ`-S7O\`D#^&/^P8_P#Z5W-8=;FO
M?\@?PQ_V#'_]*[FL.L,/\#]9?^E,;W"BI))YIDA2661TA39$K,2$7<6POH-S
M,<#N2>]1UN(*LR?\@N#_`*[2?^@I5:K,G_(+@_Z[2?\`H*5,MU_70WH_!4]/
M_;HE:MSP7_R/?A[_`+"=M_Z-6L<SS-;I;M+(8$=G2,L=JLP`8@=`2%4$]]H]
M*V/!?_(]^'O^PG;?^C5K+%?P)^C_`",8[HPZ***W$=!XA_Y`?A/_`+!4G_I;
M=5S]=)XCGF;PWX0MVED,":9*Z1ECM5FO+@,0.@)"J">^T>E<W0`4444`%%2&
M>9K=+=I9#`CLZ1ECM5F`#$#H"0J@GOM'I4=`!1110`45()YEMWMUED$#NKO&
M&.UF4$*2.A(#,`>VX^M1T`%%%%`!1110`5N>-/\`D>_$/_83N?\`T:U8=;GC
M3_D>_$/_`&$[G_T:U82_CQ])?G$?0PZ***W$%%%%`&YXL_Y#%O\`]@S3_P#T
MDAK#K<\6?\ABW_[!FG_^DD-8=887^!#T7Y#EN%%%%;B"K-U_Q[V7_7$_^C'J
MM6W#X>UK5M/M)]-T?4+R%8V1I+:V>10V]CC*@C."./>LJDXPLY.RO^C-Z*]R
MIZ?^W1,2BMS_`(0OQ5_T+.L_^`$O_P`31_PA?BK_`*%G6?\`P`E_^)J?K5#^
M=?>C'E?8PZ*W/^$+\5?]"SK/_@!+_P#$T?\`"%^*O^A9UG_P`E_^)H^M4/YU
M]Z#E?8+K_D1-)_["=[_Z*M:PZ[6Y\(^)6\%Z9`/#VK&9-0O':,64FY5:.V`)
M&W(!*M@]\'TK&_X0OQ5_T+.L_P#@!+_\36&'Q-!0?OK>75?S,;BS#HK<_P"$
M+\5?]"SK/_@!+_\`$T?\(7XJ_P"A9UG_`,`)?_B:W^M4/YU]Z%ROL8=%;G_"
M%^*O^A9UG_P`E_\`B:/^$+\5?]"SK/\`X`2__$T?6J'\Z^]!ROL8=%;G_"%^
M*O\`H6=9_P#`"7_XFC_A"_%7_0LZS_X`2_\`Q-'UJA_.OO0<K[&'16Y_PA?B
MK_H6=9_\`)?_`(FC_A"_%7_0LZS_`.`$O_Q-'UJA_.OO0<K[&'16Y_PA?BK_
M`*%G6?\`P`E_^)H_X0OQ5_T+.L_^`$O_`,31]:H?SK[T'*^QAT5N?\(7XJ_Z
M%G6?_`"7_P")H_X0OQ5_T+.L_P#@!+_\31]:H?SK[T'*^QAT5N?\(7XJ_P"A
M9UG_`,`)?_B:/^$+\5?]"SK/_@!+_P#$T?6J'\Z^]!ROL8=%;G_"%^*O^A9U
MG_P`E_\`B:/^$+\5?]"SK/\`X`2__$T?6J'\Z^]!ROL8=%;G_"%^*O\`H6=9
M_P#`"7_XFC_A"_%7_0LZS_X`2_\`Q-'UJA_.OO0<K[&'70>#?^0Y<_\`8*U+
M_P!(IJC_`.$+\5?]"SK/_@!+_P#$UN^$_"/B6WUFX>;P]JT:'3-00,]E(`6:
MTF51RO4D@`=R0*%B:#T4U]Z#E9PU%;G_``A?BK_H6=9_\`)?_B:/^$+\5?\`
M0LZS_P"`$O\`\31]:H?SK[T'*^Q'<V-O'X-TR_6/%U-J%W#(^X_,B1VQ48Z<
M&1_S]A6/7<W7A'Q*W@328!X>U8S)J=Z[1BRDW*K16H!(VY`)5L'O@^E87_"%
M^*O^A9UG_P``)?\`XFAXF@OMK[T'*R3P)_R4/PU_V%;7_P!&K7/UW/@OPCXE
MMO'?AZ>?P]JT4,6IVSR2264BJBB52225P`!WK"_X0OQ5_P!"SK/_`(`2_P#Q
M-'UFAOSK[T'*S#HK<_X0OQ5_T+.L_P#@!+_\31_PA?BK_H6=9_\``"7_`.)H
M^M4/YU]Z#E?8PZ*W/^$+\5?]"SK/_@!+_P#$T?\`"%^*O^A9UG_P`E_^)H^M
M4/YU]Z#E?8PZ*W/^$+\5?]"SK/\`X`2__$T?\(7XJ_Z%G6?_```E_P#B:/K5
M#^=?>@Y7V,.BMS_A"_%7_0LZS_X`2_\`Q-'_``A?BK_H6=9_\`)?_B:/K5#^
M=?>@Y7V,.BMS_A"_%7_0LZS_`.`$O_Q-'_"%^*O^A9UG_P``)?\`XFCZU0_G
M7WH.5]C#HK<_X0OQ5_T+.L_^`$O_`,31_P`(7XJ_Z%G6?_`"7_XFCZU0_G7W
MH.5]C#HK<_X0OQ5_T+.L_P#@!+_\31_PA?BK_H6=9_\``"7_`.)H^M4/YU]Z
M#E?8PZ*W/^$+\5?]"SK/_@!+_P#$T?\`"%^*O^A9UG_P`E_^)H^M4/YU]Z#E
M?8PZ*W/^$+\5?]"SK/\`X`2__$T?\(7XJ_Z%G6?_```E_P#B:/K5#^=?>@Y7
MV,.BMS_A"_%7_0LZS_X`2_\`Q-'_``A?BK_H6=9_\`)?_B:/K5#^=?>@Y7V#
M7O\`D#^&/^P8_P#Z5W-8==KK7A'Q++I7AU(_#VK.\6GNDBK92$HWVJX;!^7@
MX93CT(/>L;_A"_%7_0LZS_X`2_\`Q-88?$T%!^^MY=5_,QN+,.BMS_A"_%7_
M`$+.L_\`@!+_`/$T?\(7XJ_Z%G6?_`"7_P")K?ZU0_G7WH7*^QAU9D_Y!<'_
M`%VD_P#04K3_`.$+\5?]"SK/_@!+_P#$U7U/2]0TFSMH-2L;FSF:21UCN86C
M8KA!G#`'&0>?:A5Z4Y)1DF_7R-Z2?)4]/_;HF76YX+_Y'OP]_P!A.V_]&K6'
M6YX+_P"1[\/?]A.V_P#1JT8K^!/T?Y&$=T8=%%%;B.@\0_\`(#\)_P#8*D_]
M+;JN?KH/$/\`R`_"?_8*D_\`2VZKGZ`"BBB@`HHHH`****`"BBB@`HHHH`**
M*DAGFMG+P2R1.49"R,5)5E*L..Q4D$=P2*`(ZW/&G_(]^(?^PG<_^C6K#K<\
M:?\`(]^(?^PG<_\`HUJPE_'CZ2_.(^AAT45)#/-;.7@EDB<HR%D8J2K*58<=
MBI(([@D5N(CHHHH`W/%G_(8M_P#L&:?_`.DD-8=;GBS_`)#%O_V#-/\`_22&
ML>&>:V<O!+)$Y1D+(Q4E64JPX[%201W!(K#"_P`"'HOR'+<CHHHK<059NO\`
MCWLO^N)_]&/5:KKSS6O]FW%O+)#/%'OCDC8JR,)'(((Y!!YS4RW7]=#>C\%3
MT_\`;HE*BBBJ,`HHJ2">:UN(KBWEDAGB</')&Q5D8'(((Y!!YS0!'1110`44
M5)!/-:W$5Q;RR0SQ.'CDC8JR,#D$$<@@\YH`CHHHH`****`"BI)YYKJXEN+B
M62:>5R\DDC%F=B<DDGDDGG-1T`%%%%`!14D\\UU<2W%Q+)-/*Y>221BS.Q.2
M23R23SFHZ`"BBB@`HJ2>>:ZN);BXEDFGE<O))(Q9G8G)))Y))YS4=`!1110`
M5H:+JSZ)J8O8[:"Y_=2PO#/NV.DD;1L#M96^ZYZ$53GGFNKB6XN)9)IY7+R2
M2,69V)R22>22><U'0!T'_"0Z7_T)FA_]_KW_`.2*/^$ATO\`Z$S0_P#O]>__
M`"17/T4`=Y=:[IP\"Z3*?">C%&U.]41&6\VJ1%:Y8?O\Y.0#DD?*,`<YP_\`
MA(=+_P"A,T/_`+_7O_R14FI3S7/@#17GEDE<:G>H&=BQ"K!9JHY[!0`!V``K
MFZ`.HL/%]IIFHVU_9^$=#CNK65)H7\R\.UU(*G!N,'!`ZUR]%%`!14DT\URX
M>>625PBH&=BQ"JH51SV"@`#L`!4=`!1110`45)-/-<N'GEDE<(J!G8L0JJ%4
M<]@H``[``5'0`4444`%%233S7+AYY9)7"*@9V+$*JA5'/8*``.P`%1T`%%%%
M`!14DD\TR0I++(Z0ILB5F)"+N+87T&YF.!W)/>HZ`"BBB@`HJ22>:9(4EED=
M(4V1*S$A%W%L+Z#<S'`[DGO4=`!1110`45))/-,D*2RR.D*;(E9B0B[BV%]!
MN9C@=R3WJ.@`HHHH`*LR?\@N#_KM)_Z"E1&>9K=+=I9#`CLZ1ECM5F`#$#H"
M0J@GOM'I4LG_`""X/^NTG_H*5,MU_70WH_!4]/\`VZ)6K<\%_P#(]^'O^PG;
M?^C5K#K<\%_\CWX>_P"PG;?^C5K+%?P)^C_(QCNC#HJ0SS-;I;M+(8$=G2,L
M=JLP`8@=`2%4$]]H]*CK<1T'B'_D!^$_^P5)_P"EMU7/UT'B'_D!^$_^P5)_
MZ6W5<_0`45(9YFMTMVED,".SI&6.U68`,0.@)"J">^T>E1T`%%%%`!14AGF:
MW2W:60P([.D98[59@`Q`Z`D*H)[[1Z5'0`4444`%%2">9;=[=99!`[J[QACM
M9E!"DCH2`S`'MN/K10!'1110`5N>-/\`D>_$/_83N?\`T:U8=;GC3_D>_$/_
M`&$[G_T:U82_CQ])?G$?0PZ***W$%%%%`&YXL_Y#%O\`]@S3_P#TDAK#K<\6
M?\ABW_[!FG_^DD-8=887^!#T7Y#EN%%%%;B"K-U_Q[V7_7$_^C'JM5FZ_P"/
M>R_ZXG_T8]3+=?UT-Z/P5/3_`-NB5J***HP"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#H+S_DGFC?\`85O_
M`/T5:5S]=!>?\D\T;_L*W_\`Z*M*Y^@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*LR?\@N#_KM)_Z"E5JL
MR?\`(+@_Z[2?^@I4RW7]=#>C\%3T_P#;HE:MSP7_`,CWX>_["=M_Z-6L.MSP
M7_R/?A[_`+"=M_Z-6LL5_`GZ/\C&.Z,.BBBMQ'0>(?\`D!^$_P#L%2?^EMU7
M/UT'B'_D!^$_^P5)_P"EMU7/T`%%%%`!1110`4444`%%%%`!1110`4444`%;
MGC3_`)'OQ#_V$[G_`-&M6'70>+IF@\?^(G01DG4+M/GC5QAG=3PP(S@\'J#@
MC!`-82_CQ])?G$?0Y^BBBMQ!114D,S0.701DE&3YXU<892IX8$9P>#U!P1@@
M&@#8\6?\ABW_`.P9I_\`Z20UAUN>+/\`D,6__8,T_P#])(:PZPPO\"'HOR'+
M<***D@F:VN(IT$9>-PZB2-74D'/*L"&'L00>];B(ZOZA:S6]EI4DJ;4N+5I(
MCD'<HFE3/M\RL.?2J%=-KES)#H/A-56(@Z7(?GB5C_Q^W/<@U,EV-:4DKJ6S
M5MK]4^Z[',T59^WS?W+?_P`!H_\`XFC[?-_<M_\`P&C_`/B:+R[?C_P"N6A_
M,_N7_P`D5J*L_;YO[EO_`.`T?_Q-'V^;^Y;_`/@-'_\`$T7EV_'_`(`<M#^9
M_<O_`)(K459^WS?W+?\`\!H__B:/M\W]RW_\!H__`(FB\NWX_P#`#EH?S/[E
M_P#)%:BK/V^;^Y;_`/@-'_\`$T?;YO[EO_X#1_\`Q-%Y=OQ_X`<M#^9_<O\`
MY(K459^WS?W+?_P&C_\`B:/M\W]RW_\``:/_`.)HO+M^/_`#EH?S/[E_\D5J
M*L_;YO[EO_X#1_\`Q-'V^;^Y;_\`@-'_`/$T7EV_'_@!RT/YG]R_^2*U%6?M
M\W]RW_\``:/_`.)H^WS?W+?_`,!H_P#XFB\NWX_\`.6A_,_N7_R16HJS]OF_
MN6__`(#1_P#Q-'V^;^Y;_P#@-'_\31>7;\?^`'+0_F?W+_Y(K459^WS?W+?_
M`,!H_P#XFC[?-_<M_P#P&C_^)HO+M^/_```Y:'\S^Y?_`"16HJS]OF_N6_\`
MX#1__$T?;YO[EO\`^`T?_P`31>7;\?\`@!RT/YG]R_\`DBM15G[?-_<M_P#P
M&C_^)H^WS?W+?_P&C_\`B:+R[?C_`,`.6A_,_N7_`,D5J*L_;YO[EO\`^`T?
M_P`31]OF_N6__@-'_P#$T7EV_'_@!RT/YG]R_P#DBM15G[?-_<M__`:/_P")
MH^WS?W+?_P`!H_\`XFB\NWX_\`.6A_,_N7_R16HJS]OF_N6__@-'_P#$T?;Y
MO[EO_P"`T?\`\31>7;\?^`'+0_F?W+_Y(U[S_DGFC?\`85O_`/T5:5S]=1=W
MLH^'^CML@R=4OA_Q[IC_`%5IVQ[U@?;YO[EO_P"`T?\`\31>7;^ON!1H_P`S
M^Y?_`"16HJS]OF_N6_\`X#1__$T?;YO[EO\`^`T?_P`31>7;\?\`@!RT/YG]
MR_\`DBM15G[?-_<M_P#P&C_^)H^WS?W+?_P&C_\`B:+R[?C_`,`.6A_,_N7_
M`,D5J*L_;YO[EO\`^`T?_P`31]OF_N6__@-'_P#$T7EV_'_@!RT/YG]R_P#D
MBM15G[?-_<M__`:/_P")H^WS?W+?_P`!H_\`XFB\NWX_\`.6A_,_N7_R16HJ
MS]OF_N6__@-'_P#$T?;YO[EO_P"`T?\`\31>7;\?^`'+0_F?W+_Y(K459^WS
M?W+?_P`!H_\`XFC[?-_<M_\`P&C_`/B:+R[?C_P`Y:'\S^Y?_)%:BK/V^;^Y
M;_\`@-'_`/$T?;YO[EO_`.`T?_Q-%Y=OQ_X`<M#^9_<O_DBM15G[?-_<M_\`
MP&C_`/B:/M\W]RW_`/`:/_XFB\NWX_\``#EH?S/[E_\`)%:BK/V^;^Y;_P#@
M-'_\31]OF_N6_P#X#1__`!-%Y=OQ_P"`'+0_F?W+_P"2*U%6?M\W]RW_`/`:
M/_XFC[?-_<M__`:/_P")HO+M^/\`P`Y:'\S^Y?\`R16HJS]OF_N6_P#X#1__
M`!-'V^;^Y;_^`T?_`,31>7;\?^`'+0_F?W+_`.2*U%6?M\W]RW_\!H__`(FC
M[?-_<M__``&C_P#B:+R[?C_P`Y:'\S^Y?_)%:BK/V^;^Y;_^`T?_`,31]OF_
MN6__`(#1_P#Q-%Y=OQ_X`<M#^9_<O_DBM5^:UF3P_9W;)B"6ZGC1LCEE2(L,
M=>`Z_G4/V^;^Y;_^`T?_`,36UJ,S3?#_`$5F"`C5+\?(@4?ZJT[`"E9MZC<J
M<(M0;=]-5;JGW?8YRMSP7_R/?A[_`+"=M_Z-6L<S,UND!$>Q'9P1&H;+``Y;
M&2/E&`3@<XQDYV/!?_(]^'O^PG;?^C5K/%?P)^C_`",([HPZ***W$=!XA_Y`
M?A/_`+!4G_I;=5S]=)XCF9O#?A"`B/8FF2N"(U#9:\N`<MC)'RC`)P.<8R<\
MW0`4444`%%2&9FMT@(CV([."(U#98`'+8R1\HP"<#G&,G,=`!1110`45()F6
MW>`"/8[JY)C4ME00,-C('S'(!P>,YP,1T`%%%%`!1110`5N>-/\`D>_$/_83
MN?\`T:U8=;GC3_D>_$/_`&$[G_T:U82_CQ])?G$?0PZ***W$%%%%`&YXL_Y#
M%O\`]@S3_P#TDAK#K<\6?\ABW_[!FG_^DD-8=887^!#T7Y#EN%%%%;B"N@\0
M_P#(#\)_]@J3_P!+;JN?KK-0TG4M9TSPK;Z7I]W?3KH\CM':PM*P7[;<C)"@
MG&2!GW%`')T5T'_"%:]'Q>6L&G2=1#J=Y#92,/[P29U8KU&X#&01G(-'_"/:
M;!S>>*]*1D_UT-O'<32`C[RH1&(G;J`1)L)_CQ\U`'/T5T'_`!1]I_T'-4W?
M]<;#R\?]_P#?G_@.,?Q9X/[<T2#]W;>$K&6$?=>_N[F28^NYHI(D//3"+QC.
M3DD`Y^KEGI.I:A;W5Q9:?=W,%HF^YDAA9UA7!.7(&%&%)R?0^E:G_"::VGS6
MSV-E,/NW%AIMM:S)Z[98HU=<C@X(R"0>":T-`UW6-;UR3^UM5OK_`,G2M3\O
M[7</+LS939QN)QG`Z>@H`X^BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`Z"\_P"2>:-_V%;_`/\`15I7/UT%Y_R3S1O^PK?_
M`/HJTKGZ`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@"2"":ZN(K>WBDFGE<)''&I9G8G```Y))XQ4E]87FF7DEG?VD]I=1XWPSQF
M-UR`1E3R,@@_C6QX$_Y*'X:_["MK_P"C5JO8^+/$FF6<=G8>(-5M+6/.R&"]
MDC1<DDX4'`R23^-`&/170?\`"774OR7NEZ'=6Y^_#_94%ON]/WD"I(.<'Y6&
M<8.02"?VOX=NO^/WPO\`9]OW/[*OY(=WKO\`/$V>V-NWOG/&`#GZ*Z#[-X3N
M_FBU'5=.D?A8;BU2XCB/0%YD=6*]R5AR`<`,1R?\(O%/\NG>(]#O9AR8_/>U
MPOKNN4B0\XX#%N<XP"0`<_707G_)/-&_["M__P"BK2C_`(0?Q+)S9Z1/J,?0
MS:85O8U/]TO"64-T.TG."#C!%2:G!-:^!=+M[B*2&>+6-022.12K(PBM`00>
M00>,4`<W6YX+_P"1[\/?]A.V_P#1JUAUN>"_^1[\/?\`83MO_1JUABOX$_1_
MD..Z,.BBBMQ'0>(?^0'X3_[!4G_I;=5S]=!XA_Y`?A/_`+!4G_I;=5S]`!11
M10`4444`%%%%`!1110`4444`%%%20S-`Y=!&249/GC5QAE*GA@1G!X/4'!&"
M`:`(ZW/&G_(]^(?^PG<_^C6K#K<\:?\`(]^(?^PG<_\`HUJPE_'CZ2_.(^AA
MT45)#,T#ET$9)1D^>-7&&4J>&!&<'@]0<$8(!K<1'1110!N>+/\`D,6__8,T
M_P#])(:PZW/%G_(8M_\`L&:?_P"DD-8\,S0.701DE&3YXU<892IX8$9P>#U!
MP1@@&L,+_`AZ+\ARW(Z***W$%=IJ'B/5])\-^%;6TOI!9OIDCR6<H$MO(WVR
MY&7A<%&/`P2IP5!Z@5Q==!XA_P"0'X3_`.P5)_Z6W5`!_P`)5]H_Y"6@Z'?;
M?]7_`*']DV>O_'L8MV>/O;L8XQDY/[4\-7/SWGAJ>"0<!=,U)HHR/4B9)FW=
M>0P&,<`Y)Y^B@#K[.V\%C3[B\DN=6/[V-1%+8++Y.X.=H9;B/?\`=QN*KG'W
M1G`/[)TR7Y++4/"MU<'[D/G7MON]?WDX2,<9/S,,XP,D@'GX?^1?O/\`KZ@_
M]`EJA6*BI2E>^_=]D:N3C%6_)=V=?_PC.JR<6?AW2M1DZF'3+_[;(H_O%(9V
M8+T&XC&2!G)%7O#0U#P]XK877A]M)ODTN_N(3(MQ#*,6DQ#+N?(Y4C(]#@@B
MN"K0M==UBQTZ?3K/5;ZWL9]WG6T-PZ1R;AM;<H.#D``YZBJ]FO/[W_F3[1^7
MW(W_`/A9?B;_`*"=_P#^#.\_^/4?\++\3?\`03O_`/P9WG_QZN0HH]G'S^]_
MYA[1^7W(Z_\`X67XF_Z"=_\`^#.\_P#CU'_"R_$W_03O_P#P9WG_`,>KD**/
M9Q\_O?\`F'M'Y?<CK_\`A9?B;_H)W_\`X,[S_P"/4?\`"R_$W_03O_\`P9WG
M_P`>KD**/9Q\_O?^8>T?E]R.O_X67XF_Z"=__P"#.\_^/4?\++\3?]!._P#_
M``9WG_QZN0HH]G'S^]_YA[1^7W(Z_P#X67XF_P"@G?\`_@SO/_CU'_"R_$W_
M`$$[_P#\&=Y_\>KD**/9Q\_O?^8>T?E]R.O_`.%E^)O^@G?_`/@SO/\`X]1_
MPLOQ-_T$[_\`\&=Y_P#'JY"BCV<?/[W_`)A[1^7W(Z__`(67XF_Z"=__`.#.
M\_\`CU'_``LOQ-_T$[__`,&=Y_\`'JY"BCV<?/[W_F'M'Y?<CK_^%E^)O^@G
M?_\`@SO/_CU'_"R_$W_03O\`_P`&=Y_\>KD**/9Q\_O?^8>T?E]R.O\`^%E^
M)O\`H)W_`/X,[S_X]1_PLOQ-_P!!._\`_!G>?_'JY"BCV<?/[W_F'M'Y?<CK
M_P#A9?B;_H)W_P#X,[S_`./4?\++\3?]!.__`/!G>?\`QZN0HH]G'S^]_P"8
M>T?E]R.O_P"%E^)O^@G?_P#@SO/_`(]1_P`++\3?]!.__P#!G>?_`!ZN0HH]
MG'S^]_YA[1^7W(])NOB#XA3P3I=T-1O1+)J-Y&S?VC=9*K';$#/FY/+MP3@9
M.,9.<7_A9?B;_H)W_P#X,[S_`./50O/^2>:-_P!A6_\`_15I7/T>S7G][_S#
MVC\ON1U__"R_$W_03O\`_P`&=Y_\>H_X67XF_P"@G?\`_@SO/_CU<A11[./G
M][_S#VC\ON1U_P#PLOQ-_P!!._\`_!G>?_'J/^%E^)O^@G?_`/@SO/\`X]7(
M44>SCY_>_P#,/:/R^Y'7_P#"R_$W_03O_P#P9WG_`,>H_P"%E^)O^@G?_P#@
MSO/_`(]7(44>SCY_>_\`,/:/R^Y'7_\`"R_$W_03O_\`P9WG_P`>H_X67XF_
MZ"=__P"#.\_^/5R%%'LX^?WO_,/:/R^Y'7_\++\3?]!._P#_``9WG_QZC_A9
M?B;_`*"=_P#^#.\_^/5R%%'LX^?WO_,/:/R^Y'7_`/"R_$W_`$$[_P#\&=Y_
M\>H_X67XF_Z"=_\`^#.\_P#CU<A11[./G][_`,P]H_+[D=?_`,++\3?]!.__
M`/!G>?\`QZC_`(67XF_Z"=__`.#.\_\`CU<A11[./G][_P`P]H_+[D=?_P`+
M+\3?]!.__P#!G>?_`!ZC_A9?B;_H)W__`(,[S_X]7(44>SCY_>_\P]H_+[D=
M?_PLOQ-_T$[_`/\`!G>?_'J/^%E^)O\`H)W_`/X,[S_X]7(44>SCY_>_\P]H
M_+[D=?\`\++\3?\`03O_`/P9WG_QZC_A9?B;_H)W_P#X,[S_`./5R%%'LX^?
MWO\`S#VC\ON1Z3X/^(/B&]\;:!:SZC>O%/J-O&ZMJ-TP*M(H((:4@\'H017,
MZ;I6J:S;M<:7X,DOH%<HTEK;W4JAL`X)5R,X(./<5@03S6MQ%<6\LD,\3AXY
M(V*LC`Y!!'((/.:L:EJVI:S<+<:IJ%W?3J@19+J9I6"Y)P"Q)QDDX]S1[->?
MWO\`S#VC\ON1T?\`PCE\O$NE>'()!PT-QK444D9[JZ/<AD8="K`$'@@&C['X
M;@_>7.JZ'+"/O)86]_),?3:LOE(>>N77C.,G`/(44>SCY_>_\P]H_+[D=7J4
M'@VQO-Z'6;Q7BB86L<<=F$W(K;O,9YR>OW=O\7WOEYJ?VSH-M\EGX5@GC/);
M4[V:60'T!A:%=O3@J3G/)&`,[6/^/V/_`*];?_T2E4*=)W@GY!4TF_4Z#_A+
MKJ+Y++2]#M;<?<A_LJ"XV^O[R=7D/.3\S'&<#```N:]JVI:SX%T2XU34+N^G
M74[Y%DNIFE8+Y5H<`L2<9)./<UR==!>?\D\T;_L*W_\`Z*M*L@Y^MSP7_P`C
MWX>_["=M_P"C5K#K<\%_\CWX>_["=M_Z-6L,5_`GZ/\`(<=T8=%2&9FMT@(C
MV([."(U#98`'+8R1\HP"<#G&,G,=;B.@\0_\@/PG_P!@J3_TMNJY^N@\0_\`
M(#\)_P#8*D_]+;JN?H`**D,S-;I`1'L1V<$1J&RP`.6QDCY1@$X'.,9.8Z`"
MBBB@`HJ0S,UND!$>Q'9P1&H;+``Y;&2/E&`3@<XQDYCH`****`"BI!,RV[P`
M1['=7),:ELJ"!AL9`^8Y`.#QG.!@H`CHHHH`*W/&G_(]^(?^PG<_^C6K#K<\
M:?\`(]^(?^PG<_\`HUJPE_'CZ2_.(^AAT445N(****`-SQ9_R&+?_L&:?_Z2
M0UAUN>+/^0Q;_P#8,T__`-)(:PZPPO\``AZ+\ARW"BBBMQ!70>(?^0'X3_[!
M4G_I;=5S]=!XA_Y`?A/_`+!4G_I;=4`<_1110!?A_P"1?O/^OJ#_`-`EJA5^
M'_D7[S_KZ@_]`EJA6</BEZ_HBY[1]/U8445J>']*AUG5OLEQ<R6T"V]Q<22Q
MQ"5@L4+RD!2R@DA,=1UK0@RZ*Z#['X/_`.@[KG_@FA_^2J/L?@__`*#NN?\`
M@FA_^2J`.?HKH/L?@_\`Z#NN?^":'_Y*H^Q^#_\`H.ZY_P"":'_Y*H`Y^BN@
M^Q^#_P#H.ZY_X)H?_DJC['X/_P"@[KG_`()H?_DJ@#GZ*Z#['X/_`.@[KG_@
MFA_^2J/L?@__`*#NN?\`@FA_^2J`.?HKH/L?@_\`Z#NN?^":'_Y*H^Q^#_\`
MH.ZY_P"":'_Y*H`Y^BN@^Q^#_P#H.ZY_X)H?_DJC['X/_P"@[KG_`()H?_DJ
M@#GZ*Z#['X/_`.@[KG_@FA_^2J/L?@__`*#NN?\`@FA_^2J`.?HKH/L?@_\`
MZ#NN?^":'_Y*H^Q^#_\`H.ZY_P"":'_Y*H`Y^BN@^Q^#_P#H.ZY_X)H?_DJC
M['X/_P"@[KG_`()H?_DJ@#GZ*Z#['X/_`.@[KG_@FA_^2J/L?@__`*#NN?\`
M@FA_^2J`.?HKH/L?@_\`Z#NN?^":'_Y*H^Q^#_\`H.ZY_P"":'_Y*H`[SX!6
MMEK/BJ^TG5-,TV^LULI+E5NK&*5A)OB7(=E+8P3\N<<DXS7%^/[LR>,M7L$M
MK&WM;'4+F&W2TLH8-J"0@`F-06P%'WL]_4UZ9\`H-!B\=7S:7J6I7,_]F2!D
MNM/2!0OFQ<AEF<DYQQCN>>.>'\:6OA5O'7B%KC6=9CG.IW)D2/28G56\UL@,
M;D$C/?`SZ"@`\'^(HK/PCXEMYM#T:]N+2R2>SN;O3X9&@)N$C;)*9<GS@1N)
M`V`8(.*X>>9KFXEG<1AY'+L(XU102<\*H`4>P``[5Z!X?T?P\_A;Q;?P:KK+
MV<5E!!<RMI<*F,O=0LFU?M)+$F,^@`R<YP#S?V/P?_T'=<_\$T/_`,E4`>YZ
MI>S>)?V8FN+?2K2VGNW1([+3+<I'N^W!0$C&3DD9QW)/K7SQJ6DZEHUPMOJF
MGW=C.R!UCNH6B8KDC(#`'&01GV-?1^EW]MHO[-*W6FZQJ5K;HCHE]'9H+A0]
MV5;$?FX!^8C(?('S#!XJO=W^E?$CX%7]UK&L7;'2KAG;4KFSCA<RIAAMA24(
M24E\H`L,DYZXH`^?-,T+6-;\W^R=*OK_`,G'F?9+=Y=F<XSM!QG!Z^AJ.'2=
M2N=4.EP:?=RZ@'9#:)"S2AESN&P#.1@Y&.,&OIO2[FSFT?P+>Z=K,_A*Q@E$
M,&F36X3^UU=HE)6(2N=K%CAFWL/,WD]'-/3;ZRTC]HK4M+T_4;NW?4W5[RP3
M38A!*RVID!\[S-X.69R0@RQ(.>M`'SY?>$_$FF6<EY?^']5M+6/&^:>RDC1<
MD`98C`R2!^-5[/0M8U"S-Y9:5?7-J)5@,T-N[H)&("IN`QN)90!U.X>M>V?%
M'QK)8^,]>T.7Q7K-I:36\=M-90:1!/$(VB!(5WF4Y/F,2P`/(&2%7'9Z;<V?
MC:\TOQ)X)\3WUI:Z/$D5UX?AB`210-PB\IF5$8J60/RO`VD;,T`?*D\$UK<2
MV]Q%)#/$Y22.12K(P.""#R"#QBNLTSQ38:+X!-A;:3I5SK=QJ$DCW=Y8QSO;
MP!(MH7S$*G<V_P!<8;C+`B3Q+_PBNH^*M7O;C4?$%G/<7LTLEM)HT6Z%F<DH
M<W(.03CH.G05E_8_!_\`T'=<_P#!-#_\E4`>D:S<PVGP&\/>)8-)T--7N]0>
M&>X_L:U.]`TX`VF/:/N+T';ZUAZMK6@^,/A]H6DZ;I&FV_C.34XX)EM+!+;S
MU(=58.H"X8M'D$CYLG``%=1KL&@G]G+PQ'+J6I+IXU-S%.NGHTK-NN.&C\X!
M1][D.>@XYXS_`()Z;X5?XD6TUIK.I2WEO;RR6\-U916RR,5V$`B9RQ"LYV@#
MH3G`((`:U:>%/A%I<.FOIVF^)/&<R!KHWB&6UM$;:=OED@9P/EZ-@EB5!"GR
M.^O9=0O)+J9($D?&1!`D*#``X1`%'3L.>O6OH.T\9Z#/\5]0T#4'CEM+Z]>P
MNK2XT-'2XF65O*9YS,\C$-M5<KL`P`B#E?//B!X(\-^#_%MSI]UJ>JVT<V;F
MVC@TV.9%A9CM4,UR&.W!7+`$[<]""0#SN"":ZN(K>WBDFGE<)''&I9G8G```
MY))XQ76-=2_#S49+.VM[&?Q#%L\^\E1+E;&0%7"0@Y3S%(P[D$ALJNW:6?J/
MAA;>&[36-:U;3M5U62^TS1+N[@EFTR-/L[!0ID4"=@[`.0$8!3GDC`K0^&'A
MCPQ8Q7GQ!N-0OKG3-"W%8[NRAA$DX4$!?WSY8;EV@[<NR8/!%`%C_A(?C9;:
M/_:VK:;]MTF3]Q)97]E`/.\QO*"-"H64Y9@``.<CJ#SS_C;PVFHZ=K.K_P!A
M0>'-:T#[+'JVG6[JUM,)@!'+#LR$;/5.1@@[MV[/7_#>_L];\<ZUXYN?$6N3
MPZ9:2S70GMA%#%&Y9A$`)Y7:,`.RH!@%`<Y`#8GAJYT&:U^(?C!M3U*5+FRD
MM;R,:6D91KV7`>,?:&W!6!^4D<=Z`/&Z]$\)3^&?!WA^+Q!XCT./6]0U!V.F
M6,CKY:1(=CR2#<>&9G"AHSS"2,9R.;^Q^#_^@[KG_@FA_P#DJM3PYX4\/>*?
M$%GHNFZWK)N[IRJ>9I$*JH`+,Q/VKH%!/&3QP">*`.X\;Z%X4\3?"8>//#.D
M6FEW:7$8OH8Y2/*'^J:,(OR`[FC;.U25^8X)P:_PY\,-I/@.Y\9S^#(_%4EU
M<"WMK%@K&.`$AYE7#[B9`%QLW`*3G:35CQ-I_A5$\/\`PKT_7[L2V]Z!>7%O
MIT4J37DC;`7;S$(*;F&!NP"%))3C@_#OQ1\8^&/+CL=:GEM4\L"UNSYT>Q.B
M`-DHN./D*\8YX&`"3QQXVTKQ3;V<&D^$=-T!(79YC:I&6F)`"Y98U(`^;C.#
MD9Z"N@\3:3IOPEO?#^G2:?::OJSH+S59+J%9(I(2^!!$'#!1^[?+E-_(((!*
MC<\<7VEW$OP_^*/F0":>6`ZC;6Z['E>%@7:-&P6VE7C+,W_/(`XYJG^TA!,O
MCK3+AHI!`^F*B2%3M9EED+`'H2`RDCMN'K0!2^/'@VU\,^*+/4=/2.&RU.(X
MMTX$4D>U6"J``J;63`R>=W08%>45[A\6;JS3X-_#VS>WW7TMI!+%-L!V1I;J
M'7=U&2\9P.#MYZ"O#Z$K:(&[ZL*Z"\_Y)YHW_85O_P#T5:5S]:4]Y(_AJQL2
MJ^5#>7$RD#YB72$'/M^['ZTF[%1@Y)M=/\[?J9M;G@O_`)'OP]_V$[;_`-&K
M6'6YX+_Y'OP]_P!A.V_]&K6.*_@3]'^0H[HPZ***W$=!XA_Y`?A/_L%2?^EM
MU7/UT'B'_D!^$_\`L%2?^EMU7/T`%%%%`!1110`4444`%%%%`!1110`4444`
M%;GC3_D>_$/_`&$[G_T:U8==!XNF:#Q_XB=!&2=0NT^>-7&&=U/#`C.#P>H.
M",$`UA+^/'TE^<1]#GZ***W$%%%20S-`Y=!&249/GC5QAE*GA@1G!X/4'!&"
M`:`-CQ9_R&+?_L&:?_Z20UAUN>+/^0Q;_P#8,T__`-)(:PZPPO\``AZ+\ARW
M"BBI()FMKB*=!&7C<.HDC5U)!SRK`AA[$$'O6XB.N@\0_P#(#\)_]@J3_P!+
M;JN?KH/$/_(#\)_]@J3_`-+;J@#GZ***`+\/_(OWG_7U!_Z!+5"K\/\`R+]Y
M_P!?4'_H$M4*SA\4O7]$7/:/I^K"N@\&_P#(<N?^P5J7_I%-7/UT'@W_`)#E
MS_V"M2_](IJT(.?HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BB
MB@`HHHH`****`-#0]9O/#VN66KV#[+JTE65,D@-CJK8()4C((SR"17H&OZE\
M.O'7VO7)YK[PMK;?O)[:.W^UPW3?/G9MVXD;Y,LQ1<GH22U>7T4`=1?>)[.S
MT?5-`\-6<]MI.H2QO<37THEN9UC8F,':%1%R0V`"V<_.1Q7+T44`>P>$?B%X
M6O/APOP^\5I?:?8\_P#$QM"'S^^:;E=I*\A5X#YR?N]:P]3^),,'A/1/">A6
M<DFDZ9<+<RR:C@F_8-YA22)#M$6]F^0LV0$Y!!SYW10![YXF^)WPWU77O#_B
MIM)U+4-4MG"-"TA@-JB2;UD(!*NX.2JAL$,V\C"@3V'CCX7W/Q/U#Q;<7NI6
MMY$\9@N)D9HYL120,$C1"0FWRVRY#$D8"@$-\^44`=Q\6M6T;7OB!=:QH>I?
M;K6\BB=CY#Q>4ZJ(RGS@$\(&SC^+':N\U_QKX`/Q#;QQI&J:D-3L$!-NEK\F
MJ,8]@".X/E`+\KEE&0,H-W)\+HH`T-<UBX\0:Y>ZO=I!'<7DK2R+!$(T!/H!
M_,Y)ZDDDDU["&WN-1MH;RZ^R6LDJ)-<>69/*0D!GVCEL#)P.N*KT4`>^:SJG
MPMU7X9:9X-B\826HT]TF2Y73KAP\H#;V9"N<,9'.`PP2.<#!\3T/6;SP]KEE
MJ]@^RZM)5E3)(#8ZJV""5(R",\@D5GT4`>P?\)_X'O/%_P#PG][8:J-=CY_L
MEO*EMWE$>R)UE(!55"`G*[@[J5!"G/G?C#Q+-XP\67^O3V\=N]VZD0H20BJH
M11D]3M49/&3G@=*PZ*`.P^&FHV=GXO%GJFH?8=)U6TGTZ^FX&(Y8R!\Q!V_.
M$.[H,<\9KT31/$^D:#\/+[X<_$?3M2T]X4F:'RH"#,GF;UV-DAG\W?M;'ED*
M,D\Y\+KM++XBW/\`PC]EH&O:/INO:9:.!$;Q7%Q#%E28XIE8%!\H`.#QQRH"
MT`>@:'\4_!<?A7Q/X632Y-`TN>WN%L)(D:XDEWIM/F`G)E)Y&6VXPI8;06YN
M-]'USPO)&8+[2O!.@_:)(W>9!<:K?2']TC,%V^9LQT1_+0')P01S\6O^"8/M
MSIX&GGDGR;=;O6I&CMCS@`1HC,O(X9B2%'(.2<?7_$VH^(Y8?M9@AM;?>+6R
MM(5A@ME9BQ"(HP,D\DY8X&2<4`8]>^?#/7_A;X.\-$W6NR'6M0MPM[.+:X1X
M0PR8HW1<J%/\2G)(W9X4+X'10!]+^'O$WPK\/7\,7@8P?VOJ-W:V>)(;IBT;
MSHK@-(/E^4LW4`E5R#@"O,+";X2ZAX7MGU6UUS3-7LXD2X2PD$GVYR0"ZF3<
MJXQN(.S&X@;L"N7\"?\`)0_#7_85M?\`T:M<_0!TGB_Q6OB:XL8K/38]*TG3
M[<6]GI\4K2+$,Y9B3C<[,<EL`G`SDC)ZR#QCX3\1^$-!T[QE_:HO/#WRP"T1
M&CO(#)$#$0"I5O+7;G(P%+;F8A:\OHH`['XD^,M1\9>)1=WCM';)#&UK:!LI
M;JZ*Q`X&22>6QDX'0``<=5_6/^/V/_KUM_\`T2E4*BFVX)OL745IM(*LR?\`
M(+@_Z[2?^@I5:K,G_(+@_P"NTG_H*4Y;K^NAI1^"IZ?^W1*U;G@O_D>_#W_8
M3MO_`$:M8YF9K=("(]B.S@B-0V6`!RV,D?*,`G`YQC)SL>"_^1[\/?\`83MO
M_1JUEBOX$_1_D8QW1AT445N(Z#Q#_P`@/PG_`-@J3_TMNJY^ND\1S,WAOPA`
M1'L33)7!$:ALM>7`.6QDCY1@$X'.,9.>;H`****`"BI#,S6Z0$1[$=G!$:AL
ML`#EL9(^48!.!SC&3F.@`HHHH`**D$S+;O`!'L=U<DQJ6RH(&&QD#YCD`X/&
M<X&(Z`"BBB@`HHHH`*W/&G_(]^(?^PG<_P#HUJPZW/&G_(]^(?\`L)W/_HUJ
MPE_'CZ2_.(^AAT445N(****`-SQ9_P`ABW_[!FG_`/I)#6'6YXL_Y#%O_P!@
MS3__`$DAK#K#"_P(>B_(<MPHHHK<05T'B'_D!^$_^P5)_P"EMU7/UT'B'_D!
M^$_^P5)_Z6W5`'/T444`7X?^1?O/^OJ#_P!`EJA5^'_D7[S_`*^H/_0):H5G
M#XI>OZ(N>T?3]6%=!X-_Y#ES_P!@K4O_`$BFKGZZ#P;_`,ARY_[!6I?^D4U:
M$'/T444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M=!X$_P"2A^&O^PK:_P#HU:Y^N@\"?\E#\-?]A6U_]&K7/T`%%%%`%_6/^/V/
M_KUM_P#T2E4*OZQ_Q^Q_]>MO_P"B4JA6=+^''T1=3XWZA5F3_D%P?]=I/_04
MJM5F3_D%P?\`7:3_`-!2JENOZZ&E'X*GI_[=$K5N>"_^1[\/?]A.V_\`1JUA
MUN>"_P#D>_#W_83MO_1JUEBOX$_1_D8QW1AT445N(Z#Q#_R`_"?_`&"I/_2V
MZKGZZ#Q#_P`@/PG_`-@J3_TMNJY^@`HHHH`****`"BBB@`HHHH`****`"BBI
M(9F@<N@C)*,GSQJXPRE3PP(S@\'J#@C!`-`$=;GC3_D>_$/_`&$[G_T:U8=;
MGC3_`)'OQ#_V$[G_`-&M6$OX\?27YQ'T,.BBI(9F@<N@C)*,GSQJXPRE3PP(
MS@\'J#@C!`-;B(Z***`-SQ9_R&+?_L&:?_Z20UAUN>+/^0Q;_P#8,T__`-)(
M:QX9F@<N@C)*,GSQJXPRE3PP(S@\'J#@C!`-887^!#T7Y#EN1T445N(*Z#Q#
M_P`@/PG_`-@J3_TMNJY^N@\0_P#(#\)_]@J3_P!+;J@#GZ***`+\/_(OWG_7
MU!_Z!+5"K\/_`"+]Y_U]0?\`H$M4*SA\4O7]$7/:/I^K"N@\&_\`(<N?^P5J
M7_I%-7/UT'@W_D.7/_8*U+_TBFK0@Y^BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@#H/`G_)0_#7_85M?_`$:M<_70>!/^2A^&
MO^PK:_\`HU:Y^@`HHHH`OZQ_Q^Q_]>MO_P"B4JA5_6/^/V/_`*];?_T2E4*S
MI?PX^B+J?&_4*LR?\@N#_KM)_P"@I5:K,G_(+@_Z[2?^@I52W7]=#2C\%3T_
M]NB5JW/!?_(]^'O^PG;?^C5K#K<\%_\`(]^'O^PG;?\`HU:RQ7\"?H_R,8[H
MPZ*D,S-;I`1'L1V<$1J&RP`.6QDCY1@$X'.,9.8ZW$=!XA_Y`?A/_L%2?^EM
MU7/UT'B'_D!^$_\`L%2?^EMU7/T`%%2&9FMT@(CV([."(U#98`'+8R1\HP"<
M#G&,G,=`!1110`45(9F:W2`B/8CLX(C4-E@`<MC)'RC`)P.<8R<QT`%%%%`!
M14@F9;=X`(]CNKDF-2V5!`PV,@?,<@'!XSG`P4`1T444`%;GC3_D>_$/_83N
M?_1K5AUN>-/^1[\0_P#83N?_`$:U82_CQ])?G$?0PZ***W$%%%%`&YXL_P"0
MQ;_]@S3_`/TDAK#K<\6?\ABW_P"P9I__`*20UAUAA?X$/1?D.6X4445N(*Z#
MQ#_R`_"?_8*D_P#2VZKGZZ#Q#_R`_"?_`&"I/_2VZH`Y^BBB@"_#_P`B_>?]
M?4'_`*!+5"K\/_(OWG_7U!_Z!+5"LX?%+U_1%SVCZ?JPKH/!O_(<N?\`L%:E
M_P"D4U<_70>#?^0Y<_\`8*U+_P!(IJT(.?HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`Z#P)_R4/PU_V%;7_T:M<_70>!/^2A
M^&O^PK:_^C5KGZ`"BBB@"_K'_'['_P!>MO\`^B4JA5_6/^/V/_KUM_\`T2E4
M*SI?PX^B+J?&_4*LR?\`(+@_Z[2?^@I5:K,G_(+@_P"NTG_H*54MU_70TH_!
M4]/_`&Z)6K<\%_\`(]^'O^PG;?\`HU:PZW/!?_(]^'O^PG;?^C5K+%?P)^C_
M`",8[HPZ***W$=!XA_Y`?A/_`+!4G_I;=5S]=!XA_P"0'X3_`.P5)_Z6W5<_
M0`4444`%%%%`!1110`4444`%%%%`!1110`5N>-/^1[\0_P#83N?_`$:U%%82
M_CQ])?G$?0PZ***W$%%%%`&YXL_Y#%O_`-@S3_\`TDAK#HHK#"_P(>B_(<MP
MHHHK<05T'B'_`)`?A/\`[!4G_I;=444`<_1110!?A_Y%^\_Z^H/_`$"6J%%%
M9P^*7K^B+GM'T_5A70>#?^0Y<_\`8*U+_P!(IJ**T(.?HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`Z#P)_R4/PU_V%;7_P!&
MK7/T44`%%%%`%_6/^/V/_KUM_P#T2E4***SI?PX^B+J?&_4*LR?\@N#_`*[2
M?^@I1152W7]=#2C\%3T_]NB5JW/!?_(]^'O^PG;?^C5HHK+%?P)^C_(QCNC#
MHHHK<1T'B'_D!^$_^P5)_P"EMU7/T44`%%%%`!1110`4444`%%%%`!1110!_
"_]DK
`


#End
