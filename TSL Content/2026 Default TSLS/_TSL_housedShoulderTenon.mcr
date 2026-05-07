#Version 8
#BeginDescription
Can be used for both perpendicular and non perpendicular connections
provided by hsbSOFT USA








#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
Unit(1,"inch");

PropDouble dTnDepth(1,U(100, 4),T("Depth tenon"));
PropDouble dTnWidth(2,U(50, 2),T("Width tenon"));
PropDouble dShoulderDepth(3, U(10, 0.5), T("shoulder depth"));
String strFlip[] = {"Unflipped","Flipped"};
PropString propstrDir (0, strFlip, T("Lateral tenon offset dir"));
PropString propStrFlip (1, strFlip, T("Shoulder orientation"));

// tolerances
PropDouble dTolDepth(4, U(0, 0), T("Tolerance depth"));

// pegs
String strList[] = {T( "Yes"), T("No")}; 
PropString strDrillMale (2,strList,T("Drill in male beam"), 0);
int bDrillMale = strDrillMale == T("Yes");

// pegs
PropDouble dPegDiam (5,U(10, .75), T("Peg diameter"));
PropDouble dPegOffsetX(6,U(20, 2), T("Peg offset X"));
PropDouble dPegOffsetY(7,U(0, 0),T( "Peg offset Y"));
PropDouble dPegSp(8, U(15, 2), T("Peg spacing"));
PropInt iQtyPegs(0, 2, T("Peg quantity"));

if (_bOnInsert) 
{
	showDialogOnce();
	Beam bm1 = getBeam("\n"+T("Select male beam"));
	if (!bm1.bIsValid()) {
		eraseInstance();
		return;
	}
	_Beam.append(bm1);
	bm1 = getBeam("\n"+T("Select female beam"));
	if (!bm1.bIsValid()) {
		eraseInstance();
		return;
	}
	_Beam.append(bm1);
	return;
}

// check if valid
if (_Beam.length() < 2)
{
	eraseInstance();
	return;
}

int iDir = 1;
if (propstrDir == "Flipped")
	iDir = -1;
int iFlipOrient = 1;
if (propStrFlip == "Flipped")
	iFlipOrient = -1;

/////////////////////////////////////////////////////////////
// define reference point (ptTenon )
Vector3d vecXDir = _X1; // direction in which reference point will be offset
if (vecXDir.dotProduct(_X0) > 0)
	vecXDir = -vecXDir;
vecXDir *= iFlipOrient;
vecXDir.vis(_Beam1.ptCen(), 5);

double dHeight = _H0;
double dWidth = _W0;
Vector3d vecPerp = _Z0;
double dDp1 = abs(_Z0.dotProduct(_Z1));
double dDp2 = abs(_Y0.dotProduct(_Z1));
if (dDp1 < dDp2) {
	dHeight = _W0;
	dWidth = _H0;
	vecPerp = _Y0;
}
// calc length of offset
double dDp =abs( _X0.dotProduct(vecXDir));
double dAngle = acos(dDp);
double dTnLength = dHeight; // length of contact surface
Cut cutTn2(_Pt0+_Z1*dTnDepth, _Z1);
if (dDp != 0) { // not required if beams are perpendicular
	dTnLength = (dHeight )/sin(dAngle);
	// add end cut to tenon beam
	Point3d pt = _Pt0-vecXDir*dTnLength *0.5*iFlipOrient;
	Cut cutTn(pt, -vecXDir*iFlipOrient);
	_Beam0.addTool(cutTn, TRUE);
	// limit tenon depth
	_Beam0.addTool(cutTn2, FALSE);
}
else
	_Beam0.addTool(cutTn2, TRUE);// limit tenon length // in case beams are perp. add end cut

// define reference point for tenon
Point3d ptTenon = _Pt0+vecXDir*dTnLength *0.5;
//ptTenon .vis(1);


// define tenon Y Dir
Vector3d vecTnYn = _Y1*iDir;
//vecTnYn.vis(ptTenon, 1);
Point3d ppp = ptTenon+vecTnYn*dHeight*0.5;


// offset lateraly
ptTenon += (dWidth*0.5-dTnWidth)*vecTnYn;
//ptTenon .vis(2);

// calc rotation angle
double dRotAngle = 0;
dRotAngle = atan(dShoulderDepth/dTnLength);
// rotate tenon axisis
Vector3d vecTnZ = _Z1;
//_Z1.vis(_Pt0, 3);
//_Y1.vis(_Pt0, 3);

vecTnZ = vecTnZ.rotateBy(dRotAngle, _Y1*iFlipOrient);
if (vecTnZ.dotProduct(vecXDir) < 0) {
	vecTnZ = _Z1.rotateBy(dRotAngle, -_Y1*iFlipOrient);
}

//vecTnZ.vis(_Pt0, 4);

Vector3d vecTnX = vecTnYn.crossProduct(vecTnZ);
//vecTnX.vis(_Pt0, 1);

//_Z1.vis(_Pt0, 3);
//_Y1.vis(_Pt0, 2);

int iXFlag = 1;
if (vecXDir.dotProduct(vecTnX)  < 0)
	iXFlag *= -1;
