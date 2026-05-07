#Version 7
#BeginDescription
Versie 1.2   as@hsb-cad.com
Diameter als tekst naast de pijp
Versie 1.1   as@hsb-cad.com
Mantelpijp verticaal aangepast. Bovenkant mantelpijp met dakhelling mee.
Versie 1.0   j.vanheun@vurenhawa.nl
Voorbeeld script gemaakt tijdens de TSL cursus Zwolle 1.
Deze TSL is verder aangepast door J. van Heun (VURENHAWA) lengteinstelling is toegevoegd.(10-03-2004)



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm

String arStr[] = { "Vertikaal" , "Loodrecht" };
PropString strType(0,arStr,"Type");

double arDiam[]={U(200),U(100)};
PropDouble dDia(0,arDiam,"Diameter mantelpijp");

PropDouble mpLe(1,U(200),"Lengte mantelpijp");

PropString sDimStyle(1,_DimStyles, "Dimstyle");

/////////////////////////

if (_bOnInsert) {
  
  Element el = getElement(); 
  _Element.append(el);
   _Pt0 = getPoint(); // select point

  return;
}

Element el = _Element[0];
ElemZone elZn = el.zone(-5);
CoordSys cs = elZn.coordSys();
Vector3d elZ = el.vecZ();

// move the intersection point towards the element in world Z direction
Plane pl(cs.ptOrg(),cs.vecZ());
Line ln(_Pt0,_ZW);
_Pt0 = ln.intersect(pl,0);
cs.vecY().vis(_Pt0,1);

Vector3d vecD = _ZW;
if (strType==arStr[1]){ // loodrecht
  vecD=elZ;
}

Point3d pt1 = _Pt0;
Point3d pt2 = _Pt0+mpLe*vecD;
Point3d pt3 = _Pt0-mpLe*vecD;
pt1.vis();
pt2.vis();
pt3.vis();

//Create a metalpart.
MetalPart mpOut(pt3,pt2+mpLe*vecD, 0.5*dDia);
//make a drill. Length of drill 1000 drawing units (mm). 
Drill drl(pt3,vecD,U(1000), 0.5*(dDia-U(2)) );
mpOut.addTool(drl);

//Display diameter
Point3d ptTxt = pt2 + el.vecX() * (.5 * dDia + U(100));
Display dp(-1);
dp.dimStyle(sDimStyle);
dp.draw(dDia, ptTxt, el.vecX(), el.vecY(), 1, 0);

//Cut the metalpart on the above and below side. 
Cut ct1(pt1,cs.vecZ());
mpOut.addTool(ct1);
Cut ct2(pt2,-cs.vecZ());
mpOut.addTool(ct2);

Sheet arSh[] = el.sheet();
if (_bOnDebug) {
  reportNotice("\nAantal sheets: " + arSh.length());
}

Drill drl2(pt3,pt2+mpLe*vecD,0.5*(dDia+U(0)) );
for ( int i=0; i<arSh.length(); i++) {
  arSh[i].addTool(drl2);
}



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
M!0`4`%`!0`4`6K>;("-U[5:=S1.Y9IC(+B+>-R_>%)JXFKE.H,PH`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`%!P<B@"[!+YB\_>%:;ZFJ=]26@"K<PX^=1
MQWI-=26KZE:H("@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`<C%&!':FG8:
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
-"@`H`*`"@`H`*`#_V4`%
`


#End
