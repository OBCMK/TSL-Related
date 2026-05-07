#Version 7
#BeginDescription
Version 2.6    13.02.2006     th@hsbCAD.de
   - bugFix
Version 2.5    13.02.2006     th@hsbCAD.de
   - Auswechslung in Giebelwänden wird unterstützt
Version 2.4    05.09.2005     th@hsb-systems.de
   - Darstellung Verschneidungskörper ausgeschaltet
   - Kopfrahmen benötigt Stabcode 'A'
Version 2.3    05.09.2005     th@hsb-systems.de
   - neue Option 'Text' ermöglicht Eingabe eines freien Beschreibungstextes.
     Wird kein Text eingegeben, so wird der gewählte Typ als
     Beschreibungstext verwendet.
   - Kopf- und Fußrahmen werden nur bei vorhandenem Stabcode 'O',
     bzw. 'U' vermaßt
   - Bemassung wird als Satelitten-TSL eingefügt.
   - Bemassung erhält Master/Slave Relation. Eigenschaften der Bemassung können
     nur verändert werden, wenn diese Relation ausgeschaltet wird.
     HINWEIS: Werden trotzdem  Eigenschaften verändert, so werden diese
     bei der nächsten Ausführung des Masters zurück gesetzt.
Version 2.2    17.09.2004     AF Firma Baufritz
  - Bezeichnungen geändert
Version 2.1    14.09.2004     th@hsb-systems.de
   - Bemassungspunkt OK Sturzriegel ergänzt
Version 2.0    18.08.2004     th@hsb-systems.de
   - Bemassung verbessert
   - mehrfache Sägelinien entfernt
Version 1.9    15-06-2004     th@hsb-systems.de
   Kaminaussparung erweitert
   Maschinen- und Plattenbearbeitung für Typ "...ohne Ausblattung" unterdrückt
   Bemssung auf Bemassungslayer Zone 0
Version 1.8    15-06-2004     th@hsb-systems.de
   HINWEIS: alle Eigenschaften bzgl. Zonen, Breiten und Höhen können vom Benutzer nur beim Typ
   "frei" verändert werden. Bei allen anderen Typen werden die Masse automatisch nach OK ausgefüllt.
   Breite und Höhe je Zone ergänzt
   Das Deltamaß gibt nun die Verschiebung aus der Mitte an 
   Bemassung ergänzt
Version 1.7    14-06-2004     th@hsb-systems.de
   Maschinevorneinstellung geändert
Version 1.6    14-06-2004     th@hsb-systems.de
   Beschriftung und Typ ergänzt
   description and type added
Version 1.5 19-02-2004   th@hsb-systems.de
   colors changed, assignment of bmXX-beams modified
Version 1.4 21-01-2004   as@hsb-cad.com
Version 1.3 Date created: 15-12-2003   Author: as@hsb-cad.com
 

This TSL requires a wall-element and an insert point

On insert:
1. select the wall-element.
2. select an insert point.
3. set parameters in dialog.

The TSL created an opening in the wall on the projection of the insertpoint on zone 0. If there is enough space left, extra beams are placed around the opening. When the opening has overlap (no more than half the beamheight) with the beam on top or the beam on the bottom, the overlap region is cut out of the beam.

Parameters:

- Width : Define the width of the opening. (default: 500 mm or 15 inch)
- Height: Define the height of the opening. (default: 800 mm or 30 inch)
- Zone A: Select the zone to saw (0 is no sawing). (default zone 0 (no sawing))
- Delta zone A: Define the sawing line in zone A as a delta to the dimensions of the opening.
- Zone B: Select the zone to saw (0 is no sawing). (default zone 0 (no sawing))
- Delta zone B: Define the sawing line in zone B as a delta to the dimensions of the opening.
- Zone C: Select the zone to saw (0 is no sawing). (default zone 0 (no sawing))
- Delta zone C: Define the sawing line in zone C as a delta to the dimensions of the opening.
- Tooling index: the machine might have multiple aggregates/toolings, the tooling index identifies the correct one to  be used (default: 0)
- Turning direction: Defines the turning direction of the aggregate/tool of the machine (default: "Against course")
- Overshoot: Defines whether the machine uses overshoot or not.(default: "No")
- Vacuum: Defines whether the machine uses vacuum or not. (default "No")


***********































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
// basics and props
	Unit(1,"mm"); // script uses mm
	String sArNY[]= {T("No"),T("Yes")};	
	setExecutionLoops(2);

	String sArType[] = { T("Dunstrohr mit Einbau"),T("Dunstrohr nur Auswechslung"), T("LTM-Luefter nur Auswechslung"), T("LTM-Luefter mit Einbau"), T("Kaminaussparung nur Auswechslung"), T("Kaminaussparung mit Ausschnitt"), T("Freie Auswechslung")}; 
	PropString sType(3,sArType,T("Type"));	
	PropString sTxt(4,"",T("Text"));
	String sOffOn[] = {T("Off"), T("On")};
	PropString sMasterSlave(12,sOffOn,T("Master/Slave Relation"),1);	
	PropDouble dWidth(0,U(500,15),T("Width"));
	PropDouble dHeight(1,U(800,30),T("Height"));	

// Define which zones needs to be sawed.
// Use "Delta zone X" props to adjust opening size of sheeting.
	int arZones[] = {0,1,2,3,4,5,6,7,8,9,10};	
	String sArWPTool[] = {T("Saw"), T("Mill")};		
	String arSTurn[]= {T("Against course"),T("With course")};
	int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};	
	String arSOShoot[]= {T("No"),T("Yes")};
	int arNOShoot[]={_kNo, _kYes};
	
	PropInt nZoneA(0,arZones,"A  " + T("Zone"));	
	PropDouble dWidthA(5,U(500,15),"   A " + T("Width"));
	PropDouble dHeightA(8,U(800,30),"   A " + T("Height"));	
	PropDouble dDeltaZoneAX(11,U(0,0),"   A " + T("Delta X"));
	PropDouble dDeltaZoneA(2,U(0,0),"   A " + T("Delta Y"));	
	PropString sWPToolA(5,sArWPTool,"   A " + T("W+P Tool"));
	PropInt nToolingIndexA(3,0,"   A " + T("Tooling index"));	
	PropString sTurnA(0,arSTurn,"   A " + T("Turning direction"),1);
	int nTurnA = arNTurn[arSTurn.find(sTurnA,0)];	
	PropString sOShootA(1,arSOShoot,"   A " + T("Overshoot"));
	int nOShootA = arNOShoot[arSOShoot.find(sOShootA,0)];
	
	
	PropInt nZoneB(1,arZones,"B  " + T("Zone"));		
	PropDouble dWidthB(6,U(500,15),"   B " + T("Width"));
	PropDouble dHeightB(9,U(800,30),"   B " + T("Height"));
	PropDouble dDeltaZoneBX(12,U(0,0),"   B " + T("Delta X"));
	PropDouble dDeltaZoneB(3,U(0,0),"   B " + T("Delta Y"));	
	PropString sWPToolB(6,sArWPTool,"   B " + T("W+P Tool"));
	PropInt nToolingIndexB(4,0,"   B " + T("Tooling index"));	
	PropString sTurnB(8,arSTurn,"   B " + T("Turning direction"),1);
	int nTurnB = arNTurn[arSTurn.find(sTurnB,0)];	
	PropString sOShootB(10,arSOShoot,"   B " + T("Overshoot"));
	int nOShootB = arNOShoot[arSOShoot.find(sOShootB,0)];
					
	PropInt nZoneC(2,arZones,"C  " + T("Zone"));		
	PropDouble dWidthC(7,U(500,15),"   C " + T("Width"));
	PropDouble dHeightC(10,U(800,30),"   C " + T("Height"));
	PropDouble dDeltaZoneCX(13,U(0,0),"   C " + T("Delta X"));
	PropDouble dDeltaZoneC(4,U(0,0),"   C " + T("Delta Y"));
	PropString sWPToolC(7,sArWPTool,"   C " + T("W+P Tool"));	
	PropInt nToolingIndexC(5,0,"   C " + T("Tooling index"));	 
	PropString sTurnC(9,arSTurn,"   C " + T("Turning direction"),1);
	int nTurnC = arNTurn[arSTurn.find(sTurnC,0)];	
	PropString sOShootC(11,arSOShoot,"   C " + T("Overshoot"));
	int nOShootC = arNOShoot[arSOShoot.find(sOShootC,0)];


	
