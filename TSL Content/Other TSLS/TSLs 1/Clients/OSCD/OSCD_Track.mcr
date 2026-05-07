#Version 8
#BeginDescription
Last modified by: Alberto Jena (aj@hsb-cad.com)
23.10.2009  -  version 1.3



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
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
* date: 30.06.2008
* version 1.1: Set the Beam Type of the Track in _kSpline
*
* date: 23.10.2009
* version 1.3: Add 2 extra track spacing for 165 and 125 width walls
*
*/

Unit (1, "mm");

int nInt=0;
int nDouble=0;
int nString=0;

PropString sDimStyle(nString,_DimStyles,T("Dimstyle"));nString++;
//PropDouble dCutFromBottom (nDouble, U(50), T("Cut From Bottom"));nDouble++;
//PropDouble dOpHeight (nDouble, U(2100), T("Opening Stand. Height"));nDouble++;
//PropDouble dDrillOffset (nDouble, U(83.4), T("Offset First Drill from Op."));nDouble++;
PropDouble dOffset (nDouble, U(1000), T("Center Spacing"));nDouble++;
PropDouble dGapSE (nDouble, U(10), T("Offset on each side"));nDouble++;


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
 			Element el = (ElementWall) ents[i];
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
	
	lstPropDouble.append(dOffset);
	lstPropDouble.append(dGapSE);
	//lstPropDouble.append(dDrillOffset);
	for (int i=0; i<_Element.length(); i++)
	{
		lstEnts.setLength(0);
		lstEnts.append(_Element[i]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,	lstPropInt, lstPropDouble,lstPropString);
	}		
	eraseInstance();
	return;
}//End On Insert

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

if (_Map.hasEntity("bm"))
{
	for (int i=0; i<_Map.length(); i++)
	{
		Entity ent=_Map.getEntity(i);
		if (ent.bIsValid())
			ent.dbErase();
		
		
	}
}


CoordSys cs=el.coordSys();
Vector3d vX=cs.vecX();
Vector3d vY=cs.vecY();
Vector3d vZ=cs.vecZ();
_Pt0=cs.ptOrg();

//Find the length of the element
Line lnX (_Pt0, vX);
PLine plOutlineWall=el.plOutlineWall();
Point3d ptAllVertex[]=plOutlineWall.vertexPoints(TRUE);
ptAllVertex=lnX.projectPoints(ptAllVertex);
ptAllVertex=lnX.orderPoints(ptAllVertex);
double dElLength=abs(vX.dotProduct(ptAllVertex[0]-ptAllVertex[ptAllVertex.length()-1]));

//Find the height of the element
Line lnY(_Pt0, vY);
PLine plEnvelope=el.plEnvelope();
plEnvelope.vis(1);
Point3d ptAllVertexEnv[]=plEnvelope.vertexPoints(TRUE);
ptAllVertexEnv=lnY.projectPoints(ptAllVertexEnv);
ptAllVertexEnv=lnY.orderPoints(ptAllVertexEnv);
double dElHeight=abs(vY.dotProduct(ptAllVertexEnv[0]-ptAllVertexEnv[ptAllVertexEnv.length()-1]));


Beam bmAll[]=el.beam();
if (bmAll.length()<1)
	return;

Beam bmVer[]=vX.filterBeamsPerpendicularSort(bmAll);
if (bmVer.length()<1)
	return;

double dElWidth=bmVer[0].dD(vZ);

String sProfileName;
if (dElWidth > 175)
	sProfileName="Track Spacer 2 PM";
else if (dElWidth <=175 && dElWidth > 140)
	sProfileName="Track Spacer 150";
else if (dElWidth <=140 && dElWidth > 100)
	sProfileName="Track Spacer 165mm";
else if (dElWidth <=100)
	sProfileName="Track Spacer 125mm";


Point3d ptCenBm=bmVer[0].ptCen();
Line lnXBm(ptCenBm, vY);

