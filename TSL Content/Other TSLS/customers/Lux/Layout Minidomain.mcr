#Version 7
#BeginDescription
Version 1.1   23.06.04   th@hsb-systems.de
   Anwendung bei Multiwänden führt nicht zu Fehlermeldung
Version 1.0   03.12.03   Author TH

erzeugt skalierbaren Ansichtspfeil für Minidomain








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
Unit(1,"mm"); // script uses mm

PropDouble d0 (0, 2, T("Skalierung"));
String sJN[] = {T("Ja"),T("Nein")};
PropDouble d1 (1, 0, T("max. Länge"));
PropString s0(0,sJN,T("Wandnummer prüfen"));
showDialog();
if (_bOnInsert) {
  
  reportMessage("\nAfter inserting you can change the OPM value to set the direction, and the zone.");
   _Pt0 = getPoint(); // select point
  Viewport vp = getViewport("Select a viewport, you can add others later on with the HSB_LINKTOOLS command."); // select viewport
  _Viewport.append(vp);

  return;

}

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));



// do something for the last appended viewport only
if (_Viewport.length()==0) return; // _Viewport array has some elements
Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Element el = vp.element();
int nZoneIndex = vp.activeZoneIndex();

Display dp(0); 
dp.color(1);

Vector3d  vx = el.coordSys().vecX();
Vector3d  vy = el.coordSys().vecY();
Vector3d  vz = el.coordSys().vecZ();
Point3d pOl[] = el.plOutlineWall().vertexPoints(TRUE);
if (pOl.length() <= 0) return;

double  dElLength = (pOl[0] - pOl[1]).length();
Point3d pX = el.coordSys().ptOrg();
pX.transformBy(ms2ps);

Vector3d vxps = vx;
vxps.transformBy(ms2ps);
Vector3d vyps = vy;
vyps.transformBy(ms2ps);
Vector3d vzps = vz;
vzps.transformBy(ms2ps);

pX = pX + vxps * 0.5 * dElLength;

PLine plA(_ZW);
plA.addVertex(pX + vxps * 50 * d0 + vzps * d0 * 100);
plA.addVertex(pX);
plA.addVertex(pX - vxps * 50 * d0 + vzps * d0 * 100);
plA.addVertex(pX - vxps * 5 * d0 + vzps * d0 * 100);
plA.addVertex(pX - vxps * 5 * d0 + vzps * d0 * 200);
plA.addVertex(pX + vxps * 5 * d0 + vzps * d0 * 200);
plA.addVertex(pX + vxps * 5 * d0 + vzps * d0 * 100);
plA.addVertex(pX + vxps * 50 * d0 + vzps * d0 * 100);

dp.draw(plA);

if (d1 > 0) {
	Point3d pntsMs[0]; // define array of points in MS
	pntsMs = el.plEnvelope().vertexPoints(TRUE);
	double dElL = vx.dotProduct( pntsMs[0] - pntsMs[2]);
	if ( dElL > d1)
		reportNotice("\n\n" + T("WARNUNG") + "! " + "Das Element" + " " + el.number() + " " + 
					T("entspricht nicht den vereinbarten Konventionen") + ".\n" + T("Eine Elementlänge von") + "\n           " + dElL + "\n" +  T("überschreitet die maximal zulässige Elementlänge") + "!");
}
if ( s0 == sJN[0] && el.number().length() <= 2) {
	reportNotice("\n\n" + T("WARNUNG") + "! " + "Die Elementnummer" + " " + el.number() + " " + 
			T("entspricht nicht den vereinbarten Konventionen") + ".\n" + T("Bitte überprüfen Sie die Elementnummer") + "!");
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
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
A!0`4`%`"G[HI%/9"4R0H`*`%_A%(KI]_Z"4R0H`*`/_9
`

#End