// start beamcut outside of beam (in case beam are perp).
Point3d ptBc = ptTenon;// - vecTnX*2;
// define beamcut to cut tenon beam
BeamCut bc1 (ptBc,  vecTnX*iFlipOrient ,  vecTnYn, vecTnZ,
  dHeight *5, (dWidth-dTnWidth)*1.1, dTnDepth*2, 
			-1*iFlipOrient*iXFlag,-1,1);
_Beam0.addTool(bc1);

//////////////////////////////////////////////////////////////////////////////////////
// handle female beam
//////////////////////////////////////////////////////////////////////////////////////
// define pline for shoulder cutout
Point3d pta = ptTenon-vecXDir*dTnLength;
Point3d ptb = pta+_Z1*dShoulderDepth;
PLine pline(ptTenon, pta, ptb);
//pta.vis(3);
ptb.vis(4);
//pline.vis(4);
Body bd (pline, _Y1*iDir*(dWidth-dTnWidth), -1);
SolidSubtract sosu(bd);

ptTenon .vis(2);
ChamferedLap chl(ptTenon, -vecXDir*iFlipOrient, vecTnYn, _Z1, dTnLength, dTnWidth, dTnDepth+dTolDepth, iFlipOrient,1,1, _X0);
_Beam1.addTool(chl, FALSE);


// make CNC for female shoulder cutout
Line l1 (ptTenon,  ptb);
Vector3d vecHX = ptb-ptTenon;
vecHX.normalize();
vecPerp = vecHX .crossProduct(vecTnYn);
vecPerp.normalize();
if (vecPerp.dotProduct(_X0) <0)
	vecPerp = -vecPerp;
vecPerp.vis(ptb, 1);
vecHX.vis(ptb, 1);
vecTnYn.vis(_Pt0,5);
Line l2 (pta, vecPerp);
Plane pldummy(ptb, vecPerp);
Point3d ptH = l2.intersect(pldummy,0);
ptH.vis(3);
Vector3d vecHZ =  vecPerp.crossProduct(vecHX);
double dLen =(ptTenon-ptH).length();
// define housing
House ht (ptTenon, vecPerp, vecHX, vecHZ, dLen, dLen, _Beam0.dD(_Y1), -1,1,1*iFlipOrient*iDir);
ht.setDoSolid(FALSE);
_Beam1.addTool(ht, FALSE);
_Beam1.addTool(sosu); // cleanup the solid

//////////////////////////////////////////////////////////////////////////////
// pegs
//////////////////////////////////////////////////////////////////////////////
if (iQtyPegs < 1) return;

Vector3d vecPS = vecXDir ;


Point3d ptP = _Pt0+_Z1* dPegOffsetX + vecPS*dPegOffsetY;
ptP.vis(1);

double dPegL = dPegSp*(iQtyPegs-1)+dPegDiam;
int iExtraLen = iQtyPegs-2;
if (iExtraLen > 0) {
	dPegL += dPegDiam*iExtraLen;
}

Point3d ptS = ptP - vecPS*dPegL*0.5;
Point3d ptE = ptP + vecPS*dPegL*0.5;
ptE.vis(5);

double dBeamW =  _Beam0.dD(_Y1);
ptS-= _Y1*dBeamW*0.51;
ptS.vis(1);
for (int i=0; i < iQtyPegs; i++) {
	Drill dr(ptS, ptS+_Y1*dBeamW*1.1, dPegDiam*0.5);
	_Beam1.addTool(dr);
	if (bDrillMale)
	{
		_Beam0.addTool(dr);
	}
	ptS+= vecPS*(dPegDiam+dPegSp);
}

