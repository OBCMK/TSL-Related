#Version 7
#BeginDescription
Version 1.2    08.06.2004   th@hsb-systems.de
   Dialogsteuerung ergänzt
   Bearbeitungsrichtung für Ausblattung geändert   
Version 1.1    08.09.2003   Author: TH
erzeugt Bohrschablone

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// © 2003-2004 Thorsten Huck hsb-Systems gmbh

setExecutionLoops(2);
U(1,"mm");
PropInt iAchsen(0,6, T("Anzahl Achsen"));
PropDouble dAchsAbstand(1,U(750), T("Achsabstand"));
PropDouble dRadius(2,U(450), T("Radius"));
PropDouble dBBlatt(3,U(100), T("Breite Blatt"));
PropDouble dTBlatt(4,U(30), T("Tiefe Blatt"));
PropDouble dOffset(5,U(55), T("Absatz"));

PropDouble dBmW(10,U(395),T("Width"));
PropDouble dBmH(11,U(42),T("Height"));
PropString sBTName(0,"Bohrschablone",T("Name"));
PropString sMat(6,"3S",T("Material"));
PropString sGK(7,"",T("Grade"));


//PropInt nInserted(9,0);
if (_bOnInsert){
	showDialog();
	_Pt0 = getPoint(T("select insertion point"));
	Beam bm;
	bm.dbCreate(_Pt0, _XW,_YW,_ZW,U(1000),dBmW,dBmH,1,1,0);
	//nInserted.set(1);

	_Beam.append(bm);
}

	_Beam[0].setMaterial(sMat);
	_Beam[0].setGrade(sGK);
	_Beam[0].setName(sBTName);
Vector3d vx = _Beam[0].vecX();
Vector3d vy = _Beam[0].vecY();
Vector3d vz = _Beam[0].vecZ();

//_Pt0 = _Beam[0].ptCen() - vx * _Beam[0].solidLength() * 0.5 -
//	vy * _Beam[0].dW() * 0.5;
_Pt0.vis(7);

Cut ct0(_Pt0 + vx * dAchsAbstand * iAchsen, vx);
_Beam[0].addTool(ct0,1);
if (iAchsen <= 1) return;

Point3d p0 = _Pt0 + vy * dTBlatt;
Point3d p1 = _Pt0 - vy * dOffset;
Point3d p2 = p1 + vy * dRadius;

PLine plCut(vz);
plCut. addVertex(p2,0);
p1.vis(1);
p2.vis(1);
p0.vis(32);

double dx,dy;
dx = (dAchsAbstand - U(120))/ 2 ;
dy = sqrt(dRadius*dRadius-dx*dx);
p2 = p1 + dx* vx + dy * vy;

//dim of radius
/*
Vector3d vxDim, vyDim;
vxDim = p2 -p1;
vyDim = vz.crossProduct(vxDim);
DimLine dl0(p2, vxDim,vyDim);
Dim dim0(dl0,"R=(<>)","(<>)",1);
dim0.append(p1);
dim0.append(p2);
*/


BeamCut bc0;
for (int i = 0 ; i <= iAchsen; i++) {	
	p2.vis(3);
	plCut. addVertex(p2,dRadius,_kCWise);
	plCut.addVertex(p2 + vx * U(120), 0);
	p1 = p1 + vx * dAchsAbstand;
	p1.vis(4);
	Point3d p00;
	if ( i == 0 ) {
		bc0 = BeamCut(p0 + vx *  dBBlatt, vx,vy,vz,dBBlatt + U(20), _Beam[0].dD(vy),_Beam[0].dD(vz)*2, -1,-1,0);
	}
	else if ( i == iAchsen ) {
		bc0 = BeamCut(p0 - vx * dBBlatt, vx,vy,vz,dBBlatt + U(20), _Beam[0].dD(vy),_Beam[0].dD(vz)*2, 1,-1,0);
	}
	else {
		bc0 = BeamCut(p0, vx,vy,vz,dBBlatt, _Beam[0].dD(vy),_Beam[0].dD(vz)*2 ,0,-1,0);
	}
	p00.vis(77);
	
	//MetalPart mp0 (p00, vx,vy,vz,dBBlatt, _Beam[0].dD(vy), _Beam[0].dD(vz),0,-1,0);
	_Beam[0].addTool(bc0);
	p0 = p0 + vx * dAchsAbstand;
	p2 = p1 + dx* vx + dy * vy;
}
FreeProfile fp1(plCut,p1 + vy * dRadius * 2);
_Beam[0].addTool(fp1);



//set display and dim
Display dp(2);
dp.dimStyle("SOFI35");

//dim blattbreite
DimLine dl1(_Pt0 - vy * U(500), vx, vy);
Dim dim1(dl1,"<>","(<>)",1);
dim1.append(_Pt0 + vx * (dAchsAbstand - 0.5 * dBBlatt));
dim1.append(_Pt0 + vx * (dAchsAbstand + 0.5 * dBBlatt));
dp.draw(dim1);

//dim blatttiefe
DimLine dl2(_Pt0 + vx * (dAchsAbstand - dBBlatt * 2), vy, -vx);
Dim dim2(dl2,"<>","(<>)",1);
dim2.append(_Pt0 + vx * (dAchsAbstand + 0.5 * dBBlatt));
dim2.append(_Pt0 + vx * (dAchsAbstand + 0.5 * dBBlatt) + vy * dTBlatt);
dp.draw(dim2);

//dim bauteilbreite
DimLine dl3(_Pt0 - vx * U(500), vy, -vx);
Dim dim3(dl3,"<>","(<>)",1);
dim3.append(_Pt0 );
dim3.append(_Pt0 + vy * _Beam[0].dD(vy));
dp.draw(dim3);

