#Version 8
#BeginDescription
Creates the birdsmouth with tenon between a rafter and a plate.
provided by hsbSOFT Ecuador (SB).
v1.6: 06-Jun-07: David Rueda (dr@hsb-cad.com): Support cut in female beam adjusted to male beam's width
v1.56 25-Jul-06: Added Extra Tenon Backcut Property (rl)
v1.5: 10-Jul-06: bugfix (sb)
v1.4: 07-Jul-06: Use solid subtract to avoid modeling problems (sb)
v1.3: 24-Apr-06: Peg quantity and Peg spacing added.(dr)
v1.2: 20-Apr-06: Added 'Do not stretch' option for plate. (sb)
v1.1: Mortise length is not specified explicetely anymore, but instead a backcut parameter to control the lengtth has been added.

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
U(1,"mm");

PropDouble dDepth(0, U(25, 2), T("Shoulder depth"));
PropDouble dMb(10, U(50, 4), T("Mortise backcut"));
PropDouble dTb(12,U(0,0),T("Extra Tenon backcut"));//RL Added extraproperty to allow backcut gap 
PropDouble dTnW(2, U(20, 2), T("Tenon width"));
PropDouble dTnD(3, U(30,3), T("Additional tenon depth"));
PropDouble dTnLatO(8, 0, T("Tenon lateral offset"));

String strCutMode[] = {T("Plumb"), T("Along rafter slope"), T("Do not stretch")};
PropString prStrCutMode (1, strCutMode, T("Cut plate"), 0);

int iCutMode = 1;
if (prStrCutMode == T("Plumb"))
	iCutMode =0;
else if (prStrCutMode == T("Do not stretch"))
	iCutMode = 2;