//Display something
double dSize = Unit(25, "mm");
Point3d ptDraw = _Pt0+_X0*(dTnDepth*0.5);
Display dspl (-1);
PLine pl1(_ZW);
PLine pl2(_ZW);
pl1.addVertex(ptDraw+_X1*dSize);
pl1.addVertex(ptDraw-_X1*dSize);
pl2.addVertex(ptDraw-_X0*dSize);
pl2.addVertex(ptDraw+_X0*dSize);
dspl.draw(pl1);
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
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#WS8G]T?E1
MY:_W1^5.HH`;L7^Z/RI-B_W1^5/HH`S->1?[!OOE'^I;M[4SBI->_P"0#??]
M<6_E45`!112&@04E%%`!2&C-)0`444F:8&"H&^;_`*[2?^AFG8I$^]-_UVD_
M]#-.H`3%%%&:`$I*7-)F@`IIH)II-`'3Z4B_V/9?*/\`CWC[?[(JWL7^Z/RJ
MOI0_XDUC_P!>\?\`Z"*MXI#(]B_W1^5)L7^Z/RJ3%)B@"/8O]T?E2;%_NC\J
MEQ28H`BV+_='Y4FQ?[H_*I<4F*`(MB_W1^517,MO:6TEQ<.L<,8RSGM_B?:I
M;B:&UMY+BXD6.&,9=VZ`5Y;XE\22ZY<".,&.RC.8XSU8_P!YO?\`E7%C<;'#
M0[R>R/1R[+IXRI;:*W?Z>HSQ#XAEUNXVH#%9QG]W%Z_[3>I_E6)117R52I*K
M)SF[MGWE&C"C!4Z:LD%%%%0:A1110`4444`%%%%`!1110`5T-<]70UO0ZG)B
MNA['BDI:*^V/S@2BEI,4`9VO_P#(`OO^N+?RJ&IM?_Y`%]_UQ;^55Z!"YI**
M2@!:2C-)0`444F:8!1129H`PE^]+_P!=I/\`T,TZFK]Z7_KM)_Z&:4F@`I*"
M::30`M-)I":86H`<6IA:FEJ86H`[32?^0-8_]>\?_H(JYBJFD?\`(%L/^O>/
M_P!!%7,4AC<48IV*3%`#<4F*?BDQ0`S%1SS16T$D\\BQQ1KN=VZ`4^>:*V@>
M>>18XHQN9V/`%>5>*/%$NN3^3#NCL8S\B=W/]YO\.U<>,QD,-"[U;V1Z&7Y?
M4QE2RTBMW_749XE\2S:Y<>7'NCLHS^[C[L?[S>_\JP***^1JU9U9N<W=L^]H
MT84(*G35D@HHHJ#4****`"BBB@`HHHH`****`"BBB@`KH:YZNAK>AU.3%=#V
M.BBBOMC\X"BBB@#.U_\`Y`%]_P!<6_E5:K.O_P#(`OO^N+?RJKF@`I***!!1
MFDI,TP%I,T$TW-(!<TE%%`&$I^:7_KM)_P"AFE)I@/SS?]=I/_0S2%J8#B::
M6II:HRU`#RU1LU-9ZA9Z`)&>HF>HVDJ!Y*`/2='_`.0)8?\`7M'_`.@BKM4]
M&_Y`>G_]>T?_`*"*NTAC<48IV*2@!N*9-+'!"\TSK'&@W,['``I9I8K>%YIG
M6.-!N9F.`!7E7BKQ5)K<QMK8M'8(>!T,A_O'^@KCQF,AAH7>_1'H9?E]3&5+
M+2*W?]=1OBKQ1)K=SY%N62PC/R*>#(?[Q_H*YNBBODJM6=6;G-ZL^\H4*="F
MJ=-62"BBBLS8****`"BBB@`HHHH`****`"BBB@`HHHH`*Z&N>KH:WH=3DQ70
M]CHHHK[8_.`HHHH`SM?_`.0!??\`7%OY54JWK_\`R`+[_KBW\JITP"C-)12$
M%%&:;F@!212444`%%)FBF!SQ;]Y-_P!=I/\`T,TPM37;$T__`%VD_P#0C4;/
M0`\O43/4;25"TGO0!*TE0O)43RU7>6@"5Y:KO-[U&79V"H"S'H`,DU?MO#>K
M7N#Y'DH?XICM_3K^E`'IFB_\@+3_`/KVC_\`015ZJFE1F+1[&,G)2WC4_@HJ
MY2&)3)9$AB>65U2-`69F.`!ZFG.Z11M)(P1%!+,QP`/4UY1XM\62:S*;2T9D
ML$/T,I'<^WH/\CDQ>+AAH<SWZ([\!@*F,J<L=$MWV#Q;XK?6I3:6I*6"-GT,
MI'<^WH/\CEJ**^1K5IUIN<WJ?>8?#T\/35.FK)!11169N%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!70USU=#6]#J<F*Z'L=%%%?;'YP%%%%`&=K_\`
MR`+[_KBW\JI5=U__`)`%]_UQ;^54<T`+29I**!!1124P%S249I,T`&:,TE%(
M#E9GQ<3C_IM)_P"A&J[24^599[ZY2"-Y6$S\(I./F-7(/#=_/S*8[=?]H[F_
M(?XTP,IY?>H07FD$<2-(YZ*HR?RKL+;PQ8Q8,QDG;_:.!^0_KFK<TL-C'Y%I
M&D9[A%`"_P#UZ`.0MM"O[NX\EE6$XW$R'MQV'?FMRU\(6<>#<RR3MZ#Y5_3G
M]:O:6N;F9CV10/Q)S_(5JXI`5[:RM;-=MO;QQ#_97!/U/>GW#%;:5EZA"1^5
M25'*-RJG9W5#]"P!_G0,V$18XU1?NJ`!1(Z11M)(P1%&69C@`>II6940N[!5
M49))P`*\L\8^+6U:5K&Q<BQ0_,PX\T__`!/H/QKEQ>+AAH<TM^B.[`8&IC*G
M)'1=7V&^+O%SZO(UE9,4L%/+=#,?4^WH/\CDJ**^1K5IUIN<WJ?>X;#4\/35
M.FK)!11161N%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`5T-<]7
M0UO0ZG)BNA['1117VQ^<!1110!G:_P#\B_?_`/7%OY50J_K_`/R+]_\`]<6_
ME6?F@!:2BDS3$+24F:*`"BBDH`6J1>34;EK6V9EB0XGG7M_L+_M>I[?6E9I;
MZ=K6U8HBG$\X_A_V5_VOY?6M2WMXK6!(($"1H,*HH`6&&*WA6&%`D:C`4=JD
MHJI>7@A'EQG,A[_W?_KT@$O;SR1Y<9_>'J?[O_UZRNO)ZT$DDDG)/4FBF!H:
M2OR3OWWA?P`!_J:T:I:6,66[NSL3^!Q_2KM(`II*B:#>0J;]S,3@`*"V3^5.
M_P`\UP'BOQ2+T/IVGO\`Z,#B64?\M3Z#_9_G7+BL5##0YI;]%W.W`X&IC*G)
M#;J^P[QAXO;5':PL'*V2G#N.#,?_`(G^=<=117R->O.O-SF]3[[#8:GAJ:IT
MUH%%%%9'0%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`445H0QP:
M=;)?WZ!]W-M;'_EJ?[S>B#]>@[D5"#F[(SJ5%!781QPZ9;)?7T8DD<;K:U;_
M`):?[;_['_H7TS6W_P`)'J7_`#UB_P#`>/\`PKB[R\N+^[DN;F0R2N<DG^0'
M8#TK?KOHSY;J&B/,Q,.>TJBN_P`O3^M3VZBBBOK#X0****`,[7_^1?O_`/KB
MW\JSLUHZ_P#\B_?_`/7%OY5FT`+FDHHS0(*3-%%,0549I;Z=K6U8HB'$\X_A
M_P!E?]K^7UILKS7MPUG:,45?]?<#^#_97_:_E6O;V\5K`D,*!(T&`!0,(((K
M6!(84"1H,`"I**JWEV(%VKS(1Q[>](!+R\$`V)@R']*R2222223R2:"22222
M3R2:*8!1139"5B=AU"DB@#:L!BP@]2@8_4\_UJT`2<"F11[(TC'10!^5<+XJ
M\5^>)--TV3]S]V:93_K/]E?]GW[_`$Z\N*Q4,/#FE\EW.S!8*IBZG)#;J^PS
MQ7XI^UE].T]\6P.)91_RU]A_L_S^E<A117R->O.O-SFS[_"X6GAJ:ITUI^84
M445B=`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!115^*"&RM%U
M'4$+1L2+>#.#.1W/H@[GOT'J*A!S=D9U*BIJ[%MXK>QM1J&H)O4_\>UMT,Y]
M3Z(.Y[]!WQB7=Y/?W3W%PY>1SR>@`[`#L!T`HO+V?4+IKBX?<[<<#`4#H`.P
M'85!WKH;27+';\SE2;ESSW_+R_K<=735S-=-6E'J98CH>W4445]>?`!1110!
MG:__`,B_?_\`7%OY5FUI:_\`\B_?_P#7%OY5F4Q,****`"JCO+>3M:6C;=O$
MTX_Y9^P]6_EU/8$=Y;R=K2T;;MXFG'_+/V'JW\NI[`ZEO;Q6D"PPIM1>@]?<
M^IH`+>WBM(%AA3:B]!Z^Y]34M127,,1VO(-W]T<M^0YJK<:BT<1>.!L9`W.<
M=3CIU[]\4@);N[%NNU<&0]!Z>]9))9BS$DGDD]Z&8NQ9B2QY)-)3`****`"@
M(9'2,#.]U7\"0#2JK.P502QX`%<[X@\0+&KZ?I\@)/RSSJ>OJJGT]3W^G7FQ
M6*AAX<\_DNYUX+!5,74Y(?-]BQXM\4"7?ING2YB^[/,O\?\`LJ?3U/?Z=>+H
MHKY#$8B=>;G,^_PF%IX6FJ=-?\$****Q.D****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHJ];0V]M;_`-H:B";8$B*$'#7#C^$>BCNW;IUJH0<W
M9&=2HJ<>9B0PP6EJ-0U`$PDD0P`X:X8?R4=S^`YZ8]]?W&I7;7-R^7(`4`85
M%'15'8#TIM_?SZE=M<3D;CPJJ,*BCHJCL!4`KITBN6.WYG(KRESSW_+^NHHI
M>](*7O4FB'5TU9&CZ/>:YJ"6=G'N=N68_=1>Y)]*]-_X5]_U$O\`R#_]E77A
M</5J)N*T//QN+HT9*,Y69W%%%%?4GQ`4444`9VO_`/(OW_\`UQ;^59E:>O\`
M_(OW_P#UQ;^59=,`S5"\N9))OL=L7$A&9953/ECT';<>V?K5^JEI_P`?M]_U
MT7_T!:!$]MFUMU@M8%AC'>0[F)[D@=2?7-.9'D_ULTC^P.T?D.OXYI]%`#41
M(QA%51Z`8J&^_P"/4_[Z?^A"K%5[[_CU/^^G_H0H`J444$@`DG`'>@`HK$GU
M:]4":&U7R.H\S(+#UST'ZUHV%_%J$'F("K*<.C=5-`&=XEUEK*,Z;;`K+*@,
MTO?:PSM7\.I_"N-K=\6_\AUO^N,7_H`K"KXW'U9U,1+F>SLC]"RJC"EA(<BW
M2;]6%%%%<9Z(4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!115RW
MMX(;8W]^66T4X5%.'G;^ZO\`4]OK@54(.;LB*E2-./-(=!;0V]F=2U`$6H.V
M.,'#7#C^%?0#NW;ZUB7^H3ZE=&><@8&U$486-1T51V`HU#4I]3N?-EVJJC;'
M$G"1KV51Z?SZGFJ@KJLHKEC_`,.<-Y3ESSW_`"_KJ.IPIM.%2S1"BKVDZ5=Z
MSJ$=G91[Y7ZGLH[DGL*;I6F76L:A%96<>^60_@H[D^@%>X^'/#EIX<T\00#?
M,^#-,1RY_H/05V8/!RQ$KO2*//S#,(X6-EK)[+]6+X<\/6OAW31;0?/*WS33
M$<NW]!Z"MC%%%?2PA&$5&*LD?&U*DJDG.;NV+1115$!1110!G:__`,B_?_\`
M7%OY5E5J:_\`\B_?_P#7%OY5ETP"JEI_Q^W_`/UT7_T!:M9JK9_\?M__`-=%
M_P#0%H$7:***`"J]]_QZG_?3_P!"%6*KWW_'J?\`?3_T(4`5*BN8S+:RQJ<%
MT*@_45+10`L=K!>V<,T2IED!`0--(N1T)/W#VP:S(K<6VJJT9^61&5QO#$D$
M8SC@8Y_.KR&XM6?R%AFB<Y,%P245B>67L"?<'^>3_2)[K[1<N"579'&I!$8[
M\@#.<#L.@H`Y/Q;_`,AUO^N,7_H`K"K=\6_\AUO^N,7_`*`*PJ^)QG^\3]7^
M9^CY?_NE/_"OR"BBBN<[`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M*N6MK"MK)J%\YCLHCC@_-*_4(GOZGL.:J$'-V1%2I&G'FD%M;P1P&_ORR62-
MC"\-,W]Q?ZGH!^`.+J>IS:K=^=(JQHJA(H4X6)!T4?YY/-)J6IS:G<"20+'$
M@VQ0I]R)?0?U/4GDU3%=:2@N6/\`PYP-RG+GE\O+_@CA2BD%**DM#JNZ7IEW
MJ]_%9641DF?\E'<D]A3-.TZZU6^BL[.(RS2'``[>Y]![U[EX6\,6WAK3A$FV
M2ZD&9YL?>/H/85UX3"2Q$M?A1P8_'QPL--9/9?JQWAGPS:>&[#RHL27+@&:<
MCECZ#T'M6Y117TL(1A%1BK)'QU2I*I)SF[MABDQ2T51`F:6FYI:`%HI*7-`&
M;X@_Y%^__P"N+?RK*K5\0?\`(OW_`/UQ;^595,`JK9_\?M__`-=%_P#0%JU5
M6S_X_;__`*Z+_P"@+0(NT444`%5[[_CU/^^G_H0JQ5>^_P"/4_[Z?^A"@"I1
M110`44PRQK((S(@<]%+#)I]`',:[92:AXLCM8SAI(H^<9P`@)/X`&HKC3+&%
MS$;:X"C@R+*&D!]2H&,>V1]:T+J>*W\>VSS%!&T21DN,J-T6W)]N:Z&]L4`"
M-N&?N*<0J?\`=4?/^AKYOZO&I.I+KS,^O6*G1IT8].5?>>:WMF]E<&)F#*0&
M1QT=3T(_SUR*KUTOBFU%M:V'R[26E`&PKA?D(&#SU+>G4US5>57I^SJ.)[F&
MJ^UI*?\`6CL%%%%9'0%%%%`!1110`4444`%%%%`!1110`445:MK:,PR7EY(8
M;*(X>0#ECV1!W8_IU-5"#F[(B<XPCS2V%M[>(0/>WKF*RB.&8?>D;^XGJQ_(
M#DUB:IJDNJ3JS*(H(QM@@3[L2^@]3ZGJ31J^KR:M<*WEK#;0C9;VZ?=C7^I/
M4GN:H5VJ*@N6)YTIRJ2YI?)=O^".%.%-%.%2RD.%6].T^ZU6_BLK.(R3RG"J
M/YGT%,T^QN=2O8[.SB:6>4X55_SP/>O<O"7A*V\,V7\,M]*/WTV/_'5]!_/^
M75A<)*O+RZG'CL='"P[R>R'^%?"MKX9L=JXEO)`/.GQU]AZ"N@HHKZ.$(TXJ
M,59(^.JU9U9N<W=L****L@****`(\TN:9FES0`_-&:;FES0!GZ__`,B_?_\`
M7%OY5EYK3U\_\2"__P"N+?RK+IB"JUG_`,?M_P#]=%_]`6K-5K+_`(_+[_KH
MO_H"T`7:***`"J]]_P`>I_WT_P#0A5BJ]]_QZG_?3_T(4`5*ANYC;V<\PP3'
M&SC/L,U-39$66-HW&58%2/8T`8][X?"1#SAAFZO,0I<^H`R3]":FTF6>,M9W
M)=BHW1NX(++T(.>>./SK8TZY66`V[M'#<QJ!*QVQEP.`Q9LE@>O`X)QFJ;K%
M_:P\IPYCC82D;CM+%2!ENO"D\8[>M`'+^+?^0ZW_`%QB_P#0!5C3_&E_9VOV
M>2-)E'\>=CL,8`+#D_7K[U7\6_\`(=;_`*XQ?^@"L*OCJ]:=+$S<';5_F?H.
M%P]*M@Z4:BOHOR+NJ:I/JUUY\^!@;4122%&<]\D\D\FJ5%%<<I.3YI;GH0A&
M$5&*LD%%%%(H****`"BBB@`HHHH`****`"BBK5M;(\4EU=2^190X\V7&23V5
M1W8]A^)P!51BYOEB1.<81YI;"V=K$\<EU>2F"Q@QYL@&23V11W8]A]2>!6#J
MVK2:I.GR"&UB&V"W4\1C^I/<]Z-7UA]4E1$3R+.'(@MP<A1W)/=CW/\`(`"L
MX5W1@J:Y5\W_`%T/-G.567-+Y+M_P?Z]7CI3J:.E.I,:'"K-E9W&H7<5K:1-
M+/*VU$4<DTVRL[C4+R*TM(FEGE;:B*.2:]R\'>#[?PS9^9)MEU"5?WLN.%']
MU?;^?Y`=&&PLJ\O+JSDQN-AA87WD]D2>$/"5OX9L`6"R7\JCSIO3_97V_G_+
MI***^CITXTXJ,5H?(5:LZLW.;NV%%%%69A1110`4444`5\TN:CS2YH`DS2YJ
M/-+F@"CKQ_XD%]_UQ;^59>:TM>/_`!(;[_KBW\JS<T"%JM9?\?E]_P!=%_\`
M0%JQ5>R_X_+[_KHO_H"TP+U%)10`M5[[_CU/^^G_`*$*L9JM??\`'J?]Y/\`
MT(4`5:***`&20Q3`"6)'`Y`90<4L<<<2!(T5%'15&!3J*`./\6_\AUO^N,7_
M`*`*SO[)O_*$GV27:1N`V\X]<=<>]='>PQW'CNUCE"E/+C;#G`)$>0#[9%6[
MS2#+*9HV:20MN#Q98Y]?,/!KY6KAO:U:DO[S/N*.-]C0I0_NIG"T5LZ[:>6(
M;H[1(Y:.8*>K+CYC[D'GW!/>L:O.J0<)<K/7I5%5@IH****@T"BBB@`HHHH`
M****`"BBK-I:K-YDUQ*(+.$;IYV&0@[`#NQZ`=Z<8N3Y8[D3G&$7*6R"UM5D
M22XN)1!9PX,TQ&<>@`[L>P_IDUB:SK;ZJ\<,2&"P@R((`>GJS>K'N?Z4W6]9
M.IRK#`A@T^$GR(,\^[-ZL>Y_`<"LM:]&$%3C9?/^NQY=2I*K+FEMT7]=?R_-
MXI12"E%`(>.E6+2UGOKJ*UM8FEGE;:B*,DFF6UO-=W$=O;QM+-(P5$49+$]J
M]T\%>#(/#5H)YPLFI2K^\DZB,?W5_J>];X;#2KRLMNIRXS&0PT+O5O9"^"_!
ML/AFU\Z;;+J,JXDD'1!_=7V]3WKJZ**^AITXTXJ,5H?)5:LZLW.;NV%%%%69
MA1110`4444`%%%%`%'-+FH@:=F@"3-+FH\TN:`*>NG_B0WW_`%Q;^59V:O:X
M?^)%??\`7%OY5GTQ,=5>R_X_+[_KHO\`Z`M39J"R_P"/R^_ZZ+_Z`M`%^BDI
M<T`%5[[_`(]3_O)_Z$*L57OO^/4_[R?^A"@"I1110`9I:2B@#E?$=S)9^*([
MF$XDB2%U/N%!KK[;5[#6[;SOM"!SPT$K;F!]-ORK@=F.??FN*\6_\AT_]<8O
M_0!6'7RD\7*AB*BM=-O0^YIX&&)PE)WLU%:_(Z?Q;>VSF"QM9"_EL7D.Y2`>
M`%&WCCGIZUS%%%<%:JZLW-GJ8>BJ--4UT"BBBLS8****`"BBB@`HHJQ:VOG^
M9))(L-M"NZ:=_NQK_4GH`.2:<8N3LMR9SC"+E)Z"VMIYZRS2R"&T@7=/.PR$
M']2>@'>L#6=;.I,EO;H8-/A),4)/)/=W/=C^G04NMZZ=1"6=HKPZ;"Q,<1/S
M.W0N_JQ_(#@>^..M>E3IJFK+?J>15JRK2N]NB_7U_(D'2E6D[4JTV)#Q4UM;
MS7=S';V\32S2,%1%&2QID$,MS/'##&TDLC!411DL3T`%>Y>!/!">'+?[9>A7
MU.5>>XA']T'U]3^'UVP^'E6E9;'/B\7##0N]^B'^"/!$/ANV%U=!9=3D7YFZ
MB('^%?ZG_)[&BBOH*=.-./+'8^3K5IUIN<WJ%%%%69A1110`4444`%%%%`!1
M110!E;J4&HMU*&H`E!IP-0AJ<#0!4UP_\2*]_P"N+?RJE5K6S_Q([W_KDW\J
MITQ,=4%C_P`?E_\`]=%_]`6I:AL?^/R^_P"NB_\`H"T`7Z*2ES0`57OO^/4_
M[R?^A"K%5;YU,!C!R^Y3M')QN'.*`*U+FF*ZOG:P..N#3J`%HI*1FV(6/0#-
M`''^*6+:SN/>"(CZ;!BL6MWQ<ABUTQGJL$2_D@K"KXG&?[Q/U?YGZ/E_^Z4_
M\*_(****YSL"BBB@`HHHH`***LV=FUV[G>L4$2[YIGX6)1W/^'4GBG&+D[+<
MF<XPBY2=DA+2U-RSL\BPV\2[YIW^[&OJ?Z#J3P*PM>UQ=19;.Q1X=-A.8T8_
M-(W>1_5CZ=`.!W)9KFO#4`ME8JT.FQ-E5;[TK?WW]_0=%''J3C"O3I4E25NI
MX]:LZTKO9;+]?ZV'+3AUIJTX=:IDHD[5)!%)/,D42,\CL%55&2Q/0"FQ1232
MI%$C/(Y"JBC)8GH`*]P\!>`DT")=1U%%?4W7Y5ZB`'L/]KU/X#N3K0P\JTK+
M8PQ6*AAX<SWZ(E\"^!8O#L"WU\JR:I(OU$`/\(]_4_@/?MJ**]^G3C3CRQ/E
M:U:=:;G-ZA1115F04444`%%%%`!1110`4444`%%%%`&"&IP:H0U*&H`G!I0U
M0AJ<&H$5=:/_`!)+S_KDW\JKU+K)_P")+>?]<FJ'-,!:@L?^/N^_ZZ+_`.@+
M4V:IO:W"W,DT%PH60@M$ZG!(`'52".!0!HO-&A"LWS'HH&2?H!S3U2XD^[%L
M']Z0X_0?UQ52&^N+5=K::A7N;:0<^^&Q_,U877++_ELTEN>_G1E1_P!]=/UH
M`G6R!_UTKO[+\H_3G]:L1Q1PKMB147T48IL,\-PF^&5)%]48$?I4E(!DMO#/
M_K8D?'3<H.*JOI<!^XTD?T;/\\U=I<T`93Z9<+]R2.3V8%?\:JRVUP$*O;R`
M-QE1N_EFM^B@#S3QH=WB24X(S%'P1S]T5S]=#XV_Y&:;_KG'_P"@BN>KXK&?
M[Q/U?YGZ/E_^Z4_\*_(****YSL"BBB@`HHJ>UM7NI"JE41%+R2.<)&HZLQ[`
M4XQ<G9$RDHIRD]`M;5KEV^=(XHUWRRR'"1J.K$_YST'-8&O:^MZG]GZ?OCTV
M-MWS<-.P_C?]<+V^N32^(O$$5[&NF::&33HFW,[##7+_`-]AV']U>P]S7/BO
M5HT527F>+7Q#KR[16R_5CUIXIBT\5;,T.6I(T>214C5F=CA549)/H*LZ=I.H
MZK+Y=A93W+9P?*C+`?4]!^->R^`?A\NA*NIZJBOJ1'R1Y!$`_D6]^W:M*.'G
M5E9;=S'$8NG0C=[]A_P^\!KH4*ZGJ<2MJ;CY$/(@4]O][U/;IZY[ZDS2U[E.
MG&G'EB?,5JTZTW.>X4445H9!1110`4444`%%%%`!1110`4444`%%%%`',!J<
M&J`-3@U`$P:G!JA#4X-0!7UAO^)->?\`7)J9FDU=O^)/=_\`7(TF:8AU%)FC
M-`#LT4E%`$#V%K(^\P('_OJ-K?F.:58;B+_47]R@_NNPD'_CP)_6ILTM`#5O
M=3B^\EM<#V+1'_V8?RJ5=95?^/BSNHO<)Y@_\=)/Z4RB@".Y\5:7;+Q*TS?W
M8T.1]<XK`O?&UW)E;2!(1_>?YF_P_G6%>C_B87?_`%WD_P#0C5<K0!9\0327
M&H133-ND>VA9FQU.P5E5KIJEVD2Q.T<\2C`2>-9`!Z#<"1^%(;G3IO\`7Z8(
MR?XK68I^C;A^6*^>Q64U9U)5(-.[N?5X+/:%.E&E4BU9)7WV,FBM/[%IDW^H
MU%X3_=NH2!_WTF[^0I#H5\W-LL5V/^G:59#_`-\@[OTKS*F!Q%/XH/\`/\CV
M:.9X2K\-1?/3\S-HI\L,L#E)HWC<?PNI!_6GVMK)=S>7'M``+.[G"HHZLQ[`
M>M<RBV^5+4[7.*CS-Z"V=I)>S^7&54!2[R.=JQJ.K,>P%<_X@\0)=(=,TPLN
MG(V7D(PURX_B;T7^ZO;J>:V+NVUGQ''_`&7X:TZYDTW(,MT4\L7+#N6;`"#L
MN?<\]-?1_@Q>2$/J^I10+_SRMAO;Z%C@#]:]K"X*45=*[/G<;F-.4K.5HKIU
M]7^G]6\OK5TK0-7UIL:;IUQ<C."Z(=H^K=!^)KW?2/AYX8TC:R:>MU*/^6MV
M?-/Y?='X"NI0*B*B*%51@*!@`5Z$,"W\;/*J9HE_#C]YXUI'P<U2X"OJE[#9
MJ>3'&/-?Z'H!^9KN])^&GAG2PK/:->RC^.Z;</\`OD87\P:ZS-+FNJ&%I0V1
MPU,;7J;RMZ!%%'!$L4,:1QJ,*B*`!]`*?FFYI<UT'(.S2YIF:7-`#J,TF:,T
M`.HI**`%HHS10`4444`%%%%`!1110`4444`<<&IP:H`U.#4`3AJ4-4(:G!J`
M(=6;_B47?_7,T[-0:J?^)3=?]<S4],0M%)10`N:7-)FB@!V:*;2YH`6C-)FE
MS0!P=V,WUU_UWD_]"-0%:M7(_P!-NO\`KO)_Z&:A(H`@(II6IB*:10!`5IA&
M*L$4PK0!/%J^HPH(Q=R/&/\`EG+B1/\`OELBIAK]PEM)#%;647F$&1DMERV.
M1P<@8//`%9Y6F%:EPBW=K4M5)I<J;L>WPN6AC).3M'\JDS5>`_N(_P#='\JE
MS3)),TN:CS2YH`DS2YJ/-+F@"3-+FH\TN:`),TN:9FC-`$F:,TS-+F@!^:7-
M,S2YH`=FEIN:,T`.I<TW-+F@!:*2C-`"T444`%%%%`'!AJ<&JN&]Z<&H$6`U
M.#57#4X-0,9JC?\`$JN?^N9JSFJ.I-G3+G_KF:NTQ#LTN:;FB@!U%-S2YH`6
MES29HH`6BDHH`XN<9N[G_KO+_P"AFHB*GE&;FY_Z[R_^AFHR*`(B*:14I%-(
MH`A(II%3$4TB@"`K32M3$4TB@#UZ!OW$?^Z/Y5*#5:$_N(_]T?RJ4-2&2@T[
M-0AJ<#0!*#2YJ(&G9H`DS3LU$#2@T`2YI<U%FG9H`DS2YJ/-+F@"3-+FH\TN
M:`'YI<TS-+F@!^:7-,S2YH`=FES3<T9H`?FBFYI<T`+FES3<TN:`/.`U.#>]
M5PWO3@U`%D-3@U5PU.#4`-U%O^);<?[AK1K)U!O^)=/_`+AK5IB'9HIN:6@!
M<TM-I<T`+2YIM&:`'9I:;10!R,@_TBX_Z[R_^AFFD5(P_?W'_7>7_P!#--(H
M`B(II%2D4TB@"(BFD5,13"*`(B*:14I%-(H`]/A;]S'_`+H_E4H:JT+?N4_W
M14@:D!.#2AJA#4X-0!*&IP:H0U.!H`E!IV:A#4X-0,E!I0:B!IP-`$N:7-1`
MTN:`)<TN:CS2YH`DS2YJ/-+F@"3-+FH\TN:`),TN:CS3LT`/S2YJ/-+F@!^:
M7-,S2YH`\P#4X/[U6#T\-0!8#4\-58-[TX-0`7[?Z!/_`+AK:K`O6S8S<_P&
MM[-,0M+FFT9H`=2YIM&:`'49I**`'44F:*`.7ZRW'_7>7_T-J0BG#_63_P#7
M>7_T-J4B@"(BFD5*132*`(R*:14A%(10!$132*E(II%`'?PM^Y3_`'14H:JL
M+?N4_P!T5*&I#)@U.#5"&IP:@"8-2AJA#4X-0!,&IP-0AJ4-0(FS3@U0AJ<&
MH`E!IVZH0:=NH&2@TH-1!J4-0!-FE!J(&E!H`ES2YJ/-*#0!+FES40-+F@"7
M-+FH\TN:`),T9IF:7-`'DX>GAZKBG`G-,18#T\/[U7IX/%`!>-_H<O\`NFNB
MS7,79_T27_=KIJ`'44VE%`#LT4E%`#LT4E%`"YI:2B@#G$^_/_UWE_\`0VI2
M*(_O3_\`7>7_`-&-2GK0`S%(13S24`1D4TBI*0T`1$4A%2&FF@#L8F_=)_NB
MI`U5H2?*3_=%2TADP:E#5$#3A0!,&I0U0T\=*`)0U.#5"*<*`)0U.#5$*44`
M3!J4-40IPH`E#4X&HA2B@1*&I0U1BEH`E#4H-1BE%`R7-*#48I10!(#3LU&*
+44`29HS3*6@#_]D&
`

#End
