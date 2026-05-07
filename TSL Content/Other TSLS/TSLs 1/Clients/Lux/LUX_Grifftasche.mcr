#Version 8
#BeginDescription
Version 1.16   12.03.2010 AL
   Vorgaben für lange GT auf 287 mm geä.
Version 1.15   07-01-2009   AL
   ToolIndex von 0 auf 3 geä. --> Maschinenoptimierung
Version 1.14   06-09-2005   AL
   Eigenschaft Frästiefe ergänzt.
Version 1.13   08-07-2004   AL
   Faktor für die Frästiefe von 1.2 auf 1.0 geä. (Zeile 199)
Version 1.12   08-06-2004   AL
   bez. vorheriger Anpassung wird jetzt die Textfarbe richtig angezeigt
Version 1.11   03-06-2004   th-hsb-systems.de
   Zonenbezeichung in aktuelle Syntax geändert
   Zone 1 bis 5 = Zone auf der Iconseite
   Zone -1 bis -5 = Zone auf der Gegenseite des Icons
   TSL LUX_Grifftasche_noDialog entfällt
Version 1.10   10-05-2004   AL
   Darstellung von gedrehten GT(über Drehwinkel) war in Elementansicht falsch - Winkeleingabe veränderte nur die Fräsgeometrie!
Version 1.09   16-04-2004   AL
   Maße für Steg geä. + Abstand 1. zu 5. Pkt auf 1 mm geä. dadurch wird GT nicht zerspahnt!
Version 1.08   15-04-2004   th-hsb-systems.de
   neue Option 'vollständige Fräsung', Vorgabe 'nein'. Über diese Option wird entschieden, ob die
   Grifftasche vollständig ausgefräst wird oder ein Steg erhalten bleibt. Visualisierung verbessert
Version 1.07   02-04-2004   th-hsb-systems.de
   CNC Werkzeuge und Visualisierung vollstänig überarbeitet
Version 1.06   02-04-2004   th-hsb-systems.de
   Visulaisierung in Elementhülle entfernt
Version 1.05   29-03-2004   A.L.
   -Falztiefe für GT mit Falz berichtigt
   -5. Koordinate für MFB ergänzt
Version 1.04   25-03-2004   A.L.
   Falztiefe war falsch   //   text display modified
Version 1.03   19-03-2004   A.L.
   Textdarstellung geändert "ÖF" hinzu   //   text display modified
Version 1.02   16-03-2004   th@hsb-systems.,de
   Textdarstellung geändert   //   text display modified
Version 1.01   09-02-2004   as@hsb-cad.com

11-02-2004: Add option: with or without rabbit.

Dieses TSL benötigt ein Element und einen Einfügepunkt

Beim Einfügen
1. wählen Sie ein Wandelement
2. wählen Sie einen Einfügepunkt
3. wählen Sie die gewünschten Parameter im Dialogfenster aus

Das TSL erzeugt eine Grifftasche in der gewählten Zone. Die Ausrichtung der Grifftasche ist frei wählbar

Parameter:

- Breite : Breite der Öffnung
- Höhe : Höhe der Öffnung
- Winkel: Rotationswinkel
- Zone: Zone der Bearbeitung
- Werkzeugindex: 
- Drehrichtung: definiert die Drehrichtung des Werkzeugs (Gleichlauf oder Gegenlauf)
- Freistich: definert die Bearbeitung mit/ohne Freistich
- Absaugung: schaltet die Absaugung an oder aus


















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 16
#KeyWords 
#BeginContents
Unit(1,"mm"); // script uses mm
/***************
How to use.
**************
This TSL requires a wall-element and an insert point

On insert:
1. select the wall-element.
2. select an insert point.
3. set parameters in dialog.

The TSL created an opening in the wall on the projection of the horizontal and vertical aligned (see parameters) insertpoint on zone 0. 
Parameters:

- Width : Define the width of the opening. (default: 500 mm or 15 inch)
- Height: Define the height of the opening. (default: 800 mm or 30 inch)
- Rotation angle: Define the rotation angle of the opening.
- Zone: Select the zone to saw . (default zone 1)
- Tooling index: the machine might have multiple aggregates/toolings, the tooling index identifies the correct one to  be used (default: 0)
- Turning direction: Defines the turning direction of the aggregate/tool of the machine (default: "Against course")
- Overshoot: Defines whether the machine uses overshoot or not.(default: "No")
- Vacuum: Defines whether the machine uses vacuum or not. (default "No")
*/


