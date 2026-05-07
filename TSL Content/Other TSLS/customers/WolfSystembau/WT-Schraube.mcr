#Version 7
#BeginDescription
erzeugt ein WT-Verschraubung für die Listenausgabe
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
// © 2003 Thorsten Huck hsb-Systems gmbh
U(1,"mm");
int iBX[0];
int iSX,iWTx;
int bIsError=FALSE;
int iPaare[]={2,3,4,1};
PropInt iP(0,iPaare,"Anzahl Paare");
double dSL[]={U(160),U(190),U(220),U(245),U(300)};
String sCode[] = {"C/1","B/2","A/3","F/4","A/6","C/3","B/4","A/5","E/5","G/7","C/5","B/6","D/6","F/8","H/10","J712","C/7","I/8","A/9","E/9","G/11","I/13","C/11","E/13","G/15"};
if (_bOnInsert){
   _Beam.append(getBeam("Bauteile 1 der Verbindung wählen oder <ENTER> um fortzufahren"));
   _Beam.append(getBeam("Bauteile 2 der Verbindung wählen"));
return;
}

_Pt0=_Beam[0].ptCen();
_Beam[0].ptCen().vis(0);
_Beam[1].ptCen().vis(1);


Beam bm[0];
bm.append(_Beam[0]);
bm.append(_Beam[1]);

Point3d p0,p1,pm;
Vector3d vx,vy,vz;
vx= bm[1].ptCen()-bm[0].ptCen();
vy= vx-vx.dotProduct(bm[0].vecX())*bm[0].vecX();
vx= vx-vx.dotProduct(bm[0].vecY())*bm[0].vecY();
vx.normalize();
vx.vis(bm[0].ptCen(),1);
vy.normalize();
vy.vis(bm[0].ptCen(),3);
vz=vx.crossProduct(vy);
vz.vis(bm[0].ptCen(),150);
p0=bm[0].ptCen() + vx * bm[0].solidLength()/2;
p1=bm[1].ptCen() - vx * bm[1].solidLength()/2;

p0.vis(0);
p1.vis(1);
pm= (p0+p1)/2;
pm.vis(2);



if (bm[0].dD(vy) < bm[1].dD(vy)) {
	iBX.append(0);
	iBX.append(1);
}
else{
	iBX.append(1);
	iBX.append(0);
}

if (bm[iBX[0]].dD(vy) == U(70)){
	if (bm[iBX[0]].dD(vz) == U(140)) iSX = 0;
	else if (bm[iBX[0]].dD(vz) == U(160)) iSX = 1;
	else if (bm[iBX[0]].dD(vz) == U(180)) iSX = 2;
	else bIsError = TRUE;
}
else if (bm[iBX[0]].dD(vy) == U(80)) {
	if (bm[iBX[0]].dD(vz) == U(160)) iSX = 5;
	else if (bm[iBX[0]].dD(vz) == U(180)) iSX = 6;
	else if(bm[iBX[0]].dD(vz) == U(200)) iSX = 7;
	else bIsError = TRUE;
}
else if(bm[iBX[0]].dD(vy) == U(90)) {
	if(bm[iBX[0]].dD(vz)== U(180)) iSX = 10;
	else if(bm[iBX[0]].dD(vz) == U(200)) iSX = 11;
	else bIsError = TRUE;
}
else if(bm[iBX[0]].dD(vy)  ==  U(100)) {
	if (bm[iBX[0]].dD(vy) ==         U(140)) iSX = 3;
	else if (bm[iBX[0]].dD(vz) == U(160)) iSX = 8;
	else if (bm[iBX[0]].dD(vz) == U(180)) iSX = 12;
	else if (bm[iBX[0]].dD(vz) == U(200)) iSX = 15;
	else if (bm[iBX[0]].dD(vz) == U(220)) iSX = 16;
	else if (bm[iBX[0]].dD(vz) == U(240)) iSX = 17;
	else bIsError = TRUE;
}
else if (bm[iBX[0]].dD(vy)  == U(120)) {
	if(bm[iBX[0]].dD(vz) == U(140)) iSX = 4;
	else if(bm[iBX[0]].dD(vz) == U(160)) iSX = 9;
	else if(bm[iBX[0]].dD(vz) == U(180)) iSX = 13;
	else if(bm[iBX[0]].dD(vz) == U(200)) iSX = 19;
	else if(bm[iBX[0]].dD(vz)== U(240)) iSX = 22;
	else bIsError = TRUE;
}
else if (bm[iBX[0]].dD(vy)  == U(140)) {
	if(bm[iBX[0]].dD(vz) == U(180)) iSX = 14;
	else if (bm[iBX[0]].dD(vz)== U(200)) iSX = 20;
	else if (bm[iBX[0]].dD(vz) == U(240)) iSX = 23;
	else bIsError = TRUE;
}
else if (bm[iBX[0]].dD(vy) == U(160)) {
	if(bm[iBX[0]].dD(vz) == U(180)) iSX = 15;
	else if(bm[iBX[0]].dD(vz) == U(200)) iSX = 21;
	else if (bm[iBX[0]].dD(vz) == U(240)) iSX = 24;
	else bIsError = TRUE;
}

if (iSX<=4) iWTx = 0;
else if (iSX<=9) iWTx = 1;
else if (iSX<=15) iWTx = 2;
else if (iSX<=21) iWTx = 3;
else if (iSX<=24) iWTx = 4;
else bIsError=TRUE;

if (bIsError==TRUE) {
reportWarning("\n\nWARNUNG:\n\nDie Querschnittkombination\n\n"
+ bm[iBX[0]].dD(vz) + " / " + bm[iBX[0]].dD(vy) + " und " + bm[iBX[1]].dD(vz)
+ " / " + bm[iBX[1]].dD(vy) + "\n\nist für die WT-Verschraubung nicht definiert.\n
Bitte ändern Sie den Querschnitt oder löschen\nSie die Verbindung !");
return;
}
Point3d pT=p0 + vz *U(100);
if (pT.Z()<p0.Z()) {
	vx=-vx;
}
Display dp(6);
dp.draw(iP + "x WT-T-8,2 x " + int(dSL[iWTx]) + " (" + sCode[iSX] + " )" ,pm,vx,vy,0,0);

Hardware( "Schraube", "WT-Verschraubung", "WT-T" , int(dSL[iWTx]), U("8.2"), 2 * iP, "", "");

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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
K`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#_V0`H
`

#End
