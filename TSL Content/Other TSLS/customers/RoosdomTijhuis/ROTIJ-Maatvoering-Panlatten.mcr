#Version 7
#BeginDescription


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
/*
*  COPYRIGHT
*  ---------
*  Copyright (C) 2005 by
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
*
* REVISION HISTORY
* ----------------
*
* Revised: Anno Sportel 050419
* Change:  First revision
*
* Revised: Anno Sportel 050512
* Change: Add beamcode
*
*/


Unit(1,"mm"); // script uses mm
double dEps = U(0.1);

String arSRefBmCode[] = {
  "GP",
  "G"
};

//Used to set the distance to the element.
PropDouble dDimOff(0,U(300),T("Distance dimension line to element"));
PropDouble dTextOff(1,U(100),T("Distance text"));

//Used to set the side of the text.
String sArDeltaOnTop[]={T("Above"),T("Below")};
int nArDeltaOnTop[]={TRUE,FALSE};
PropString sDeltaOnTop(2,sArDeltaOnTop,T("Side of delta dimensioning"),0);
int nDeltaOnTop = nArDeltaOnTop[sArDeltaOnTop.find(sDeltaOnTop,0)];
 
String sArTextSide[]={T("Left"),T("Right")};
int nArTextSide[]={1,-1};
PropString sTextSide(3,sArTextSide,T("Side of dimensioning text"),0);
int nTextSide = nArTextSide[sArTextSide.find(sTextSide,0)];

String sArStartDim[]={T("Left"),T("Right")};
int nArStartDim[]={1,-1};
PropString sStartDim(4,sArStartDim,T("Start dimensionsing"));
int nStartDim = nArStartDim[sArStartDim.find(sStartDim,0)];

String arSAlignment[] = {T("Left"), T("Right")};
int arNAlignment[] = {0,1};
PropString sAlignment(5, arSAlignment, T("Alignment"));
int nAlignment = arNAlignment[arSAlignment.find(sAlignment,0)];

//Used to set the dimension style
String sArDimStyle[] =	{	T("Delta perpendicular"),
							T("Delta parallel"),
							T("Cummulative perpendicular"),
							T("Cummalative parallel"),
							T("Both perpendicular"),
							T("Both parallel"),
							T("Delta parallel, Cummalative perpendicular"),
							T("Delta perpendicular, Cummalative parallel")
						};