// ***
// Create properties.
// This part of the scriptcreates the properties which can be changed by the user.
// These properties are visible in the OPM.
// ***

//PropDouble's
// Width of the opening
double dStandardWidth = U(287);
PropDouble dWidth(0,dStandardWidth ,T("Width"));
// Height of the opening
double dStandardHeight = U(137);
PropDouble dHeight(1,dStandardHeight ,T("Height"));
// Rotation angle of the opening
PropDouble dRotation(2,0,T("Rotation angle"));
// Width of Rabbet, opening should be like this: '''''''|----,          ,----|'''''''
PropDouble dRabbetWidth(3,U(10),T("Width Rabbet"));
// Depth of Rabbet
PropDouble dRabbetDepth(4,U(8),T("Depth Rabbet"));

// Depth of milling
PropDouble dMillingDepth(5,U(0),T("Milling depth (0 = Plattendicke)"));

//PropString's
String arSRabbit[] = {T("Yes"),T("No")};
PropString strRabbit(0,arSRabbit,T("With")+" "+T("Rabbit"),0);

String arSHorAlign[] = {T("Left"),T("Middle"),T("Right")};
int arNHorAlign[] = {-1,0,1};
PropString strHorAlign(1,arSHorAlign,T("Horizontal alignment"),1);
int nHorAlign = arNHorAlign[arSHorAlign.find(strHorAlign,0)];

String arSVerAlign[] = {T("Bottom"),T("Middle"),T("Top")};
int arNVerAlign[] = {-1,0,1};
PropString strVerAlign(2,arSVerAlign,T("Vertical alignment"),1);
int nVerAlign = arNVerAlign[arSVerAlign.find(strVerAlign,0)];

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(3,arSTurn,T("Turning direction"));
int nTurn = arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(4,arSOShoot,T("Overshoot"),0);
int nOShoot = arNOShoot[arSOShoot.find(strOShoot,0)];

String arSVacuum[]= {T("No"),T("Yes")};
int arNVacuum[]={_kNo, _kYes};
PropString strVacuum(5,arSVacuum,T("Vacuum"),1);
int nVacuum = arNVacuum[arSVacuum.find(strVacuum,1)];

String arSYN[] = {T("No"),T("Yes")};
PropString strCompleteMill(6,arSYN,T("complete milling"),0);
double dCompleteMillOffset = U(0);
if (strCompleteMill == arSYN[0]) dCompleteMillOffset = U(30);

//PropInt's
// Define which zone needs to be sawed.
int arZones[] = {1,2,3,4,5,-1,-2,-3,-4,-5};
PropInt nZone(0,arZones,T("Zone"),0);

PropInt nToolingIndex(1,3,T("Tooling index"));

//  ***
//  End of properties. 
//  ***

// ***
// Start insert
// This code is executed when the TSL is inserted.
// ***
if (_bOnInsert) {
  _Element.append(getElement(T("Select an element")));
  _Pt0 = getPoint(T("Select insert point"));
  showDialog();
  return;
}
// ***
// End insert.
// ***

if (_Element.length() == 0) { eraseInstance(); return; }

// Define a coordinate system. Based on the element, through _Pt0
CoordSys csEl = _Element[0].coordSys(_Pt0);
_Pt0 = csEl.ptOrg();
// Add this TSL tozone Z0
assignToElementGroup(_Element[0],TRUE,0,'Z');