Point3d ptAllBlocks[0];
Point3d ptStart=lnXBm.closestPointTo(lnX);
Point3d ptEnd=Line(bmVer[bmVer.length()-1].ptCen(), vY).closestPointTo(lnX);

LineSeg ls (ptStart, ptEnd);
Display dp(3);
dp.draw(ls);

ptAllBlocks.append(ptStart);

for (int i=1; i<100; i++)
{
	Point3d ptAux=ptStart+vX*(i*dOffset);
	if (abs(vX.dotProduct(_Pt0-ptAux))<(dElLength-U(20)))
		ptAllBlocks.append(ptAux);
	else
		break;
}

ptAllBlocks.append(ptEnd);

for (int i=0; i<ptAllBlocks.length(); i++)
{
	Beam bm;
	bm.dbCreate(ptAllBlocks[i], vX, -vZ, vY, U(30), U(190), U(20), 0, 0, 0);
	bm.setExtrProfile(sProfileName);
	bm.assignToElementGroup(el, TRUE, 0, 'E');
	bm.setName("Track Spacer");
	bm.setMaterial("Cleats");
	bm.setType(_kSpline);
	bm.setColor(3);
	_Map.appendEntity("bm", bm);
}


Sheet shZone1[]=el.sheet(1);
Sheet shZone6[]=el.sheet(-1);
Point3d ptAllZ1[0];
Point3d ptAllZ6[0];

if (shZone1.length()<1 || shZone6.length()<1)
{
	return;
}

for (int i=0; i<shZone1.length(); i++)
{
	PLine pl=shZone1[i].plEnvelope();
	ptAllZ1.append(pl.vertexPoints(TRUE));
}

for (int i=0; i<shZone6.length(); i++)
{
	PLine pl=shZone6[i].plEnvelope();
	ptAllZ6.append(pl.vertexPoints(TRUE));
}

Point3d ptBottom[0];
ptBottom.append(ptAllZ1);
ptBottom=lnY.projectPoints(ptBottom);
ptBottom=lnY.orderPoints(ptBottom, U(1));

Plane plBottom(ptBottom[0], vY);

ptAllZ1=lnX.projectPoints(ptAllZ1);
ptAllZ1=lnX.orderPoints(ptAllZ1, U(1));
double dLen1= abs(vX.dotProduct(ptAllZ1[0]-ptAllZ1[ptAllZ1.length()-1]));

ptAllZ6=lnX.projectPoints(ptAllZ6);
ptAllZ6=lnX.orderPoints(ptAllZ6, U(1));
double dLen6= abs(vX.dotProduct(ptAllZ6[0]-ptAllZ6[ptAllZ6.length()-1]));

ElemZone elZ1=el.zone(1);
ElemZone elZ6=el.zone(-1);

Point3d ptCreate1=elZ1.ptOrg(); ptCreate1.vis(1);
Line ln1 (ptCreate1, vX);
ptCreate1=ln1.closestPointTo(ptAllZ1[0]);

Point3d ptCreate6=elZ6.ptOrg(); ptCreate6.vis(6);
Line ln6 (ptCreate6, vX);
ptCreate6=ln6.closestPointTo(ptAllZ6[0]);

ptCreate1=plBottom.closestPointTo(ptCreate1);
ptCreate6=plBottom.closestPointTo(ptCreate6);

Beam bmTrack1;
bmTrack1.dbCreate(ptCreate1+vX*(dGapSE), vX, -vZ, vY, dLen1-(dGapSE*2), U(30), U(30), 1, 0, 0);
bmTrack1.setExtrProfile("Track 2 PM");
bmTrack1.setName("Track");
bmTrack1.setMaterial("Track");
bmTrack1.setType(_kSpline);
bmTrack1.assignToElementGroup(el, TRUE, 0, 'E');
bmTrack1.setColor(3);
_Map.appendEntity("bm", bmTrack1);