// pegs
String strList[] = {T( "Yes"), T("No")}; 
PropString strDrillMale (0,strList,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");
// pegs
PropDouble dPegOffsetX(4,U(20, .5), T("Peg offset X"));
PropDouble dPegOffsetY(5,0,T( "Peg offset Y"));
PropDouble dPegDiam(6, U(15, .75), T("Peg diameter"));
PropInt dPQty(0, 1, T("Peg qty."));
PropDouble dPSp(7, U(2, .5), T("Peg spacing"));

if (_bOnInsert) {
	showDialogOnce();
	Beam bm1 = getBeam(T("\nSelect rafter"));
	if (!bm1.bIsValid()) {
		eraseInstance();
		return;
	}
	_Beam.append(bm1);
	bm1 = getBeam(T("\nSelect plate"));
	if (!bm1.bIsValid()) {
		eraseInstance();
		return;
	}
	_Beam.append(bm1);
	return;
}

if (_Beam.length() < 2){
	eraseInstance();
	return;
}

Vector3d vecFx = _X1;
if (vecFx.dotProduct(_X0) < 0)
	vecFx= -vecFx;
	
//////////////////////////////////////////////////////////////////////////////////////////
// handle male...
// add end cut
Cut ct(_Pt0+_Z1*(dDepth+dTnD), _Z1);
_Beam0.addTool(ct,TRUE);

Vector3d vecMz = _Beam0.vecD(_X1);
double dMh = _Beam0.dD(vecMz);
double dMw = _Beam0.dD(_Y1);

double dDp =abs( _X0.dotProduct(vecFx));
double dAngle = acos(dDp);
double dConLen = dMh;
if (dAngle != 0)
	dConLen /= sin(dAngle);
	
Point3d ptMin =_Pt0-vecFx*dConLen *0.5;
//ptMin.vis(5);
Point3d ptMax =_Pt0+vecFx*dConLen *0.5;
//ptMax.vis(5);

// limit tenon length
Point3d ptBct(ptMax-vecFx*dMb);
//ptBct.vis(1);
Vector3d vecTx = vecFx.crossProduct(_Z1);
vecTx.normalize();
if (dMb > 0)
{
	BeamCut bct(ptBct-vecFx*dTb, vecTx, vecFx, _Z1,_W1*3, dConLen*2,  _H1*2, 0,1,1);//Added -vecFx*dTb to the insertion point
	_Beam0.addTool(bct);
}
	
///////////////////////////////////////////////////////////////////////////////////////
// female beam

// add end cut to female beam
Vector3d vecCutFem(vecFx);

if (iCutMode == 1) 
{
	vecCutFem= _Y1.crossProduct(_X0);
	vecCutFem.normalize();
	if (vecCutFem.dotProduct(vecFx) < 0)
		vecCutFem= -vecCutFem;
//	vecCutFem.vis(_Pt0, 2);
}
if (iCutMode < 2)
{
	Cut ctf(ptMax, vecCutFem);
	_Beam1.addTool(ctf, TRUE);
}

// birdsmouth
Line ln1(ptMin, _X0);
Point3d ptBc = ln1.intersect(_Plf,dDepth);
//ptBc.vis(1);

Vector3d vecBcZ = _Y1.crossProduct(_X0);
vecBcZ.normalize();
if (vecBcZ.dotProduct(_Z1) > 0)
	vecBcZ = -vecBcZ;
vecTx = (-_X0).crossProduct(vecBcZ);
vecTx.normalize();
double dBcLen = (ptMin-ptBc).length();
Line lnB(ptBc, vecBcZ);
Point3d ptA = lnB.intersect(_Plf,0);
double dBcLen2 = (ptA-ptBc).length();
BeamCut bcb(ptBc, vecTx, -_X0, vecBcZ, _Beam0.dD(vecTx)+U(0.01), dBcLen*1.1,dBcLen2*1.1,0,1,1);
_Beam1.addTool(bcb);
//bcb.cuttingBody().vis();

// mortise
Point3d ptChl = ptMin+_Y1*dTnLatO;
Vector3d vecTy = _Z1.crossProduct(vecFx);
vecTy.normalize();
ChamferedLap chl(ptChl, vecFx, vecTy,_Z1, dConLen-dMb, dTnW, dTnD+dDepth,1,0,1,_X0);
_Beam1.addTool(chl);

// add lateral housings to male beam....
double dHdLat1 = dMw*0.5-(dTnLatO+dTnW*0.5);
double dHdLat2 = dMw*0.5+(dTnLatO-dTnW*0.5);

Line ln2(ptBc,vecBcZ);
Point3d ptHa = ln2.intersect(_Plf,0);
Point3d ptH = ptHa+ vecFx*dConLen*0.5+_Z1*(dTnD+dDepth)*0.5;

Point3d ptH1 = ptH+_Y1*dMw*0.5;
//ptH1.vis(4);
vecTx = _Z1.crossProduct(-_Y1);
vecTx.normalize();
House hh(ptH1, vecTx, _Z1, -_Y1, dConLen, dTnD+dDepth, dHdLat1, 0,0,1, _kFemaleSide, _kNotRound);
hh.setDoSolid(0);
_Beam0.addTool(hh);
// second housing...
Point3d ptH1a = ptHa+_Y1*dMw*0.5 - vecBcZ*dBcLen2;
//ptH1a.vis(4);
//ptHa.vis(40);
vecTy = (-_Y1).crossProduct(_X0);
vecTy.normalize();
House hha(ptH1a,  _X0, vecTy, -_Y1, dBcLen*3, dBcLen2*2,  dHdLat1, 1,0,1, _kFemaleSide, _kNotRound);
hha.setDoSolid(0);
_Beam0.addTool(hha);

// opposite face...
Point3d ptH2 = ptH-_Y1*dMw*0.5;
//ptH2.vis(4);
vecTx = _Z1.crossProduct(_Y1);
vecTx.normalize();
House hh2(ptH2, vecTx, _Z1, _Y1, dConLen, dTnD+dDepth, dHdLat2,0,0,1, _kFemaleSide, _kNotRound);
hh2.setDoSolid(0);
_Beam0.addTool(hh2);

// second housing...
Point3d ptH2a = ptHa-_Y1*dMw*0.5 - vecBcZ*dBcLen2;
vecTy = _Y1.crossProduct(_X0);
vecTy.normalize();
House hh2a(ptH2a,  _X0, vecTy, _Y1, dBcLen*3, dBcLen2*2,  dHdLat2 , 1,0,1, _kFemaleSide, _kNotRound);
hh2a.setDoSolid(0);
_Beam0.addTool(hh2a);


// solid subs to male beam
//ptH2a.vis(3);
//ptH2.vis(5);
//ptHa.vis(1);
//_Y1.vis(ptH2a, 5);
vecTy.vis(ptH2a, 4);
vecTx.vis(ptH1a,5);
vecFx.vis(ptH1a,6);

Vector3d vecSoY = vecTy;
if (vecTy.dotProduct(vecFx) < 0)
{
	vecSoY = - vecTy;
}

PLine plS1(_Y1);
plS1.addVertex(ptH2a-vecSoY *dBcLen2);
plS1.addVertex(ptH2a+vecSoY *dBcLen2);
plS1.addVertex(ptH2a+vecSoY *dBcLen2+vecFx*dConLen);
plS1.addVertex(ptH2a+vecSoY *dBcLen2+vecFx*dConLen+_Z1*dConLen);
plS1.addVertex(ptH2a+vecSoY *dBcLen2-vecFx*dConLen+_Z1*dConLen);

// make a body from the polyline
Body bd(plS1,dHdLat2*_Y1*2, 0);
//bd.vis(9);
// subtract or add the solid 
SolidSubtract sosu(bd, _kSubtract);
_Beam0.addTool(sosu);

//ptH1a.vis(1);
PLine plS2(-_Y1);
plS2.addVertex(ptH1a-vecSoY*dBcLen2);
plS2.addVertex(ptH1a+vecSoY *dBcLen2);
plS2.addVertex(ptH1a+vecSoY *dBcLen2+vecFx*dConLen);
plS2.addVertex(ptH1a+vecSoY *dBcLen2+vecFx*dConLen+_Z1*dConLen);
plS2.addVertex(ptH1a+vecSoY *dBcLen2-vecFx*dConLen+_Z1*dConLen);
Body bd2(plS2,dHdLat1*_Y1*2, 0);
//bd2.vis(9);
SolidSubtract sosu2(bd2, _kSubtract);
_Beam0.addTool(sosu2);

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// pegs
double dMortiseLen = abs(vecFx.dotProduct(ptBc-ptBct));
ptBc+= _Y1*_W1*0.6;
ptBc += vecFx*(dMortiseLen *0.5+dPegOffsetY);
ptBc += _Z1*(dTnD*0.5+dPegOffsetX-dDepth*0.5);

//Moving centerpoints when there are more than one peg
ptBc += vecTx* ((dPegDiam*0.5*(dPQty-1)) + (dPSp*(dPQty-1))/2);

for (int i=0; i<dPQty;i++)
{
	Drill dr(ptBc- vecTx*((dPSp+dPegDiam)*i), ptBc-(vecTx*(dPSp+dPegDiam)*i)-_Y1*_W1*1.2, dPegDiam*0.5);
	_Beam1.addTool(dr);
	if (bDrillMale)
	{
		_Beam0.addTool(dr);
	}	
}

Point3d ptDraw = ptBc- vecTx*(((dPSp+dPegDiam)*(dPQty-1))/2);
Display dspl (-1);
PLine pl(_ZW);
PLine pl2(_ZW);
pl.addVertex(ptDraw+_Y1*(_Y1.dotProduct(_Beam1.ptCen()-ptDraw)-U(15)));
pl.addVertex(ptDraw+_Y1*(_Y1.dotProduct(_Beam1.ptCen()-ptDraw)+U(15)));
pl2.addVertex(ptDraw-_Z1*U(15)+_Y1*_Y1.dotProduct(_Beam1.ptCen()-ptBc));
pl2.addVertex(ptDraw+_Z1*U(15)+_Y1*_Y1.dotProduct(_Beam1.ptCen()-ptBc));
dspl.draw(pl);
dspl.draw(pl2);

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`8`!@``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`%;`6D#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W_%)2T4`)
M11BB@!**6C%`#:,4M&*`&TF*=28H`;BDQ3\4F*`&8I,4_%(:`&'`!)(`'))K
MS3Q?XK.H.^GV$F+-3AY%_P"6Q_\`B?YT_P`7^+C?%].TYR+4'$LH_P"6OL/]
MG^=<8:^=S+,>>]*D].K[GUN491[.U>NM>B[>;\_R]0HHHKQ#Z0*0TM)0`444
M4""BBBF`E%%%,0AI*4TE`@I#2TAIH0TT&@T&J)8T]*:>E./2FGI5(3$---.-
M--4B&----.---6B&,/6FFG'K336B,V,/6F&GGK6H[Q^&K832J&UF0!H(F`(M
M5/1V']\]E[=3VK>G!R9SU:B@O,:\J>&(=SJ&UN1<QH?^7,'^)O\`IH>P_AZG
MG&.4=F=BS,68G)).233Y'>61I)&9W8EF9CDDGJ2:C-=JLM$<#NW=[B44'I15
M"/KJBBBO7/EPHHHH`2BEHH`2DQ2T4`)28IU)0`E)BG4E`#3P,GI7FWC#QA]K
M+Z;ILF+?[LLRG_6>P_V?Y_3K)XR\8"Y$FEZ;)^Y^[-,O\?\`LK[>I[_3KPM?
M/9EF-[T:3TZO]#ZO)\HY;8BNM>B_5A2&EI#7AGTX4444""D-+2&@`HHHH`**
M**8A****8A#24II*!!2&EI#30AIH-!H-42QIZ4T]*<>E-/2J0F(:::<:::I$
M,::::<:::M$,8>M--./6M,^3H-I'>7*I)J,HW6ULXR(U[2N/_05/7J>.#O3@
MYNR.>K44%J-9HO#MJMU,%?5I0&MH&7(@4])''][^ZI^I[5R\TLDTKRRNSR.2
MS.QR6)ZDFG3SRW,[SSR-)+(Q9W<Y+$]2341KN225D<#NWS2W&'K333J::M$,
M0]**Z3PQX8DU>47-PI6Q0\_]-3Z#V]3_`)'?_P!C:;_SX6W_`'Z7_"NFG0E-
M7.&MC84I<NYZO1117H'AA1110`4444`%&***`$HI:3%`!7G7C3Q>)0^EZ;+\
MGW9YE/WO]D'T]33_`!IXO.9-*TV7C[L\RG\U!_F?PKSZO`S+,=Z-)^K_`$/J
M<GRC;$5UZ+]7^@4445X)]2%(:6D/-`@HHHH`*0TM(:`"BBB@`HHHIB$HHHIB
M$-)2FDH$%(:6D--"&F@T&@U1+&GI33TIQZ4T]*I"8AIIIQIIJD0QIIIIQK1$
M<.BVD6H7T2RW$PW6EJ_1A_ST<?W?0?Q?3KM3@YNR,*M105V-VPZ':17]VB2W
MDPW6MJ_(`[2./3T4]>IXZ\U<7$UW<R7%Q(TLTC%G=CDL:?=W4][<R7-S*TLT
MC;G=CR35>N^*25D>>[M\TMQIIIIQIIJT0QE=%X7\+RZW<">=62PC;YVZ&0_W
M1_4TOA7PO-KUWYLH9+",_O)!P6/]U??^7Y5ZQ#;16L"001K'%&-JHHX`KLP]
M#F]Z6QYN,Q?L_<AO^17CMXX(DBB14C0;551@`4;:L%:3;7H'B'>T444`%%%%
M`!1110`4444`%<!XS\8F,R:5IDF'^[/.IZ>JK[^II_C+QEY'F:9IDG[W[LTZ
MG[G^RI]?4]OKT\WKP<RS&UZ-)^K_`$/I\GRB]L177HOU?Z!1117@'U8444G6
M@`ZT&EI#0(****`"D-+2&@`HHHH`****8A****8A#24II*!!2&EI#30AIH-!
MH-42QIZ4T]*<>E-/2J0F(:::<:O1Q6^FVB:AJ"!]XS;6I././]YNX0'\^@[D
M:TX.;LC&K44%=@D<&DVD>H:A&)))!NM+1O\`EI_MO_L#T_B^F37.WEW<7]U)
M=74IDFD.68_YX'M3[Z]N-1O)+JZD,DSGDG]`!V`'`':JQKNBE%<L3SVW)\TM
MQAIM.--K1$,::W_"WA>;Q#=[GW1V,1_>R@=3_=7W_E^65\+>%Y_$=[C+1V<1
M'G2X_P#'5]_Y?S]CM+&WT^TCM;6)8X8QA5%=F'H<_O2V/,QN,5)<D/B_(AM[
M2"RMH[:WB6.&,;51>PIY6IRM-*UZ9X+=]65BM-VU8*TW;0!V5%%%`!1110`4
M444`%<-XR\8BS$FF:;)FX/RS3*?]7[#_`&OY?7H_QGXO%BDFFZ=)_I;#$LJG
M_5#T'^U_+ZUYB3DY/6O#S+,>6]&D]>K_`$/I<GRCGM7KK3HN_F_(****^>/K
M0HHHH`2EHHH`*0TM(:`"BBB@04AI:0T`%%%%`!1113$)1113$(:2E-)0(*0T
MM(::$--!H-!JB6-/2FGI3CTJ];P06EJNI:BI,&?W$&<-<,.WL@[G\!STTIP<
MW9&=2HH*[$A@M["T74=13=&V?L]MG!G([GT0=SWZ#N1A:AJ%SJ=X]U=2;Y']
M!@*.P`[`=`*?J.H7&IWKW5RP+M@`*,*JC@*H[`#C%4C7=%**Y8GGR;D^:6_Y
M#3UI#2GK2&M$0QAK<\+^&+GQ)?%%)CM(B#--CI[#U)I?#/AB[\27WE19CMHR
M#-.1PH]!ZGVKVS3M+M=)L([.SB$<,8X'<GN2>Y-=N&P[G[TMCS,=C%27)#XO
MR(['3K;3+*.TM(A'#&,!1_,^I]ZF*U.13"M>JE;1'S[;;NR`K32M3E:85H$0
M%:;BIRM-VT`=11110`4444`%<9XR\7?V:C:?I\@-XPQ)(/\`ED/_`(K^5/\`
M&/B\:4C6%BP-ZP^=^T0/_LU>6,S.[.[%F8Y))R2:\3,LQY+TJ3UZOM_P3Z3)
M\H]I:O77N]%W\WY?GZ`268LQ)).23WI***^=/K@HHHH`****`"BBB@`I#2TA
MH`****!!2&EI#0`4444`%%%%,0E%%%,0AI*4TE`@I#2TAIH0TT&@U?L[:WB@
M.H:CN%DA(5%.&G?^ZOMTR>P]R*TA!S=D9U)J$>9B6MO!;VPU'40?LH;$<(.&
MN6'\(]%'=NW3K6+J6H3ZG=O<SE02-JHHPJ*.BJ.P%/U+49M3NS/-M48VQQH,
M+&@Z*H[`52/2NZ*45RQ.!MRES2W_`"&'K3#3SUIAJD2QIZUL^&_#=WXDU#R(
M!L@3!FG(X0?U/H*3P[X=O/$FI"VMAMC7!FF(^6-?ZGT%>YZ1H]IH>FQV-FFV
M-.23]YV[L3ZUW8;#NH^9['F8[&J@N6/Q?D,TK2;31=/CLK*/9$GYL>[$]R:M
MD5*12$5ZZ22LCYN4G)W9"132*F(II%,1"5II6IB*:10!`5I-M2E:3;0!OT44
M4`%<CXO\7II$;65DP:_8<MU$(]3[^@_R>LD4O&RJ[(2"`RXR/<9R*X.^^&QF
ME>:#579W)8^?'DDGN6!_I7%C7B/9\M!:L]'+5A?:\V*E9+I9Z^IYV[O+(TDC
M%G8Y9F.23ZTVNJNOA]KMODQ)!<`?\\Y,'_Q[%8MUH6JV6?M&G7*`?Q>62OYC
MBOEJF&K0^.+^X^WI8S#U/X<T_F9]%%%8'4%%%%`!1110`4444`%(:6D-`!11
M10(*0TM(:`"BBB@`HHHIB$HHHIB$-)2FDH$%(:6KMC9PM$][?.T5C$<,5^]*
MW9$]SZ]AR?>X1<G9&=2:A'FD%E:0"%K_`%`LEC&<87AIF_N+_4]A^`.1J6HS
M:E<>;+M5%&V*)!A(U'15'^<]33]2U&749P[JL<2#9%"GW8U]!_CU)Y-46Z5V
MQ2BN6)Q.\GS2_P"&&&D/2E-(>E4B6,/6M+0/#][XBU);2T7`&#+*1\L:^I_H
M.]+H>A7OB#4EL[-,D\O(?NQKZFO=]"T*S\/Z8EE:)TYDD(^:1NY/^>*[L+AG
M5=WL>9C\:J"Y8_$_P&Z+HEIH.F1V-FF%7EG(^9V[L?>M`BGXI,5[222LCYB4
MG)N4MR,BD(J0BFD4Q$9%-(J4BFD4`1$4TBIB*:10!"12;:E(I,4`:]%%%`!1
M110`4444`5;G3;&\_P"/FRMYCZR1AC^M8MUX$T"Y!VVKP,?XHI"/T.1^E=)1
M64Z%*I\<4_D;TL57I?PYM?,X&Z^&4)R;349$]%EC#?J,?RK%NOAWK<&3#]GN
M!VV28/\`X]BO6**XYY5AI;*WHST*6>8R&\K^J_RL>&W7A[6++)GTVY4#JP0L
M/S'%9Q!4D$$$=0:^@ZKW-C:7@Q=6L,P_Z:1AOYUQSR1?8G]Z/0I<22_Y>4_N
M9X'17L=UX(T"ZR?L7E,?XHG*X_#I^E8MU\,K5CFTU":/VE0/_+%<<\HQ$=K/
MY_YGH4L_PD_BO'U7^5SS:D-=A=?#G6(<F"2VN!Z*Y4_J,?K6`^AZFJ%UM'E0
M=7@Q*OYKD5Q5,+6I_%%GHTL;AZJO":?S,ZBE=&1BKJ58=01@BDK`Z0I#2TAH
M`****`"BBBF(2BBBF(0TE*:NV-BL\<MU<R&&R@QYL@ZL3T11W8_IU-5&+D[(
MB<XP7-(+&RCEBDO+R0PV,/WW'WG;LB>K']!R:S=2U*349ER@B@B&V&!/NQK_
M`%)[GJ33]3U)]0D1500VT0VP0*>$']2>Y[UGFNM)17+$XG><N:7R7;_@_P!>
MK3TIK=*<>E-;I5(3&&K^C:+>:]J*65E'N=N68_=0>K'L*-(TB\UO48[&RC+R
M.>3V1>[$]@*]W\.^'++PWIPM;5=TC<RS$?-(WO[>@KNPN&=9W>QYN/QT</&R
MUDPT#P_9^'=-6TM%R3S+*1\TC>I_P[5J8I])BO=C%15D?*SG*<G*3NV,Q28I
M^*3%,D9BDQ3\4F*`&$4TBI,4A%`$1%(14A%(10!$128J0BDQ0!HT4F:6@`HH
MHH`****`"BJ<^I6T#%`QEE'6.(;B/KV'XD52EO[N;A-MNGM\S_KP/R/UH`UI
M9HH$WS2)&OJQP*H2:MNXMH&?_;D^1?RZG\A]:H")0_F-N>3^^Y+-^9Z#VI],
M0223W'^OF+#^XGRK^74_B30F8^(V=!Z(Q`_(444`3+>72?\`+8/_`+Z#^F*F
M74Y!]^%6'<JV"?P/^-4Z*`-./489&52LB,QP`5SG\LX_&O!U=XV#HS*PZ%3@
MBO:8/^/B/_?'\Z\4->!GG_+OY_H?4\-:^U_[=_4OKKFI*@1KMYD'19P)1^3@
MB@ZM#)_Q\:59O_M1AHC_`..G'Z5G&F-7C1JSZN_KJ?12HT^BMZ:?D:7G:)+C
M<M]:D]2"LP'_`*":9>6:P10W$$WGVTP.R3;MY!Y4CL1QQ[BLMZT-(O(E9]/O
M'"VER1\YZ0R?PO\`3L?8GT%:*,:BM:S_`*^1E*4J7O)MKMO_`,$@HJ6YMY;2
MYDMYD*R1L58'UJ*N:S3LSK335T%%%%`"445<L;'[4))I7\FTA`,TQ&=OH`.[
M'L/Z9-5&+D[(B<U!<T@LK`7"2W,[F&R@P99L9^BJ.['L/QZ53U+4C?,D<<?D
MVD.1#`#D*.Y)[L>Y_H`*?J>I?;-D$">390Y\J'.?JS'NQ[G\!Q6=72K17+'Y
M_P!=CDUG+FE\EV_X/_#>K33#3S3#5(&-/2K>EZ5=ZSJ,5C9Q[Y9#^"CN3Z`4
M[3-*O-9OH[.RA,DKG\%'J3V%>X^%_"]IX9L/*BQ)<R`&:<CECZ#T`]*[L)A9
M5G=['F8_'1PT;+63V0[PUX:L_#6G"WMQOF?!FG(YD/\`0>@K:Q2TF*]^,5%<
ML=CY.<Y5).4G=L2DQ3J3%40)BDQ3J2@!N*3%.Q1B@!F*3%/Q28H`9BFXJ3%-
MQ0`PBDQ3\4F*`+=%)1F@!V:CFGAMHS)/*D:#^)VP*RO%-_<:9X;O+RT<)/&%
MV,5!QE@.A^M><VGC>X1Q)=V,5Q+WE$C!A]-V[\A@4`>ER:P6XM+=G_VY?D7\
MNI_+'O521I[G_CYG9E/\"?(GY#D_B37,V_CG2Y<>='<P'N63</\`QTD_I6M;
M:]I5V0(=0MRQZ*S[6_(X-,1H(BQJ%10JCH`,`4M`((R#D&B@`HHHH`***9*[
M1Q,Z1-*P&0B$`M],D#]:`'U#/=06P!FD52>@ZEOH.I_"N;O=7UEW*_8Y+.+^
M]MW$_P#`L8'X?G3;'#-YA)9VZN3DGZGO0!TMM/-=7$8A3RDW#YY/O?@H_J?P
MKR`_3%>Q:9_K8_\`>%>.&O`SS_EW\_T/J>&O^7O_`&[^HTTQJT=,TR34IG`=
M8H8UW2RL,A!TZ=R>PK5/ANPG0K;WL\;CH\\0$9/N0<K^M>12P]2:YHH]ZMBJ
M5.7+)ZG*/4+U<OK2:QNI+:X39+&<,.O_`.L53>JBFG9A)IJZ-VWF_MG3"&.;
M^RC&?66`<9^J=/\`=QZ51K.MKN:PNXKJW?;+$VY3_0^H/0BMZ]C@ECBU"S7%
MI<YPF<^4X^]&?IG(]0155Z?,O:+Y_P"9&'J<DO9O9[?Y?JBE115JQL6O'<EU
MB@B&Z:9_NQK_`%/H.I-<L8N3LCKE)15V%E8F[9W=Q#;1#=-,PX0?U)[#O46I
M:E]J5+6V1H;&$GRHB>2>[MZL?TZ"I-2U);B..SM5:*QA.40_>=N[OZL?T'`K
M+-="M%<L?F_ZZ'-9S?-/Y+M_P?R&FFTXUT/AWP\+PIJ.I)(NE1N/,*\%AGD_
M[H[GTSCVTHTI59*$%J98BO"A!SJ/0JZ-X2UG70KVEJ1`3_KY3M3\^_X9KOM(
M^%NG6V)-4G>\DZ^6GR)_B?S%=W#%%!`D4**D2*%15&`!VQ3Z^@HY?2IZRU9\
MGB<VKU6U!\J\M_O*]G8VNGP""SMXH(A_#&H4?I5BBBNY)+1'F-MN[$HI:,4Q
M"4E+10`E)3J2@!*2G4E`#<4F*?BDH`9BDQ3\4F*`&8HQ3L48H`DHS3<TN:`,
M'QO_`,B=J'T3_P!#6O&1TKV7QO\`\B??_1/_`$-:\:'2FA,<.E*`#P1D4@Z4
MX=:8B6"::U.;>>6#_KE(4_E6M!XHUFWQ_IGF@?PRH&'YC!_6L;O3J!G5V_CF
MZ7'VBQAD]6C<I^A!_G6K!XTTR7B9+F#W>/</_'2:X$=*<.M(#T^WUO3+L@0W
M]NS'HA<!OR/-7Z\CVAN&`(]#4UO--;'_`$>>:'VBD*C\@:`/5JBDMH)6W/$C
M-_>*\_G7`P>(]8@QB[$H'\,T8(_,8/ZUI0>,[A>+BQC<=VBD*G\B#_.@#K8X
M1"P:)W0@YZY_GFN1N/`:')MKYAZ+*F?U&/Y5IP>+]-D_UJW$!_VX]W_H.:T[
M?5].NV"P7MN[_P!P2#=^76L*^&I5TE45['3AL97PS;HRM<Y^TT"]TW3&MEBC
MGD>?S&9&XVA0%X..02WYU#-;S1,/.AF8C@90J@_'_P#57945C]1II6CH=']I
MUG)RG9MGFWBV%'T_3+P%#*0\+[>F%(*_7J1^5<B]>W7.GV=Z,7-K#-_OH#BL
M:Y\$Z'<'(MWA.<GRY#_(Y%<5?+)RGS0:/2PV=4X4U"I%F'I?ARTL+2,W-I'<
MWKJ'D,PRD.1D*!TSZD]^![Z<&CZ;=1SV<<8MVN!DB$'RRPZ,%/1ASTP""1W!
M&M=Z8\LTEP]RIR2V'&T#\<]*RWE>U>)SN,9D`22!3Y>[^'YCC//&>>>*IX><
M-''W?T(CC(5=5.TOU./CTFX:^FMI"L2P<S3,?D1?[V>X/&,=<C%0:SJ]M'#'
M9QN+>RB.55_]9*W]]@.23V[`<>IJKXNU_45U2^TF.YV6MM=R*GEC:V`Q"@MU
M.T?*/05FZ;I2VP2\O4#3,-T,+C(`/1V'\AWZGC`/`\-3I)MO3^M#UUBJM9QM
M'7\/7^MC17ROLGF.D@DD`,2MP0O]YA[]AGISZ9KFI'9G<LS%F8Y))R2:V]!\
M-W&JI)>-$6MHLD)NVF9A_"#V^O\`D<T(.M4Y::.NI5CAZ3G5E_7D.\,^&FU:
M87-TI6Q0\]C*?0>WJ?\`(]*4QQQ")$58U7:$`P`/3%9EO=PM:QF`!8=H"J!C
M:/3';%*UU[U]-A<+'#PLM^K/B\=CIXN?,]$MD;&@WOV>4Z3*V0JEK5CW0=4^
MJ_RQZ&N@KSZXF+A6CDV31L'BD_NL.A_H1W!(KL=&U1-6T];A5V2*=DT><[''
M4?3H1Z@BNDXC0HJ*:YA@_P!9(%)Z#J3^'6J4NI.W$,87_:DY_0?XT`:)(`))
MP!U)JI+J,*\1YE/^ST_/_#-9TC/*<RNTG^]T_+I24`:"ZG&?OQ2)ZG`(_3G]
M*F6]M6_Y;HI]'.T_D:R:*8C=HK`5`GW,H?5"5_E4RW-PGW9V('0,`1_C^M(9
MLXI*S5U&=?O1QO\`0E<?SJ9=3B/WXY$]3C(_3G]*`+F*2H5O;9O^6Z`^C':?
MR-3T`-Q1BEQ10`W%)BG48H`9FG9J/-.S0!A>-O\`D3[_`.B?^AK7C8Z5[%XV
M/_%(7_T3_P!#6O'1TIH3'#I3AUIHZ4X=:8AW>G4WO3J!CATIPZTT=*<.M`AX
MZTX=::.M.'6@!U**2E%`QXI2JN,,H8>A&:04X4")())K;BWGFA'I%(RC\@<5
MHP^(-7A_Y>EF'I-$#_Z#M-9E.%(9T4'BZX'%Q8H_JT4F#^1']:V+'4FU:#SK
M0+#&&*MYO+J1V*@X'KG/X5PZ]:MZ?J#Z7>?:!DPN-LZ#N.S#W'\L^U`'<+;1
M;@TI:9QR#(<X]P.@_`4ZXCBN;>2"4;HW&"/\]#5872N@=&#*PR"#D$4QKCWI
M`>6ZAHATC7[F6]D^TR^89(=ZY#YYWMG@\]O4'/`P:\CO+(TDC%G8Y9F.23ZU
MZ!XBL%U:Q^3'VF++1$]_5?H?YXKF_#_AJXU>82S1O':(?F9LKO(_A'X\$]OT
MKY_'X2JZR4%=/;R/K<KQ]%8=RJ.TH[^:Z6#PWX:DUJ?SIMT=DA^9N[G^Z/\`
M'M7IL,,5O"D,*+'$@VJJC@"FVJQ1VT:01B.)!M5`,;<=J;/>VUJZ)//'&\GW
M%9N6^@[UZV$PD</&RWZL\''X^>+G=Z16R_KJ8.M6[:=<&[C!^S3M^\`Z1R'^
M+Z-W]_K68]Z`.M=A-%]LMWADC7R9%*L&YR#[#_&H++1K&P"F*+=(/^6DAW-]
M?;\*ZS@.?MK._O<&.$JA_CD^4?XG\*WM+TQ]->6474A>50LBI\JG'3WR,GG(
MK1HH`0*%S@=>OO2T44`%%%%`!1110`4444`%%%%`!3514_U>8_\`<.W^5.HH
M`D6YN$^[.Q`Z!@"/\?UJ5=0F'WHXW]P2N/YU6HH`O+J4?\<<B>^,C].?TJ3[
M?;?WF_[]M_A6;10!I@T[-1@TH-(9B>-3_P`4A?\`T3_T-:\>'2O7_&A_XI&_
M^B?^AK7D`Z4T)CATIPZTT=*<.M,0[O3J;WIU`QPZ4X=::.E.'6@0\=:<.M-'
M6G#K0`ZE%)2B@8\4X4T4X4"'4X4VG"D,<O6G=Z:O6G=Z`+>G7S6;"T<_N6/[
MH_W3W7Z=Q^(]*T6O/>L-XUEC*-T/IU'O54WLD9,4Q_>+U/3<.QH`Z%KWWJ32
M-56RU#RG;%M<MW/"2=`?HW3ZX]37*O?^]0M=/.?*1"[/P%]:`/2;[5(M+CG+
M#?*TF(80<%CM4GZ#)R3[^IKEW+W,LD]R1)-+]\D<`=E`[`>G]:AA6;:'NIVG
MN"`&D;^0]JG%`"11+#_J"\'_`%Q<Q_\`H)%7(M1U*'[E\[CLLJ*P_D#^M5AT
MIPH`TXO$%\F!+;6\WJ4<Q_H0W\ZN1^)+8_Z^VNH??8''_CI)_2L(=*<*`.FA
MUG39V"I>PAST1VVM^1P:O9R,BN,*JZE6`(/8BFQVT<7^IWP?]<',?_H)%`':
MT5RL=YJ,7^KOW8#HLJ*X_D#^M6H];OTP)+>VF]2CM'^A#?SH`Z"BLA/$$/\`
MRWM;J'WV!Q_XZ2?TJS%K&G3,%6\A#GHCML;_`+Y.#0!>HHSD9%%`!1110`44
M44`%%%%`!1110!>!IP-1`TX&D,Q?&9_XI*^^B?\`H:UY$.E>M^,C_P`4G??1
M/_0UKR0=*:$QPZ4X=::.E.'6F(=WIU-[TZ@8X=*<.M-'2G#K0(>.M.'6FCK3
MAUH`=2BDJUIR))J=HD@!1ID#`]QN%`RMJ.HZ?HC+!=1W%U>$`M!`P01YZ`L0
M?F]@./7/%36DUIJ5J\UDTB2QC=-:3D>;&N<;L#JO3G`ZCC!!K)U1)GOKJ:5E
MMGDD9GQDR,2><]_SP*K:,#INLVEY;P`1K*%DDF;[Z'AU';E21@9/->33S#FG
M9['O5<I4:=X[G04X4^YA^SW<T&<^6[)GUP<4H=+2QGOY83.(R$BAY_>2-G`.
M.<8!)QZ8[UZDI*,7)['APA*<E&.[&KUIW>N>_P"$IUBVN?,O7LGM^]H+2/IZ
M#;@K_P!]`_6NC22"[LK;4+0.+:Y!*J_WHV'WD/KCCGN"#6=.M"I\)M7PM2C\
M0HJK?6GVJ'*8\Y.4/K[?C5H4HK4YSF5RS*JJ2['`7OGTK?L+%;1=S8:9A\S>
MGL/:I([6%+AYUC`D?JU6!UH`<*<*:*<*`'#I3A31TIPH`<.E.%-'2G"@!PZ4
M\4P=*>*`%%.[TT4[O0`\4%5<;64,IZ@C-`IPZT`1)9PQ_P"I5H/^N#F//_?)
M%6$FOXO]7?R$=EE17'\@?UI!3A0!.FJ:@F`\%M-ZE6:,_D0W\ZG37(Q_K[2Z
MB]]@D'_CA)_2J8IU`&E%J^GRL$6\B5ST1VV-_P!\G!J[G(R*P6174JZAE/4$
M9%0K86Z?ZE#!_P!<',>?^^2*`.DHK"7[;%_JM0E([+*BN/Y!OUJ9;_48\!X;
M6?U*LT9_(AOYT`:]%9JZPJ_Z^SNHAZA!(/\`QPD_I3O[:LO^GC_P%E_^)H`V
M`:4&H@:<#2&8_C$_\4I??1/_`$-:\G'2O5O%Y_XI6]^B?^AK7E(Z4T)CATIP
MZTT=*<.M,0[O3J;WIU`QPZ4X=::.E.'6@0\=:<.M-'6G#K0`ZG*Q1@RDA@<@
MCM3:44#+NIV7VHMJME#&4E.^X+8/DN>HV^A/(X/IVJGI>EQWE^MS<;Y;:!@\
M\S9"`#G:.Y)Z`<?3%36\\UM()()7BD'1D8J?S%2SWMU=@"XN)90OW0[$@?05
MY<LLA[7G3TWL>U'.JBH>R<;RM:_]?YB3RM<7$DS8W2.7./4G-.NT\WPW(/.9
M$CN5,@49)#*0/KR/UJ&K5E<K;NZR)OAE79(@ZD>H]""`0?45VXBFZM*4%NSS
M<)65&O&H]D<NUJ47?%&D"]1+*<L?IQ_(5L^'54:-J*[Y9-MS"V^3NS*X./\`
MOD<^PJU+H2O)YEO=6URK<^9<3",K]4)R2/8D59<QVUE%80R^:J.9))`NU6<\
M?*.R@?GDFO*P%*O&K[ZLD>[FF)PTZ'[N2;?]?U>WH1"E%(*45[9\T/%.'6FB
MG#K0`X4X4T4X4`.'2G"FCI3A0`X=*<*:.E.%`#ATIXI@Z4\4`**=WIHIW>@!
MXIPZTT4X=:`'"G"FBG"@!PIU-%.H`=3J;3J`'"G"FBG"@!PI:04M(#4#4X&H
M0U.#4#,KQ<<^%KWZ)_Z&M>6@5Z?XL.?#-X/]S_T-:\S5<TT)B`4X"GA:=LIB
M&`4M.V4[;0`T=*<.M&TTX+0`HZTX=::!3@*`'4HI*44#'BG"FBG"@0ZG"FTX
M4ACEZT[O35ZT[O0`\4HI!2B@!XIPZTT4X=:`'"G"FBG"@!PZ4X4T=*<*`'#I
M3A31TIPH`<.E/%,'2GB@!13N]-%.[T`/%.'6FBG#K0`X4X4T4X4`.%.IHIU`
M#J=3:=0`X4X4T4X4`.%+2"EI`6PU/#5`&IP:@9F^*3GPW=_\`_\`0UKSE*]&
M\1127&@W44,;22$+A4&2?F!Z5YTRO`VV:-XF_NR*5/Y&FA,F4<4_;4:-4H-,
M`VT;:<*44"&;:7;4@`I<4`1;:7;4NVEVT#(L4H%2;:7;0(8!3@*=MHQ2&)3A
M1BG8-,0+UIW>@"E`I#'"E%(*<*`'"G#K313AUH`<*<*:*<*`'#I3A31TIPH`
M<.E.%-'2G"@!PZ4\4P=*>*`%%.[TT4[O0`\4X=::*<.M`#A3A313A0`X4ZFB
MG4`.IU-IU`#A3A313A0`X4M(*6D`X-3PU5PU/#4#)PU#!9%*LH93U!&:C#4X
M&@"E-H6ES\O91`GJ8QL/_CN*SYO"5FV3#//$?0D,/U&?UK?!IU`'(2^%;Q/]
M3<0RC_:!0_UJC+H^I0?>M'8>L9#?H.?TKO<4FVG<5CSE\Q';*K1MZ.I4_K2@
MUZ&T892K`$'J"*HRZ+I\V=UI&#ZH-A_3%%PL<92UTLOABV;_`%4\T9]"0P_4
M9_6J<OAJ[7/E3PR?[P*?XT`8X%+5N32M0A^_:.1ZH0WZ#G]*J/F)@)5:,YZ2
M*5/ZTQ"[:7`I<YZ4HI##%&*6EH`3%+BE`IU`"`4H%+BEH`*4"@"G4`%.%(*<
M*`%'2G"D'%**`'#I3A31TIPH`<.E/%,'2GB@!13N]-%.[T`/%.'6FBG#K0`X
M4X4T4X4`.%.IHIU`#J=3:=0`X4X4T4X4`.%+2"EI`5@U/#56#5(&H`LAJ>&J
ML&IX:@98#4\-5<-3PU`$X-.J$-3PU`#\4;:0&G`T`)MHVT\4X4`1;:0QAAA@
M"#U!J?%&V@#,ET73YLEK2,$]2@V'\QBJ4OAFV/\`JIYH_8D,/U&?UKH=M)LH
M`Y27PW=IGRIX9/\`>!3_`!JG+I>H0_>M'(]4(;]!S^E=OLHV4[BL>?,?*;$H
M,9])%*G\C3@:[UHPP*L`0>H-4I=%T^4DM:1J3U,8V'\QB@#D:45T,GAJW/\`
MJ9YX_8D,/U&?UJG)X=O$SY4\$O\`O`I_C0!ETM69--OX?OV<A']Y"&'Y`Y_2
MJK.(V`ES&?20%3^1H`>*<*:.:<.E`"THI!3A0`HIPIHZTM`#P:<#3!3A0`X&
MG@U&#3@:`)`:<*C!IP-`$HIPJ,&G`T`2"G5&#3P:`'TZF`TX4`/%.%-!IPH`
M<*6D%+2`R@U2!ZJAZD#4P+(:I`U50U2!Z`+(:GAJK!J>&I#+(:GAJKAJ>&H`
ML!J<&J`-3PU`$X:GAJKAJ>&H`G!IP-0AJ>&H`E%+48:GAJ`'XHVT@-.!H`3;
M1LIXI:`(]E)Y=38I<4`5_+IK1!E*LH(/4$5:VT;*`,B71-/E))M(U)ZF,;#^
M:XJG)X;@_P"6-Q/'Z`D,/U&?UKHME)Y=`')R>'[U,^7-!+_O`I_C562POX?O
MV<A']Y"''Y`Y_2NU\ND,=`'!&5(VQ*3$WI*"A_(U(#GD5V[1!E*LH(/4$50E
MT/3Y22;2-2>IC^0G\5Q3$<P*<*VY/#</6&YGC_V20P_49_6JKZ#>Q_ZN:"7_
M`'@8_P#XJ@#/IU226-]#]^SD('\49#C\@<_I5=I4C.)28F/:4%#^1Q0!*#3@
M:8#G!%.H`>#3@:8*6@"0&G@U$#3@:`)0U/#5`#3@:`+`:G`U`&IP:@"P#2U"
M&IV:`,(/4@>JBO4@>@"V&J0-517J17H`M!JD#55#5(&H`LAJ>&JL&J0-0!9#
M4\-58-3PU(99#4\-58-4@:@"<-3PU0!J<&H`L!J<&J`-3PU`$X:G!J@#4\-0
M!,&IX-0!J>&H`F!IP-0@TX&@"4&G5$#3@:`)*7%,!IP-`"[:-M*#2T`,V4AC
MJ6EH`@,=-,=6<4;:`*ICIC1!@0P!![&KNRD\N@#&DT33Y"2;2-2>K1C83^*X
M-5)/#T7_`"QN9X_120P_49_6NC,=-,5`'*OHE]'_`*N6WF_W@8__`(JJSVE[
M%_K+*7`_B0AQ^0.?TKL3%33%0!Q)GCC($C&(^DH*'\CBI5YY'2NN:$,"&`(/
M4&J,FBV$A)^RQHQZM'\A/XK@TQ&#2BM1]`C_`.6-S/'_`+)(<?J,_K59]'OX
M_N26\WU#1_\`Q5`%:G`T/;WD7^LLI<#^)"''Y`Y_2H?M,2$+(_E,>BR@H?R.
M*`+*FG4U,$`CD4_%`'+*_K4BO5933P2#2&6E>I`]5ATJ13Q3$60]2!ZK`U(#
M0!9#4\-5<&I!0!8#4\-5=:D%`%@-3PU0+3P:0$X:GAJ@!IXH&3AJ>&J`'BGB
M@"<-3@U0BGCK0!,&IX:H13A0!,&IP:HA3A0!,#3@:B%.%`$H-.!J(4X4`2@T
MX&HA3A0!(#3@:C%.%`#P:=FF"E%`#Z6F"G"@!<48HI:`$VBDV4^EH`B,=-,5
M3T4`5C%3#%5LBD(%`%,Q4TPA@58`@]0:N$"DP/2@#+.A:=*23:(C'JT68V/X
7K@TW_A&K#UNO_`J3_P"*K84#-/H`_]D:
`

#End