PropString sDimStyle(6,sArDimStyle,T("Dimension style"));
int nArDimStyleDelta[] = {_kDimPerp, _kDimPar,_kDimNone,_kDimNone,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nArDimStyleCum[] = {_kDimNone,_kDimNone,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int nDimStyleDelta = nArDimStyleDelta[sArDimStyle.find(sDimStyle,0)];
int nDimStyleCum = nArDimStyleCum[sArDimStyle.find(sDimStyle,0)];

//Used to set the dimensioning side. Which side of the entity's in the element is dimensioned.
String sArSide[]={T("Left"),T("Center"),T("Right"), T("Left & Right")};
int nArSide[]={_kLeft, _kCenter, _kRight, _kLeftAndRight};
PropString sSide(7,sArSide,T("Dimensioning side"));
int nSide = nArSide[sArSide.find(sSide,0)];

//Used to set the dimensioning layout.
PropString sDimLayout(8,_DimStyles,"Dimension layout");

if (_bOnInsert) {
  Viewport vp = getViewport(T("Select a viewport.")); // select viewport
  _Viewport.append(vp);

  showDialogOnce();
  return;
}

// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
CoordSys csEl = el.coordSys();

Display dp(-1);
dp.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Set vectors
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();
//Vectors are set.
Vector3d vxps = vx; vxps.transformBy(ms2ps);
Vector3d vyps = vy; vyps.transformBy(ms2ps);
Vector3d vzps = vz; vzps.transformBy(ms2ps);

//Calculate reference point in vy direction.
Beam arBm[] = el.beam();
Point3d ptMaxY, ptMinY;
double dMaxY, dMinY;
int nYSet = FALSE;

Point3d arPt[0];
for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
  if( arSRefBmCode.find(bm.name("beamcode").token(0)) != -1){
    if(vz.dotProduct(bm.ptCen() - el.ptOrg()) > 0) continue;
    arPt.append(Body(bm.realBody()).allVertices());Display dpT(3);dpT.draw(Body(bm.realBody()));
  }
}
for(int i=0;i<arPt.length();i++){
  Point3d pt = arPt[i];
  double dDistY = vy.dotProduct(pt - el.ptOrg());
  if( !nYSet ){
    nYSet = TRUE;
    dMaxY = dDistY;
    dMinY = dDistY;
  }
  else{
    if( (dDistY - dMaxY) > dEps ){
      dMaxY = dDistY;
    }
    else if( (dMinY - dDistY) > dEps ){
      dMinY = dDistY;
    }
  }
}

//Calculate extreme points in vz direction.
GenBeam arGBm[] = el.genBeam();
Point3d ptMaxZ, ptMinZ;
double dMaxZ, dMinZ;
int nZSet = FALSE;

Point3d arPtExtr[0];
for(int i=0;i<arGBm.length();i++){
  GenBeam gBm = arGBm[i];
  arPtExtr.append(Body(gBm.realBody()).allVertices());
}
for(int i=0;i<arPtExtr.length();i++){
  Point3d pt = arPtExtr[i];
  double dDistZ = vz.dotProduct(pt - el.ptOrg());
  if( !nZSet ){
    nZSet = TRUE;
    dMaxZ = dDistZ;
    dMinZ = dDistZ;
  }
  else{
    if( (dDistZ - dMaxZ) > dEps ){
      dMaxZ = dDistZ;
    }
    else if( (dMinZ - dDistZ) > dEps ){
      dMinZ = dDistZ;
    }
  }
}

ptMaxY = el.ptOrg() + vy * dMaxY + vz * dMaxZ;
ptMinY = el.ptOrg() + vy * dMinY + vz * dMaxZ;
ptMaxZ = el.ptOrg() + vz * dMaxZ + vy * dMinY;
ptMinZ = el.ptOrg() + vz * dMinZ + vy * dMinY;
//extreme points calculated

Point3d ptInsert;
if(nAlignment == 0){
  ptInsert = el.ptOrg() + vy * dMinY + vz * (dMaxZ + dDimOff);
}
else{
  ptInsert = el.ptOrg() + vy * dMinY + vz * (dMinZ - dDimOff);
}

Point3d arPtDim[0];
arPtDim.append(ptMinY);

Sheet arSh[] = el.sheet();
Sheet arSh05[0];
for(int i=0;i<arSh.length();i++){
  Sheet sh = arSh[i];
  if( sh.myZoneIndex() == 5 )arSh05.append(sh);
}

Line lnSort(ptInsert, vy*nStartDim);
Vector3d vDimX = vy;
Vector3d vHeadUp = vz;

arPtDim = lnSort.orderPoints(arPtDim);
arPtDim = lnSort.projectPoints(arPtDim);

DimLine dimLine(ptInsert, vDimX, vHeadUp);
arPtDim.append(dimLine.collectDimPoints(arSh05, nSide));
Dim dim(dimLine, arPtDim,"<>","{<>}",nDimStyleDelta,nDimStyleCum);
dim.setReadDirection(vy+vz);
dim.transformBy(ms2ps);
dim.setDeltaOnTop(nDeltaOnTop);

dp.draw(dim);

Point3d ptText;
if( nTextSide == -1 ){
  ptText = ptInsert - vy * nTextSide * (dTextOff + dMaxY);
}
else{
  ptText = ptInsert - vy * nTextSide * dTextOff;
}
ptText.transformBy(ms2ps);
dp.draw("Panlatten", ptText, vyps, vzps, -nTextSide, 0);

if(_bOnDebug){
  GenBeam arGBm[] = el.genBeam();
  Display dpDebug(-1);
  for(int i=0;i<arGBm.length();i++){
    GenBeam gBm = arGBm[i];
    if(gBm.myZoneIndex() != 0)continue;
    dpDebug.color(gBm.color());
    Body bd(gBm.realBody());
    bd.transformBy(ms2ps);
    dpDebug.draw( bd );
  }
}




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#_VP!#``,"`@,"`@,#`P,$`P,$!0@%!00$
M!0H'!P8(#`H,#`L*"PL-#A(0#0X1#@L+$!80$1,4%145#`\7&!84&!(4%13_
MVP!#`0,$!`4$!0D%!0D4#0L-%!04%!04%!04%!04%!04%!04%!04%!04%!04
M%!04%!04%!04%!04%!04%!04%!04%!3_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#]4Z***`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHKPGXJ_&WQQ8^/K_P`)_#+P
MIIGBG4/#^G1:QK[:K?M:JL4GF>3:P;58F>012,&8;%`7.=W'H8'`5LPJ.E1M
MHKMR:BDM%=MM):M)7W;2ZD2FH*[/=J*^>?B'^V!I/A_X#Z9X^\,:1+XHU75]
M&?6K+0XY-KQ6T:!KF:=P"(XX<[68]7VH/F85#\;OCQ\4?AIX>NO%NC>`M!U3
MP59Z-'JEUJ6H:[]FE1BA9XUCV$L?NJO=BP`KUJ/#F95I0@X*#G*45S2C&\HM
M)KWFM;NR[NZ5[.T.M!:GT97-_$?QQHGPW\"ZWXF\1WPTS0]-MFFNKMD9Q$G3
M.U`6/)'0'K3_`(?:YJ?B?P+X>UC6=+.B:M?V$%U=Z:6W&UE=`S1Y[[22/PK#
M^/GA(^//@?\`$#PXHR^JZ!?6:=?O/`ZKT!/4CH*^=JTY4IRIRW3:TUV\UHS5
M.ZN,^`?CS0OB5\'?">O^&]135=)FL(X4NXT=%9XAY4@PX!X=&&<=J]`KQ_\`
M9`\)-X'_`&6_A7HTL+V]Q!X=LY)XI-P9)9(A)("&P1\[MP>G2O8*S&%%%%`!
M1110`4444`<W\0B1X7EP<?Z3:_\`I1'7';C[UU_Q!8'PO+@@_P"DVO\`Z41U
MQ]?E_%+_`-KA_A7YL^GRS^`_7]$+N/O1N/O245\;=GK"[C[UY!\;'8>-OAYA
MB`;T\9_Z>;.O7J\@^-O_`".WP\_Z_3_Z4V=?HGA]KQ+A?^XG_IN9Y6:?[G/Y
M?FCZUHHHK[X^7"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HKE/B3\0]
M-^&?AB?6-1+/@^7!`@^::0@[5'ITY/85Y#\+?VI8;[^T+;QQY>DW*!KFVG2)
ME1XR,B/')W8^Z?XA[]?+KYGA,-7CAZL[2?W+U?2_0]K#9-CL9AI8NA3<HQ=M
M-WZ+K;KV/HFBOFOP?^U>VH>.9H]<M!IWA:]?R["Y9"&A(.,R-T(/?'W21VKZ
M0CD2:-9(V5T895E.01Z@U>"S##X^+EAY7L[/O_PSZ&>8Y7B\KG&&*C;F5UV\
MU?NMFB2BBBO1/)"BBB@`HHHH`****`"BBB@`KYA_:O\`ALOBSQ#8RZ#X<\>3
M^-+_`$R6SAU;PAJ?]GV,B(6,=OJ4QD7$(>4OP"^-^WT/T]17K97F-3*L5'%4
ME=J^EVD_6S3:\NIG."G'E9\+^.?V`4\/?`+4SH_BWQFWBJQ\'_V>^BZ#J)2P
MU.>*%V\HP;"SQR3/(=F[G>>`37H&L_"GQ%X@;X,_"5DUV_\`!6C0P^(/$VN:
MRQE-VUNP:VL'D*[9"9L,R8&$B6OJBBOHI\89E7C'ZS)3E%RE%O=2E'E35NL=
MX]G9]$9+#P6V@5YU\9+;P[X3^&WC7Q9>:18O+IND7FH23R01EF,<+-DEN"?E
M[UZ+7%_&?X>6_P`6OA3XJ\&WFH76EV>MZ?+93W5CM\Y(W&&"[@1R,@Y'0FOA
MSI.._9ACT/QU\`?AEXK;2].DU"]T&PNI;B.WC!%P(4WG*C`(<-TZ$>U>RUY;
M^S!\-;3X0_`/P3X5L-0O-3L[+3T>*XORAEQ*3+L.Q5&%,A4<9P!G)YKU*@`H
MHHH`****`"JFK_\`(*O?^N+_`/H)JW45Q`MS;RPOG9(I1L'G!&*B:<HM(SJ1
M<H.*ZH\)T:)(K2\V(J9CML[0!G_2H:Z6KVN^"+/PQH5Q<6]S<SNTEK%B<K@#
M[1$?X5'H*HU^-9IAJF$E3I559\OZL[.$,'5P&6>PK*SYG^@4445XA]J%>0?&
MW_D=OAY_U^G_`-*;.O7Z\@^-O_([?#S_`*_3_P"E-G7Z+X>_\E-A?^XG_IN9
MY6:?[G/Y?FCZUHHHK[X^7"BBB@`HHHH`***0_7!H`6BO,?&WQK@TKQ'%X5\+
M:>_BSQ6[8FM;1LPV"_W[F0<1^RGDUZ%I+WK:=;_VDL4=^4'G+`28PW?;GG%`
M%RBBB@`HHHH`****`/SW_;$^)]WX`_;L^%L%WJB6_A&_TB&WUJSOF+V;VK7,
MQD9D/`8;%(8#(*CMP;GP^^.FE_MU?'?5_#^D>$[G3_"&BVB26WB:$JD^P.05
MGC;C;+TC"Y9-I)!!(7GOVS8TE_X*-_`..15>-UT]65AD,#>S`@CTJ#]J;]E_
MQ=^RUXY'QM^`"3:?IT1,NM:!9*7C@7.6<0C[]NW\:?P?>7`^[RU\+1Q,'"M%
M-/\`0[\-C,1@YQJ8>;C);?/1_?U&_`6WOOBI^U_\</AKJVJW)\+Z7%,NE6@(
M*:>UM<1Q0M$#T^1V#8QOSELD`U^A/@OPG:>!O#-CH=E)--;6B;5>X<N[<Y)]
MN2>!P*_-+_@FUX\;XG_ME?%#QA):BQ?7-*N=0>W5]PC,EU`Q`/<9S7G]EKFN
M_'?XSW]KH&H>(=$\:^)/'=Q<Z+XDFUN6VTN'3;8@2PPQ%\22@X8*%S@J/440
MPM"G4]M""4K6OY+H%3&XFK2^KSFW"_-9]WNS]BJ*^%=1_;W\;):VOQ`T[PKH
M,WP@D\1+X>B\Z^;^W;O]X8FG2$':O()"$;L8^M+K/[?'C<M;>.-&\*:!/\)I
MO$J^&X4N;YAKMVWF^6TT<(.T#.2$(+8P3QS74<-C[IJE?ZSI^ES6L5[?6UG+
M=R>5;I/,J-,_]U`3\Q]A7QGJW[>VN^$_B-\1+;Q1H%GX<\/^&+2^NK#2+VTN
MEU76(H6$<<\,N/(\MY#SR2%YKQKXG?'_`,9ZM\7O@[XG^*^AZ#::1X>T^^\=
M6]GX:NVNI3;_`&?,4<P;[L@8(`0=IWY[&@+'Z?45\*-^W5\2?`T]I=>//"/A
MA-.U_P`+7WB71H=`U![B>U$$(E1+O/&'W*N5QR3@G!`CTG]L_P"-U_XATG2)
MO!'@Z&XUKP._C&T)O[C99P*K$27!QG!VXV*,_.OS=<`6/N^HYIX[>)I)9$CC
M099W(``]2:\E^#?BNX_:3_9IT36?$UFVC2>*=)<7D&F3O$45]R$Q/G<N0,@Y
MR,]>]?G[X(\$^'+7X%:]XSU"RU/QDWB#QZ_@_0]+UK7[T6ILI+I$0MM<%G4(
MQW?[)H`_5&^U[3-+"F\U&TM`TBP@SSJF9&&53D_>(Z#J:OU^5WB+5!\6?'_A
MVS\'>"M,L]9U3XK7<J(]],(=4ATFW"K+,[ES&@WD%8QCC@9-?0GPL_;7\8^,
M=1^'.AZMX=T2VUS7_%FJZ#?R6TTGV<6UDFZ2>`L<DY#)\QZI[X`%C[(GNH;;
M89I8X@[!%WL%W,>@&>I/I4M?`Z_M(']HOQ_\/-*U3P1I.L6J>/=4.D3+>7";
M+;3(U?[8`&57<[FPK94$=*]:_9,_:<\4_'KQAXMT[Q-9Z1X:GTJ-9!X8^S7<
M6K60:0A#<&4"-P4"G,?=A^(%CZ>HHHH$%07_`/QXW'_7-OY5/4%__P`>-Q_U
MS;^5`&+\.O\`DGWAC_L%VO\`Z*6NAKF_A]N_X5WX:V;?,_LJVV[NF?)7&:^$
M;W3-8\?ZEHVCZ[-\2Y/CE-XHBAU3[-<7]CI-C8+<DW#6TD;+`EM]F&48$R,2
MIZDU]/DN2K-O:.=7DC"U].9I._O-75H1M[TKZ76CN8U*GL[:'Z)45Y3\!6\8
MZ?'XQ\/>+)=0U.UT/6GM-$UO4XMD^H6!BC=&=L`2,C,\9D`&[8#R<D^K5XF+
MPWU2O*CS*5K:K9II-/[GL]4]'J:1?,KA1117&4%%%%`'-_$/_D5Y?^OFU_\`
M2B.N-KLOB'_R*\O_`%\VO_I1'7&U^7\4_P"^0_PK\V?3Y9_`?K^B"BBBOC#U
M@KR#XV_\CM\//^OT_P#I39UZ_7D'QM_Y';X>?]?I_P#2FSK]%\/?^2FPO_<3
M_P!-S/*S3_<Y_+\T?6M%%%??'RX4444`%%%>:?'O]H7P9^SAX)F\3>,]26TM
M@=EO:QX:XNI/[D:9R?<]!WH`[_5M6LM!TVXU'4;N"PL+9#+/<W,@CCB0=69C
MP!7R5+\8O&/[9'B;4/#/PIGF\/?"2W/V?5?B%'NCN;U@?G@L`P]L&7'&:\\\
M%>#?B7_P4*U6U\5?$,77A#X'"<OIWA2WD>WFU:-3E)+CDEE/3L#CBOO'P[X<
MTOPGH=EI&B:?;Z7I=E$(;:TM(Q''$@X`51Q0!Y%I*Z-\'WU+X9_#G1(T\5PZ
M)_:]M)J+$K?OO*9FF)W2/D9))[]A7A5C\6OVWX;@I=?!_P`)W0BDRWEZDL8E
M3T5O-.#[_I7?ZQXZETK_`(*/:#X:)0VVI^`9'^=<LLD=T[#:>V1NSZX%?4%S
M<):Q>9+)'%&"-SR/M`'U-`'Q_;_'3]KN*1!<_L]:#*N1N,?B6,'&>?6NUT#X
MW?'Z]UG[-J7[/T=A9'I=+XHMWQ^&VO9=8^+/@C0'V:EXQT#3Y,XVW6IPQG/X
MM6_I&LV.OV*7FG7MMJ%J_P!V>TF66-OHR\&@"73YI[BPMI;FW^RW+QJTL&\/
MY;D#*[AP<'(S[58HHH`****`/-_$GP4^''Q'^(VF>,]5T:SU?Q=X:>.*VOA<
M/YEDZ'S44JK8!!DW88?Q#M78:'XHTGQ4^JQ:;=)>_P!G7;6%WM!PDP569#GJ
M0'7/UQ7*Z]X4US2?B"OB3PO#:2_VI:?8-4M[N4Q1JR9:"ZP`2[+EHRHP6#+R
M-E9/B#X3^(KZ[O9-/\1I"UQ9)&9Y8V#O.TH:X+*A"[98T2,'[R*N%]:`,SX=
M?"'X._"[XJ>))/"/ANRT+Q/)9HVIW%L[+&([F5BD6"VU69HBP4`<`8X-9%W^
MSI\(M`TK1=&MO`%[);>$]634]-^R23!K:XG96:XCE,H+J&0;AN.-OW>E=5J_
MPFUO4?#][H\=_H:6-QJ$4[17&EF826R(!Y9R^58%5"L.55!@Y.16USX5-#<Z
M)806Z26-UJ.G>;!9VPBM;"WLB]PJ@<G#R`#D\EZ`.23]GKX(^`_C!>^*M,\!
MI<^,;5TUB>2VF:2.U>>79YPA>41HW$CY"@@*Q')`K0TO]F#X":1\:I-<M/#V
MDK\0'DDU?[.;R1FC=C\TZVQ?8AR<[@HY.1760_`S2K?49[Z;6+QKJ\\A]1EQ
M$IOI(;GSXWDRIZ'Y,#^'CWJ/P%X>B\->.]?U>4"PL+N%8$^V7`\PR+/*6)9F
M9I-P8-DX"C"J"`30!QO@?]FGX)^&E\8VL?A&'3C?17&D:@NL:HURTUGE9'V%
MYG,<1WHQ^Z1\I('%9L?[,?P3^"NH:7%H?@*Q:37X)]'NIKO49FC73W0O<-(9
M&8%=H"CIRR`$9%>BZOX)^'NI;FU#7()`DUS<'S-1C`$D\J22$_\`?`49Z+D>
M]:^LQ^!_%VJ6-_/KNG37FFC-I-!?QA[8D@LRD'C<`%(Z$#%`SS;PU^R!^S_X
M4T'Q7I>F^&=.ALK^/^SM7DDU"9W6-=LI@,K2%HU&%8JI'OQ6WXG^'OPD\-RZ
M_JDVEPW.K:;X73P]<V5G=2/<C3'&V*U6,/P7(VK@!B<<UMZCX!\$:^MO;3ZM
M:WL*W\]_-!/<13"X$HE\R$@]$;S3G`R0`"2*9I7P?TG2]7NM1TGQ#-!)=W5K
M<R./*F>3R6E.UG8'()F;`X"8&T#`H`TO`6H>%?#GAW1O!%AI[^&X+6.32['1
M;EQYBPP(,E3N8E`A4ALY^89P<UR,?P=^%>F>$]#\)V&AP6=AX;U:/4O#\-U/
M,(&U&3=+%+&^XF;YG?/+`?-QQ71ZG\%K6^MK^.SU^]L9KN.56G18V??)<&=R
M3C)4GY"O&5`!)P*#\'KC3]2BU'2M9BCN;;SI+>&[L(WA1S;Q0P`!=NU8_*_A
MP<2.`1G-`CRW]G;]F[1/@3X$\&W/C"*TUSQ_HUYJ"6U]IDTLO[Z]E)E2-#MW
M'8%W%E^4(22`":[37_V-?A!XG\(Z9X:O_"2OI.FW=Q?6B1WMQ'+#-.296$JR
M!_F)R1NQGM4>F?L]ZD]WH3ZOXACDCTJ9KU'L+?R)I)GG$K1NX/S1G9&&)RS[
M3DX)!O6OPF\66$>E+:^)8[94N9+_`%.*%Y@+N>6:-I=K$G8I19.@^](Q&V@"
M:']E'X56VEZ5IT'A&WM[+2]-O-)LX89YD$5M=9^TJ"'R6?)RY^;G@BM7X1?`
M[X?_``-2_P!/\%Z3%IES>;)KMY+J2YNI5&53?)*S.4&"%&<#G'>J$'A[XC6H
MLH$UB".6]GO);ZZ4"=+?<V82-^TD*N$"*%'&22>:[/PGHYA:\UB]L39ZSJ;!
MKE9'21XT3*QQ;UX*J,D`=W8]2:`.BHHHH`*@O_\`CQN/^N;?RJ>H+_\`X\;C
M_KFW\J`,+X?[_P#A77AOR]OF?V5;;=W3/DKC-?+'@;]F[QW\1?#_`(3O_'WB
M?Q);QWNH7TWCWP[J6LW$<5X4DE^R_9!&V(8E<1L!&R!H]N>5`KZG^'P<_#OP
MUL(#_P!E6VTL,@'R5QFOE;P3^R/KWCO2O#U_XZU+6%?5-1OIOB'H.HZK<>3K
MCHTBVCQ+&VV.-2L3*JE08]JMDJ!7W/#F*CA:%><L0J.L=>7FG\-32*NK=T^E
M54M8_$N:M'F:TO\`TOZ]+GKG[+ND:IX8B^(7A][/6;3PII7B26W\-G7))9)6
ML_)B+>5)+\[PB7S=C$G@X!.*]QKPS]EOPYJ7@N'X@^'!I>JZ3X/TKQ)+;>&8
M-6>5V%F((=PB:3YC!YOFE.HPV`3BO<Z\;/I*>8U))WORN_>\5J]7[SWGJ_>O
MJS2E\""BBBOGS4****`.;^(?_(KR_P#7S:_^E$=<;79?$/\`Y%>7_KYM?_2B
M.N-K\OXI_P!\A_A7YL^GRS^`_7]$%%%%?&'K!7D'QM_Y';X>?]?I_P#2FSKU
M^O(/C;_R.WP\_P"OT_\`I39U^B^'O_)387_N)_Z;F>5FG^YS^7YH^M:***^^
M/EPHHHH`*^1OVYOV(#^TQ_97BS0=5-CXX\/1C[!;W@\RRNE5MXC="0%);^+\
M#Q7US28H`^2/V3?VUK3X@:I_PJWXC6">"_BOI)-I+ITJ^5;WP3`#P9P,GGY!
MZ<>@^MP,?2O#_P!I?]D;P5^TOHJ_VK"^C^*K-=VE^)M/^2\LI`<J<C&Y<_PG
M\"*\I^&7[1'CG]G66W\$_M$VDZZ=;.MGIWQ+MHR^G7@.0GVM_P#EDY&T;B,$
MYW$=:`.=^(MX#_P5B^'B+.MN8O!LJ.2,[\R387VSD5]0_'?X$Z!^T+X)_P"$
M7\276IVFG_:$N-^E71MY25SP6&>.?2OC+]HO1?B]X=_;AT+XN?#/P!_PL32G
M\/+8VTL<JFW8,"2X?./X@01ZUV^G?'+]LR\E2*7X&^';;!):6;5,+@].C'I[
M4`>B>#O^"<OP%\)6IBG\&IXDD/\`RWUZX>Z?]2!^E>]^"?`OA_X=Z%'HWAK2
MX-'TN,DI;6X(4'\:^=-%\<_M;ZEM-Q\.O`=BI(!-QK$PP/H%)KTO3+OXZF6+
M^T-,\"K'_P`M/(O;LD_3,=`'KPZ4M16IF-M$;A46X*#S%C)*AL<@$\D9J6@`
MHHHH`*Y/Q5IGC/4M1C70-=TK1=."#>USIKW=PSY.<?O44+C&."<UUE%`'G?_
M``J_7;TJ=2^)/B68@G<MDEI:(P]/EAR/J#GWIW_"D-!FB,=YJ?B;40?^?KQ%
M>D_I**]"HH`\YF_9W^'-WDWGA2SU)B`-VHM)=-QTYD9C5ZU^!WP[LTV0^!_#
MZ+R,?V;$?YK7<44`<S:?##P;I^/LOA+0[;#;AY.FPKSZ\+UK3M_#6D6C%H=*
MLH6(P3';HI(_`5IT4`5/[(L1_P`N5O\`]^E_PJ!_#6D/(9&TJR:0G)8VZ$D_
M7%:5%`%*+1=/@4K%8V\()!/EQ*O/KP*G6TB4Y"D'U!-344`(JA0`,X'J<TM%
M%`!1110`4444`%07_P#QXW'_`%S;^53UP_QN^(B_"7X1^+?&3Z9-K$6AZ=+?
M2V5O(L;R1HN7PS<#"Y/X<9-`&O\`#K_DGWAC_L%VO_HI:Z&O*OV6?B5'\7OV
M?O!'BN'2[C1X+ZP5([6ZD1WVQDQ!R5XPVS<!U`(SS7JM`!1110`4444`%%%%
M`'-_$/\`Y%>7_KYM?_2B.N-KLOB'_P`BO+_U\VO_`*41UQM?E_%/^^0_PK\V
M?3Y9_`?K^B"BBBOC#U@KR#XV_P#([?#S_K]/_I39UZ_7E7QAT;4M6\7>")-.
ML9;TVL[RR^6.$`GM6RQ[#Y3SVK[K@C%T,#G^'Q.)FH0BIW;T2_=S_-Z);MZ+
M4\[,*<ZN&E""NW;\T?5=%<7I_CF_N=5LK6?3;6.*YF\HR17;.R_*S`X,8S]W
M'7O7:5]YA<90QL'4P\KI.VS6OS/F:M&=!\M1684445VF(4444`1RQ+*H#9Z@
M\''-97B_PEI'COP[?>']?TRVUC1-0C,%W9W:[HY$/8C'KCTQUK9HH`\.^$'P
M`UGX":Y#I'A+Q1+<_#`I(R>'=8!GFTZ0D%1;39SY6=WR-TXQFO;^=W;%.HH`
M2EHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*^6?VG
MOC1?:;\3M,^'UGKOB;PSID6BOKNLZCX/T5]2U)HVE,4,2$12+`GR2N\I7/RH
M`>37U-7BWQ8^%GCF7XA6OC[X8ZSHNG>)'TS^Q-1LO$4$LEE=VPE,D4G[I@RR
M1,\I'4,)"#CK7TW#U7"4<=SXNUN67+S?#S6TO>,TNMFXM)V>FZQJJ3C[IY;I
M_B#Q/\>_%=AX9\"_%C4M(\+Z)X,L=9MO$-E!$][K%[.TL<4MUYD9`C7[.Q>$
M*I9G(.,`+YE8_M-^)OB?X>OM;USXKI\'KS2/"-CJVEV:QV@AUJ]=;A9YRLR,
MTL1DB\L0H<@X/7&?5_#?[)/C3X&Q:7<?"3Q5I":G/HQT?77\2VLCQ7#^=),M
MY`L9^1T>>;$1RA4J"<C=3_%G[)7B6[\">%OAIH=QX-_X0S3]#_LN?Q!K6DO=
MZY:S.6^TS6A+;$,H8XY&PYQNXQ^E4L=D%.HX1G"5.\>23A%3BE=U923IM2<V
ME9-/W6^51:Y3B<:K5[._]6Z]#WKX,>-;KXD?"/P7XKO8$MKS6M'M=0GAB.42
M22)78+GMDFJ?Q<DT;Q9\._&7A:[G8'4M*N["1/*;CS(64\[2/XNO-=/X-\*:
M?X$\):+X<TF-HM,TBSBL;9';<1'&@1<GN<`5R_[0?BP^`_@1\0_$2G#Z9X?O
MKM,@GYD@<KT(/7'<5^,XN5*>(J2H*T')\J[*^B^X]&-TE?<P?V:DTWP)\!_A
MKX4:<"\L-`L+214B;:9O(3><A0#EB3GOG->OUXW^QOXL/C;]E;X5:NTC32R>
M'K.&9WSEI(HQ$Y.2?XD;GO7LE<I04444`%%%%`!4<TR6\3R2':B*68^@')J2
MJFK_`/()O?\`K@__`*":B;Y8MKH9U).,')=$<7XG\7Z9XA\/3PV,LCR)-:R$
M/"Z?+]HC&?F`]1617.:00;2[P0?W=M_Z50UT=?CF:XJIC)TZM2U^7IZOU._A
M/&U<PRWV]:U^9K3;IYL****\(^R"LV?_`)&.R_Z])_\`T.&M*LV?_D8[+_KT
MG_\`0X:"D:^G?\A_1?\`K\_]I25ZC7EVG?\`(?T7_K\_]I25ZC7ZCPM_N<_\
M3_)'S&9_Q8^GZL****^R/'"BBB@`HHHH`*AN+F&UB,DTBQ1CJ[G`'U/:OD?]
MO/\`;PM?V3](L](T2R@UGQOJ2EH;>9B(K6+G]X^.IZ87O7P5X:^!?[7'[;27
M'C*_US4-,T^Z&()-2O9+"WD3L(X4XV#UVF@#]K+:\@O5W6\\4Z#^*-PP_2IZ
M_%K7OV"OVL/@A9C7M#\4S:G+"#(Z:'J\\CJ%^8Y5P,]/2OJ'_@G9_P`%"+_X
MXZK/\./B3<1#QK$K-I^H+&(EOE4?/&PXQ(N,^_/>@#]!****`"BBB@`HHHH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`K`\>^$-&\?>#=7\/^
M(=.AU;1;^W:*YLK@9CE7K@_B`?PK?J"__P"/&X_ZYM_*@#B_@;X-T3P%\(_"
MFC>'=,M]'TJ/3XI4M+5=L:O(HDD('^T[LQ]R:[NN>^'7_)/O#'_8+M?_`$4M
M<9XL_:D^$G@;Q0WAW7OB%H.F:TC&.6TFNUS`V/NRD96,^SD5UX;!XG&R<,+2
ME-I7M%-NW?2^A,I1CK)V/5**IZ5JUCKVFVVHZ;>0:A87*"6"ZM95DBE0]&5E
M)!!]15RN5IQ;C)6:*"BBBD`4UE#J5(#`C!![TZB@#C_&VDV.G>&9FM+*WM6:
MXM5)AB5"1]HCXX%<S79?$/\`Y%>7_KYM?_2B.N-K\MXGC&&+@HJRY?U9])E,
M(T\.XP5E=[>B"BBBOCCV0KS?XK^,+_P;J_AF>P$3&YE>VE21-VY&D@&`<C:>
M>O:O2*\<_:#_`./WP?\`]?H_]'6]?3<-X2CC\VHX;$*\)<UU_P!NM_GJ<V)J
M2I4I3CNCU>QU&[M]9T^XNM->"UMKCS)9%G60JNQESM')^\.G;/TKUZ&:.XA2
M6)UEB=0RNAR&!Z$'TKRYQ\[=N:O:#KTGAV4JP:33'),D:C)A)ZN@[CU7\1SD
M'KX?S:&#;P];2,G>_9Z+7R_+\N+'X5UTJD-UT/1Z*BAFCN(DEBD62)P&5T.0
MP/0@U+7ZEN?,!1110`4F.<TM%`'XM?M"6B?$G_@J_9^'M?;^T-*&O6-H+>89
M00^5&Q3`[$Y_.OV@M;:*RMHK>WB2&")0D<:#"JH&``.P`K\(_P!K?Q;XA\%_
M\%&?%'B7PO;BY\1:=K4$]A;F!I1(ZQ(HRHY(XKU*]_X*%_M=++,3X-CMV$VS
MRDT"?(8]@"3Q0!^QQ&:_%SXRZ;:?"+_@K#IQ\.0QZ5:OK5A<M%;*`H,\:M+Q
MT^8LQ_&KX_X*$_M?;AGP>V,]_#LM>(Z/\1O%GQ;_`&YO"7BCQSIB:5XCO]=L
M5N+=+=X(T5`J#".2W09SDT`?T!#FEI!2T`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!4%__`,>-Q_US;^53U!?_`/'C<?\`7-OY
M4`87P^0O\._#:ABA;2K8!EZC]RO(KX-DLH?#^GGP!J_B;X93>%/!7B>VUC5?
M&_\`:2RZQ*JWAG,,UJ%9C=R/F-F#8.6&"<BOO+P!'YOPZ\-IN9=VE6PW*<$9
MA7D&OD+X>Z9\#_A?HOA*;Q1\0_#]YXC^$FHZC$\FD2":2Z-W+(B":$(9)IOG
M0GRPQ$JMSUK]'X2K^QIXAJ,IN\+1A%R?-:?+*Z3M[UH*]U>HI.,N6SXZZNU_
M7;_A_D>\_LQ:1H%EH?BO4/!GB#3=:\#:SKDVHZ/::6Y:+35>./SX`#_J\S"2
M3RP`%,A&*]HKP;]E*W@U!/B3XKTW5M"U+0?%'BF;4M/BT!V9($$$,1\Y61"D
M[&/?(A'#,3DDU[S7R^?)QS*JI2;>E[[WY5=2T5Y)Z2=E=IOJ;TO@04445X!J
M%%%%`'-_$/\`Y%>7_KYM?_2B.N-KLOB'_P`BO+_U\VO_`*41UQM?E_%/^^0_
MPK\V?3Y9_`?K^B"BBBOC#U@KR+X[6WVW6/!-OO,?FZ@J;U`)7,]N,@'@UZ[7
ME/QI_P"1D\!_]A-/_2BWK[;@I*7$.$3[O_TF1P8]VPTVNQZU>VL^FWTEI=J%
MF&65E^[*F?O+_4=0?8@F,BO1=:T6WUVS\B?*LIW13)]^)NS*?TQT()!X->>7
M=K<:9>-9WBA9U&Y64?)*O]]?TR.H)],$\&<9-++Y>UI:TW^'D_T?].,)BU77
M++XD6M"UJ3PW,=B&33Y&+2VZ#)0GJZ#U[E1UZCG[WHEO<Q7MO'/!(LL,BADD
M0Y#`]Q7E];G@9[P:C.EN,Z8-QGW?=67_`&/<_P`0Z=#USGU>'LTJ\ZP51.2Z
M/MZ^7Y'-F&%BXNM'1]?/_@G=4445^CGSH4U@Q*X;&#D\=13J*`/);W]ESX=7
M_P`:(?BG+H@/C&)=HNED(5C@`,5[G@<UZP"K>AP:^:OVAO\`@H)\*/V<=5N=
M%UN]N]4\10\'3-+A\QU;:&`=B0%ZCFO@+XD?\%-?CI^T%J]SHGPB\/S^'["4
M^4O]F6YN;[!.`6DP0GU`%`'ZP_$CXQ^"?A%I3ZCXP\2Z=H-LHS_I4P#MQV0?
M,?P%?D_X[_:<\,_%S_@I7\/?$WANUM=4\/6]U:6$4TT`0R[P-TA]P2<$^E?+
MGB3X>^-_$?[2&G>"_BKJ-]'XFOKZV@NI+^9I'3SBIY)Z?*W;O7UIJO\`P3S\
M4_"O]N/P7;>"-%U*7P!'>6UZFMR)YL<"+@RAV'&X$$8[\&@#]@J*0<4M`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5!?\`_'C<
M?]<V_E4]07__`!XW'_7-OY4`87@",3?#KPW&2RAM*MERIP1F%>AKR+X2_LGZ
M;X,T/X:IKUS'J&M>`+S4I=+O;)`BW$5RTH'GAE)9]CJ201\ZYR:]@^'7_)/O
M#'_8+M?_`$4M=#7I8;,<5@Z4Z-"?*IZNV_PSCOV<9R3[W(<(R:;_`*_JQYI\
M(OAGJG@+Q#\1M4U*\LI1XH\0MJUO:V",D=O%Y$4*[L@9D81!G(').<FO2Z**
MY\5B:F+JNM5WLEVT227X)#C%15D%%%%<I04444`<W\0_^17E_P"OFU_]*(ZX
MVNR^(?\`R*\O_7S:_P#I1'7&U^7\4_[Y#_"OS9]/EG\!^OZ(****^,/6"O*?
MC3_R,G@/_L)I_P"E%O7JU>4_&G_D9/`?_833_P!*+>ON."/^2BPG^)_^DR//
MS#_=:GH?5E9VM:+;Z[9^1/E64[HIDX>)NS*?\@C(/!K1HK](G"-2+A-73/E(
MR<6I1>IYU9^%-3NM0>SN4-M#&?WMY']V1>WE]P3WS]WWX)[ZSLX=/MH[>WC6
M*",85%Z`5/17G8'+</EZDJ*WZO?T]$=%?$U,1;GZ!1117J'*%(:6FNN[;R1@
MYX[T`?@;^W=X6U3QO^W;X[T+P]8?VAK-]?11VMI;']Y+)Y2?(H/!8]<5Z5^S
MU_P4!\8?LBRCP=XT^%MC;6EK,(+J6*P^PWZX."&;&)"/>OMW4?\`@G^VK?ML
M0?&^?Q!%-ID=PE^-->(^9YZKA<'I@5]-?$7X0>"OBYH\^F>+_#6G:]:3KL87
M4(+X]G&&7\"*`/Q*\<_&_0_CA_P4(T3XA:0PMM!GU?365]2.T1HBQJ2_I@@U
M^I?CC]O/P?X(_:<T3X-S:==75[J+Q0OJT,BF"&:091".IZC)[9KY\^.W_!''
MPMK\CZG\+?$$_A;4-Q<V&H'SK;CD!"`&7G'4FOAOP-\'?&_PM_;F\">$/&2S
M/XGBUJS9IVD,OF*<,K!N<@#O[4`?T"4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`5GZKK^F:&UN-2U*TT\W,@B@%U.L?FN>BKN(W'V%:%?
M//[77@[X?:OX7N+G7?!%GXX\>ZG8RZ1X<TQH3+=W$Q#%1%CF)$9][RC:$49+
M#`KU<KPM/&XN&'JN24M/=2;]=7%)+=MO1*YG.3C&Z/=KS7M,TV;R;O4;2UEQ
MN\N:=4;![X)]JKZGXNT+1(+*;4=:T^PBOI%BM9+FZ2-;AST6,DC<3V`S7RK\
M;O@QH6A?L_>#M'USPKH7C#XP:CING>#--U34K5;B3[6T6QIMY4DI"OG39(Z1
MY/6HM)^`W@SQ'\6/$WP\\5:;%XF\/>!_`>D:=HL.ID-]E$@N1/.G]V5_)B)D
M7!&U1G`%?3TLBR^6'>)GB)<L>:]H*[C&48\T+SU3E-6O;12ZJQBZL[VL?8]>
M:?M*Z_XA\*?L_P#Q"USPI<K9^(=+T2ZO[.5X%G`>*,R8V-P<A2.>F<X.,5G?
MLE^)=2\8?LU?#G5]8N6O-2N-&@\ZXD^](5&T,Q[DA02>YR:Z'XARZQ?>&/$E
MA<:'83:+-8W$,L\VH$%H6B8,6C\EAT)XR:^0QN%E@<55PLW=TY.+?G%M?H=$
M9<T5)=3D/V,/$?B3QA^R[\.=<\6W"7.M:AI:7+/%;K`ODLQ,`"KQQ%Y?/?J0
M,U[57D?P!.I:3\'/AUIVD:18S^'8-"T^&VO5U$[GMQ!&%DV>2.2N#CCDUZY7
M$4%%%%`!1110`445!>3_`&6TGFQN\M&?;TS@9I-J*NR9-13;,+XA_P#(KR_]
M?-K_`.E$=<;3M0\<3^)]&N;::SCM@K6LP:.4M_R\Q#&"!ZTVOR;B'$TL7B(5
M:+NN7TZON>[D.+HXW".M0=X\SZ-=%W"BBBOECZ(*\I^-/_(R>`_^PFG_`*46
M]>K5Y3\:?^1D\!_]A-/_`$HMZ^XX(_Y*+"?XG_Z3(\_,/]UJ>A]64445^EGR
M04444`%%%%`!2'_)I:0G`]:`/RX_;P_X*"?&#X"_'F_\'>&ETW3M-M8898Y)
M;<3-,&&<\^M>\?\`!//]I;XQ?M!6NN2_$GPNMEID$226&LQVAMEG8G!0`\-Q
MSD>E?%%KH,/QP_X*PW^F>)9C<V$&O3?N+S]XKQP)\D0#9&TX&!TK]H+*QM]-
MLX;6U@CM[:%0D<42A511T``Z4`5?$4E_%H.HOI2+)J2V\AMD?H9=AV`_\"Q7
MY;?L;_MD>(/$'[4">%?CGX:TNZ\8S7,MCI_B&>PCAO=-F&<P9QQ&>@QCKUK]
M6J_%[_@H1:0^&O\`@HSX<O\`3D0W5S+I4\T<8P2^]5.<=R!0!^T-%(O*BEH`
M****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KRCXD?LU^$OBAXVM_
M%FJ7GB&PUVWL/[-CN=%UNYL-L&\N4Q$Z]6.3ZX7/05ZO179A<9B,#4]KA:CA
M*UKIV=GNOF3**DK21P.@?!7PYH.H^%;_`'ZEJE[X8MKJVTRXU:_ENY(Q<,#*
M[-(26D(&P.3D*2HX-<W\9OV7O"_QLUJ+5M0U3Q!X>U(V#Z7=7'AS4#9M?VC-
MN\BXPI\Q`=Q`/]]O6O8J*ZJ6;8^A76*IUI*:ND[]&VVOFVWZN^Y+IQ:Y6M#/
MT'0[#PSH>GZ/I=M'9:;86\=K;6\0PL42*%50/0``5YY^U/K%_H/[-_Q,O-*M
M[J[U0>'[V*TALHGDF:9XF1-JI\V=S`Y'3KVKU.H+_P#X\;C_`*YM_*O+E*4Y
M.4G=LT/$/V&=6U#5_P!DCX7-JEE=:??VNC16$EO>020R#R,PJ2KC/*QJ0>A!
MR."*]VKG?AX<?#WPR2<#^R[4DG_KDM>3WG[7VAW%Y<#PQX&\>>.]*B=HAKGA
MK0C/83.K%7$4K.GF!6!!905R#@FN_!Y=BL>Y?5J;ER[O9*^UV[+76W>S[$2G
M&/Q,]ZHKC?A7\5=#^+_AI]8T07EOY%P]G>Z?J5LUM>6-R@!>&>)N4<!E..A#
M`@D&NRKEKT*N&JRHUHN,HZ-/=%)J2N@HHHK`855U.-IM-NXT!9VB=54=R0:M
M45,H\R:9,H\T7%]3Q*TT>_T_3KN6ZLI[6/;;)NE3:"WVF'C]#6O79?$/_D5Y
M?^OFU_\`2B.N-K\BSS"1P5:G1B[KE_5GK\-X&.78'V$)-I2;U\T@HHHKYL^H
M"O*?C3_R,G@/_L)I_P"E%O7JU>4_&G_D9/`?_833_P!*+>ON."/^2BPG^)_^
MDR//S#_=:GH?5E%%%?I9\D%%%%`!1110`4A&>^*6DZT`?C/^WCX`\5_LF?MB
M:?\`&;P_`)],U2^74K>=E)B6?&)(7/09'2OO+X)_\%'?@U\5_"=M?ZCXHL_"
M6KJJK=Z?JS^5Y<F.=KGAEST-?0_C?P#X=^)'ARZT#Q/H]IK>D7*E)+6[C#J0
M1C([J?<8(KX.^)__``1V^$MY<WNK:)XHU;P;9?-(\5U+'-:VX]BX#8'^TQ^M
M`'T1\1_V_?@=\.-(>\F\=:;J\Q1FBM=*E$[R$`D#*\#)XZ]Z_-G]GW3?%'_!
M0;]N&+XAZUI;V7A_3+B*]NI+4?NK>.'F"$L>K'`![]377Z#^Q!^RAX8\7'2?
M%/[0L.IW,1YL8Y8H%W>AD&Y?PS7Z>_`WX;_#_P"&O@.TL?AQ9:=:^'IP)5ET
MU@Z3MC!<OD[C^-`'H0I:**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`J"__P"/&X_ZYM_*IZ@O_P#CQN/^N;?RH`PO`$23?#GP
MW'(NY'TJV5E]085R*^)?@7\468Q^!_AQ\98O!FD)/,FA>'OB'X75[GR1*R;+
M6[6X1+B,.'"C)D&"#TK[<^'AQ\/?#.>!_9=K_P"BEKY0^"_B/X+:[X%T;X/^
M(;"Y\6Z%_:%_;Z9XF\0>'S;:1J5TUU-(T5I<.S`2`NZJ006*':<D"OT'AJ48
MX+%N5*517AHHQFHI*HW-QG&46UI97C)IRM*RD<E;XHZVW_0^B_@K\(F^$^CZ
MP;_7KKQ3XCU[4&U76-9NXDB-Q<-&D>$C3B.-4C553)P!UKT:O'?V;4T#2M+\
M:>&_#=YXBN=.\.>(Y])\KQ#>?:C;,D,+&*WD+,Y@`<%0Y+`EATQ7L5?*YM[5
MXVHZTG)NVK2CI96]U:1TM9+1+1:&].W*K!1117D&@4444`<W\0_^17E_Z^;7
M_P!*(ZXVNR^(?_(KR_\`7S:_^E$=<;7Y?Q3_`+Y#_"OS9]/EG\!^OZ(****^
M,/6"O*?C3_R,G@/_`+":?^E%O7JU>4_&G_D9/`?_`&$T_P#2BWK[C@C_`)*+
M"?XG_P"DR//S#_=:GH?5E%%%?I9\D%%%%`!1110`4444`(3@=,U^.?[=WQ[\
M>_M3_M%2_!#P!]H.CV-W]C^SVLF1>RKC?(Y7^`<\>U?L6X+(P'4BOQ/_`&2]
M4M/@7_P4GUB+QY*NDO-=ZC:)/=?=629B8R6[`CC=0![?HW_!$O2YO"D;ZM\1
M[X>(Y(@S^19)]G1R/N\DL0#WS7CG[,7Q2^('["7[5T7PC\5:K)/X6O;^*SN8
MKHMY"I)CR[B)2<KG(X%?M#%,LT<4D;K+$ZAA(IR"",@CZU^-'[>UW8?$[_@H
MKX7TCPXRZO=6TFG6MPMKA@9E<,5W#T&,^G(H`_9L'-+2+PHSUQ2T`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!4%_\`\>-Q_P!<
MV_E4]>9_M,:UXA\-?L^?$36?"=Z=.\1:9H=U?65R(8YMKQ1F3&R0%3D*5Y!Z
MYZT`=1\/XUF^'7AN-U#(VE6RLIZ$&%>*Y;P;\`?#7ACX,GX7W\;>)/"FVX@%
MMJ:AB+>29Y%BR,?ZO>%5A@C8I!!&:P/V+==\2^*/V6OAQK/BV^_M#6]0TI+I
MYA!'"/*<DP*%C`7`B\L9QDXR><U[9772Q=>A!TZ4W%<T9:?S1ORN^Z:YG:W<
MEQ3=V>4?L]?`R3X#Z#XBTV;Q->>+)-6UF753?:A&%N`K111(DC`GS&"PKE^-
MQR<"O5Z**>,Q=;'UY8G$2O.6[LEY;*R^Y!&*@N5!1117&4%%%%`'-_$/_D5Y
M?^OFU_\`2B.N-KKOB3YG_")7'D[!+]HMMOF9VY^T1]<<XKS_`!K7][3?^^)/
M\:_+^*?]\A_A7YL^HRS^`_7]$:5%9N-:_O:;_P!\2?XT8UK^]IO_`'Q)_C7Q
MAZUC2KRGXT_\C)X#_P"PFG_I1;UZ)C6O[VF_]\2?XUY9\79KY?%W@.&\^S'=
M?JZM;AAC%S:@@[O][]*^[X&A*?$>$45UD_NA)O\``\[,6EA)M_UJ?7=%%%?I
M!\D%%%%`!1110`5S_P`0=2N]&\">(M0L9!%>6FG7$\+D`@.L;,IP?<5T%5[Z
MQ@U&UFMKF,3031M%)&W1D888'ZB@#\0_AW^V7^U[\7;JZL/`^KWWB.YL9&EG
MM;#3HI)(4S@%SMSMSD#GL:X'XF_L]?M.?%WQ=<>+/%/PW\3W.M387[3!INS+
M#HQQT^M?LM^SS^R7X`_9IOO$=UX.LYENM;GWW,T[[V102RQ+Z*-U=1XC_:&^
M&GA'7_[$UGQOHNG:L&V&SFNU$@;T(['VH`_(W3X/V[M'\*V^DV=GX\CTJ%!#
M&@@S,J8QM&><5X[\!=*\9?"7]M'P'!K]A>:1XG36X#<PZNFV4M(1NW?7)Q7[
MN?%'XY^!O@SX3A\2^+O$5II.CSX\BX9M_G9&1L"Y+9&.GJ*^:/A=I_[-/[7G
MQZMOBOX9U*2_\<Z0%?\`L^>3RMVSA9C"1S]0?K0!]IT4E+0`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%<=XPM?$.OZ7K.C)HFE
MW&G7MO+:>;/J;*S(Z%263[.P'4\9(KL:*`/.OA;X;\0_#KP+X2\(IH^F'3M$
MTZUTL7*ZH[.8X8UCW[?LR@G"YQD?A7HM%%`!1110`4444`%%%%`&3XFT>37]
M&ELXIUMI&DCD61TWJ"DBOR`1G.W'7O7-?\(%JW_04L?_``"?_P".UW=%>7BL
MLPF-FJE>%VE;=K3Y,ZJ6*JT(\M-V7R.$_P"$"U;_`*"EC_X!/_\`':/^$"U;
M_H*6/_@$_P#\=KNZ*XO[`RW_`)]?C+_,V^OXG^;\%_D<)_P@6K?]!2Q_\`G_
M`/CM<GXP^`6H>,->\.:A-XAM;9=(N/.,4>GL3*/,B<C)F^4_N0,X/WNG%>ST
M5Z678##Y5BHXS!QY:D;V=V]TT]&VMF^AE5Q5:O!TZCNGY(****[SD"BBB@`H
MHHH`****`$)`!)Z"OP@@^%EK^V7_`,%#O%6@VTTECHM_K-U<74R?>6"$X<CW
M./UK]WG02(R-T8$''%?A[\*OB!8_L3_\%#O%5_XUM;F#28[G4+:1XTRRQSG?
M'(!W'3\Z`+G[3&C7/[1/[<WA?X'V.HSP^%O#SV_AG3R1DP0QQ@R.<=3P1D^@
MJKXP\`P?L$?M_>#['PSJ=Q/I2S6C!KL?,;><A'1B.HR371_L"_:OCO\`\%`?
M$WQ**,FB64VH:U-/*?EB1RRPJ3[`C\JS?VMO'.G?M3?\%`O"6G^$;B*_L[:Y
ML=.AN,?+,R2[W'N,YQ0!^V`.1FEI`,`"EH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBO`OVU$\6GX0V;^$[CQ7'LUNQ&KV_@
MF'?JUSIK2;+E(&`)C8*V_>/[F,@'(`/?:*^/_P!EF;P&OQ/BC\/>$/C%HFHO
MILS)>^.KZ[ET^2(,@;"RW,B%R<8(7LW(K[`H`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"O#/V@_P!C3X7_`+2DL5WXPT0R:K!'
MY<.HVLSPR*/5MI`?'^UFO<68*,DX%?%G[8?_``4O\+_LU>(W\):-I?\`PE7B
MRW=/MELSF."!",X+C.7Y'%`'M?P]_9&^'7PG^%>N^!/".GSZ-I^M6\D%Y>I<
M.UU)O4@GS2<\9.`.*^;?@;_P2=\)_!KXN>'O%\_CG4=9GTB87MOI[1)#OE4?
M>+`Y(![5XG)_P6S\3<-'\+;`QDX!:]E_^)KR'1?VRO&7QW_;C\`>*U>^\/QM
M?VUF=%CO7$"Q<!UP?[V23QS0!^XU%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`5\_P#[;&BZMKGPBT^'3Q=ZAIZZ[8G5_#VG
MW@M;K7K$N5EL87+IEWW*VP,"XC*?Q8/T!7P/_P`%&]4\(6GCCP+#K7Q>\9^"
MM3^W:7*VB:'YWV1;47DF^_&R%U^T)AMOS$_NU^0T`<_^R%I.O3>/?V>](U/P
MGJ_@.Y\":!KFGWUQXE5;"767E93]EM(6;S+A(CB1GV[5QG/()_1BOSY_9[OO
M!6M?M2>!6\+>/?'WQQFMK#4WEU?Q=<W2Q^&@8E4.B/;Q(_GY\ODDC:"!Z?H-
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4E+6)XVUF?
MPYX.US5;9(WN+&QGN8UE.$+(A89/IQ0!JW,PBC?YD\P*64.>./\`Z^*_$_\`
M94T#3_BW_P`%+-<'Q+AAO;C[?J5RMG?J"DUPC$1(5/!&WD#O@5NVO_!7?XX:
M@\L6F^%]'U+R6;<\-G)(2N["D[>G0C-?+OCGXF_$7QK\<KSXJ6^AWWAWQ-/=
M+>*^G6$JK'(!@D<=^_UH`_H)7X,^`4B6)?!7A\1KT7^S(<#_`,=KYC\<_L.?
M#S7?VQ?"_P`1K;Q-I^AZA9M%=R>%(5B1KF2(?(ZH""`<`D8KXUTK_@JM^T)I
MNDV5F_@RWO9H$"/=3Z=,7EQQDX'6O)_#_P`??'?QF_;@\`>,?$RKHWB$ZK:6
M_P!G6-HECC&`%\L\X(_.@#]\**04M`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`5X%^V-:^+M7\&>#-&\'FXLKO5O%VF65YK=II
M:W\VCVQ=F:[1&5E1E94'FD?)OSD=1[[7R'^V#\)]$TO4X_'6H>/?C);:AKM_
M9Z%IWACP#X@%K#/=R#9$B(P"1[MI+.[@9SW(!`/)OV1OB#\3K+]I7P_X+\7_
M`!!\5^,M8CLM;MO%?A_4K(QP:+)!.!97?F",*\=Q&`4(8\N.3FOT5KXU_91^
M%7B3P?\`%AM3U;2?C59P-ITL)G\?>+[+5-/)W)@>5#(S[^#M;&!\WK7V50`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`52UG2;;7M(O=,
MO8_-L[R![>9/[R.I5A^1-7:*`/F;]DW]A?PI^R?KWC'5-(U"?5Y]>E"Q"ZC4
M"TME)98AZG+<GV%?2?V*W_YX1?\`?`J:B@"'[';C_EA'_P!\"OGWQG^Q'X!\
M;?M$:)\8+MKZ#Q!I4D4BVT!5;>5XQ\C,,9^M?1%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%?/'[<S>'+SX.:=HWB"Q
M\1ZI<:SX@T^RT>P\*74=I?SZCYGF0!)Y/EBP8V8N<8V\'.*^AZ^4?VH_&7B'
MQ?\`$6T\$^#?"VA:_J/@2TMOB!>76OWMQ;+'+')*+6WMVAQB:3RY<F0^7L."
M&R<`'D?[$OBG2KGXQ>'9TM?BW91^(M*U1M+F\<^+H]2L;HVLR17*"`?,LT;@
MC#8(&XXP<U^A5?,'[,?P9^%OBZ?PY\>_#5MJL.H:]9SZG9:3>ZF\]GHTMZ=]
MZMO!PL9:3>&*C!.<`9KZ?H`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`KY\^.'["WPH_:&\<?\);XRT[4KG6?LD=EY
MEIJ,ENAB0L5&U3C^-J^@Z*`/GSX&_L*_"C]G;QK_`,)5X+T[4K35OLLEEFYU
M&2>/RW*EAL8XSE1S7T'110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
;%%%%`!1110`4444`%%%%`!1110`4444`?__9
`


#End