//predefined dependent from type
	double dArWidth[] = {U(200), U(200), U(300), U(300),U(600), U(600), U(600)};
	double dArHeight[] = {U(200), U(200), U(300), U(300),U(600), U(600), U(600)};
	double dArWidthA[] = {U(200), U(200), U(225), U(225),U(600), U(600), U(600)};
	double dArHeightA[] = {U(200), U(200), U(225), U(225),U(600), U(600), U(600)};
	double dArWidthB[] = {U(200), U(200), U(225), U(225),U(600), U(600), U(600)};
	double dArHeightB[] = {U(200), U(200), U(225), U(225),U(600), U(600), U(600)};
	double dArWidthC[] = {U(0), U(0), U(0), U(240),U(0), U(0)};
	double dArHeightC[] = {U(0), U(0), U(0), U(230),U(0), U(0)};
	int nArZoneA[] = {1,1,1,1,1,1};
	int nArZoneB[] = {3,3,3,3,3,3};
	int nArZoneC[] = {0,0,0,6,0,0};
	double dArDeltaA[] = {U(0),U(0),-U(7.5),-U(7.5),U(0),U(0)};
	double dArDeltaB[] = {U(0),U(0),U(2.5),U(2.5),U(0),U(0)};
	double dArDeltaC[] = {U(0),U(0),U(0),U(0),U(0),U(0)};


	String arSVacuum[]= {T("No"),T("Yes")};
	int arNVacuum[]={_kNo, _kYes};
	PropString strVacuum(2,arSVacuum,T("Vacuum"),1);
	int nVacuum = arNVacuum[arSVacuum.find(strVacuum,0)];

	PropString sDimStyle(13, _DimStyles, T("Dimstyle"));	
	
// on insert
	if (_bOnInsert) {
	  _Element.append(getElement(T("Select an element")));
	  _Pt0 = getPoint(T("Select insert point"));
	  showDialog();
	}
// End insert.




if (_Element.length() == 0) { eraseInstance(); return; }

int nIndex;
for (int i = 0; i < sArType.length(); i++)
	if(sArType[i] == sType) nIndex = i;

// preset props
if (sType != sArType[6]) {
	nZoneA.set(nArZoneA[nIndex]);
	nZoneB.set(nArZoneB[nIndex]);
	nZoneC.set(nArZoneC[nIndex]);
	dDeltaZoneA.set(dArDeltaA[nIndex]);
	dDeltaZoneB.set(dArDeltaB[nIndex]);
	dDeltaZoneC.set(dArDeltaC[nIndex]);
	dWidth.set(dArWidth[nIndex]);
	dHeight.set(dArHeight[nIndex]);
	dWidthA.set(dArWidthA[nIndex]);
	dHeightA.set(dArHeightA[nIndex]);
	dWidthB.set(dArWidthB[nIndex]);
	dHeightB.set(dArHeightB[nIndex]);
	dWidthC.set(dArWidthC[nIndex]);
	dHeightC.set(dArHeightC[nIndex]);
}



// coordsys
	CoordSys csEl = _Element[0].coordSys(_Pt0);
	_Pt0 = csEl.ptOrg();
	assignToElementGroup(_Element[0],TRUE,0,'E');

	Element el = _Element[0];
	Beam bmElem[] = el.beam();

	Vector3d vx, vy, vz;
	vx = csEl.vecX();
	vy = csEl.vecY();
	vz = csEl.vecZ();		
	Point3d ptOrg = csEl.ptOrg();

// Select vertical beams of the element and put them in an array.
	Beam verBeams[0];
	Beam horBeams[0];
	Beam bmTopL, bmTopR;
	
	for (int i=0;i<bmElem.length();i++) {
  		if ( (bmElem[i].vecX()).isPerpendicularTo(csEl .vecX()) ) {
    	//put all beams perpendicular to the X-axis of the element in an array. 
    		verBeams.append(bmElem[i]);
  	}
  		else if ( (bmElem[i].vecX()).isPerpendicularTo(csEl .vecY()) ) {
    		//put all beams perpendicular to the Y-axis of the element in an array.
    		horBeams.append(bmElem[i]);
  		}
	}
	


Point3d ptUppL = _Pt0 - dWidth/2*csEl.vecX() + dHeight/2*csEl.vecY(); ptUppL.vis();
Point3d ptUppR = _Pt0 + dWidth/2*csEl.vecX() + dHeight/2*csEl.vecY(); ptUppR.vis();
Point3d ptLowL = _Pt0 - dWidth/2*csEl.vecX() - dHeight/2*csEl.vecY(); ptLowL.vis();
Point3d ptLowR = _Pt0 + dWidth/2*csEl.vecX() - dHeight/2*csEl.vecY(); ptLowR.vis();


// find left and right top beam
	Body bdInt(ptLowL, vy, vx,vz, U(10000),U(1), U(1000),0,0,0);
	double dMaxZ = ptOrg.Z();
	for(int k = 0; k < 2; k++)
	{
		for(int i = 0; i < bmElem.length(); i++)
		{
			Body bdBm = bmElem[i].realBody();
			if (bdBm.intersectWith(bdInt) && !bmElem[i].vecX().isParallelTo(vy))	
				if (bdBm.ptCen().Z()>dMaxZ)
				{
					dMaxZ = bdBm.ptCen().Z();
					if(k==0)
						bmTopL = bmElem[i];	
					else
						bmTopR = bmElem[i];
				}
		}// next i
		bdInt = Body(ptLowR, vy, vx,vz, U(10000),U(1), U(1000),0,0,0);	
		dMaxZ = ptOrg.Z();
	}//next k
	bmTopL.ptCen().vis(1);
	(bmTopR.ptCen() + vx * U(100)).vis(2);
	horBeams.append(bmTopL);
	horBeams.append(bmTopR);

int nZones[0];
nZones.append(nZoneA);
nZones.append(nZoneB);
nZones.append(nZoneC);

double dXDeltas[0];
dXDeltas.append(dDeltaZoneAX);
dXDeltas.append(dDeltaZoneBX);
dXDeltas.append(dDeltaZoneCX);  

double dDeltas[0];
dDeltas.append(dDeltaZoneA);
dDeltas.append(dDeltaZoneB);
dDeltas.append(dDeltaZoneC);  

double dDeltaX[0];
dDeltaX.append((dWidth - dWidthA)/2);
dDeltaX.append((dWidth - dWidthB)/2);
dDeltaX.append((dWidth - dWidthC)/2);

double dDeltaY[0];
dDeltaY.append((dHeight - dHeightA)/2);
dDeltaY.append((dHeight - dHeightB)/2);
dDeltaY.append((dHeight - dHeightC)/2);

String sWPTool[0];
sWPTool.append(sWPToolA);
sWPTool.append(sWPToolB);
sWPTool.append(sWPToolC);

int nToolingIndex[0];
nToolingIndex.append(nToolingIndexA);
nToolingIndex.append(nToolingIndexB);
nToolingIndex.append(nToolingIndexC);

int nTurn[0];
nTurn.append(nTurnA);
nTurn.append(nTurnB);
nTurn.append(nTurnC);

int nOShoot[0];
nOShoot.append(nOShootA);
nOShoot.append(nOShootB);
nOShoot.append(nOShootC);

PLine pl(csEl.vecZ());
pl.addVertex(ptUppR);
pl.addVertex(ptUppL);
pl.addVertex(ptLowL);
pl.addVertex(ptLowR);
pl.close();
pl.vis();