//dim bauteillänge
DimLine dl4(_Pt0 + vy * (U(500) + _Beam[0].dD(vy)), vx, vy);
Dim dim4(dl4,"<>","(<>)",1);
dim4.append(_Pt0 );
dim4.append(_Pt0 + vx * _Beam[0].solidLength());
dp.draw(dim4);

//draw dim of radius
dp.draw("R=" + dRadius,_Pt0 + vx * dAchsAbstand + vy * (_Beam[0].dD(vy) + U(50)),vx,vy,0,1);

//draw dim of radius
//dp.draw(dim0);

//draw cutting poly
//dp.draw(plCut);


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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`K?>/UI(J6[]
M1*9(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*WWC]:2*EN_42F2%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"M]X_6DBI;OU$IDA0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`K?>/UI(J6[]1*9(4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*WWC]:2*EN_42F2%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`"M]X_6DBI;OU$IDA0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`K?>/UI(J6[]1*9(4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`*WWC]:2*EN_42F2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`"DY)-`V[NXE`@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`T/LT7]S]3479G=C/LD?JWY_P#U
MJ=Q\S#[)'ZM^?_UJ+AS,8UF<?*X)]QBCF'S$;6TJY^7('<&G=#NB)E*G#`@^
MXIC$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@!0,G`ZT`
M/6"5AD(?QXI70KH>MI(>N%HN+F1*+-,<LQ/M2YA<POV2/U;\_P#ZU%PYF.%M
M$!@J3[DTKL.9B_9HO[GZFB[%=A]FB_N?J:+L+L8;2//5A^-.X^9C&LS_``N/
MQHYA\Q&;:7/W<_C3NAW1&RLOWE(^HIC&T`%`!0`4`%`!0!JUF9!0`4`%`!0`
MA&1@]*`(9+5&^[\I]J=RE(KO;2)G`W#U%5<I-$-,84`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`/CB>0_*./7M2N)NQ9CM`.9#GV'2E<ER)U54&%``J1#
MJ!!0`4`%`!0`4`%`!0`4`%`!0!"]M&^<#:?44[E)LKR6KK]WYA[55QJ1!3*"
M@`H`*`-6LS(*`"@`H`*`"@`H`*`&21)(/F'/KWIW&G8JR6K+RGS#T[U292D5
MZ904`%`!0`4`%`!0`4`%`!0`4`%`!0!+%`\O3A?4TF[";L6H[:-.2-Q]ZFY+
M;)J1(4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!E5H:A0`4`%`&K69D%`!0
M`4`%`!0`4`%`!0`4`1RPI(#D8;U%-,:=BE+$T38(X[&J3N6G<CIC"@`H`*`"
M@`H`*`"@`H`<JLYPH)-`%N*U5.7^8^G:I;(<BQ4DA0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`95:&H4`%`!0!JUF9!0`4`%`!0`4`%`!0`4`%`!0`
MC*&4JPR#0,HSVYB^8'*_RJT[EIW(:8PH`*`"@`H`*`"@!\432M@=.Y]*3=A-
MV+\42Q+@=>Y]:ENY#=Q](04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0!E5H:A0`4`%`&K69D%`!0`4`%`!0`4`%`!0`4`%`!0`4`5)[;DM&..Z_X
M529:95JB@H`*`"@`H`FA@:0@GA/6DV)NQ=55084`"H('4""@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#*K0U"@`H`*`-6LS(*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`,JM#4*`"@`H`U:S,@H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`RJT-0H`*`"@#5K,R"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#
M*K0U"@`H`*`-6LS(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`,JM#4*`"@`H
M`U:S,@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`RJT-0H`*`"@#5K,R"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@#*K0U"@`H`*`-6LS(*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`,JM#4*`"@`H`U:S,@H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`RJT-0H`*`"@#5K,R"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#*K
M0U"@`H`*`-6LS(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`,JM#4*`"@`H`M
M_;/^F?Z__6J>4GE#[9_TS_7_`.M1RARA]L_Z9_K_`/6HY0Y0^V?],_U_^M1R
MARDL$WG;OEQCWI-6):L2TA!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0!5^V?],_U_\`K57*7RA]L_Z9_K_]:CE#E#[9_P!,
M_P!?_K4<H<H?;/\`IG^O_P!:CE#E)H9?-0MC'..M)JQ+5B2D(*`"@`H`*`,J
MM#4*`"@`H`*`"@`H`*`+%K(D>[><9QCBDT3)7+'VF+^_^AJ;,FS#[3%_?_0T
M6868?:8O[_Z&BS"S#[3%_?\`T-%F%F'VF+^_^AHLPLP^TQ?W_P!#19A9A]IB
M_O\`Z&BS"S#[3%_?_0T6868?:8O[_P"AHLPLP^TQ?W_T-%F%F'VF+^_^AHLP
MLP^TQ?W_`-#19A9A]IB_O_H:+,+,/M,7]_\`0T6868?:8O[_`.AHLPLP^TQ?
MW_T-%F%F'VF+^_\`H:+,+,/M,7]_]#19A9A]IB_O_H:+,+,/M,7]_P#0T686
M8?:8O[_Z&BS"S#[3%_?_`$-%F%F'VF+^_P#H:+,+,/M,7]_]#19A9A]IB_O_
M`*&BS"S#[3%_?_0T6869GU9H%`!0`4`6K:5(XR&;!SGI4M$M7)OM,7]_]#2L
MR;,/M,7]_P#0T6868?:8O[_Z&BS"S#[3%_?_`$-%F%F'VF+^_P#H:+,+,SZL
MT"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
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
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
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
8`*`"@`H`*`"@`H`*`"@`H`*`"@`H`/_9
`

#End
