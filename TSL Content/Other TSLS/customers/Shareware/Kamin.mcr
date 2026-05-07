#Version 7
#BeginDescription
erstellt einen Kamin
Version 1.31   12.05.2004    th@hsb-systems.de
   Dialog vor Zeichnungseingabe
   Vorschaubitmap erweitert
Version 1.3   27.02.2004    th@hsb-systems.de
   main XY alignment rotated, exhaust representation enhanced
Version 1.2   26.02.2004    th@hsb-systems.de
   second exhaust added
Version 1.1   13.02.2004    th@hsb-systems.de
   optional selection of one or more roofplanes to detect distance to roofplane or distance to ridge
Version 1.0   created 12.02.2004   Author: th@hsb-systems.de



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
U(1,"mm");

String sAr0[] = {"LAS 8", "Ø 12", "Ø14", "Ø16 ", "Ø 18", "LAS 8/18", "Ø12 Ø18", "Ø14 Ø18", T("frei")};
String sAr1[] = {T("links"), T("mittig"), T("rechts")};
String sAr2[] = {T("unten"), T("mittig"), T("oben")};
String sAr3[] = {T("Ja"), T("Nein")};
int nSide[] = {1,2,3,4};

PropString s0(0, sAr0, T("Kamintyp"));
PropString s1(1,sAr1,T("horizontale Ausrichtung"));
PropString s2(2,sAr2,T("vertikale Ausrichtung"));
PropString s3(3,sAr3,T("Wechsel generieren"),1);
PropInt n0(0,nSide, T("Seite Putztüre"));
PropInt n1(1,nSide, T("Seite Rauchabzug"));
PropInt n2(2,nSide, T("Seite Rauchabzug") + " 2");

PropDouble d0(0,0,T("Sockelhöhe"));
PropDouble d1(1,U(1200),T("Abstand Dachfläche"));
PropDouble d2(2,0,T("Durchmesser Rauchabzug"));
PropDouble d3(3,0,T("Höhe Rauchabzug"));
PropDouble d4(4,0,T("Durchmesser Rauchabzug") + " 2");
PropDouble d5(5,0,T("Höhe Rauchabzug") + " 2");
PropDouble d6(6,0,T("Breite") + " " +T("Wechselholz"));
PropDouble d7(7,0,T("Höhe") + " " +T("Wechselholz"));


double dHH[] = { U(280), U(340), U(340), U(360), U(380), U(380), U(380), U(380)};
double dBB[] = { U(280),  U(340),  U(340), U(360),  U(380),  U(620),  U(660),  U(660)};
double dDM[] = { U(80), U(120), U(140), U(160), U(180), U(80), U(120), U(140), U(100)};


if(_bOnInsert){
	showDialogOnce();
	_Pt0 = getPoint("Einfügepunkt wählen:");
	_PtG.append(getPoint("Richtung wählen:"));
	//_Beam.append(getBeam(T("Stab wählen")));
	String sMsgTxt;
	sMsgTxt = T("Dachfläche(n) wählen") + "," + T("<ESC> um abzubrechen");	
	while (1) {//
   		PrEntity ssE(sMsgTxt,Entity());
    		if (ssE.go()==_kOk) {
			Entity ents[0]; 
			ents = ssE.set();
			for (int i=0; i<ents.length(); i++) 	_Entity.append( (Entity)ents[i]);
	
    		}
    		else {// no proper selection
    			break; // out of infinite while
    }
	
}
	return;
}

Entity entRoofplane[0];
int nRoofplaneFound = FALSE;
for (int i = 0; i < _Entity.length(); i++) {
	String sEntName =_Entity[i].typeDxfName();
	if(sEntName  == "HSBROOFPOLYLINE") {
		nRoofplaneFound = TRUE;
		entRoofplane.append(_Entity[i]);
	}
}
if (nRoofplaneFound == FALSE) {
	reportMessage(T("Es wurden keine hsbCAD Dachflächen gewählt"));
	//eraseInstance();
}

_Pt0.setZ(d0);
_PtG[0].setZ(d0);
int nIndex;
for (int i = 0 ; i < sAr0.length(); i++) {
	if (sAr0[i] == s0) {
		nIndex = i;
		break;
	}
}
Vector3d vx, vy, vz;
vx = _PtG[0] - _Pt0;
vx.normalize();
vy = _ZW.crossProduct(vx);
vz = _ZW;

