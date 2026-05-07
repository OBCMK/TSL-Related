#Version 6
#BeginDescription
Version 1.02
26-03-2004 as@hsb-cad.com
Add check. Vertical beam must be selected.
Version 1.01
25-03-2004 as@hsb-cad.com
==========
How to use:
==========
Select a vertical beam.
Fill in properties.

A drill is applied to the beam above the selected stud (if upper beam has beamcode A).
The X/Y offset parameters are used to place the drill starting from the left or right (property) corner of the beam.



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#BeginContents
String arSSide[] = {T("Left"),T("Right")};
int arNSide[] = {-1,1};
PropString sSide(0,arSSide,T("Side"),0);
int nSide = arNSide[arSSide.find(sSide,0)];

PropDouble dDiam(0,U(30),T("Diameter"));

PropDouble dXOff(1,U(10),T("X offset"));
double dOff = U(130);
if(TRUE) dOff = U(60);
PropDouble dYOff(2,dOff,T("Y offset"));


int ok = FALSE;
if (_bOnInsert){
  while( !ok ){
    Beam bmStud = getBeam(T("Select a stud."));
    Element elStud = bmStud.element();
    if( bmStud.vecX().isPerpendicularTo(elStud.vecX()) ){
      _Beam.append(bmStud);
      // find the element which the beam belongs to.
      _Element.append(elStud);
      ok = TRUE;
    }
    else{
      reportMessage("Wrong kind of beam selected.\nA vertical beam must be selected.");
    }
  }
  // show dialog to user.
  // show dialog only once.
  // User is allowed to select beam after beam without showing the dialog box on each beam.
  showDialogOnce();
  return;
}

if(_Beam.length() == 0 ){eraseInstance();return;}
if(_Element.length() == 0 ){eraseInstance();return;}

Beam bm = _Beam[0];
Element el = _Element[0];

//Define _Pt0 for showing the marble.
_Pt0 = bm.ptCen();

CoordSys csEl = el.coordSys();
assignToElementGroup(el,TRUE,0,'E');
Vector3d vX = csEl.vecX();
Vector3d vY = csEl.vecY();
Vector3d vZ = csEl.vecZ();

//Select all beams with beamcode "A" (beams on top of element)
Beam arBms[] = el.beam();
Beam arTopBms[0];
for(int i=0;i<arBms.length();i++){
  if(arBms[i].beamCode().token(0)=="A"){
    arTopBms.append(arBms[i]);
  }
}
//arTopBms should have a length.
if(arTopBms.length() == 0){
  reportNotice(T("Error!")+T("\nNo beams with beamcode A found."));
  return;
}

//Find the beam on top of the selected stud.
Beam arDrillBms[] = bm.filterBeamsTConnection(arTopBms,0,FALSE);
//There should be only one beam in it
Beam bmToDrill = arDrillBms[0];
//Determine point on front corner of stud on the side selected in OPM.
Point3d ptStart = 	bm.ptCen() +
					nSide*vX*0.5*bm.dD(vX) +
					vZ*0.5*bm.dD(vZ) +
					vY*0.5*bm.solidLength();
//ptStart.vis(1);
//Determine the point where the drill must start.
Point3d ptDrill = ptStart + nSide*vX*dXOff - vZ*dYOff + vY*bmToDrill.dD(vY);
//Define the drill.
Drill drill( ptDrill, -vY, bmToDrill.dD(vY), 0.5*dDiam );
//Apply drill to beam.
bmToDrill.addTool(drill);

//Place marble in drill.
_Pt0 = ptDrill;
if(_bOnDebug){
  Display dp(1);
  dp.draw("BOHRUNG",ptStart,bm.vecX(),bm.vecY(),0,0);

  dp.color(32);
  for(int i=0;i<arBms.length();i++) dp.draw( Body(arBms[i].realBody()) );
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`%G)]:R-!"`>H!_"F`8']T?E0`FQ?[HHNQ60;%_N_K1=A9">4OO^
M=/F8<J`Q+V)HYF'*A/*'][]*?,+E$,7HWYT<P<H>4?44<P<HAB;V/XT^9"LP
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
>`H`*`%'?Z'^5)C(ZHD*`"@`H`*`"@`H`*`"@`/_9
`


#End