Beam bmTrack6;
bmTrack6.dbCreate(ptCreate6+vX*(dGapSE), -vX, vZ, vY, dLen6-(dGapSE*2), U(30), U(30), -1, 0, 0);
bmTrack6.setExtrProfile("Track 2 PM");
bmTrack6.setName("Track");
bmTrack6.setMaterial("Track");
bmTrack6.setType(_kSpline);
bmTrack6.assignToElementGroup(el, TRUE, 0, 'E');
bmTrack6.setColor(3);
_Map.appendEntity("bm", bmTrack6);

assignToElementGroup(el, TRUE, 0, 'E');






#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`(<!%(#`2(``A$!`Q$!_\0`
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
MBBB@`HHHH`****`"BM[2/"&J:KB0Q_9K<@,)9@1N!Q]T=3P<@]#CK74)8>'_
M``HP#QM>W^P-\X#;3@$$#HF2`1U8`]P>>:KBH0?+'WI=E^O1?,XZV-ITWR1]
MZ79?J]E\SD+3POK5];B>"PD,9`(+LJ;@1D$!B,@CN.*J:EI=YI%PMO?1"*5D
M#A0ZM\I)`.03Z&NOU#Q5?7F4@/V6(KM(C.6/3.6_PQP<<]^8U^3=J8C#Y6*"
M*,*#PA"`LN.,'<6R/4GJ<FJHU)S^-)>A>'JU)WYTEZ?YF71116YTA1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%:VD^&]3UD;[:#;#G!FE
M.U._3N>F.`<=Z[&+PYH'AR-I-1D6\N1@HDJXSG.,1Y(Y'=LC@<COSU<5"#Y5
MJ^R_K3YG+6QE.F^1:R[+?Y]OF<IHGA74-;3SHPD-J#CSI#UYY"CJ3U]N,9S7
M8VND:!X:E1'5KS4&5=JE!(Y;Y<;5Z*2<$9YQT)[T]4\77-V98K-?(A?C>W,A
M'/?MGCIR,=?7N[/P]!9!9(!_I!):2:7YI')'.YLG.2.1T_7/G8C$M*]>7*GT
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
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`203S6THEMY9(I`"`\;%2,C!Y'L2*N'7=8.<ZK?'/7_2']
M_?W/YFL^B@#H8_'/B6-$1=5D(4`#<B,>,=21D]!U]_4UG:EK>I:NX:_O))L!
M1@X`^7..!@9&YN>O)K/HJ(TX1=TB(TH1=XQ284445984444`%%%%`!1110`4
M444`%%%%`!1110!ZU\.6>]\'7=M.SO"DSQHH)&%*AB`0/5CZ]>GKDVUE/=3B
M*-#G.&8@X3Z^E9/@GQ;;^&4O4NX[B5)BA1(@"`0&R>2,9RO^1SV4/CKPM<0*
MTDT]LQ+?(T3%AD]3@$<_>Z]<^O/B8BC7C6G*,+IM6^Y7NKWZ=CYS%4,1"O4E
M"%U)IJUK;).ZO?IV%M=`MXT!N299.X!PH_KZ_P"%:R(%"I&H`Z!5%5+7Q+X8
MO4<Q:K'$5(SYQ,?')XW8SW'?H/7G@_$7B8W4TMN)_-BB=E18.$89;#,V3D\(
M0!D$'@@YSQQP.(KSM/1+R?X;(X89=BL3-JH[)>37W:),["[\1VD)9;53>.@W
M2",X1%X^9GQ@#GKR/7%<IJ_BUW1H))Q-(H*^7:$K%DYSO?J_]W:ORD<AO7D[
MF^FN=RDB.%FW"%,A!R<?7&X@$Y.#UJM7LX;`4J&J5V?083+*&'U2N^Y<O=3N
M;T%'81P;@RP1#;&",@''<@'&XY/J35.BBNX]$****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
G`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`__9
`






#End
