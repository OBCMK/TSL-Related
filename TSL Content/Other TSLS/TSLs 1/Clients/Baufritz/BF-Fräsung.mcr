#Version 7
#BeginDescription
Version 1.06   31.03.2008   th@hsbCAD.de
   - bei ungültiger Punkteingabe wird die Bearbeitung entfernt
Version 1.05   04.10.2005   th@hsbCAD.de
   - bugFix ADT7
Version 1.04   08.05.2005   th@hsbCAD.de
   - Option 'Tiefe' umbenannt in 'Breite'
   - neue Option 'Tiefe'. Die Eigenschaft wird bei Eingabe des Wertes 0
     automatisch auf die Bauteilbreite angepasst. Dieser Wert ändert sich
     nicht automatisch, wenn nachträglich die Ausrichtung der Fräsung geämdert wird.
Version 1.03   24.05.2004   th@hsbCAD.de
   - Dialog ergänzt
Version 1.02 03-05-2004: as@hsb-cad.com
Use hundegger only. --> remove elemMill, only use the beamCut.
Version 1.01
05-04-2004: as@hsb-cad.com

How to use
=========
1. Select a beam
2. Select a start point
3. Select an end point.

Points are projected on the axis of the beam.
The side of the mill can be changed by the align z property in the Align part of the OPM. 
The depth of the mill (default 25 mm) is a property in the property dialog of the TSL.






#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 1
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
Unit(1,"mm");

//Properties.

PropDouble dWidth(0,U(25),T("Width"));
PropDouble dDepth(1,U(0),T("Depth") + " " + T("(0 = complete)"));
dDepth.setDescription("Die Eigenschaft wird bei Eingabe des Wertes 0 automatisch auf die Bauteilbreite angepasst. Dieser Wert ändert sich nicht automatisch, wenn nachträglich die Ausrichtung der Fräsung geämdert wird.");

if(_bOnInsert){
  _Beam.append(getBeam(T("Select a beam.")));

  _Pt0 = getPoint(T("Select the starting point"));
  _PtG.append(getPoint(T("Select the end point.")));
  showDialog();
  return;
}
if(_Beam.length()==0){eraseInstance();return;}
if(_PtG.length()==0){eraseInstance();return;}

// Grippoint is always on the x-axis of the beam.
_Pt0 = Line(_Beam0.ptCen(), _X0).closestPointTo(_Pt0);
_PtG[0] = Line(_Beam0.ptCen(), _X0).closestPointTo(_PtG[0]);

Vector3d vX = _PtG[0] - _Pt0;
if(vX.length()<=U(0.1)){eraseInstance();return;}
vX.normalize();
Vector3d vZ = _Z0;
vZ.vis(_Pt0,3);

//Make _Y0 dependent on the align Z in the align part of the OPM.
Vector3d vY = vX.crossProduct(vZ);

Point3d ptStart = _Pt0;ptStart.vis(1);
Point3d ptEnd = _PtG[0];ptEnd.vis(2);

//Define a beamcut to change the solid representation.
if (dDepth == 0)
	dDepth.set(_H0);
double dLength = vX.dotProduct(ptEnd - ptStart);
//nSide = -1 or 1.
BeamCut bc( ptStart - vY * 0.5 * _W0, vX,vY,vZ,dLength,dWidth,dDepth,1,1,0);
bc.transformBy(vZ * 0.5 * (_H0 - dDepth));
_Beam0.addTool(bc);


//Make cuttingbody visible.
Display dp(2);
Body bd = bc.cuttingBody();
dp.draw(bd);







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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P!*Q-0H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`&/$K<]#5*30G&Y`Z%#S^=6G<AJPVF(*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`N5B:A0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!$\(/*G'M5*7<EQ(6
M4J<$8K1.Y%K"4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%J
MLC44&D`M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"$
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
<!0`H)!R#B@"P.5!]JR-!:!A0`4`%`!0`4`#_V5`!
`







#End