double dx0, dy0;
if (s1 == sAr1[1]) dx0 = dBB[nIndex] / 2;
else if (s1 == sAr1[2]) dx0 = dBB[nIndex];
else dx0 = 0;
if (s2 == sAr2[1]) dy0 = dHH[nIndex] / 2;
else if (s2 == sAr2[2]) dy0 = dHH[nIndex];
else dy0 = 0;
Point3d p0[0];
p0.append(_Pt0 - vx * dx0 - vy * dy0);
p0.append(p0[0] + vx * dBB[nIndex]);
p0.append(p0[0] + + vx * dBB[nIndex] + vy * dHH[nIndex]);
p0.append(p0[0] + + vy * dHH[nIndex]);


//maximal Height on ridge of chimney/roofintersection
double dMaxHeight=0;

//find height if one roofplane selected 
Vector3d vOffset;
if(entRoofplane.length() == 1) {
	Point3d ptRoofplane[0];
	ptRoofplane = entRoofplane[0].gripPoints();
	Plane pnRoofplane (ptRoofplane[0], ptRoofplane[1], ptRoofplane[2]);
	vOffset = pnRoofplane.vecZ();
	vOffset.normalize();
	Plane pnRefplane(ptRoofplane[0] + vOffset * d1,vOffset); 
	for (int i = 0; i < 4; i++) {
		Line lnPt0(p0[i],_ZW);
		Point3d ptMax = lnPt0.intersect(pnRefplane,0);
		if (dMaxHeight < ptMax.Z()) dMaxHeight = ptMax.Z();
	}
	
}
//find height if more than one roofplane selected 
else if (entRoofplane.length() > 1) {
	Point3d ptRoofplane[0];
	for (int i = 0; i < entRoofplane.length(); i++) {
		ptRoofplane = entRoofplane[i].gripPoints();
		for (int j = 0; j < ptRoofplane.length(); j++)
			if (dMaxHeight < ptRoofplane[j].Z()) dMaxHeight = ptRoofplane[j].Z();
	}
	dMaxHeight = dMaxHeight + d1; 
}
// display box
Display dpPlan(0);
dpPlan.textHeight(U(70));
PLine plPlan(_ZW);
plPlan.addVertex(p0[0]);
plPlan.addVertex(p0[1]);
plPlan.addVertex(p0[2]);
plPlan.addVertex(p0[3]);
plPlan.addVertex(p0[0]);
dpPlan.draw(plPlan);

MetalPart mpChimney(plPlan,_ZW * (dMaxHeight - d0), 1);
Point3d ptChim1, ptChim2;
ptChim1 = (p0[0] + p0[1] + p0[2] + p0[3])/4;
ptChim1.vis(2);
if (nIndex >= 5) {
	ptChim2 = ptChim1 - vx * 0.25 * dHH[nIndex];	
	ptChim1 = ptChim1 + vx * 0.25 * dHH[nIndex];
	Drill dr2 (ptChim2, ptChim2 + _ZW * (dMaxHeight - d0), U(180)/2);
	mpChimney.addTool(dr2);
}
Drill dr1 (ptChim1, ptChim1 + _ZW * (dMaxHeight - d0), dDM[nIndex]/2);
mpChimney.addTool(dr1);


/* display circle
Point3d p1 = p0[0] + + vx * dBB[nIndex] * 0.2  + vy * dHH[nIndex] * 0.5;
PLine plPlan1(_ZW);
plPlan1.addVertex(p1 );
plPlan1.addVertex(p1 + vx * dBB[nIndex] * 0.6,1);
plPlan1.addVertex(p1,1 );
dpPlan.draw(plPlan1);*/

//display text
double dTxtOffset = U(30);
if (n0 == 1)
dpPlan.draw("PT", p0[0] + vx * 0.5 * dBB[nIndex] - vy * dTxtOffset , vx, vy, 0, -1);
else if (n0 == 2)
	dpPlan.draw("PT", p0[1] + vy * 0.5 * dHH[nIndex] + vx * dTxtOffset , vy, -vx, 0, -1);
else if (n0 == 3)
	dpPlan.draw("PT", p0[2] - vx * 0.5 * dBB[nIndex] + vy * dTxtOffset , -vx, -vy, 0, -1);
else if (n0 == 4)
	dpPlan.draw("PT", p0[3] - vy * 0.5 * dHH[nIndex] - vx * dTxtOffset , -vy, vx, 0, -1);