Element el = _Element[0];

// Align _Pt0 width the properties horizontal and vertical alignment.
Point3d ptIns = _Pt0 + nHorAlign*0.5*dWidth*csEl.vecX() + nVerAlign*0.5*dHeight*csEl.vecY();

// Convert zones from -5 - 5 to 0 - 10. 
int nZn = nZone;
//if (nZone>5)nZn = -nZone+5;

// Use factor for vector manipulation. factor is either -1 or 1.
// Factor is also used to place ptIns on top of the sheeting that needs to be milled.
int factor = nZn/abs(nZn);

// Place ptIns on top of zone that needs to be milled.
for(int i = 1*factor; i<=nZn; i++){
  // if zone is on the back of the element, also subtract the thickness of zone 0
  if(nZn<0)ptIns = ptIns - el.zone(0).dH()*csEl.vecZ();
  ptIns = ptIns + el.zone(i).dH()*csEl.vecZ()*factor;
}
csEl.vecZ().vis(ptIns,1);ptIns.vis(150);
// Apply the rotation to csEl.vecX and csEl.vecY.
Vector3d vX = csEl.vecX().rotateBy(dRotation,csEl.vecZ());
Vector3d vY = csEl.vecY().rotateBy(dRotation,csEl.vecZ());

// ***
// Start creating the inside part of the opening.
// ***
// Parameters used for the inner part of the opening. Milled completely through the sheeting.
double dWInside = dWidth-2*dRabbetWidth;
double dHInside = dHeight-2*dRabbetWidth;

// Define the corners of the element, rotated vectors are used.
Point3d ptURInside = ptIns + 0.5 * dWInside * vX + 0.5 * dHInside * vY; ptURInside.vis();
Point3d ptULInside = ptIns - 0.5 * dWInside * vX + 0.5 * dHInside * vY; ptULInside.vis();
Point3d ptLLInside = ptIns - 0.5 * dWInside * vX - 0.5 * dHInside * vY; ptLLInside.vis();
Point3d ptLRInside = ptIns + 0.5 * dWInside * vX - 0.5 * dHInside * vY; ptLRInside.vis();

// Create a polyline for the subtraction and milling of the opening.
PLine plInside(csEl.vecZ());
plInside.addVertex(ptURInside - vX * dCompleteMillOffset);
plInside.addVertex(ptULInside);
plInside.addVertex(ptLLInside);
plInside.addVertex(ptLRInside);
plInside.addVertex(ptURInside - vY * U(1) - vY * dCompleteMillOffset);//temporarly workaround for cnc output as PAF requires 5 points
// orig plInside.addVertex(ptURInside + vX * U(0.001) - vY * dCompleteMillOffset);//temporarly workaround for cnc output as PAF requires 5 points

//plInside.close();
plInside.vis();

// ***
// End of creating the inside part of the opening
// ***

// ***
// Start creating the outside part of the opening.
// ***
// Parameters used for the outer part of the opening. Milled partely through the sheeting.
double dWOutside = dWidth;
double dHOutside = dHeight;

if(strRabbit == arSRabbit[0])//equals: with rabbit
	dCompleteMillOffset = 0; // reset offset as only interior gap is desired

// Define the corners of the element, rotated vectors are used.
Point3d ptULOutside = ptIns - 0.5*dWOutside*vX + 0.5*dHOutside*vY; ptULOutside.vis(2);
Point3d ptUROutside = ptIns + 0.5*dWOutside*vX + 0.5*dHOutside*vY; ptUROutside.vis(2);
Point3d ptLLOutside = ptIns - 0.5*dWOutside*vX - 0.5*dHOutside*vY; ptLLOutside.vis(2);
Point3d ptLROutside = ptIns + 0.5*dWOutside*vX - 0.5*dHOutside*vY; ptLROutside.vis(2);

