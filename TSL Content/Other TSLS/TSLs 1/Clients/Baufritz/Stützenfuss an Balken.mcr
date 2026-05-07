#Version 7
#BeginDescription
Version 1.1   07.11.2005   th@hsbCAD.de
   - Markierungsbohrung ergänzt

Baufritz-Stützenfuss an Balken
Automatisch erzeugt durch Michael Leinsle 13.11.2002
Eigenschaften:
---

Version: 1.1
Datum: 14.11.02
Autor: Michael Leinsle, Thorsten Huck


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// diese 4 zeilen sollten in jedem skript stehen
_X0.visualize(_Pt0,1);
_Y0.visualize(_Pt0,3);
_Z0.visualize(_Pt0,150);
U(1,"mm");
//




// The automatic generated contents;
View vxy(_Pt0, _X0, _Y0, 0,0, U(200), U(200), 1);
View vyz(_Pt0, _Y0, _Z0, U(400),U(400), U(200), U(200), 1);
View vxz(_Pt0, _X0, _Z0, U(800),U(800), U(200), U(200), 1);


// Automatic recorded
Vector3d Gewinde_PL_VEC = _Z0;
PLine Gewinde_PL( Gewinde_PL_VEC);

//Dies ist der Einfügepunkt von Dir aufgezeichnet:
//Point3d Gewinde_PL_PT = _Pt0 + 18*_X0 -7.4558441*_Y0 -310*_Z0;

//so ist der Einfügepunkt relativ zur Stabunterkante
Point3d Gewinde_PL_PT = _Pt0 + 18*_X0 -7.4558441*_Y0 -(0.5*_H0+U(208))*_Z0;

Gewinde_PL.addVertex( Gewinde_PL_PT);
Point3d Gewinde_PL_PT0 = Gewinde_PL_PT + 14.911688*_Y0;
Gewinde_PL.addVertex( Gewinde_PL_PT0, 0);
Point3d Gewinde_PL_PT1 = Gewinde_PL_PT0 -10.544156*_X0 + 10.544156*_Y0;
Gewinde_PL.addVertex( Gewinde_PL_PT1, 0);
Point3d Gewinde_PL_PT2 = Gewinde_PL_PT1 -14.911688*_X0;
Gewinde_PL.addVertex( Gewinde_PL_PT2, 0);
Point3d Gewinde_PL_PT3 = Gewinde_PL_PT2 -10.544156*_X0 -10.544156*_Y0;
Gewinde_PL.addVertex( Gewinde_PL_PT3, 0);
Point3d Gewinde_PL_PT4 = Gewinde_PL_PT3 -14.911688*_Y0;
Gewinde_PL.addVertex( Gewinde_PL_PT4, 0);
Point3d Gewinde_PL_PT5 = Gewinde_PL_PT4 + 10.544156*_X0 -10.544156*_Y0;
Gewinde_PL.addVertex( Gewinde_PL_PT5, 0);
Point3d Gewinde_PL_PT6 = Gewinde_PL_PT5 + 14.911688*_X0;
Gewinde_PL.addVertex( Gewinde_PL_PT6, 0);
Gewinde_PL.addVertex( 0);
Vector3d Gewinde_VEC = 200*_Z0;
MetalPart Gewinde( Gewinde_PL, Gewinde_VEC, 1);
Vector3d Fussplatte_PL_VEC = _Z0;
PLine Fussplatte_PL( Fussplatte_PL_VEC);


//Dies ist der Einfügepunkt von Dir aufgezeichnet:
//Point3d Fussplatte_PL_PT = _Pt0 + 110*_X0 + 35*_Y0 -310*_Z0;

//so ist der Einfügepunkt relativ zur Stabunterkante
Point3d Fussplatte_PL_PT = _Pt0 + 110*_X0 + 35*_Y0 -(0.5*_H0+U(214))*_Z0;

Fussplatte_PL.addVertex( Fussplatte_PL_PT);
Point3d Fussplatte_PL_PT0 = Fussplatte_PL_PT -220*_X0;
Fussplatte_PL.addVertex( Fussplatte_PL_PT0, 0);
Point3d Fussplatte_PL_PT1 = Fussplatte_PL_PT0 -70*_Y0;
Fussplatte_PL.addVertex( Fussplatte_PL_PT1, 0);
Point3d Fussplatte_PL_PT2 = Fussplatte_PL_PT1 + 220*_X0;
Fussplatte_PL.addVertex( Fussplatte_PL_PT2, 0);
Fussplatte_PL.addVertex( 0);
Vector3d Fussplatte_VEC = 6*_Z0;
MetalPart Fussplatte( Fussplatte_PL, Fussplatte_VEC, 1);
Vector3d Kopfplatte_PL_VEC = _Z0;
PLine Kopfplatte_PL( Kopfplatte_PL_VEC);



//Dies ist der Einfügepunkt von Dir aufgezeichnet:
//Point3d Kopfplatte_PL_PT = _Pt0 + 50*_X0 + 50*_Y0 -118*_Z0;

//so ist der Einfügepunkt relativ zur Stabunterkante Kopfplatte, _H0 ist die Höhe des jeweiligen balkens
Point3d Kopfplatte_PL_PT = _Pt0 + U(50)*_X0 + U(50)*_Y0-(0.5*_H0+U(8))*_Z0;



Kopfplatte_PL.addVertex( Kopfplatte_PL_PT);
Point3d Kopfplatte_PL_PT0 = Kopfplatte_PL_PT -100*_X0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT0, 0);
Point3d Kopfplatte_PL_PT1 = Kopfplatte_PL_PT0 -100*_Y0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT1, 0);
Point3d Kopfplatte_PL_PT2 = Kopfplatte_PL_PT1 + 100*_X0;
Kopfplatte_PL.addVertex( Kopfplatte_PL_PT2, 0);
Kopfplatte_PL.addVertex( 0);
Vector3d Kopfplatte_VEC = 8*_Z0;
MetalPart Kopfplatte( Kopfplatte_PL, Kopfplatte_VEC, 1);


Hardware( "Stützenfuss", "Stützenfuss", "Stützenfuss", U(""), U(""), 1, "Stahl", "Werk");
Hardware( "Schrauben", "Häko Schrauben", "Häko Schrauben", U("140"), U("10"), 4, "Stahl", "Werk");
Hardware( "Expressanker", "Upat EXA 12/15", "Upat EXA 12/15", U("113"), U("12"), 2, "Stahl", "Baustelle");

Point3d ptDr = _Pt0 - _Z0 * 0.5 * _Beam[0].dD(_Z0);
ptDr.vis(3);
Drill dr(ptDr,ptDr + _Z0 * U(4), U(20));
_Beam[0].addTool(dr);

_Pt0.vis(2);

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"J8S]:5S1TV-((ZBF0TUN)
M0(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`GK,ZPH`0JI[4[DN"8TQ^
MAI\Q#I]AI1AVIW1#A)#>E,@*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`GK,ZPH
M`*`"@`H`",]:8FKC2BGVHNR7"+&F,]C3YB'3?0:5([4[D.+0E,D*`"@`H`*`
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
I0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0``_]D4
`



#End