//Body bd(pl, U(1000)*csEl.vecZ(),0);
//bd.vis();
//SolidSubtract soSu (bd,_kSubtract);
//el.addTool(soSu);
for(int i = 0;i<nZones.length();i++){
  if (nZones[i] == 0)continue;
  // Convert zones from -5 - 5 to 0 - 10. 
  if (nZones[i]>5)nZones[i] = -nZones[i]+5;
  PLine pLine(csEl.vecZ());
  pLine.addVertex(ptUppR - (dDeltaX[i] - dXDeltas[i]) *csEl.vecX() - (dDeltaY[i] - dDeltas[i])*csEl.vecY());
  pLine.addVertex(ptUppL + (dDeltaX[i] + dXDeltas[i]) *csEl.vecX() - (dDeltaY[i] - dDeltas[i])*csEl.vecY());
  pLine.addVertex(ptLowL + (dDeltaX[i] + dXDeltas[i]) *csEl.vecX() + (dDeltaY[i] + dDeltas[i])*csEl.vecY());
  pLine.addVertex(ptLowR - (dDeltaX[i] - dXDeltas[i]) *csEl.vecX() + (dDeltaY[i] + dDeltas[i])*csEl.vecY());
  pLine.close();
  // do only for types with aussparung and free AND Zone exists
  if ((nIndex == 0 || nIndex == 3 || nIndex == 5 || nIndex == 6) && el.zone(i).dH()>0) {
  		Body body(pLine, U(1000)*csEl.vecZ(),0);
  		SolidSubtract soSubtract (body,_kSubtract);
  		Sheet shInZone[] = el.sheet(nZones[i]);
 		double dSawDepth = el.zone(nZones[i]).dH();
  		if (dSawDepth == U(60)) dSawDepth = U(59);
	
		if (sWPTool[i] == sArWPTool[0]){//Saw
  			ElemSaw elSaw(nZones[i],pLine,dSawDepth,nToolingIndex[i],_kLeft,nTurn[i],nOShoot[i]);
  			elSaw.setVacuum(nVacuum);
			el.addTool(elSaw);
		}
		else if (sWPTool[i] == sArWPTool[1]){//Mill
  			ElemMill elMill(nZones[i],pLine,dSawDepth,nToolingIndex[i],_kLeft,nTurn[i],nOShoot[i]);
  			elMill.setVacuum(nVacuum);
			el.addTool(elMill);
		}
  		//for(int j= 0;j<shInZone.length();j++){
    	//	shInZone[j].addTool(soSubtract);
    	//	el.addTool(elSaw);
		for(int j= 0;j<shInZone.length();j++)
    		shInZone[j].addTool(soSubtract);
    	
  }
}

// Symbol
	PLine plCross1(csEl.vecZ());
	plCross1.addVertex(ptUppL);
	plCross1.addVertex(ptLowR);
	PLine plCross2(csEl.vecZ());
	plCross2.addVertex(ptUppR);
	plCross2.addVertex(ptLowL);

	Display dp(3);
	dp.color(3);
	dp.textHeight(U(70));
	dp.draw(pl);
	dp.draw(plCross1);
	dp.draw(plCross2);

	if (_PtG.length() <= 0) _PtG.append(_Pt0 - csEl.vecY()* dHeight * 0.8);

// define description text
	String myText = sTxt;
	if (sTxt == "")
		myText = sType;
	dp.draw(myText,_PtG[0], csEl.vecX(), csEl.vecY(), 0,0);
	
	
// ***
// Start find beams in and closest to the opening.
// Step through the vertical beams of the element.
// When the beam crosses the opening; add it to the array of beams that need to be split.
// When the does not cross the opening, check if it is the closest beam on the left or right side of the opening.
// ***
Beam bmClLeft;
Beam bmClRight;
Beam bmToSplitVer[0];
double dClLeft;
double dClRight;

for (int i=0;i<verBeams.length();i++) {
   // check the endpoints of the beam in cs.vecY direction that they are on the opposite side
   // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = verBeams[i].ptRef() + verBeams[i].dLMin()*verBeams[i].vecX();
  Point3d ptMaxBm = verBeams[i].ptRef() + verBeams[i].dLMax()*verBeams[i].vecX();
  double dBYMin = csEl .vecY().dotProduct(ptMinBm -_Pt0);
  double dBYMax = csEl .vecY().dotProduct(ptMaxBm -_Pt0);
  if ( dBYMin*dBYMax>0 ) {
    continue;
  }

  double dBm = csEl .vecX().dotProduct(verBeams[i].ptCen()-_Pt0);
  // Check if beam is in opening. If < 0 Then beam is in opening
  if ( (abs(dBm) - dWidth/2- verBeams[i].dD(csEl .vecX())/2)<0 ){
    // the beam is in the X-range of the opening
    bmToSplitVer.append(verBeams[i]);
  }
  else { //Beam is outside opening
    if (dBm < 0 ) { //Beam is on left side of opening
      if (dBm > dClLeft || !bmClLeft.bIsValid()) {
        dClLeft = dBm;
        bmClLeft = verBeams[i];
      }
    }
    else if (dBm > 0) { //Beam is on right side of opening
      if (dBm < dClRight || !bmClRight.bIsValid()) {
        dClRight = dBm;
        bmClRight = verBeams[i];
      }
    }
  }
}

// ***
// Start find beams in and closest to the opening.
// Step through the horzontal beams of the element.
// When the beam crosses the opening; add it to the array of beams that need to be split.
// When the does not cross the opening, check if it is the closest beam on the top or bottom side of the opening.
// ***
Beam bmTop;
Beam bmBottom;
Beam bmClAbove;
Beam bmClBelow;
Beam bmToSplitHor[0];
double dClAbove;
double dClBelow;
double dBmMinMax;
double dBmMin;
double dBmMax;

for (int i=0;i<horBeams.length();i++) {
  dBmMinMax = csEl.vecY().dotProduct(horBeams[i].ptCen()-csEl.ptOrg());
  
  if( (dBmMinMax < dBmMin) || (!bmBottom.bIsValid()) ){
    dBmMin = dBmMinMax;
	 if (horBeams[i].name("beamcode").token(0) == "U")
    	bmBottom = horBeams[i];
  }
  else if( (dBmMinMax > dBmMax) || (!bmTop.bIsValid()) ){
    dBmMax = dBmMinMax;
	 if (horBeams[i].name("beamcode").token(0) == "A")
    	bmTop = horBeams[i];
  }

  // check the endpoints of the beam in csEl.vecX direction that they are on the opposite side
  // of the center of the opening, otherwise it is not considered
  Point3d ptMinBm = horBeams[i].ptRef() + horBeams[i].dLMin()*horBeams[i].vecX();
  Point3d ptMaxBm = horBeams[i].ptRef() + horBeams[i].dLMax()*horBeams[i].vecX();
  double dBXMin = csEl .vecX().dotProduct(ptMinBm -_Pt0);
  double dBXMax = csEl .vecX().dotProduct(ptMaxBm -_Pt0);
  if ( dBXMin*dBXMax>0 ) {
    continue;
  }




  double dBm = vy.dotProduct(horBeams[i].ptCen()-_Pt0);
  // Check if beam is in opening. If < 0 Then beam is in opening
  if ( (abs(dBm ) - dHeight*0.5- horBeams[i].dD(csEl .vecY())*0.5)<0 ){
    // the beam is in the Y-range of the opening
    if(horBeams[i] == bmTop || horBeams[i] == bmBottom){
      // beam should not be split 
      if( (dBm>0) && (csEl.vecY().dotProduct(horBeams[i].ptCen()-ptUppL) >0) ){
        // Beam is in such a Y-range of the opening (on the above site)
        // that it should be milled.
        BeamCut bcBmTop(ptUppL,csEl.vecX(),csEl.vecY(),csEl.vecZ(),dWidth,dHeight,U(1000),1,-1,0);
        horBeams[i].addTool(bcBmTop);
      }
      else if( (dBm<0) && (csEl.vecY().dotProduct(horBeams[i].ptCen()-ptLowL)<0) ){
        // Beam is in such a Y-range of the opening (on the below site)
        // that it should be milled.
        BeamCut bcBmBottom(ptLowL,csEl.vecX(),csEl.vecY(),csEl.vecZ(),dWidth,dHeight,U(1000),1,1,0);
        horBeams[i].addTool(bcBmBottom);
      }
      else{
        reportNotice(T("Opening has too much overlap with beam. (Max 0.5 * beamheight.)"));
        return;
      }
    }
    else{
      bmToSplitHor.append(horBeams[i]);
    }
  }
  else { //Beam is outside opening
    if (dBm > 0) { //Beam is above the opening
      if ( (dBm < dClAbove || !bmClAbove.bIsValid()) ) {
        dClAbove = dBm;
        bmClAbove = horBeams[i];

      }
    }
    else if (dBm < 0) { //Beam below the opening
      if ( (dBm > dClBelow || !bmClBelow.bIsValid()) ){
        dClBelow = dBm;
        bmClBelow = horBeams[i];
      }
    }
  }
}