else{
}


String sRATxt = T("RA");
if (d2 > 0 || d3 > 0) sRATxt = T("RA") + " d:" + d2 + " h:" + d3;
if (n0 == n1) dTxtOffset = U(120);
if (n1 == 1)
dpPlan.draw(sRATxt, p0[0] + vx * 0.5 * dBB[nIndex] - vy * dTxtOffset, vx, vy, 0, -1);
else if (n1 == 2)
	dpPlan.draw(sRATxt, p0[1] + vy * 0.5 * dHH[nIndex] + vx * dTxtOffset, vy, -vx, 0, -1);
else if (n1 == 3)
	dpPlan.draw(sRATxt, p0[2] - vx * 0.5 * dBB[nIndex] + vy * dTxtOffset, -vx, -vy, 0, -1);
else if (n1 == 4)
	dpPlan.draw(sRATxt, p0[3] - vy * 0.5 * dHH[nIndex] - vx * dTxtOffset, -vy, vx, 0, -1);
else{
}

double dTxtOffset2 = U(120) + dTxtOffset;
String sRATxt2 = T("RA2");
if (d4 > 0 || d5 > 0) sRATxt2 = T("RA2") + " d:" + d4 + " h:" + d5;
if (n0 == n2) dTxtOffset2 = U(120)+ dTxtOffset;
if (d4 > 0 || d5 > 0){
if (n2 == 1)
dpPlan.draw(sRATxt2, p0[0] + vx * 0.5 * dBB[nIndex] - vy * dTxtOffset2, vx, vy, 0, -1);
else if (n2 == 2)
	dpPlan.draw(sRATxt2, p0[1] + vy * 0.5 * dHH[nIndex] + vx * dTxtOffset2, vy, -vx, 0, -1);
else if (n2 == 3)
	dpPlan.draw(sRATxt2, p0[2] - vx * 0.5 * dBB[nIndex] + vy * dTxtOffset2, -vx, -vy, 0, -1);
else if (n2 == 4)
	dpPlan.draw(sRATxt2, p0[3] - vy * 0.5 * dHH[nIndex] - vx * dTxtOffset2, -vy, vx, 0, -1);
else{
}
}
/*
for (int i = 0 ; i < _Beam.length(); i++) {
	int nFloors = 0;
	String sIndexName = "Index" + i;
	if (_Map.getInt(sIndexName) == 0) {
		_Map.setInt(sIndexName ,TRUE);
		_Map.setEntity("bm" + i, _Beam[i]);
}
*/


