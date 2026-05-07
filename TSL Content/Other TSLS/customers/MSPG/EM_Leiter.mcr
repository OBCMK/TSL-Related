#Version 6
#BeginDescription
erzeugt eine Leiter mit 2 Holmen
# Version 1.0   17:02.2004   th@hsb-systems.de + jakob.seel@spielplatzgeraete-maier.de

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
U(1,"mm");
setExecutionLoops(2);
// declare some props
String sAr0[] = {T("Links"), T("Mitte"), T("Rechts")};
String sAr1[] = {T("Deutscland"), T("Europa")};
String sAr2[] = {T("75x75"), T("95x95"), T("75x115")};
String sAr3[] = {T("Ja"), T("Nein")};

PropString s0 (0,sAr0, T("Ausrichtung"),1);
PropString s1 (1,sAr1, T("Land"));
PropString s2 (2,sAr2, T("Querschnitt Holme"));
PropString s3 (3, sAr3, T("Bauteile erzeugen"));
PropString s4 (4, sAr3, T("Bemassung zeigen"));

double dArBB[] = { U(75), U(95), U(75)};
double dArHH[] = { U(75), U(95), U(115)};

PropDouble d0 (0,U(1500), T("Podesthöhe"));
PropDouble d1 (1,U(550), T("Breite Leiter"));
PropDouble d2 (2,U(240), T("Abstand 1. Sprosse"));
PropDouble d3 (3,U(50), T("Abstand Holme unten"));

if(_bOnInsert) {
	showDialog();
	String sMsgTxt;
	sMsgTxt = T("Pfosten wählen") + "," + T("<ESC> um abzubrechen");	
	while (_Beam.length()<2) {//
   		PrEntity ssE(sMsgTxt,Beam());
    		if (ssE.go()==_kOk) {
				Entity ents[0]; 
				ents = ssE.set();
				for (int i=0; i<ents.length(); i++) 	_Beam.append( (Beam)ents[i]);
    		}//end if
    		else {// no proper selection
    			break; // out of infinite while
			}//end else
    }// end while
	_Beam.append(getBeam(T("Geländer wählen")));
	_Pt0 = getPoint(T("Einfügepunkt wählen"));
	_PtG.append(getPoint(T("Punkt für Seite und Bezugshöhe wählen")));
	return;
}

if(_Beam.length() < 2) {
	reportNotice(T("nicht genügend Bauteile gewählt"));
	return;
}

// define vectors for leddar
Vector3d vx,vy,vz;
vz = _ZW;//Leddar always vertical

Point3d pt0;
Line ln0(_Beam[0].ptCen(), vz);
pt0 = ln0.closestPointTo(_Beam[1].ptCen());
pt0.vis(4);

_Beam[1].ptCen().vis(3);
vx = _Beam[1].ptCen() - pt0;
vx.normalize();


Point3d pt00 = _Beam[0].ptCen();
pt00.setZ(_PtG[0].Z());//bring to height PtG
//align PtG perpendicular vx
_PtG[0] = _PtG[0] - vx * vx.dotProduct(_PtG[0] - pt00);
vy = _PtG[0] - pt00;
vy.normalize();

vx.vis(pt0,1);
vy.vis(pt0,3);
vz.vis(pt0,150);
_PtG[0].vis(6);

// check left/mid/right
double dOffset = 0;
if (s0 == sAr0[0]) dOffset = -d1/2; // left
else if (s0 == sAr0[2]) dOffset = d1/2; // right

Point3d ptInsert = _Pt0 + vx * dOffset;
ptInsert.setZ(_PtG[0].Z());
ptInsert.vis(4);

// get length of studs
double dLL;
Point3d ptOK = _Beam[2].ptCen() + vz * _Beam[2].dD(vz)/2;
dLL = abs(ptOK.Z() - _PtG[0].Z());

//get index of section
int nIndex = 0;
for (int i = 0 ; i < sAr2.length(); i++) if (s2 == sAr2[i]) nIndex = i;

//calculate distance
double dSprossenAbstand;
int nAnzahlSprossen = (d0 - U(280) - d2 - d3) / U(270);
dSprossenAbstand = (d0 - U(280) - d2 - d3) / nAnzahlSprossen;

