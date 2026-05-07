#Version 7
#BeginDescription
Baufritz-Stützenfuss
Automatisch erzeugt durch Helmut Jäger 11.11.2002
Eigenschaften:
---
Version 1.2   2006-03-16   th@hsbCAD.de
   - Höhe wird als Fahne dargestellt
Version 1.1   2006-03-15   dr@hsb-cad.com
 - Basishöhe als Nur-Lese-Eigenschaft verfügbar

Version: 1.0
Datum: 11.11.02
Autor: Helmut Jäger



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
//Version No. 1.1 ,2006-03-15, David Rueda (dr@hsb-cad.com), TSL Team, Quito, Ecuador.
// - Added height from _PtW as read-only property 

	PropString sDimStyle(0,"HSB-Nummerierung",T("Dimstyle"));
	PropInt nColor (0,3,T("Color"));


_X0.vis(_Pt0,1);//zeigt Vektor X von Stab 0 an
U(1,"mm");//lege mm als Standardeinheit fest
Point3d p1=_Pt0-_X0*U(200);//definiere Punkt p1 relativ von _Pt0- 200mm
//die nächste Zeile war der Originalcode:
//Cut endcut (_Pt0, _Z1);
//die nächste Zeile ersetzt den Punkt _Pt0 durch p1 und schiebt dadurch den Schnitt vom Fundament weg
Cut endcut (p1, _X0);

//Prop
PropDouble prHeightWCS (0, 0, "Height from WCS");

// The automatic generated contents;
//Cut endcut (_Pt0, _X0);
_Beam0.addTool(endcut,1);
View vxy(_Pt0, _X0, _Y0, 0,0, U(200), U(200), 1);
View vyz(_Pt0, _Y0, _Z0, U(400),U(400), U(200), U(200), 1);
View vxz(_Pt0, _X0, _Z0, U(800),U(800), U(200), U(200), 1);


// Automatic recorded
Vector3d A_MP_PL_VEC = -_X0;
PLine A_MP_PL( A_MP_PL_VEC);
Point3d A_MP_PL_PT = _Pt0 -110*_Y0 + 35*_Z0;
A_MP_PL.addVertex( A_MP_PL_PT);
Point3d A_MP_PL_PT0 = A_MP_PL_PT + 220*_Y0;
A_MP_PL.addVertex( A_MP_PL_PT0, 0);
Point3d A_MP_PL_PT1 = A_MP_PL_PT0 -70*_Z0;
A_MP_PL.addVertex( A_MP_PL_PT1, 0);
Point3d A_MP_PL_PT2 = A_MP_PL_PT1 -220*_Y0;
A_MP_PL.addVertex( A_MP_PL_PT2, 0);
A_MP_PL.addVertex( 0);
Vector3d A_MP_VEC = -6*_X0;
MetalPart A_MP( A_MP_PL, A_MP_VEC, 1);
Vector3d A_MP_PL0_VEC = -_X0;
PLine A_MP_PL0( A_MP_PL0_VEC);
Point3d A_MP_PL0_PT = _Pt0 -192*_X0 -50*_Y0 + 50*_Z0;
A_MP_PL0.addVertex( A_MP_PL0_PT);
Point3d A_MP_PL0_PT0 = A_MP_PL0_PT + 100*_Y0;
A_MP_PL0.addVertex( A_MP_PL0_PT0, 0);
Point3d A_MP_PL0_PT1 = A_MP_PL0_PT0 -100*_Z0;
A_MP_PL0.addVertex( A_MP_PL0_PT1, 0);
Point3d A_MP_PL0_PT2 = A_MP_PL0_PT1 -100*_Y0;
A_MP_PL0.addVertex( A_MP_PL0_PT2, 0);
A_MP_PL0.addVertex( 0);
Vector3d A_MP0_VEC = -8*_X0;
MetalPart A_MP0( A_MP_PL0, A_MP0_VEC, 1);
Vector3d A_MP0_PL_VEC = -_X0;
PLine A_MP0_PL( A_MP0_PL_VEC);
Point3d A_MP0_PL_PT = _Pt0 -18*_Y0 -7.4558441*_Z0;
A_MP0_PL.addVertex( A_MP0_PL_PT);
Point3d A_MP0_PL_PT0 = A_MP0_PL_PT + 14.911688*_Z0;
A_MP0_PL.addVertex( A_MP0_PL_PT0, 0);
Point3d A_MP0_PL_PT1 = A_MP0_PL_PT0 + 10.544156*_Y0 + 10.544156*_Z0;
A_MP0_PL.addVertex( A_MP0_PL_PT1, 0);
Point3d A_MP0_PL_PT2 = A_MP0_PL_PT1 + 14.911688*_Y0;
A_MP0_PL.addVertex( A_MP0_PL_PT2, 0);
Point3d A_MP0_PL_PT3 = A_MP0_PL_PT2 + 10.544156*_Y0 -10.544156*_Z0;
A_MP0_PL.addVertex( A_MP0_PL_PT3, 0);
Point3d A_MP0_PL_PT4 = A_MP0_PL_PT3 -14.911688*_Z0;
A_MP0_PL.addVertex( A_MP0_PL_PT4, 0);
Point3d A_MP0_PL_PT5 = A_MP0_PL_PT4 -10.544156*_Y0 -10.544156*_Z0;
A_MP0_PL.addVertex( A_MP0_PL_PT5, 0);
Point3d A_MP0_PL_PT6 = A_MP0_PL_PT5 -14.911688*_Y0;
A_MP0_PL.addVertex( A_MP0_PL_PT6, 0);
A_MP0_PL.addVertex( 0);
Vector3d A_MP00_VEC = -200*_X0;
MetalPart A_MP00( A_MP0_PL, A_MP00_VEC, 1);