#End
#BeginThumbnail
M_]C_X``02D9)1@`!``$`*0`>``#__@`?3$5!1"!496-H;F]L;V=I97,@26YC
M+B!6,2XP,0#_VP"$`#0C)RTG(#0M*BTZ-S0]3H)43D='3I]R>%Z"O:;&P[FF
MMK/0ZO_^T-W_X+.V____________ROO___________\!-SHZ3D1.F514F?_7
MMM?_________________________________________________________
M___________$`:(```$%`0$!`0$!```````````!`@,$!08'"`D*"P$``P$!
M`0$!`0$!`0````````$"`P0%!@<("0H+$``"`0,#`@0#!04$!````7T!`@,`
M!!$%$B$Q008346$'(G$4,H&1H0@C0K'!%5+1\"0S8G*""0H6%Q@9&B4F)R@I
M*C0U-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H.$A8:'
MB(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4U=;7
MV-G:X>+CY.7FY^CIZO'R\_3U]O?X^?H1``(!`@0$`P0'!00$``$"=P`!`@,1
M!`4A,08205$'87$3(C*!"!1"D:&QP0DC,U+P%6)RT0H6)#3A)?$7&!D:)B<H
M*2HU-C<X.3I#1$5&1TA)2E-455976%E:8V1E9F=H:6IS='5V=WAY>H*#A(6&
MAXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&Q\C)RM+3U-76
MU]C9VN+CY.7FY^CIZO+S]/7V]_CY^O_``!$(`9,!:`,!$0`"$0$#$0'_V@`,
M`P$``A$#$0`_`-2@!N:`$#Y/L>E,!](`H`C*<[EX/\Z`'*^X=,'T-`#J`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`JSQG<OKCDD=30!$J9=]_.#R3TZT`.1
M`),Y7@#G/0^O%`$6,J3P.??_`#_^J@!.-OOZ4`*"`",!@?S%``9"2#R"!QCU
M[F@!#QP<\=O0T`#.6)+')/M0`F3TR?2@!1WZ4`/W.5&>1CV[?_KH`=(YPJ'(
MV$X/&0*`$+@\]>Y![Y/M0!-`^1T&!T&??\J`+"G(Y&#0`M`!0`4`%`!0`4`%
M`"&@",\C!SUZ#O3`&SCICGB@!ZG(!]:0#J`"@!K)N'7!]10`@/.T]?YT`/H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&NNY2,GG]*`*S6[,6)Z]N<_K_GI0`\
MD1)C:,=0!U'YT`5G)&WGG`/!_+\:`&9QWH`.0IZ8-`#,^IH`<",C/`H`3/2@
M!10`X$CIP?7-``#V/2@`.,\9Q0`H!V$@9]3CI0!/`@8J0<@=AQCCK0!:7A1U
M_&@!:`"@`H`*`"@`H`*`$-`#,_-]!3`:?NKGNU`$@'-(!U`!0`4`-958<C-`
M#06!PWY_Y_S_`"H`DH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$QR3D\T`0O&
M,C&%X^53ZT`5&Y`8#`/%`#:`$/2@!I]*`#-``.M`#E&3TZ=0#VH`>>A'/'/2
M@!..A[>G>@!ZC/S+PJ\DG&:`)H8RZ%B/F;U_/-`%@(HZ`>WM0`I(&,]Z`%H`
M*`"@`H`*`"@`H`*`&X]*`#;DC/:@!U`!0`4`%`!0`TC<N#0!'S'U.5]^W_UO
M\_0`FH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&NH;&[&`>AH`JRQY?H<'`'/
M3TX-`%<\<<<4`(?SH`:U``!G@`YH`3O0`X'CMGUH`EP-I8'!_3_/-`!@;>#R
M>P[^U`%B.-."AZ@@<9_$T`*ARX3:V`3DCM[?EB@";!#=3M__`%T`,DA\R0,6
MX'\)%`$M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!#CRQ\H^7T']/\
M_P#UP"12",B@!U`!0`4`%`!0`4`%`!0`4`%`!0`4`!&1@]*`*$TBC(C/U.*5
MQI$-`PS0)H;UIB%R<8[4``QD<''>@!0`!ZY'Y4`/4\\#D\#'8T`2JN6W$EN.
MHX^OU[T`6HP`"`",'OF@`0I_"5/T-`#Z`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@"-D.=R'!].QH`<#D?TH`=0`4`%`!0`4`%`!0`4`%`!0
M`TL%7+'`]Z`*,]P9,A.$_G4\Q<8D`I#8X=*H@6F`TB@0G>@!W<&@!:`%!P">
M_:@"TH)<*2K;@#@#[OY4`*&\\.B=!GG'7_)H`DAC$:8'7N:`)*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`8R9.1PWK0`*^3@C!H`?0`4
M`%`!0`4`%`!0`4`,D<1IN-`&?-,\IY^5?[M2:I6(Z0!0`X52(8M,0F*!!VH`
M6@`H`4')R>:`+(C/E[0,@=QP??F@":*,(,X&XT`24`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#2,C^M`#`2K8;\#Z_\`U_\`/T`)
M:`"@`H`*`"@`H`@GG6%?4^E!48W*#N9'R_6H+$H`*`"@!131#'51(E`!0`M`
M!0,3)QG^=(.I;MKA6PC?*W;WHN#1:IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`&E0RX89'O0!'DQ'GE/7T^O^/Y^M`$U`!0
M`4`%`%6XN0F47[WKZ5/,4HE)BQ;+-N-(L*`"@`H`*`%%-$L=5$"&@`H`6@!#
MTI#0=:!WL-J2BU!==%DZ?WO\:?,*42[5$!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!#@Q'CE/3T^G^'Y>E`$@.Y<B@`)VK
MDT`4Y[K/$;8']ZIYBXQ*U(H*`"@`H`*`#[M`A%?)P00/7%58ELDSSBF2)GG&
M./6@`[XH`,\\"@!JMDD<\#G/6@8[M2';4;4EA0!-;7'E_*WW/_0:?,3*)?5@
MZ@J<@U1`Z@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@"%B(?FX'J/[W_U_P"?\@"I-.9..B>E3S%QB0TB@H`*`"@`H`*`(9G9
MFV+3)D.B92<X7:>,XY^E422_*XZ_D<4"%&<GG(S^5`"T`-8#@\`?2@!(U&.Y
M.<\]:!@S8(!'%)CB%26%`!0!)#,\1X^9?[M,&KFA&XD3<*HR'T`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$4TRPID]>PH`H22&1\
MG\!Z5!JERC*`"@`H`*`"@`H`*`*C-F5FJB!\62<=2WJ:8B90S(,X/&"IXQQ0
M(EH`*`$//KCVH`.<].,4`0.2V&(P.W%(I#U^9:DL=0`4`%`"HYC?*=:`+L5V
MDC["-I/KW/I57UL+V;Y>9%FF9A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`5I[A8_E7EOY4#42D2223R34&@E`!0`4`%`!0`4`%`!0!6E4"
M4YZ,>:HADBK\V>C8SG^@IB)N1CH!WXZT"'#IS0`$@#)XH`9PS#&,#F@!3P3D
M<'K0,BE/S8%(:'1?<J2XCJ`"@`H`*`!AN!R<$4F5"33T)4OG5`I4,0>I[BCF
M-94$W<F^WJ8_E0^9T"]:?,9^P:>KT);:%DW/(Q,C]>>E-+N14FGI'9$]49!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!2N+GC9&?JU3S%1B5:184`%`!
M0`4`%`!0`4`%`!0`R2,L`1]Y:`E$C4[F&U<9[=/RJS,L`$``CH?R_P`]*!#J
M`&/N(PIP?Y4`&X*F21D>OK0`K'Y2>GUH`K\NQSU-(LG7Y5J2@H`*`"@`H`:W
MW:3-*7Q#*DZB6U)%RF"!SWIQW,ZOP,UZU.`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`:6"KEC@>]`%&>X,F0G"?SJ>8N,2"D4%`!0`4`%`!0`4`%`!0`4
M`%`!0!&Z!CU*GOBJ"400%.=I+#@XQS09D@.7QGW&,BF(`6WM[=!0`FY75LCD
M>HZ4AC'?S!@#%`TAR+MJ2QU`!0`4`%`!0`UV"K@TF:0C]I[%?SA_=-'*/ZPN
MQJ16<;0`DG<PSGTJN5$.O*Y+;R2!O)F4[AT;L10F]F*<8M<T2Q5&(4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`,D<1IN-`&?-,\IY^5?[M2:I6(Z0!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`-*C.1D$]Q0'**H.2<]:H7*(J*O\-2/E'4`%`!
M0`4`%`!0`R654_VFH"4BJSLV,]*I*PI3<M&.A0O,B#J33(.BH$%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0!!/.L*^I]*"HQN4'<R/E^M06)0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`-+`>]*YI&FWN1R2E1[GI
M0M1U5&,?,KUH<X4`6=/3?=)D9`YH$;E`@H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`JW%R$RB_>]?2IYBE$I,6+99MQI%A0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`TL.U*YK&DWN-)-3<VC!1V&DX&305)J*NR!FW'-
M:I6.&4N9W$IDA0!HZ2G,CY]J!&I0(*`"@`H`*`"@`H`*`"@`H`*`"@`H`I7=
MP4?RU...6J6-%6D:!0`4`%`!0`4`%`!0`4`1/,J[E6F',)YW^S1RD\Q(KJ:1
M7,.H`*`"@`H`*`"@`H`*`"@`H`*`&E23R>*5C6,U%:(:<`<GFE8U4G+5;#0<
MC-(M.ZN12MDX'05I%=3EK3N[(1(W?.Q&;'7`S3<DMS$&BD09=&4>I&*%)/9@
M+Y,FW=Y;[<9SM.,4N:-[7`U=+3;:Y(ZFJ)+M`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`&)>/NN7/OMJ2A$E_A:@?,2TB@H`*`"@`H`*`"@!LK;4^7[U`2*A[FJ(
M'?W5I`/_`+S4#)D;*TBAU`!0`4`%`!0`4`%`!0`4`%`#'=5']:5[[&W*HKFD
M5F<NPSG%4E8RE/G:70DD;:,#K4Q5S>K/E5D0UH<A=T\,8K@)]XJ,8]>:YZUK
MQN`\>9%:2BZ;.X?(K$$Y_P`XI:2FN0`LY)Y9VE=\1C.[)XHJ1C&/*MP-"$*(
MEV#`/(%=$4TM226F`4`%`!0`4`%`!0`4`%`!0`4`%`#68*I)Z"@#"9MS,S?-
M4E#:`)$?;_NT#YB96S]VD4%`!0`4`%`!0`UEW+0!692,(>M40._BW4@%6@9,
MB[5I%#J`"@`H`*`"@`H`*`"@`Z4`E?1$4DNWCK_6EN:OEIZRW*S-N;)JTK&$
MI.3NPIB`DDY-`-MN["@":"?RHY4VY\P8SGIU_P`:SE#F:?8"&M`+\=TDNRW%
MO@$\`/BL%2DGS7U`UA6R32U)"F`4`%`!0`4`%`!0`4`%`!0`4`%`$-TVRV=A
MZ4`8E24%`!0`Y'VM0,F5LK2*'4`%`!0`4`%`#656^]0`GDKNIARBJBK2`=0`
M4`%`!0`4`%`!0`4`(2!0.,7+8@DE[#K_`"H2N:2FJ>BW(2<]:LYV[[A0`4`%
M`!0`4`%`%G3TWW29&0.:!&Y0(*`"@`H`*`"@`H`*`"@`H`*`"@`H`HZH?W*+
MZM05$S*D`H`*`"@!RLR_=H&3(ZG_`'J10Z@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`&8`9/6DV7&',5I)2QPOYTTNK%.KR^[`BJS(*`"@`H`*`"@`H`*`-'2
M4YD?/M0(U*!!0`4`%`!0`4`%`!0`4`%`!0`4`%`&9J3YF"9Z"I*11H`*`"@`
MH`*`"@"='S\K4B^8?0`4`%`!0`4`%`!0`4`%`!0`4`%`#7<*,4KFD8*UY;%5
MY"W':J2L1.KS:+8;5&84`%`!0`4`%`!0`4`%`&QI:;;7)'4T$EV@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@#$O'W7+GWVU)1#0`4`%`!0`4`%`!0!*DO\+4#YB6
MD4%`!0`4`%`!0`4`%`!0`4`1R2`#_/-+?8V:4%>169BQR>E6E8PG-R=V)3)"
M@`H`*`"@`H`*`"@`H`*`.@MD\N!$YX'>@DEH`*`"@`H`*`"@`H`*`"@`H`*`
M"@!K,%4D]!0!A,VYF9OFJ2AM`!0`4`%`!0`4`%`!0!(C[?E;[M`^8FI%!0`4
M`%`!0`4`%`!TH!*^B())<<=_2DE<U<HT_4@)).36ASMMN["@`H`*`"@`H`*`
M"@`H`*`"@!\*;YD3.,F@#HJ"0H`*`"@`H`*`"@`H`*`"@`H`*`"@"&Z;9;.P
M]*`,2I*"@`H`*`"@`H`*`"@`H`*`)$=E_P!V@9,&4]*15@H`*`"@`H`3(!Q0
M-Q:5RO+-GA.E40Y$5,04`%`!0`4`%`!0`4`%`!0`4`%`%O3DW70.,A1F@1M4
M""@`H`*`"@`H`*`"@`H`*`"@`H`*`*.J']RB^K4%1,RI`*`"@`H`*`"@`H`*
M`"@`H`*`'`X-)JYK"?+Z$R.,<TKENG?6.PA<TKFBI);BAO6A,B5*VJ&L_&:+
MWV!0C%7D5W<MTZ5:5C"I4<F-JB0H`*`"@`H`*`"@`H`*`"@`H`*`"@#1TJ//
MF."01Q0(T5;=P>".HH$/H`*`"@`H`*`"@`H`*`"@`H`*`"@#,U)\S!,]!4E(
MHT`%`!0`4`%`!0`4`%`!0`4`%`!0`],8XJ9'516C'5)N%`$$A._V%:QV.&I\
M3&TR`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`VM-0K:#=W.:"2PR!OJ.A]*`$5
MSG:XP?7L:`)*`"@`H`*`"@`H`*`"@`H`*`"@#$O'W7+GWVU)1#0`4`%`!0`4
M`%`!0`4`%`!0`4`%`#D_2ID;T;IM]!]2=*=]A,]N]`7Z%<YR<]:V1P2O?4*!
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!T%NFR!%QCB@DEH`:P!&#0`Q2RMACD
M=C_G_/\`4`EH`*`"@`H`*`"@`H`*`"@!K,%4D]!0!A,VYF9OFJ2AM`!0`4`%
M`!0`4`%`!0`4`%`!0`HQWH9<%%OWF*3GZ4DK#G4<M%L)V-,S3:V(JH!Y8,O/
MWA^M2DT]#5S4XZ[C*HR"@`H`*`"@`H`*`"@`H`*`"@`H`*`'PIOF1,XR:`.B
MH)"@`H`:1N7!H`CYCZ#*^W;_`.M_GZ`$@.Y<B@!U`!0`4`%`!0`4`%`%>\?9
M;/S@]*`,:I*"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!'^Y3`93`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@"WIR;KH'&0HS0(VJ!!0`4`%`!0!&0P.5_+_/\`
MG^=`#E((R*`'4`%`!0`4`%`!0!0U-\1HGJ<T%1,VI`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`$?\`AH`O73K#.J);Q,"`<;>3S7/33E&[;`;)%;)?!2&Y((5<
M8!SW]NE.,IN%P*]ZJK=N%``&.`/:M:3;@K@05H`4`%`!0`4`%`!0`4`%`!0`
M4`%`&CI"#,C]^E!)J4`%`!0`4`%`!0!&4YW+P?YT`.5]PZ8/H:`'4`%`!0`4
M`%`&5J3YG5<]!2&4Z0PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`8_WJH"[=7S>
M8/L\GRXY^7O^-<].BK>\@(+<HTPDFF(*D'D$YK2::5HH!UZ8I)#+'+N+$?+M
M(QQZTJ2DERM`5JU`*`"@`H`*`"@`H`*`"@`H`*`"@#:TU"MH-W<YH)+=`!0`
M4`%`!0`4`%`#63<.N#ZB@!U`!0`4`%`!0!BW9WW+Y]=M2404`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`$9Y.:H`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M#H+=-D"+C'%!)+0`4`%`!0`4`%`!0`4`%`!0`4`%`#7;8A8]AF@#`J2@H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`7^%J`(JH`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`'PIOF1,XR:`.BH)"@`H`*`"@`H`*`"@`H`*`"@`H`*`*]X^RV?G!/
M%`&-4E!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`C_<I@,I@%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0!;TY-UT#C(49H$;5`@H`*`"@`H`*`"@`H`*`"@`H`*`
M"@"AJ;XC1/4YH*B9M2`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`(_\-`#*H`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-'2$&9'[]*"34H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`RM2?,ZKGH*0RG2&%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#'
M^]5`)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`&UIJ%;0;NYS026Z`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`,6[.^Y?/KMJ2B"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`C/)S5`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`=!;IL@1<8X
MH)):`"@`H`*`"@`H`*`"@`H`*`"@`H`:[;$+'L,T`8%24%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`"_P`+4`150!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/A
M3?,B9QDT`=%02%`!0`4`%`!0`4`%`!0`4`%`!0`4`5[Q]EL_.">*`,:I*"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@!'^Y3`93`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@"WIR;KH'&0HS0(VJ!!0`4`%`!0`4`%`!0`4`%`!0`4`%`%#4WQ&B
M>IS05$S:D`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`1_X:`&50!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`:.D(,R/WZ4$FI0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!E:D^9U7/04AE.D,*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&/]ZJ`2@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`-K34*V@W=SF@DMT`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`8MV=]R^?7;4E$%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!
M&>6J@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`.@MTV0(N,<4$DM`!0`4`
M%`!0`4`%`!0`4`%`!0`4`-=MB%CV&:`,"I*"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`;[K4`1U0!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`/A3?,B9QDT`=%
M02%`!0`4`%`!0`4`%`!0`4`%`!0`4`5[Q]EL_.">*`,:I*"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@!'^Y3`93`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@"WI
MR;KH'&0HS0(VJ!!0`4`%`!0`4`%`!0`4`%`!0`4`%`%#4WQ&B>IS05$S:D`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`1_X:`&50!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`:6D)]^3GTH)-.@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#*U)\SJN
M>@I#*=(84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`,?[U4`E`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`;6FILLUY^]S026Z`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`,6[.^Y?/KMJ2B"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`C/+50!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`'0PILA1<8P*"22@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@#`;[U24-H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`7^%O\`=H`B
MJ@"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`5/OCZT`=)02%`!0`4`%`!0`4`
+%`!0`4`%`!0!_]D`
`

#End