//create studs
if(s3 == sAr3[0]) {
	Beam bm;
	bm.dbCreate(ptInsert - vx * 0.5 * d1, vz, vx, vy, dLL, dArBB[nIndex], dArHH[nIndex], 1, -1, 1);
	_Beam.append(bm);
	bm.setColor(4);
	bm.setMaterial("Robinie");
	bm.setName("Leiterholm");
	assignToGroups(_Beam[0]);
	bm.dbCreate(ptInsert + vx * 0.5 * d1, vz, vx, vy, dLL, dArBB[nIndex], dArHH[nIndex], 1, 1, 1);
	bm.setColor(4);
	bm.setMaterial("Robinie");
	bm.setName("Leiterholm");
	_Beam.append(bm);
	s3.set(sAr3[1]);
}

//set dimline
DimLine dl0(ptInsert, vz, vx);
Dim dim0(dl0,"<>","{<>}",_kDimBoth);

//create drills and sprossen
Display dpSprosse(5);
Point3d ptSprosse = ptInsert + vz * d2 + vy * 0.5 * dArHH[nIndex]- vx * (0.5 * d1 + U(50));

//add dim points
dim0.append(ptInsert);

// now loop over amount of sprossen
for ( int i = 0; i <= nAnzahlSprossen; i++) {
	dim0.append(ptSprosse);
	Body bd0(ptSprosse, ptSprosse + vx * (d1 + U(100)),U(34)/2);
	Hardware( "Bolzen", "Sprosse", "", d1 + U(100), U(33.7), 1, "V2A", "");
	dpSprosse.draw(bd0);
	Drill dr0(ptSprosse, ptSprosse + vx * (d1 + U(100)),U(34)/2);
	_Beam[3].addTool(dr0);
	_Beam[4].addTool(dr0);
	ptSprosse = ptSprosse + vz * dSprossenAbstand ;
	
}

// display for planview
Display dpTxt(50);
dpTxt.addViewDirection(vz);
//dpTxt.dimStyle("HSB25");
dpTxt.draw(T("Leiter PH:") + d0, ptInsert + vy * dArHH[nIndex], vx, vy, 0, 1);

//display element view
Display dpDim(50);
dpDim.addViewDirection(vy);
dpDim.dimStyle("M-060-1");
if (s4 == sAr3[0]) dpDim.draw(dim0);

//reposition + resize beams
Point3d pCtrl = ptInsert;
_Beam[3].setPtCtrl(pCtrl - vx * 0.5 * (d1 + dArBB[nIndex]) + vy * 0.5 * dArHH[nIndex],vz);
_Beam[4].setPtCtrl(pCtrl + vx * 0.5 * (d1 + dArBB[nIndex]) + vy * 0.5 * dArHH[nIndex],vz);
_Beam[3].setD(vx, dArBB[nIndex]);
_Beam[3].setD(vy, dArHH[nIndex]);
_Beam[4].setD(vx, dArBB[nIndex]);
_Beam[4].setD(vy, dArHH[nIndex]);




