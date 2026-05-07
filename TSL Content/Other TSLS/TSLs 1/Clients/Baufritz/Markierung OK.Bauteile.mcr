#Version 7
#BeginDescription
erzeugt eine Markierung an zwei kreuzenden Stäben. Wählen Sie zuerst alle markierenden Bauteile und dann das Bauteil, welches markiert werden soll.

Eigenschaften:
Markierseite = 1 (2,3,4)

Version: 1.0
Datum: 25.02.02
Autor: Thorsten Huck




#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Point3d pt1 = Line(_Pt1,_X0).intersect(_Plf,0);
Point3d pt2 = Line(_Pt2,_X0).intersect(_Plf,0);
pt1.visualize(3);
pt2.visualize(3);
_Z1.visualize(pt1,3);
_Z1.visualize(pt2,3);

Vector3d VecMark;
int MarkSeite[]={4,2,3,1};
PropInt MarkierSeite(1,MarkSeite,"Markierseite");

int found=0;
for (int i=0;i<MarkSeite.length();i++)
   if(MarkSeite[i]==MarkierSeite) found=i;
if (MarkSeite[found]==1) VecMark=-_Z1;
else if (MarkSeite[found]==2) VecMark=-_Y1;
else if (MarkSeite[found]==3) VecMark=_Z1;
else if (MarkSeite[found]==4) VecMark=_Y1;

Mark mrk; // default constructor
String strText;
mrk = Mark(pt1,pt2,VecMark, strText);
 // 0 is index of _Beam0
_Beam1.addTool(mrk);

_X0.vis(_Pt0,1);
_Y0.vis(_Pt0,3);
_Z0.vis(_Pt0,150);
_X1.vis(_Pt1+_X0*100,2);
_Y1.vis(_Pt1+_X0*100,3);
_Z1.vis(_Pt1+_X0*100,150);
//(c) 25.02.2002 HSB-Systems GmbH Thorsten Huck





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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!YJSE$H`1U#J5-`T[.Y3=2
MC8-0="::NAM`PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`+4$I;Y6Z]CZU29A
M.%M4351F%`!0`4`%`!0`4`%``:0Q*`$90ZX;I0--K5%-U*-@U!T)IJZ&T#"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`-"M#D$I#"@!DJ>8N.A[&AJY49<K*C`J2",
M$5!NG<2@84`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*#@Y%`%N&3S%Y^\*M.YSS
MCRLDID!0`4`%`!0`4`%`!0`E(84`-D02+COV-#1496938%201@BH-T[B4#"@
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
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`<CE&RM`FDU9CI)6<YZ?2FV*,4B.D4%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
E`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``#_V10`
`




#End
