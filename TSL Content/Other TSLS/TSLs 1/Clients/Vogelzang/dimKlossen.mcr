#Version 7
#BeginDescription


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
Unit (1,"mm");

PropString sDimStyle(0, _DimStyles, "Dimstyle");
PropDouble dDimOff(0, U(100), "Afstand tot dimline");
PropInt nColor(0,1,"Kleur");

if(_bOnInsert){
  _Viewport.append(getViewport("Select a viewport"));

  return;
}

if(_Viewport.length() == 0) return;
Viewport vp = _Viewport[0];
if( !vp.element().bIsValid() )return;

Element el = vp.element();
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Beam arBm[] = el.beam();

Point3d arPtDim[0];
Beam arBmRef[0];

//Eindregel: => A
String arBcEindregel[] = {
		"GO-D-1",
		"GO-V-1",
		"GO-H-1",
		"GO-K-OK-D-1",
		"GO-K-OK-V-1",
		"GO-K-OK-H-1",
		"GO-K-BK-D-1",
		"GO-K-BK-V-1",
		"GO-K-BK-H-1"
		};


for(int i=0;i<arBm.length();i++){
  Beam bm = arBm[i];
  if(bm.name("hsbId").atoi() == 4109){
    arPtDim.append(bm.ptRef() + bm.vecX() * bm.dLMin());
    arPtDim.append(bm.ptRef() + bm.vecX() * bm.dLMax());
  }
  if(arBcEindregel.find(bm.beamCode()) != -1){
    arBmRef.append(bm);
  }
}

Display dp(nColor);
dp.dimStyle(sDimStyle);

DimLine dl(el.ptOrg() - el.vecX() * dDimOff, el.vecY(), -el.vecX());
arPtDim.append(dl.collectDimPoints(arBmRef, _kCenter));
Dim dim(dl, arPtDim,"<>","<>",_kDimDelta);

//Now we go to paperspace
dim.transformBy(ms2ps);
dp.draw(dim);





if(_bOnDebug){
  Display dp(32);
  for(int i=0;i<arBm.length();i++){
    Body bd = arBm[i].realBody();
    bd.transformBy(ms2ps);
    dp.draw(bd);
  }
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"G0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`.0]J30T/J2@H`<K8X-)H:9)4C"@`H`0@$8-,"NZ%#[5HG<S:
ML-IB"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H``<&@"0-FIL5<6D,*`'*V.#TI-#N/J1BT`%
M`"$`C!I@5W0H?:M$[F;5AM,04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`Y#VI,:'U)04`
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
C0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`_]D`
`


#End