#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M%J+_`%2_Y[U2V,)?$QXZBF2R"I-0H`;+_#]/ZFAE1Z_UT1'2*"@`H`*`"@`H
M`*`"@`H`*`"@`H`<$)]J5RU3;)`@'O4W-532%X`I%Z(E2+/+=/2M%#N<M3$+
M:/WDH``P!BM$K')*3D[LJS1[&R/NFLVK'33GS+7<CI&H4`%``>`0:`>B&4S,
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"U%_JE_SWJEL82^)CNQ^A
MIB(:DT"@!LO\/T_J:&5'K_71$=(H*`"@`H`*`"@`H`*`"@!0">@H&DWL/$?J
M:GF-%2[CPH7I2N:J*6P%@*+`Y)#2Y[4[$.;Z#>M,BY;#8/L:T.)H5Y54XZFB
MXE%LADD+HV0``,_J*3=T:PC:2(0,U!TBA?6BQ+DD))\K8'3`_E3L2I-H90`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!:B_U2_Y[U2V,)?$QQZ'
MZ&F(AJ30*`&R_P`/T_J:&5'K_71$=(H*`"@`H`*`"@`H`<$)[4KE*#8\1@=>
M:GF-532W'\`>E(TT0TN.W-.Q+FN@TL33L9N38E,04`%`%JM#C(7^^WUI%K8!
M]UOI_44AWLU_71B4%-M[A02,E^_^`_E0RH[??^8RD4%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`6HO]4O\`GO5+8PE\3''H?H:8B&I-`H`;+_#]
M/ZFAE1Z_UT1'2*"@`H`*`#K0&X\1D]>*FYJJ;ZCP@':E<T4$A20*5BG)(:7]
M*JQFY]AI.>M,ANX4`%`!0`=:`L)D>M`KHMUH<A"_WV^M(M;`O1OI_44`^@E(
M84`,E^_^`_E0RH[??^8RD4%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`6HO]4O\`GO5+8PE\3''H?H:8B&I-`H`;+_#]/ZFAE1Z_UT1'2*"@!0I/
M04KE*+>P\1^II<QJJ7<>``..*DT22$+@>].Q+FD-+$^U.Q#DV)3)"@`H`*`"
M@!,CZT"NA"<TR6[BQC,B@^HH1,MF6ZLP(7^^WUI%K851\CGV_K0#W0VD,*`&
M2_ZQOK0RH[(92*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+<8Q
M&H]JI&$MV*>A^AIB(:DT"@!LO\'T_J:&5'KZ_P"0BH3UXJ6S:--L>$`]ZFYJ
MJ:1(J%CQ0DV*I4C!:C)-R'!'XT^6VY"K*2]TC))ZTQ-M[A0`4`%`!0`=.M`;
M";O2BQ/-V&]:9.X4`%`#H_\`6I]130I;,MCJ*HYR`G)R:DU%'W#]1_6F+J)2
M&%`$<G^M?ZFAEQV0VD,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`N+]Q?H/Y59SO<#T/T-`$-3>QLHN6PN*ER[&T:/\PM3>YLHJ.PTL![T6!S2)
M8<,,L.^*N,4<E:K*]EH3UH<FXR559,,<>])JY<).+NBF1AB#VK,[$[JX4#"@
M+"9'UH%="$GZ4[$N3$H$%`!0`4`%`#H_]8GU%"%+9EL=15G.R"I-11]P_4?U
MIBZB4AA0!')_K7^IH9<=D-I#"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`+8.$4^PJKV1BH\TK+NQ"QK-R9UQH16^HPD"I-M$-+^E.Q#GV&DD]:9
M#;>X4Q$T/^K_`!_PJH['/5^+Y?YDCR%5&.I[U5S-139"26.2<U)HE8;)Q(V?
M4U+W-HZ17H,W>GZT6'S=A"<TR&[B4`%`!0`4`%`!0`4`.3[Z_6@3V+8ZBK.=
MD%2:BC[A^H_K3%U$I#"@".3_`%K_`%-#+CLAM(84`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0!:/^J'^Z*<MB*7\3[_U(B2!6:.MMI#:HS"@`H`*`
M)H?]7^/^%5'8YZOQ?+_,67HOXTV3$CI%$<G^M?ZFAEQV0VD,*`"@`H`*`"@`
MH`*`"@!R??7ZT">Q;'459SL@J344?</U']:8NHE(84`1R?ZU_J:&7'9#:0PH
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"RW^J7Z#^5$MA4?C?S_,
MB;M4HWD)3)"@`^M`>HF1]:+"YD6(O]4OO5K8YIN\@EZ+^-#")'2*(Y#F1B/4
MTF7'9#:!A0`4`%`!0`4`%`!0`4`.3[Z_6@3V+8ZBK.=D%2:BC[A^H_K3%U$I
M#"@".3_6O]30RX[(;2&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`6B,QK]!_*FU=$4Y*,]>NGXD+=14(Z9;@%/>F0VEN+@"G8AS[#9?O_@/Y4V3
M';[_`,QE(HM1?ZI?\]ZI;&$OB8DO8?C0QQ&I]]?K0-[$%2:A0`4`%`!0`4`%
M`!0`4`%`#D^^OUH$]BV.HJSG9!4FHH^X?J/ZTQ=1*0Q5&6`]30#V(6.YB?4Y
MI%I65A*!A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%Q>%7Z"K.=
M[B,!M8XYI61?/)V5R*D,*`&2_?\`P'\J&5';[_S&4BBU%_JE_P`]ZI;&$OB8
MDO4?2ACB-3[Z_6@;V(*DU"@`H`*`"@`H`*`"@`H`*`)(/]:/Q_E36Y$_A+(Z
MBJ,605)J+T3ZG^7_`.NF+J)2&*GWU^M,3V(*DU"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@"Z>IJSF0UON-0-;D52:!0`R7_6'VX_*AE1V&4B
MBU%_JE_SWJEL82^)B2]1]*&.(U/OK]:!O8@J34*`"@`H`*`"@`H`*`"@`H`D
M@_UH_'^5-;D3^$L=C]#5&1#4F@I^X/J?Z4Q=1*0Q4^^OUIB>Q!4FH4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`73U-6<R&O\`<-!2W(JDL*`(
MY/\`6O\`4T,N.R&TAEJ+_5+_`)[U2V,)?$Q)>H^E#'$:GWU^M`WL05)J%`!0
M`4`%`!0`4`%`!0`4`20?ZT?C_*FMR)_"6#T/T-49$-2:"G[@^I_I3%U$I#%3
M[Z_6F)[$%2:A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!=/4U
M9S(;)]S\:3*CN14BPH`CD_UK_4T,N.R&TAEJ+_5+_GO5+8PE\3$EZCZ4,<1J
M??7ZT#>Q!4FH4`%`!0`4`%`!0`4`%`!0!)!_K1^/\J:W(G\)8/0_0U1D0U)H
M*?N#ZG^E,742D,5/OK]:8GL05)J%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`%T]35G,ALGW/QI,J.Y%2+"@".3_6O]30RX[(;2&6U^XOT%6<[
MW&R]1]*3*B-3[Z_6@;V(*DU"@`H`*`"@`H`*`"@`H`*`)(/]:/Q_E36Y$_A+
M!Z'Z&J,B&I-!3]P?4_TIBZB4ABI]]?K3$]B"I-0H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`NGJ:LYD-D^Y^-)E1W(J184`1R?ZU_J:&7'9#:
M0RXOW%^@_E5G.]R.3[_T%)EQV$'?Z'^5(;(*1H%`!0`4`%`!0`4`%`!0`4`2
M0?ZT?C_*FMR)_"6#T/T-49$-2:"G[@^I_I3%U$I#%3A@?3FF)[$%2:A0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!=/4U9S(;)]S\:3*CN14BP
MH`CD_P!:_P!30RX[(;2&7%^XOT'\JLYWN1R??/X4F7'80=_H?Y4AO_+\R"D:
M!0`4`%`!0`4`%`!0`4`%`$D'^M'T--$3V+!Z'Z&J,B&I-!3]P?4_TIBZB4AB
MCO\`0_RH!_Y?F04C0*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`<
M@!=0>A(H$]$6ZLP&R?<_&DQQW(J184`1R?ZU_J:&7'9#:0RXOW%^@_E5G.]R
M.3[Y_"DRX["#O]#_`"I#?^7YD%(T"@`H`*`"@`H`*`"@`H`*`)K?[[?3^HIH
MSJ;$QZ'Z&J,R&I-!3]U1^/\`G\J8EN)2&*._T/\`*@'_`)?F04C0*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`='_K4^HIH4MF6ZHP&R?<_&DQQW
M(J18J??7ZTQ/8@J34*`+B_<7Z#^56<[W(Y/OG\*3+CL(._T/\J0W_E^9!2-`
MH`*`"@`H`*`"@`H`*`"@"6%@K$GTJXQ;(FKDQ(:,D4-6,[69%4EBMT7Z?U-,
M2ZB4ABCO]#_*@'_E^9!2-`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@!T?\`K4^HIH4MF6ZHP&2_='U-)CCN1TBQ4^^OUIB>Q!4FH4`7%^XOT'\J
MLYWN1R??/X4F7'80=_H?Y4AO_+\R"D:!0`4`%`!0`4`%`!1N`H4FM%3;%<=@
M"M%&*`4`L<**;D)NQ*JE8FS64G<S;3:&5!0K=%^G]33$NHE(8H[_`$/\J`?^
M7YD%(T"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'1_ZU/J*:%+9
MENJ,!DO1?QI,J)'2*%3[Z_6F)[$%2:A0!=/4U9S(BD^^?PI,TCL(._T/\J0W
M_E^9!2-`H`*`"@`H`7&::BWL`NWUK54^XKB\#I5JRV$(34N:&)FLW-L9+;_?
M;Z?U%2C.IL2M]QJHS6Y%4F@K=%^G]33$NHE(8H[_`$/\J`?^7YD%(T"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`'1_ZU/J*:%+9ENJ,!DO1?QI,
MJ)'2*%3[Z_6F)[$%2:A0!=/4U9S(A?[[?6D:+83HK'T'_P!:D/JB&D:!0`4`
M*`35JFV*XN`.M:*$4`N:IRL`TFLW/L%@S6;DV,2D`4`36_WV^G]131G4V)6^
MXU49K<BJ305NB_3^IIB742D,4=_H?Y4`_P#+\R"D:!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`#H_\`6I]130I;,MU1@,EZ+^-)E1(Z10J??7ZT
MQ/8@J34*`+IZFK.9$+_?;ZTC1;"'[C_3^HI#ZK^NA#0DWL:#@OK6BI]Q7%X%
M:)*.P"$TG.P"9K)S?0+"5`PH`*`"@`H`FM_OM]/ZBFC.IL2M]QJHS6Y%4F@K
M=%^G]33$NHE(8'[C_3^HH#JOZZ$-(T"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`'Q#,J^QS31,MF6JHQ&2]%_&DRHD=(H5/OK]:8GL05)J%`%T]
M35G,B%_OM]:1HMA/X6^G]13C:^H^J_KH,SBMKI%B$U#FOZ_K_,+"9K-R;&)4
M@%`!0`4`%`!0`4`36X^9CVQBFC.H2M]QJHS6Y%4F@K=%^G]33$NHE(8'[C_3
M^HH#JOZZ$-(T"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)(/]:/
MQ_E36Y$_A+-49#)>B_C2942.D4*O!SZ#/Y4`R"D:!0!=/4U9S(A?[[?6D:+8
M0_<?Z?U%"=A]5_70AI-W-`I`%`!0`4`%`!0`4`%`!0!-"P56SWQ6D8MF<U<E
M8@QD^M)Z$+<BJ2Q7ZCZ"F)"4A@?N/]/ZB@.J_KH0TC0*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`D@_UH_'^5-;D3^$LU1D1R]A^-)E1&4BA1W^
MA_E0#_R_,@I&@H&3@4`7#U-6<R(7^^WUI&BV$/W'^G]12'U7]="&D:!0`4`%
M`!0`4`%`!32N`X*:T5-]17%P!6BBEL`H#-]T4.0FTB4J5BP3W_QK&3N9WO(9
M4E"OU_`?RIB0E(8'[C_3^HH#JOZZ$-(T"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`)(/]:/Q_E36Y$_A+-49$<O4?2DRHC*10H[_0_RH!_Y?F04
MC0='_K4^HIH4MF6ZHP(7^^WUI%K80_<?Z?U%(?5?UT(:1H%`!0`4`%`"@$U2
MBWL`NWUK14TMQ7%X'2M-%L(0FLW-#L)FLW)L9-;]&_#^M",JG0DD^Y^-#)CN
M14BQ7Z_@/Y4Q(2D,#]Q_I_44!U7]="&D:!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`$D'^M'X_RIK<B?PEFJ,B.7J/I2941E(H4=_H?Y4`_\OS(
M*1H.C_UJ?44T*6S+8ZBJ.=D%2:@W$;>^!_7^E`+<AI&@4`%`"A2:T5-O<5QV
M`*T4(H`S3<K`-S6;GV"PE9MM[C"D`4`3V_1OP_K5(RJ="23[GXT,F.Y%2+%?
MK^`_E3$A*0P/W'^G]10'5?UT(:1H%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`20?ZT?C_*FMR)_"6:HR(Y>H^E)E1&4BA1W^A_E0#_R_,@I&@Z/
M_6I]130I;,MCJ*HYV05)J(_^J/U']:!K?^O(CQ0HM[%BA?6M53[BN+P.E6K+
M80A:I<T.PF:S<VQB5`!0`4`%`!0!/;]&_#^M4C*IT))/N?C0R8[D5(L5^OX#
M^5,2$I#$;B-O<@?Y_*@:W(J184`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0!)!_K1]#31$]BS5&1'+U'TI,J(RD4*._T/\J`?^7YD%(T'1_ZU/J*:
M%+9EL=15'.R"I-0/^K.?4?UJX6OJ"W_KR&9K7FL6(36;GV"PF:S<FQB4@"@`
MH`*`"@`H`*`)[?HWX?UJD95.A))]S\:&3'<BI%BOU_`?RIB0E(8C_P"J/U']
M:!K?^O(BI%A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$UO]]OI_
M44T9U-B>J,R.7J/I2941E(H.@8^@/^%`$-(T'1_ZU/J*:%+9EL=15'.R"I-1
M&_U1^H_K3O8:W_KR(JFY84`%`!0`4`%`!0`4`%`!0!-"P53GN16D8,SFKDLG
MW/QJ61'<BI%BOU_`?RIB0E(8C_ZH_4?UH&M_Z\B*D6%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`36_WV^G]131G4V)ZHS(Y?O`>@I,J.PRD4!^X
M_P!/ZB@.J_KH0TC0?$,RK]<TT3+9EH=15&#(*DU$?_5'ZC^M`UO_`%Y$5(L*
M`"@`H`*`"@`H`*:3>P#@OK6BI]Q7%X%:));"'*K/TZ4.0FTB1AMB`)YS6,F0
MM7<94E"O]]OK3$MA*0Q'_P!4?J/ZT#6_]>1%2+"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`)K?[[?3^HIHSJ;$]49D4GWS^%)EQV&TA@?N/]/ZB
M@.J_KH0TC0D@_P!:/Q_E36Y$_A+(ZBJ,605)J(_^J/U']:!K?^O(BI%A0`4`
M%`!0`H!-6H-@+MQUK14TMQ7%SCI5WLM!"$UFYH=A,UFY-C+$'^J_$_TH1C/<
M67HOXT,(D=(H5_OM]:8EL)2&(_\`JC]1_6@:W_KR(J184`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0!-;_?;Z?U%-&=38GJC,BD^^?PI,N.PVD,#]
MQ_I_44!U7]="&D:$D'^M'X_RIK<B?PE@]#]#5&1#4F@C\1CW/\O_`-=`X[_U
M_70BI%A0`4;@."FM53?45Q<`5HHJ(`32<K`-S6;J=@L)4-M[C"D`4`68/]5^
M)_I5(QGN++T7\:&$2.D4*_WV^M,2V$I#$?\`U1^H_K0-;_UY$5(L*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`FM_OM]/ZBFC.IL3U1F12??/X4F
M7'8;2&!^X_T_J*`ZK^NA#2-"2#_6C\?Y4UN1/X2P>A^AJC(AJ3023[B_4_TH
M8X[OY?J1@$TU%O8L4+ZUJJ:6XKB\#I5Z):"$+5FZB]1V$S6;DV,2I`*`"@`H
M`*`+,'^J_$_TJD8SW%EZ+^-#")'2*%?[[?6F);"4AB/Q']3_`"__`%T#6Y%2
M+"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`)K?[[?3^HIHSJ;$]4
M9D4GWS^%)EQV&TA@?N/]/ZB@.J_KH0TC0D@_UH_'^5-;D3^$L'H?H:HR(:DT
M!L;%SZG^E:02Z@M_Z\QA-:.5BQI-92G?8+"5#;>XPI`%`!0`4`%`!0`4`68/
M]5^)_I5(QGN++T7\:&$2.D4*_P!]OK3$MA*0Q)/N+]3_`$H8X[OY?J14BPH`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@">W'WCWX%-&=3H351F12?
M?/X4F7'8;2&!^X_T_J*`ZK^NA#2-"2#_`%H_'^5-;D3^$L'H?H:HR(:DT$D^
MXOU/]*=VD.._]>9%4EA0`4`%`!0`4`%`!0`4`%`$\3!4P>N?\*T4'8SDKNX^
M7HOXU+)B1TBA7^^WUIB6PE(8DGW%^I_I0QQW?R_4BI%A0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`$]OT;\/ZU2,JG0FID$4GWS^%)EQV&TAB/\`
MZH_4?UH&M_Z\B*D62P#,F?0&FB)[$YZ'Z&J,B&I-!)/N+]3_`$H8X[OY?J14
MBPH`*`"@`H`*`"@!<4U%O8!0OK6JI]Q7%X'2K5EL(<J,PST%)R[_`("<DB63
M[JY]_P"E8LB.Y'2*%?[[?6F);"4AC9/NJ.^3_2ACCO\`UYD=(L*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`GM^C?A_6J1E4Z$U,@A?[[?6D6MA*
M0Q'_`-4?J/ZT#6_]>1%2+)K?[[?3^HIHSJ;$QZ'Z&J,R&I-!)/N+]3_2ACCN
M_E^I%2+"@`H`*`"@!0":M4VQ7';0.M:*$5N%PS5-V0A"?QK-S7J.PF:AR;&6
M8O\`5+_GO0MC"7Q,27^$?C0QQ&I]]?K0-[",0O4\^E(:U&&0_P`(Q_.BY2CW
M&4B@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`GM^C?A_6J1E4
MZ$U,@A?[[?6D6MA*0Q'_`-4?J/ZT#6_]>1%2+)K?[[?3^HIHSJ;$K?<:J,UN
M15)H-E^ZH^I_S^5#''J1TBPH`*:3>P#@M:*EW%<7@5HDEL`$TG)(!N:S=3L%
MA*SW&%`!0!:B_P!4O^>]4MC"7Q,27J/I0QQ&I]]?K0-[$%2:A0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$]OT;\/ZU2,JG0FID$+_?;Z
MTBUL)2&(_P#JC]1_6@:W_KR(J19-;_?;Z?U%-&=38E;[C51FMR*I-!LO\/T_
MJ:&5'K_71#`"::@V4+M]:U5-+<5Q<XZ5=[;"$+5FZB'83-9N38Q*D`H`*`"@
M`H`M1?ZI:I&,MQ)>H^E#"(U/OK]:!O8@J34*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`GM^C?A_6J1G4Z$U,S(7^^WUI%K82D,1_]4?J
M/ZT#6_\`7D14BR:W^^WT_J*:,ZFQ*WW&JC-;D52:`^/E^G]36T$K#CU_KH,)
MJG*VY0TFLG/L%A*AMO<84@"@`H`*`"@`H`*`)(I-AP3\IIID2C<FD&2#VQU[
M4V1$B+A3\O)'Y4KE\M]R*D6%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`3VX^4GU.*I&4WK8FID$+_?;ZTBUL)2&(_P#JC]1_6@:W_KR(
MJ19+;_?/TIHB>Q,WW&JC);D52:#9?X?I_4TVW:PX]?Z[$=26%`!0`4`%`!0`
M4`%`!0`Y0#U8`#_/^?YTFP!EQR#D'H:$P$R2`,\#I3`2@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`LP?ZK\3_2J1C/<DIDD+_?;Z
MTBUL)2&))_JQ[D_Y_6ACCN14BR:W'+'TXIHSF^A*WW&JC-;D52:#9?X?I_4T
M,J/7^NB(Z104`%`!0`4`%`"@%C@`D^@HV`4*=^UOE/OVI7TN@')QV(9>O'..
M_7H1_GH:3`=*X=1\VYL\<'@?C_\`7QZTHJS`C#<$$9'\C56`;3`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"Q!_JS]:I&4]R4=1
M3,R`G)R:DU"@!)/N+]3_`$H8X[OY?J14BR>WZ-^']:I&53H2/]PTR5N15)8V
M7JH]!0RHD=(H*`"@`H`4#)QD#ZT`!!!P>#0!(#M0$X'3C/WOP]OICUYZQN_Z
MT`21PQ&W)P>K?RQZ"FD`AD)*G^)>AI\H#*8!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!8MR-A'?.:I&4]R4=13,V05)J%`
M"2?<7ZG^E#''=_+]2*D63V_1OPIHSJ="23[GXTV1'<BI%C)?O_@/Y4,J.WW_
M`)C*104`.VX;:Q"^YI7`<JYPR@$=\]!_^OM^G(I-]&`X!58D%6&,`D9`/OQ]
M<<?_`%EJP&R$'!+;G[D=#^??_/6F@(ZH`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`56*L".HH$U=6+<;!\$>O(]
M*M&$E8AJ30#Q]XX^M`>@QV#``=J"DK#*11-`P!*G^*FC.:ZDLGW/QILB.Y%2
M+&2_?_`?RH94=OO_`#%:,*J]6+C(QT_^N?Y5"=WZ%"[U``\OYAPV>_\`A^6?
M?U+/O_7Z@(=H.QR<#D$=Q_GI[]?8UW0#=[9))SD8.:=D`VF`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M/CD,;9'([BFG8F4>9`9#VXHN'*,I%!0`4`%`$XE#1X8G(/YT[F?*T]",R?W1
MM_G1<I1[C*10Y78#&YMIZ@'&:32`';<<XQ@8H2L`VF`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
)0`4`%`!0`/_9
`

#End