// Create a polyline for the subtraction and milling of the opening.
PLine plOutside(csEl.vecZ());
plOutside.addVertex(ptUROutside- vX * dCompleteMillOffset);
plOutside.addVertex(ptULOutside);
plOutside.addVertex(ptLLOutside);
plOutside.addVertex(ptLROutside);
plOutside.addVertex(ptUROutside - vY * U(1) - vY * dCompleteMillOffset);//temporarly workaround for cnc output as PAF requires 5 points
// orig plOutside.addVertex(ptUROutside + vX * U(0.001) - vY * dCompleteMillOffset);//temporarly workaround for cnc output as PAF requires 5 points
//plOutside.close();
plOutside.vis();

// ***
// End of creating the outside part of the opening
// ***

Sheet shInZone[] = el.sheet(nZn);

	double dMillDepthOutside;
	if (dMillingDepth == 0)
		dMillDepthOutside = _Element[0].zone(nZn).dH()* 1.0;//due to Amodeler tolerances
	else	
		dMillDepthOutside = dMillingDepth;

	if(strRabbit == arSRabbit[0]){//equals: with rabbit
		// add inner mill if with rabbet / falz
  		ElemMill elMillInside(nZn , plInside, dMillDepthOutside, nToolingIndex, _kLeft, nTurn, nOShoot);
  		elMillInside.setVacuum(nVacuum);
  		el.addTool(elMillInside);
	
		// Extraoffset U(1)  due to Amodeler tolerances
		BeamCut bcInside (ptIns, -factor * el.coordSys().vecZ(), vX, vY,
			 dMillDepthOutside + U(1), dWInside ,dHInside,1,0,0);
		if(_bOnDebug){
			Body bdInside (ptIns, -factor * el.coordSys().vecZ(), vX, vY,
			 dMillDepthOutside + U(1), dWInside ,dHInside,1,0,0);
			bdInside.vis(6);
		}
		for ( int j = 0; j < shInZone.length(); j++)
			shInZone[j].addTool(bcInside);
		dMillDepthOutside = dRabbetDepth;
	}
	ElemMill elMillOutside(nZn, plOutside, dMillDepthOutside, nToolingIndex, _kLeft, nTurn, nOShoot);
	elMillOutside.setVacuum(nVacuum);

	ElemNoNail elNoNailOutside(nZn,plOutside);
	el.addTool(elMillOutside);
	el.addTool(elNoNailOutside);	
	// Extraoffset U(1) due to Amodeler tolerances
	BeamCut bcOutside (ptIns, -factor * el.coordSys().vecZ(), vX, vY,
			 dMillDepthOutside + U(1), dWOutside ,dHOutside,1,0,0);
	if (_bOnDebug){
		Body bdOutside (ptIns, -factor * el.coordSys().vecZ(), vX, vY,
			 dMillDepthOutside + U(1), dWOutside ,dHOutside,1,0,0);
		bdOutside.vis(6);
	}
	for ( int j = 0; j < shInZone.length(); j++)
			shInZone[j].addTool(bcOutside);
Display dp(92);//green
dp.elemZone(el,0,'Z');
dp.textHeight(U(60));
if (nZone < 0) dp.color(4);
if (dWidth == dStandardWidth && dHeight == dStandardHeight) 
	dp.draw("GT",ptIns,csEl.vecX(),csEl.vecY(),0,0);
else
	dp.draw("ÖF",ptIns,csEl.vecX(),csEl.vecY(),0,0);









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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"6N4T"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`#6
MM+XOD1/82NDS"@`H`*`&2=J3!#*0PH`*`"@"";_6GZ#^5)C1'2&:5<IH%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`&M:7Q?(B>PE=)F%`!0`4`,D[4F"&4AA0`4`%`$$W^M/T'\J3&
MB.D,TJY30*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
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
.*`$/W6^A_E0!5J2@_]D`
`


















#End