// check if bottom and top beam found
	if (!bmBottom.bIsValid() || !bmTop.bIsValid()){
		reportNotice ("\n" + T("Invalid Construction, needs to have bottom beams with code 'U' and top beam with code 'A'"));
	}
// ***
// Start creating beams.
// This part of the script creates the beams around the opening.
// ***
Beam bmResSplitVer;
Beam bmAbove;
Beam bmBelow;
Beam bmStLeft;
Beam bmStRight;

Point3d ptAboveC = _Pt0+(dHeight/2+el.dBeamHeight()/2)*csEl.vecY()-el.dBeamWidth()/2*csEl.vecZ();ptAboveC.vis();
Point3d ptBelowC = _Pt0-(dHeight/2+el.dBeamHeight()/2)*csEl.vecY()-el.dBeamWidth()/2*csEl.vecZ();ptBelowC.vis();
Point3d ptLC = _Pt0-(dWidth/2+el.dBeamHeight()/2)*csEl.vecX()-el.dBeamWidth()/2*csEl.vecZ();ptLC.vis();
Point3d ptRC = _Pt0+(dWidth/2+el.dBeamHeight()/2)*csEl.vecX()-el.dBeamWidth()/2*csEl.vecZ();ptRC.vis();


if(_bOnElementConstructed || _bOnRecalc || _bOnInsert) {

	_Map.setEntity("bmContactRight",bmClRight);
	_Map.setEntity("bmContactLeft",bmClLeft);
  // Check if the opening is on the right place and if the beamcodes are valid,
  // before start creating beams. 

  // Break out of TSL if opening is too close to the side of the element.
  if ( !(bmClLeft.bIsValid() && bmClRight.bIsValid()) ){
    reportNotice("Opening is too close to the side of the element");
    return;
  }
  // opening is above element
  if (! bmClAbove.bIsValid()){
    if(bmTop.bIsValid()){
      bmAbove = bmTop;
    }
    else{
      reportNotice(T("Beamcode is not valid."));
      return;
    }
  }
  // opening is in element and also far enough away from the closest beam above.
  // create a new beam in the element. 
  else if ( (abs(dClAbove) - dHeight*0.5 - el.dBeamHeight() - bmClAbove.dD(csEl.vecY())*0.5) > 0 ) {
    bmAbove.dbCreate(ptAboveC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
      dWidth, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmAbove.setColor(32);
    bmAbove.assignToElementGroup(el,TRUE,0,''Z');
    bmAbove.stretchDynamicTo(bmClLeft); 
    bmAbove.stretchDynamicTo(bmClRight);
    _Map.setEntity("bmAbove",bmAbove);
    // set bmTop invalid. So the upper part of the beam.dbSplit will not be erased.
    bmTop = Beam();
  }
  else{
    // opening is in element, but too close to the beam above. No extra beam will be placed.
    // set bmAbove equal to bmClAbove. The generated studs will be streched to bmAbove.
    // the upper part of the beam.dbSplit will be erased from the database.
    bmAbove = bmClAbove;
  }

  // opening is below element.
  if (! bmClBelow.bIsValid()){
    // check if beam bottom is valid
    if(bmBottom.bIsValid()){
      bmBelow = bmBottom;
    }
    else{
      reportNotice(T("Beamcode is not valid."));
      return;
    }
  }
  // opening is in element and also far enough away from the closest beam below.
  // create a new beam in the element. 
  else if (bmClBelow.bIsValid() && (abs(dClBelow) - dHeight*0.5 - el.dBeamHeight() - bmClBelow.dD(csEl.vecY())*0.5) > 0 ){
    bmBelow.dbCreate(ptBelowC, csEl.vecX(), csEl.vecY(), csEl.vecZ(),
      dWidth, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmBelow.setColor(32);
    bmBelow.assignToElementGroup(el,TRUE,0,'Z');
    bmBelow.stretchDynamicTo(bmClLeft);
    bmBelow.stretchDynamicTo(bmClRight);
	 _Map.setEntity("bmBelow",bmBelow);
    // set bmBottom invalid. So the lower part of the beam.dbSplit will not be erased.
    bmBottom = Beam();
  }  
  else{
    // opening is in element, but too close to the beam below. No extra beam will be placed.
    // set bmBelow equal to bmClBelow. The generated studs will be streched to bmBelow.
    // the lower part of the beam.dbSplit will be erased from the database.
    bmBelow = bmClBelow;
  }

  if ( (abs(dClLeft) - dWidth*0.5 - el.dBeamHeight()*1.5) > 0 ) {
    bmStLeft.dbCreate(ptLC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
     dHeight/2,  el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmStLeft.setColor(32);
    bmStLeft.assignToElementGroup(el,TRUE,0,'Z');
    bmStLeft.stretchDynamicTo(bmAbove);  
    //bmStLeft.stretchDynamicTo(bmTopL);//TH 13.02.2006
    bmStLeft.stretchDynamicTo(bmBelow);
    _Map.setEntity("bmStLeft",bmStLeft);
  }

  if ( (abs(dClRight) - dWidth*0.5 - el.dBeamHeight()*1.5) > 0 ){
    bmStRight.dbCreate(ptRC, csEl.vecY(), csEl.vecX(), csEl.vecZ(),
      dHeight/2, el.dBeamHeight(), el.dBeamWidth(),0,0,0);
    bmStRight.setColor(32);
    bmStRight.assignToElementGroup(el,TRUE,0,'Z');
    bmStRight.stretchDynamicTo(bmAbove);  
    //bmStRight.stretchDynamicTo(bmTopR);//TH 13.02.2006
    bmStRight.stretchDynamicTo(bmBelow);
    _Map.setEntity("bmStRight",bmStRight);
  }

  for (int i=0;i<bmToSplitVer.length();i++) {
    bmResSplitVer = bmToSplitVer[i].dbSplit(_Pt0+dHeight*0.5*csEl.vecY(),_Pt0-dHeight*0.5*csEl.vecY());
    if (bmBelow == bmClBelow || bmBelow == bmBottom){
      bmToSplitVer[i].dbErase();
    }
    else{
      bmToSplitVer[i].stretchDynamicTo(bmBelow);
    }
    if (bmAbove == bmClAbove || bmAbove == bmTop){
      bmResSplitVer.dbErase();
    }
    else{
      bmResSplitVer.stretchDynamicTo(bmAbove);
    }
  }
}
// ***
// End creating beams.
// ***

// ***
// Control the beams.
// This part of the script adds controlpoints to the beams.
// The beams were stored in the _Map when created.
// ***
Entity ent;
Beam bmContactLeft, bmContactRight;
ent = _Map.getEntity("bmContactLeft");
bmContactLeft= (Beam)ent;

ent = _Map.getEntity("bmContactRight");
bmContactRight= (Beam)ent;

ent = _Map.getEntity("bmAbove");
bmAbove = (Beam)ent;
bmAbove.setPtCtrl(ptAboveC,csEl.vecX());

ent = _Map.getEntity("bmBelow");
bmBelow = (Beam)ent;
bmBelow.setPtCtrl(ptBelowC,csEl.vecX());

ent = _Map.getEntity("bmStLeft");
bmStLeft = (Beam)ent;
bmStLeft.setPtCtrl(ptLC,csEl.vecY());

ent = _Map.getEntity("bmStRight");
bmStRight = (Beam)ent;
bmStRight.setPtCtrl(ptRC,csEl.vecY());




// ***
// End control the beams.
// ***


// declare tsl props
	String sArDimDir[] = {T("horizontal"), T("vertical"), T("aligned")};
	int nArDimMode[] = {_kDimDelta,_kDimCumm,_kDimBoth};
	
	TslInst tsl;
	String sScriptName = "BF-TSL Bemassung";
	Vector3d vecUcsX = csEl.vecX();
	Vector3d vecUcsY = csEl.vecY();
	Vector3d vecUcsZ = csEl.vecZ();
	GenBeam lstGenBeams[0];
	Entity lstEnts[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	lstEnts.append(el);
	
	lstPropString.append(sArDimDir[0]);//				0	dim alignment
	lstPropString.append(sDimStyle);//					1	dimstyle	
	
	lstPropInt.append(nArDimMode[0]);//					0	dim mode	
	
// dimlines
	// horizontal	
	Point3d ptDimHor[0];
	if (_PtG.length() <= 1) 
		_PtG.append(_Pt0 + csEl.vecY()* dHeight);

	//ptDimHor.append(_Pt0);			
	ptDimHor.append(_PtG[1]);	
	ptDimHor.append(bmContactLeft.ptCen() + csEl.vecX() * 0.5 * bmContactLeft.dD(csEl.vecX()));
	ptDimHor.append(bmContactRight.ptCen() - csEl.vecX() * 0.5 * bmContactRight.dD(csEl.vecX()));

	if(bmStLeft.bIsValid()){
		ptDimHor.append(bmStLeft.ptCen() - csEl.vecX() * 0.5 * bmStLeft.dD(csEl.vecX()));
		ptDimHor.append(bmStLeft.ptCen() + csEl.vecX() * 0.5 * bmStLeft.dD(csEl.vecX()));
	}
	if(bmStRight.bIsValid()){
		ptDimHor.append(bmStRight.ptCen() + csEl.vecX() * 0.5 * bmStRight.dD(csEl.vecX()));
		ptDimHor.append(bmStRight.ptCen() - csEl.vecX() * 0.5 * bmStRight.dD(csEl.vecX()));		
	}

	if (_Map.hasEntity("horDim") ){
		Entity ent;
		ent = _Map.getEntity("horDim");
		tsl = (TslInst)ent;
		Map mapSlave;
		if (sMasterSlave== sOffOn[1]) {
			// get grip of location
			if (_kNameLastChangedProp =="_PtG1")
				ptDimHor[0] = _PtG[1];

			else
				ptDimHor[0] = tsl.gripPoint(0);

			tsl.setMap(Map());
			// write properties to map to link master/slave relation
			mapSlave.setString("sDimStyle", sDimStyle);
			for (int p = 0; p < ptDimHor.length();p++)
				mapSlave.setPoint3d("pt" + p, ptDimHor[p]);		
			
		}
		else
			mapSlave = Map();
		
		tsl.setMap(mapSlave);
		tsl.setPtOrg(_Pt0);			
	}
	else if (!_Map.hasEntity("horDim")){
		lstPoints.setLength(0);
		lstPoints.append(_Pt0);
		for (int p = 0; p < ptDimHor.length(); p++)
			lstPoints.append(ptDimHor[p]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstGenBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );
		_Map.setEntity("horDim",tsl);			
	}
	

	//vertical
	lstPropString[0] = sArDimDir[1];//				0	dim alignment
	if (_PtG.length() <= 2) 
		_PtG.append(_Pt0 + csEl.vecX()* dWidth);
	Point3d ptDimVer[0];
	//ptDimVer.append(_Pt0);			
	ptDimVer.append(_PtG[2]);	
	
	//ptDimVer[0].setZ(bmBottom.ptCen().Z() + 0.5 * bmBottom.dD(csEl.vecY()));
	if(bmBelow.bIsValid()) {
		ptDimVer.append(bmBelow.ptCen() - csEl.vecY() * 0.5 * bmBelow.dD(csEl.vecY()));		
		ptDimVer.append(bmBelow.ptCen() + csEl.vecY() * 0.5 * bmBelow.dD(csEl.vecY()));
	}
	if(bmAbove.bIsValid()) {
		ptDimVer.append(bmAbove.ptCen() - csEl.vecY() * 0.5 * bmAbove.dD(csEl.vecY()));
		ptDimVer.append(bmAbove.ptCen() + csEl.vecY() * 0.5 * bmAbove.dD(csEl.vecY()));
	}
	
	ptDimVer.append(bmTop.ptCen() - bmTop.vecD(csEl.vecY()) * 0.5 * bmTop.dD(bmTop.vecD(csEl.vecY())));
	ptDimVer.append(bmBottom.ptCen() + bmBottom.vecD(csEl.vecY()) * 0.5 * bmBottom.dD(bmBottom.vecD(csEl.vecY())));

	if (_Map.hasEntity("verDim") ){
		Entity ent;
		ent = _Map.getEntity("verDim");
		tsl = (TslInst)ent;
		Map mapSlave;
		if (sMasterSlave == sOffOn[1]) {
			if (_kNameLastChangedProp =="_PtG2")
				ptDimVer[0] = _PtG[2];
			else
				ptDimVer[0] = tsl.gripPoint(0);
				
			// get grip of location
			tsl.setMap(Map());
			// write properties to map to link master/slave relation
			mapSlave.setString("sDimStyle", sDimStyle);
			for (int p = 0; p < ptDimVer.length();p++)
				mapSlave.setPoint3d("pt" + p, ptDimVer[p]);				
		}
		else
			mapSlave = Map();
		tsl.setMap(mapSlave);
		tsl.setPtOrg(_Pt0);			
	}
	else if (!_Map.hasEntity("verDim")){
		lstPoints.setLength(0);
		lstPoints.append(_Pt0);
		for (int p = 0; p < ptDimVer.length(); p++)
			lstPoints.append(ptDimVer[p]);
		tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstGenBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString );
		_Map.setEntity("verDim",tsl);			
	}


_PtG[2].vis(3);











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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P":N8T"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$R/44`&X>HHL`F]?6G9@&\>]%@$WCT
M-%AAYGM18!/,/84[`&\^U%@$WMZT60`6)[T6`3)]33L!-4""@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`,XZT`)D>HHL`;E]:=@$WK18`WC
MWHL,3S/046`/,]J=@$WGVHL`%S18!-[>M%D`F3ZFG8`R3U-`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`$U0(*`"@`H`*`"@`H`*`"@!,CU%`!N'J*+`)O7UIV8!O
M'O18!-X]#188>9[46`3S#V%.P!O/M18!-[>M%D`%B>]%@$R?4T[`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`$F\>]38!/,
M]!18`\SVIV`3>?:BP`7-%@$WMZT60"9/J:=@#)/4T`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`)N7U'YT[!
M<6D`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`A('4XH`-RGN/SIV"XM(`H`*`$Y[`?B:8#68C`P,GWH2$V,
M,K`XPM5RH5V*6D(!49'L*6@78`3$\`_B,4>Z%V'E3>_YT<T1:BFWD/5@?QHY
MT.S%%J<<L!]!2YQ6%^R_[?Z4<X[#J104`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`FY?4?G3L%Q"ZC^(46870GF)Z_I19BNA#*ON:?*PYD'G+Z&C
ME#F$\[_9_6CE%S"&8]@*?*',.4RL/E53^/\`]>D[(+L41S'J0/K2O$-0,4N.
M7'X?_JHYHAJ"Q;B<2MQ[&ARMT`0VYSU)]\#_`!HY_P"OZ0K"&)5/WMU/F'84
M`#I2&24AA0`4`%`#D`+<C-)@25(@H`*`"@`H`*`"@"&K&%`!0`4`%`!0`A('
M4XH`3<O]X?G3LPN(9%'>BS%=`95]<T<K"Z$$H)P`:?*',(9<'&T_C1RBY@\[
M_9_6GRAS""5R<``GZ4<J"[%)E/\`"1^%+W0NQ0LY&<?RHO$-0$4Q/)Q]31S1
M#44V\AZL#^-+G068OV7_`&_THYPL'V7_`&_THYPL`M1GE^/I1SA8=]F3U:ES
ML+"B",#IG\:7.PL.$,8/"C\>:7,QV%\M/[B_E1=@.'`P*0!0`4`%`!0`'GK0
M!%(%!Z_@!5(",^U4`X=*0Q:`"@`H`5/O"D]@):D04`%`!0`4`%`!0!6'FMTC
MQ]:TT[BNP!?.#@'_`#[T:#U%P?[Q_2@8;?4DT7`=2`3:OH/RIW"PWR-Y)R`/
MI1SV):%^R_[?Z4<X6#[+_M_I1SA8/LO^W^E'.%@^R_[?Z4<X6'?9D]6I<["P
MY8448QGZTG)L+#@B@Y"@'Z4KL8ZD`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M%K@W;<*?++LR>>/=?>%'*PYE_29'(HZD@?A5)/\`IAS>OW?YC"!C(;/X4[#4
MM;6`=*10M`!0`4`"_>'UH8$U0(*`"@`H`*`"@`H`;AO[_P"E/0")EVMS5)W&
M+0`4`%`!0`^/H:E@/I""@`H`*`"@`H`*`"@`H`*:3>PG)+=A1RR[,7/'NOO"
MCE?E]Z#F7G]S_P`@HY>]OZ]`YNR?Y?G8*++NOQ_R"[[/\/\`,*/=\_N_X(7E
MV7W_`/`"CW?/\O\`,/>\OS_R"CW?/[_^`%I=U]W_``0HNNWYA9]W^'^047\E
M_7J'+W;_`*]+!5:];+Y+_(G3I=_-_G>P4<]N_P"7Y!R7WM^?XM?UW"DY-[E*
M$8[(*2;6PW%/=!1S,7*O/[V,EQ@$U2:[!9]_O_X%B/L:OH*[NK_UI_PP+4&@
MM`!0`4`&*=F)23)JS`*`"@`H`*`"@`H`858_Q_I3N@(W4@C)S5)@+0,*`"@`
MH`?'U-)@/J1!0`4`%`!5.R?_``?^`0N9K?\`#_@A2NNR_'_,=GW?X?Y!1S>G
M]>H<O>_W_P"5@HYG_20<J\_O84<TN[#DCV7W!2;;W&DEL%`PH`*`$)`&2<"@
M!-Z?WE_.G9A<0S1@XW4<K%<0SQ@=<_A3Y6%QOVA/1J?(PN#7`'13^--0L2W?
MT_K^G_PXGV@G@+S]:7(-RL*KRMU"@?2DTD/4E4Y'-2,6@`H`CE(Q@]>M-`1K
MU_"M(DS5U\U^8HY^M&X]5Z?C_P`'^O46I*"@`H`4]C5-]2$D[I]_^#^I(.@J
M+KJ@LUL_OU_X/XBTK=@YK;_\`*104`%`!0`4`(03T./PH`CD!&,G/X52`:.E
M,8M`!0`4`.3[U)@25(A"P7J0/K18!-Z?WE_.G9A<;YT?][]*?*Q70-,BCJ3]
M!3<6W\E^1,7I\W^8W[0GHU'(RKB?:?1?UHY`N(;D]E`^II\@KB"X<G``_*CD
M07#=/_=;_OFBT0NPQ</V;^5'NH+L/+N/]K_OK_Z]'-$-13;2$Y+*3]:7.A"K
M:-_$P'TYH]H@%^R?[?Z?_7H]IY`.^RIZM4^T8"BVC7DY/U-'.PV%$$>?N_K3
MYFE<G=_U_5^_],?Y:?W%_$5',^Y0C(H7*J`?84TVPEL_09BJY7V8^>/=?>*M
M'*_ZT#F7_#:_D.I<K\OO0<R\_N?^046\U^/^0<S[/\/\R.4#`)XJDEW"[[?E
M_P`$8N,CD_E5JUQ2YK;+[_\`@`,9[TM"O>\OS_R'9'I1="Y7W_#_`(/]=1,^
MPI7\OS'RON_P_P`@S["BX<O=O\ORL*>U-]!15FUY_HAZ?=%18;=AU*]MA6OO
M_P`#_@A2*"@`H`*`"@!",^OYT`-D7Y3UX]Z:>H$8Z50Q:`"@`H`5?O"DP&?9
M7]5JN=&8X6AQRX!]A2]H`"TYY?\`2E[0!WV5/5J7M&`X01XP03CU--S=E_74
M2W?]=!1!$#]W]:GG90[RT_N+^5*[`4*%&%`'TI7N`M`!0`4`%`!0`4`)GW%6
MH]T_Z^1#EYK^OF'XT[>7WZ?JA7\_N_X9AU[\4KVZ+^OF"7-U8N*7,_+[D5RK
MS^]A@4<S[ARKL(P&TT<TN[&HKLB&F..R'+UH*'4@"@!L@RGTIK<"`'!S5K0&
MKJPO1L>]#T8HNZ3'4B@H`*`#/%.ZL2T[W_KJ2)TJ9.['9+84D#J0/K4@)O3^
M\OYT[,+AO'O^1HL`;L]`3^&/YT6`0R@'!&#]1_C1R_UJ*XF]^T>1Z[A3LNX$
ME2,;)]PXIK<")>E4,6@`H`*``<$4`61TK(@*:5]A-V#(]:?++LQ<T>Z$R*?)
M*UQ<\;V#//>GRW73=]5Y"YK/K]P9]C2<;=4-2OT89/I0HQZO\&#E+M^*$+J#
M@LH/N:.5>?W?\$=Y>7W_`/`$,J@9+K^!JN6/G^!/O^7XC?/C_O\`Z4))=/Q&
MU+O^`&91U)P>_3^?]*KE[)+U;)\KW]$-,ZCG)`[9[_U_2KMY+[OZO^!-GW?W
MW_X"&_:5.`!EB<=:2]W7\E8?)?\`X+O_`,`D&\\A5^A/_P!:I=7O^'],?LDO
M^#_2'?-U.T?2DI)Z:_.S!QMKI\M!?;D5._9_A_P/N#RU7]??]XHR/2AV:6_;
M]?U&KI]/ZT_06H:[%I]PI#"@""K"/ZO\PWJIY.*+-C%$J'H2?H#1RL+B[\]%
M8_I_.BPQ&RP/R-S[_P#UZ`(:L8I^]G\:;W(CM^'W:#JDL*`"@`H`<BJ<Y`/U
M%)L3'!`I)``_"E>X#J0!0`4`%`!0`4`(WW3]*$!`M6,=0`4`%`!0`/<JC%=F
M?QII2:W,FE?8C-V<\(OY57*^[^\7*NR$-VYZ`#Z4O9KJ,3[5+_>_04_9H=Q/
M.D*,=QSD=_K5<JL2]_O_`$&&61A@L<>F:.5#&[CZT6`,GUI@`!8XZF@!=VWA
M#^-,5K[@./F;DGIGO_G^?XT!Y(0G)R:0P!(((ZB@#37K7*RA6Z4X;_UU(F[+
M^O4%Z5)25@Z'BKO=:_U?O]Q-K/3^K=OO%ZU.J96C#I3T?E_7]>7H+5?U_7^?
MJ%)JVXT[D#C)/)'/:J0+K_71"*BCMGZTVV58EZ=*D84`(2!U.*`(&QN..E6@
M`]C[53)CU7G_`,']1U26%`!0`4`.CZTF!)4B"@`H`*`"@`H`0_3-`!D_W30!
M`O6M!CJ0!0`4`%`$%S]]?]VKAL1+<AJR0H`*`')T?Z?U%,3Z#:0PH`4#)P*`
M%)P-HZ]S0+?4`!C<>GIZT`^PA))R:!B4`.\M_P"XWY4["YEW-",G:I;KCFN=
MP?8.>*ZCL@@YZTU3DFG8ASBT]0!XZ&E[/S7WE<_D_N%SST-/DT=VOZ_X<7-K
MHF'/I0E':_X,&Y=OQ#YO:E:"[CO-]@^;VIWA:VOX!:=[Z$;_`'C4Z/8N-T]>
MW^?^8E!8^D`4`-<90TUN!!5C%/0?E3>Q"W?W_I^@HZ5)8M`!0`4`*GWA2>P$
MM2(*`"@`H`*`"@!NP>K?]]&G<`V(/X1^-%V%B'C<<=*H8Z@`H`*`"@"&YQA/
M7FKAU(D059(4`%`#XAE\9QP?Y4T3+83:HZOGZ#_'%`[OM_7XCAY6.2Y^@%&@
MGS=+"AXUR!&3[EN:+H3C)]?P$WQ]HAGW)-%T'++N+YW_`$SC_*BX<GF_O#SW
M'W<*/0"BX<BZZA]HE_O?H*+L/9Q&>8_]]OSHN5RKL78-QC7=UKGF[L$D3UF6
M(O2JGO\`UU)CM_704T1[>7_!_0)=_/\`X`5)04`%`$<GWOPJD+JOF,IED@Z4
M@"@`H`KD8)%:`'\/T-/H3]KY?E_PXHZ5)8M`!0`4`*OWA0P):@04`%`!0`4`
M%`!0`A`/4`T`0M]\_6K6PQ:`"@`H`*`&3;?*&?[W44XWN1,K$8K4D2@`H`=&
M<2*3ZBA"ELQ",'!H&)0`4`%`!0`4`%`#AP,G\/\`/^?YTA>1;M23$<G.#64U
MJ4BS60Q%ZFJET?E_P"8]O/\`X(IZ41W_``^\);?UT"I*"@`H`9+VIH3Z>I'5
M%CQTI`+0`4`0RC#_`%JUL`T=#^=4MB7NON_7]!5J2Q:`"@`H`*`)J@04`%`!
M0`4`%`!0`4`02??-6M@%H&%`!0`4`-EQY+_A3CN*6Q5![$9%:&5@(Q[@]Z8)
MB4#"@!TG^L;ZTV*.R&TAA0`4`%`!0`JC/)Z#K28F!.:8RS9DX8=N*RJ#1<'0
M5B,0?>-4]E_7];DK=_U_6PM).SN-JZL`Z425G8$[JX4AA0`V3[OXTT)[?UW(
MJHL>O2D`M`!0!',.`:J($8[CVJT3+H_/_@?J"TBQU(`H`*`"@"4=!4"%H`*`
M"@`H`*`"@`H`BFZ@U40&CI3&+0`4`%`"-C8^?[IHZB>Q3K8S%!Q]/0T6$T!'
M<=/Y4@$IC'2=1]!_*FQ1_P`QM(84`%`!0`H&3@4`*Q[#H/UI(2[C:8RQ:$^8
MP[8K.IL-%U>E8#`_>%5]GY_G_P`,3]KY?E_PXM24`Z54M_Q^\F.W]=`J2@H`
M1_N&FA-71#5%)W'+2&.H`1L[3CK0@(2[$8)J[`(O7Z\52W)EM^/W:@.M(L=2
M`*`"@`H`D3[HJ7N(=2`*`"@`H`*`"@`H`9+]T?6G$",=*H8M`!0`4`*N-W/2
MA@4:V,@H`4$CH:`M<7&>5_$4A7[@WW4^G]35`MW_`%T&TAA0`4`%`#C\HQW/
M6EN+<;3&%`$ML2)ACO43V!&@O2L&4#=136S_`*_K<E[K^OZV%J2@%5+H_+_@
M?H3'JO/_`(/ZA4E!0`C?=-"`AJPCLARTBAU`#7&4(%-;@058Q0<$&FM&3)73
M0=&Q2>@T[JXZD,*`"@`H`DC^[4L0ZD`4`%`!0`4`%`!0`R4C;CUIH"->E4,6
M@`H`*``=10!4D&)&`]36JV,F-I@%`!TZ4`2$;HQC&<GC\O\`/\J-D1LR.@L*
M`"@!P^4;N_:EOH)ZZ#:8PH`*`'PG;,I'KBIEL!HKWKG90K=*<>J\O^"3+H_/
M_@"U)0=S5/9?=^OZDK=_?_7W!4E!0`4`0581_5CEZT%#J0!0!`XVL15H!M,8
MK?>-.6Y$/A0ZI+"@`H`*`'Q]ZE@/I""@`H`*`"@`H`1C@$XS0@(G?<,8Q5I6
M`:M`QU`!0`4`%`%:<`3-CIUK2.QF]R.J$%`!0`X?ZMOJ/ZTQ=?O_`$#ANIPW
M\ZG8-AO3K3&*!G)/04F)@3DYIC6@E`!0`4`*IVL".QS0]0-->M<K*%;I3CO_
M`%U)EM_704=!4E!WJOL_/\_^&)^U\OR_X<*DH*`"@"$_>/UJP6[_`*Z`.M!0
M^D`4`1RC@&JB!%5#%;M]*;(C^K_S'5)84`%`!0`Z/J:3`DJ1!0`4`%`!0`4`
M!Y&*`*U:#%7K0`ZD`4`%`!0!!<@>8".Z\U<-B);D-62%`!0`Y.C_`$_J*8GT
M&TACA\W!Z^O^>U+83TU!O3L*$"[C:8PH`*`"@`H`THB652>XS7,]"B0]#2B[
M-$R5TQ%Z4-68T[B]Q36S^_\`3]1/=?=_7W!4E!0`4`1/]\U2!;_+\O\`AQ*9
M0^D`4`%`$4C]5Q5)=0&'H*M[(E;O^NG_``!1TJ2Q:`"@`H`5/O4F!+4B"@`H
M`*`"@`H`*`()!AS5K8!!UIC'4@"@`H`*`(;D#"'OR*N'4B1!5DA0`4`.C^]^
M!_E30I;?=^8VD,<?E&WOW_P_QI;ZB6NH`\8/3^5%@L(01].Q]:=P3N)0,*`"
M@`H`OVY)B0_A7//=C)Z@8#I52W9,=@-$>J\O^#^@2Z/S_P"!^H5)04`%`$<G
MWJI"ZKYK^ON&4RR2D`4`%`$4HY!JH@,_A'UJ^A/VODOU%'2I+%H`*`"@!5^\
M*&!+4""@`H`*`"@`H`*`(INQJH@1CK5#'T@"@`H`*`([@#R@>X:JCN3(K5H0
M%`!0`Z,XD4GU%"%+9AC9R>O84M]`W&TQA0`H./<'M0)H",<CD4KA<2F,*`"@
M"[:DF+Z'%85-QHLUF,!52_1?Y$Q_5@>E$=_P^_0);?C]P5)04`%`#).U4A/I
MZ_\``(Z98\=*0"T`%`#9!E/I36X$/\)K3H2_B7H_T%6I+%H`*`"@`H`FJ!!0
M`4`%`!0`4`%`%<C!(K0!*!CZ0!0`4`%`#)0#"V>HP13CN*6Q5K4S"@`H`<H[
MGH/UI,3["R\RL?>FQ1V0R@H*`"@!0<4`*1QD=/Y4A7[C:8PH`M69^5AZ'-95
M!HN#I6(P'4U3V7]=?^"2MV!Z4D[.XVKJP#I0U9V!.ZN%(84`,DZ"FA/;\?N(
MZHL>O2D`M`!0`4`0$8+"M5L3+=>OZ,1:18ZD`4`%`!0!*.@J!"T`%`!0`4`%
M`!0!%*/F!JH@1U0QPZ4@%H`*`"@!&`,;@_W30MT)[%.MC,*`%`R<4`]`8YX'
M04D)"R=1]!_*J81_S$`).`,GVI#V`@@D'J*`W$H`*`%!P<B@!<`\KQ[4A;;C
M:8RQ9GYV'J,UG4V&BZO2L!B]ZK[/S_K\B?M?+^OS"I*`=*J6_P"/WDQV_KH%
M24%`#7^Z::$U=6(JHI.ZN.7I19O8&TMQU)IK<$T]@H&(2!U.*`(WQOR#G(K2
M'^9,MOFOS0P=:"QU(`H`*`"@"5?NBH8A:`"@`H`*`"@`H`9(,K]*:`AJQCAT
MI`+0`4`%```&X/0C%`,I5L9!UZ4`./`P/Q-(7F-IC)"N40DX&/ZFF0GJU_6P
MTMQA1@?K2*MW"3[Y/KS^?--A'8;2&%`"@9.!0`[RY!T1ORHL3S1[H7RRW8*W
MH3C/^?RHLT+F2)+8%9>W(QPPJ9JZ*YO4NJ>.E867=?C_`)#N^S_#_,.<U22L
M]?P_KN)MW6G]?TA>:GW?/^OO'[WE_7W"#-5+EWUV[_+L)7_'M\^XN/>INNWY
M_P"8[/O^08]Z+]DOS_.X6[M_UZ"$?*:;EK;3[D)1ZZ_>R+-/F?<<8QMLA5I-
MM[EJ*6R'4AA0`R497/I3B!$OWA]:TCN3/X7Z,!UI%CJ0!0`4`%`$B?=J6(=2
M`*`"@`H`*`"@`H`K'@XK0!R]*0Q:`"@`H`!U%`%1QM=@.QQ6JU1D`^49_B[>
MW^>W_P"JC<6XVF,<A4'YAGT/I^%`G?H/8,T8.=^"<D<^GX]J9*:3[$5(LD9A
M\IVCD#D_E].U,A(;O/HO_?(_PHN5RK^FP\Q^S8^G'\J+ARH<9&<8+D'Z\'_#
M_/UHN3RI=!A!!P:18E`$L+_O5+<G/7_/^?Z1):"V+Z5@REJ.-./7T_X(GT]0
MJ2@[FJ>R^[^OO)6[_K^M@J2@ZU3TT_K^OZ]96NO]?U_7H'D8J2B"K"/;S_X(
MY>M!0ZD`4`!Y&*`*Y&#BM`!OOGZTY;L4/A7HAU24%`!0`4`/CZ&I8#Z0@H`*
M`"@`H`*`(W=E;&!5)7`C)R<U0`M(8Z@`H`*`"@"O*H$S$],Y^IJXO0REO9$9
M.3DU8"4`%`#U/[ML=00?YTR7O]_Z";@?O+GWZ'_/X4#MV%?;M7!SCCI_GWH$
MKW&4B@H`*`'!N,,,C]:!6[!L)^Z-P]J=@YEU$4[6#>AS4M70S37KQ7,/S0N<
MBG'?[_R$W="]JDH3/-:<ONZZ:_G_`,,1S:Z:_P!?\$7ZU-TMAV;W"I*"@"$C
M!(JT"T;^_P#K[@'6GROLPYX]U]X^ERL.9?\`#:_D%'+Z?>@YEY_<PHLNZ_'_
M`""[[/\`#_,BD49SSS5JW<+OM][_`,KC#R>*;'%66OG^8ZI*"@`H`*`'1]32
M8$E2(*`"@`H`*`"@".4<9]*<0(JL8JT`.I`%`!0`4`07/WQSU&:N&QG):D-6
M(*`"@!R='^G]13$^@VD,*`"@!0K-]T$_04";2W%\M_[C?E3L',NXIB<`9`&?
M4@46%S)B;/5E'XY_EF@=_P"O^''[CWF!]CD_TH)LNWY?YEU#D`CN*P=NOY?\
M%#L^GY_\!CR#0G!.^OZ?JQ.,W_6OZ(!S]:3DEIK]_P#P`2;U_3_@AWZT)JST
M_K^F4T[K7^OZ0N/>IYO)?UZCMYL,4<S\ON0<J\_O88%',_\`AM`Y5_6I$W#$
M57,VMP44GM_2_P"'$'6D:#Z0!0`A./7\J`&2$%>A^N*I`150QPZ4@%H`*`"@
M!4^]Q28#\/\`WE_+_P"O2T$&&/5OR'^.:-`#:?[Y_3_"BX`%`.>?S-*X#J`"
M@!",C!H`KG@XK0!1UH&.I`%`!0`4`13JIVL6QP15PZF<[]"'"?WF_P"^?_KU
MH3K_`$_^`+^[`_B/Z?XT:"][R_/_`"$RG]UO^^O_`*U`]?Z7_!%#@=$7]?\`
M&BXN7S_+_(3?Z*H_#/\`/-`[>?\`7R';R!R%R>@VC_/^?S";7_X=@'D8_?('
MUP!1=CY8KH(TC$D!FV].M%P44AE(H*`"@!0"3@`D^U`%Z%P$4,0I`Q@FN>2U
MT&2^8G9@?I4V8QOF+C^+/^Z:J2NV2EHA?,SC"L?PQ_.A*U_ZZCLW84OQG'YU
M-BK"!R>H&/8Y_I3L%@+-V('U%%D%AI#$Y)7\O_KT]`L)L/\`?/Z?X47&+M]6
M)_3^5%P#8/5O^^C1<!#&#V7\11<"'&TD#Z5>X!0,<.E(!:`"@`H`5?O"A@2U
M`@H`*`"@`H`*`"@"&48;/K5(!HZU0QU(`H`*`"@".==T8(!)![547J3(@5&8
MX4$FK;2('&&0=4/X4N9#LQ5@=NV/J#_A0Y(+!]GE_N_K2YT%F2+;-G/\_P#)
MI>T0.-P%J<DL<_C_`/6H=0?*.^S`C&XXSZ4O:,.7J/-M&>@(^AJ>=CL@2"-?
MX<_7FAS;"R%$,><E!UHYF%A^!C&!CTJ1B;$_NK^5.["PH``P!@4@%H`*`$P,
MYQSZT`+0`4`%`!0`4`%`!0`4`0RC#?6K0#*8QRT@%H`*`"@`'!H`ER!U-0(,
MCU%%@$WKZT[,`+BBP"DD=`3]*0`#GJ"/K0`TDGD;2/7=3_K8!C<CD@?\")IH
M!E4,?2`*`"@`H`?'WI,!]2(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`3(]118`+`=Z+`)O7UIV8!O'O188GF#L*+`,<[L=L525@&'CU_*F(:"Y
M/`('T_QIZ"U).0/4^](H3:/?\S1<+`44]<G\:+BL`55Z"BX[#J0!0`4`%`$I
M`.,@'%0(6@`/(Q0!"2G9?UJ]0&'K3`=2&+0`4`%`#H_O4F!)4B"@`H`*`"@`
MH`3('4T`&1ZBBP";U]:=F`%Q18`WCWHL,3S/:BP!YGH*=@$WGVHL`F]J+`&Y
MO6BP"9/J:=@#.>M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`35`@
MH`*`&,7R<`8]::L!&P;J>?QJAB9QUS^5,`W>Q_*BP7#)_NG]*`$+-V3]:+(6
MH]"0<D?K28QV\^@I6`-Y]J+`)O;UHL@#<?4T[`)D^IH`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`7<WK2L
M`F3ZFG8`SGK0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`W<O]X?G3LPN!D4=Z+,5T)YB>OZ46870GG+Z&GR
ML.87>2,JC$?2E;S"XAD91DQD?6G9=Q7)*DH*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`$)`ZD"@!-Z_WA^=.S"XGF)Z_I19
MBN@,JCU-/E870GG+Z&CE8<P@E+'`0GZ4<HN84M)VC/Y467<+L3=+_</Y&BR[
MA=B9F_NM_P!\T_="[`^<>S?E1[HKL`DQZ!OQ.*+Q#440.6^8$>_7^M+F70+#
MQ:\_?_3_`.O2YQV'"V3'):ESL+!]G3&,G]/\*.=A8!;J#D,P/UHYV%AYC4C!
MR1_O&INQV`11@<*/QYHYF%A0B@Y"@'Z478$=4,*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`&[E_O#\Z=F%P,BCO19BNA/,3U_2BS"Z$\Y?0T^5AS"&8=@:.47,'
MG?[/ZT<H<P@E8G`4'VI\J"XN93QM*^^TTM`NP)=3@N!]0?\`"C3M_7WA=BJN
MX9\QOP4T-VZ`((V8XS)SZK_]>B]NPA_V7_;_`$I<X[""U/=_THYPL*+49Y?C
MZ4<X6'?9D]6I<["PX01X^[^M+G86%5-IX/'IS_C_`$I-W&/I`-*`GJW_`'T:
M=P%"@=,_B<TK@+0`4`%`!0`4`%`!0`4`%`!0`4`0U8Q"0.I`H`3>O]X?G3LP
MN)YB>OZ468KH#*H]33Y6%T)YR^AHY6',)YW^S^M'*+F$,Q["GRAS"><WH*.5
M!S"AI3R`<>PHT%=B@3-Q@_EBE[J'J'E3>_YT<T1:B_9Y#R2,^YHYT%A1;-W8
M#Z4N<+"_9?\`;_2CG'8=Y!_O+_WP*7-_5PL"P8)^=N?[O%#EY!8<(L$'>Y^I
MI<WD@L.**3DJ"?I2NQB@`#`&!2`6@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@"JMON'WB/JN*T<[?\.38=]E_P!O]*.<=A1;
M+CECFESL+#Q"HQW^H'^%+F86'A54Y"@?05-V,6@`H`*`"@`H`*`"@`H`*`"@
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
A`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`/_9
`







#End