//Calc distance from _PtW to bottom point of shoe
prHeightWCS.set ( _Pt0.Z() );
prHeightWCS.setReadOnly ( TRUE );

//Hardware
Hardware( "Stützenfuss", "Stützenfuss", "Stützenfuss", U(""), U(""), 1, "Stahl", "Werk");
Hardware( "Schrauben", "Häko Schrauben", "Häko Schrauben", U("140"), U("10"), 4, "Stahl", "Werk");
Hardware( "Expressanker", "Upat EXA 12/15", "Upat EXA 12/15", U("113"), U("12"), 2, "Stahl", "Baustelle");

Display dp(nColor);
dp.dimStyle(sDimStyle);
if(_PtG.length() < 1)
	_PtG.append(_Pt0 + _XW * U(150) + _YW * U(100));
	
String sHeight;
sHeight.formatUnit(prHeightWCS,2,0);
sHeight = "UK " + sHeight;
dp.draw(sHeight, _PtG[0], _XW, _YW, 0,0); 
double dOff = 0.6 * dp.textLengthForStyle(sHeight,sDimStyle);
Vector3d vx = _PtG[0] - _Pt0;
vx.normalize();

dp.draw(PLine(_Pt0, (_PtG[0] - vx * dOff)));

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`$L9^6H9T4WH/I&
M@4`%`!0`4`%`!0`4`%`"-31,A*"0H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`C;[QJD8RW&TR0H`*`"@`H`*`"@`H`*`"@"2(\$5,C
M:D^A)4FP4`%`!0`4`%`!0`4`%`"'I0)B4R`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`C?K5(RGN-ID!0`4`%`!0`4`%`!0`4`%`#X
MCR:F1K2>I+4FX4`%`!0`4`%`!0`4`%`"'I0)["4R`H`*`"@`H`*`"@`H`*`"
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
MU*_@P-`"#YCA>3Z"@!_E2?W&_*@!I&W.XA2.QZ_E_D4`(9%&0H)]S_A_]?\`
M"@!C.S=3QUP.!^5`#:`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
LH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`_]D`
`




#End
