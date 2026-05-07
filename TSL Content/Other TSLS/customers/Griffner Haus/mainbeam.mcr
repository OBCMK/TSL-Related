#Version 7
#BeginDescription
macro for intersection between mainbeam an wall

to be used:
select mainbeam
select element

INFO: CHG - 07.12.2004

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
String zosi[] = {"both", "inside","outside"};
PropString zoSi ( 0, zosi, "sheet");
String bmco[] = {"connect", "erase", "free"};
PropString bmCo ( 1, bmco, "Beam structure");
PropDouble widthSidBm ( 0, U(60), "width side Beams");
PropString nameSidBm (2, "KVH60/160", "material side Beams");
PropDouble widthMidBm ( 1, U(80), "width mid Beams");
PropString nameMidBm (3, "KVH80/160", "material mid Beams");
PropDouble widthHoriBm ( 2, U(60), "width horiz Beams");
PropString nameHoriBm (4, "KVH60/160", "material horiz Beams");
PropDouble offTop (5, U(0), " offset Top");
PropDouble offBot (6, U(0), " offset Bottom");
PropDouble offLeft (7, U(0), " offset Left");
PropDouble offRight (8, U(0), " offset Right");

if (_bOnInsert) {
	_Beam.append(getBeam());
	_Element.append(getElement());

	if (_Beam.length()== 0)eraseInstance();
	
	if (_Element.length() == 0)eraseInstance();
	
	return;
}

// definition __________________________________________________________

// general
Beam bmToUse = _Beam[0];	//Main Beam
Element elToUse = _Element[0];	// Element
Beam arEBeam[] = elToUse.beam();	// array from Element Beams

// settings of Element
Point3d ptEOrg = elToUse.ptOrg();		// reference Point Element

String codeEl = elToUse.code();	// code of Element

Vector3d vecEX = elToUse.vecX();		// Element vectors
Vector3d vecEY = elToUse.vecY();
Vector3d vecEZ = elToUse.vecZ();

// settings of Main Beam
Point3d ptBOrg = bmToUse.ptRef();	// reference Point Main Beam

double BmW = bmToUse.dW();		// width of Main Beam
double BmH = bmToUse.dH();		// height of Main Beam

Vector3d vecBX = bmToUse.vecX();	// Main Beam vectors
Vector3d vecBY = bmToUse.vecY();
Vector3d vecBZ = bmToUse.vecZ();

// Settings of TSL
	// define code structur of TSL beams
String TSLcodeBm[0];		
TSLcodeBm.append( "MB_S" + _ThisInst.handle());
TSLcodeBm.append( "MB_H" + _ThisInst.handle());

//____________________________________________________________________
// points of element
	// define 0 Zone of Element
double z0Th = elToUse.zone(0).dH();	// thickness of 0 Zone

Point3d ptZO[0];
ptZO.append( ptEOrg - (z0Th/2)*vecEZ);	// midpoint 0 Zone
ptZO.append( ptEOrg);						// internal point 0 Zone
ptZO.append( ptEOrg - z0Th*vecEZ);		// external point 0 Zone

Plane plZO[0];
for ( int i = 0; i < ptZO.length(); i++ ){
	Plane defPlane( ptZO[i], vecEZ);		// define Plane for array
	plZO.append( defPlane);				// plane in reference point
}

	// define internal Zones of Element
Point3d ptZI[0];
double zITh[0];
for ( int i = 1; i < 5; i++) {
	zITh.append(elToUse.zone(i).dH());		// thickness of zone
	ptZI.append( elToUse.zone(i).ptOrg());	// reference point of zone
}
Plane plZI[0];
for ( int y = 0; y < ptZI.length(); y++ ){
	Plane defPlane( ptZI[y], vecEZ);		// define Plane for array
	plZI.append( defPlane);				// plane in reference point
}

	// define external Zones of Element
Point3d ptZE[0];
double zETh[0];
for ( int i = 1; i < 5; i++) {
	zETh.append(elToUse.zone(i).dH());		// thickness of zone
	ptZE.append( elToUse.zone(i*-1).ptOrg());	// reference point of zone
}
Plane plZE[0];
for ( int y = 0; y < ptZE.length(); y++ ){
	Plane defPlane( ptZE[y], vecEZ);			// define Plane for array
	plZE.append( defPlane);	 				// plane in reference point
}

	// visualize
//____________________________________________________________________
// Points of Main Beam
	// define edge points of main beam
Point3d ptB[0];
ptB.append(ptBOrg + ((BmW/2) + offRight)*vecBY + (BmH/2 + offTop)*vecBZ); 	// right top point
ptB.append(ptBOrg + ((BmW/2) + offRight)*vecBY - (BmH/2 + offBot)*vecBZ); 	// right bottom point
ptB.append(ptBOrg - ((BmW/2) + offLeft)*vecBY - (BmH/2 + offBot)*vecBZ); 		// left bottom point
ptB.append(ptBOrg - ((BmW/2) + offLeft)*vecBY + (BmH/2 + offTop)*vecBZ); 	// left top point

	// define construction lines in edge points of Main Beam
Line liBm[0];
Line defLine ( ptBOrg, vecBX);
liBm.append( defLine);				// append line in origin point of main beam -> 0 value of array
for ( int i = 0; i < ptB.length(); i++){
	Line defLine ( ptB[i], vecBX);
	liBm.append( defLine);
}

//____________________________________________________________________
// calculations

double angleBm;
angleBm = vecEX.angleTo( vecBX, vecEX);	// calculation of angle from Main Beam to Element
double angleBmZ;
angleBmZ = vecEY.angleTo( vecBX, vecEY);

	// calculat intersection Points of Main Beam with Element
Point3d ptIntzO[0];
Point3d ptIntzI[0];
Point3d ptIntzE[0];

for ( int y = 0; y < liBm.length(); y++){
	for ( int i = 0; i < plZO.length(); i++){
		ptIntzO.append( liBm[y].intersect( plZO[i], 0));
		ptIntzO[i].vis(4);
	}
	for ( int i = 0; i < plZI.length(); i++){
		ptIntzI.append( liBm[y].intersect( plZI[i], 0));
		ptIntzI[i].vis(2);
	}
	for ( int i = 0; i < plZE.length(); i++){
		ptIntzE.append( liBm[y].intersect( plZE[i], 0));
		ptIntzE[i].vis(2);
	}
}

Point3d ptInsert[0];
Point3d ptBmVsR;
int flagX = 1; int flagY = 1;
int pointValL = 0; int pointValR = 0;
int pointValL2 = 0; int pointValR2 = 0;

int ptNuBmH ;						// point number for horizontal beam
int flagZBmH;

if ( angleBm < 90) {
	ptInsert.append( ptIntzO[7]);
	ptInsert.append( ptIntzO[11]);
	flagX = -1; flagY = -1;
	pointValL = 0; pointValR = 1;
}
else{
	ptInsert.append( ptIntzO[8]);
	ptInsert.append( ptIntzO[10]);
	flagX = -1; flagY = 1;
	pointValL = 1; pointValR = 0;
}
if ( angleBmZ < 90){
	ptNuBmH = 8; flagZBmH = 1;
	pointValL2 = 1; pointValR2 = 1;
}
else {
	ptNuBmH = 7; flagZBmH = -1;
	pointValL2 = 1; pointValR2 = 1;
}

for ( int i = 0; i < ptIntzI.length(); i++){
	ptIntzI[i].vis(2);
}
for ( int i = 0; i < ptIntzE.length(); i++){
	ptIntzE[i].vis(2);
}

Beam NBmS[0];
Beam NBmM[0];
Beam NBmH;
if ( bmCo == "erase" || bmCo == "connect"){
	for ( int i = 0; i < arEBeam.length(); i++){	
		for ( int y = 0; y < TSLcodeBm.length(); y++){
			if ( TSLcodeBm[y] == arEBeam[i].name("beamcode").token(0) ){
				arEBeam[i].dbErase();
				//break;
			}
		}	
	}
}
if ( _bOnRecalc ){
if ( bmCo == "connect"){
	for ( int z = 0; z < 2; z++){
		NBmS.setLength(2);
		NBmS[z].dbCreate( ptInsert[z] , vecEY, vecEX, vecEZ, U(100), widthSidBm, elToUse.zone(0).dH(), 0, flagX, flagY);	
		NBmS[z].setBeamCode( TSLcodeBm[1]);
		NBmS[z].setName( nameSidBm);
		NBmS[z].setColor(36);
		NBmS[z].assignToElementGroup(elToUse, TRUE, 0, 'Z');
		double range;
		Beam arCCBeam[] = NBmS[z].filterBeamsTConnection(arEBeam, range, 0); //beams for contact cut
		for ( int x = 0; x < arCCBeam.length(); x ++){
			NBmS[z].stretchDynamicTo(arCCBeam[x]); // function for contact cut
		}
		flagX = flagX * -1; flagY = flagY * -1;
	}

	NBmH.dbCreate( ptIntzO[ptNuBmH] , vecEX, vecEY, vecEZ, U(100), widthHoriBm, elToUse.zone(0).dH(), 0, -1, flagZBmH);	
	NBmH.setBeamCode( TSLcodeBm[1]);
	NBmH.setName( nameHoriBm);
	NBmH.setColor(36);
	NBmH.assignToElementGroup(elToUse, TRUE, 0, 'Z');
	for ( int x = 0; x < NBmS.length(); x ++){
		NBmH.stretchDynamicTo(NBmS[x]); // function for contact cut
	}
	for ( int z = 0; z < 2; z++){
		NBmM.setLength(2);
		NBmM[z].dbCreate( NBmH.ptCen() - U(500)*vecEY , vecEY, vecEX, vecEZ, U(100), widthMidBm, elToUse.zone(0).dH(), 0, flagX, 0);	
		NBmM[z].setBeamCode( TSLcodeBm[1]);
		NBmM[z].setName( nameMidBm);
		NBmM[z].setColor(36);
		NBmM[z].assignToElementGroup(elToUse, TRUE, 0, 'Z');
		double range;
		Beam arCCBeam[] = NBmM[z].filterBeamsTConnection(arEBeam, range, 0); //beams for contact cut
		arCCBeam.append(NBmH);
		for ( int x = 0; x < arCCBeam.length(); x ++){
			if ( arCCBeam[x].name("beamcode").token(0) == "B" || arCCBeam[x].name("beamcode").token(0) == TSLcodeBm[1] ){
				NBmM[z].stretchDynamicTo(arCCBeam[x]); // function for contact cut
			}
		}
		flagX = flagX * -1; flagY = flagY * -1;
	}
}
}
PLine poZI[4];
PLine poZE[4];
PLine poSZI[4];
PLine poSZE[4];
Body bdZI[0];
Body bdZE[0];
Point3d ptZEcon1;Point3d ptZEcon2;

for ( int i = 0; i < 3; i++){
	poZI[i].setNormal(-vecEZ);
	if ( angleBm <90){
		ptZEcon1 = Line((ptIntzI[8 + i]),vecEX).closestPointTo(ptIntzI[8 + i + pointValR2]);	
		ptZEcon2 = Line((ptIntzI[16 + i + pointValL2]),vecEX).closestPointTo(ptIntzI[16 + i]);	
	}
	else {
		ptZEcon1 = Line((ptIntzI[8 + i + pointValR2]),vecEX).closestPointTo(ptIntzI[8 + i]);	
		ptZEcon2 = Line((ptIntzI[16 + i]),vecEX).closestPointTo(ptIntzI[16 + i + pointValL2]);	
	}

	poZI[i].addVertex(ptIntzI[4 + i + pointValR]);
	poZI[i].addVertex(ptZEcon1); //poZI[i].addVertex(ptIntzI[8 + i + pointValR]);

	poZI[i].addVertex(ptIntzI[12 + i + pointValL]);
	poZI[i].addVertex(ptZEcon2); //poZI[i].addVertex(ptIntzI[16 + i + pointValL]);

	poSZI[i].addVertex(Line (ptIntzI[4 + i + pointValR], vecEZ).closestPointTo(_Pt0));
	poSZI[i].addVertex(Line (ptZEcon1, vecEZ).closestPointTo(_Pt0));
	poSZI[i].addVertex(Line (ptIntzI[12 + i + pointValL],vecEZ).closestPointTo(_Pt0));
	poSZI[i].addVertex(Line (ptZEcon2, vecEZ).closestPointTo(_Pt0));
	poSZI[i].addVertex(Line (ptIntzI[4 + i + pointValR], vecEZ).closestPointTo(_Pt0));
}

for ( int i = 0; i < 3; i++){
	poZE[i].setNormal(vecEZ);

	if ( angleBm < 90){
		ptZEcon1 = Line((ptIntzE[16 + i]),vecEX).closestPointTo(ptIntzE[16 + i + pointValR2]);	
		ptZEcon2 = Line((ptIntzE[8 + i + pointValL2]),vecEX).closestPointTo(ptIntzE[8 + i]);
	}
	else{
		ptZEcon1 = Line((ptIntzE[16 + i + pointValR2]),vecEX).closestPointTo(ptIntzE[16 + i]);	
		ptZEcon2 = Line((ptIntzE[8 + i]),vecEX).closestPointTo(ptIntzE[8 + i + pointValL2]);
	}

	poZE[i].addVertex(ptIntzE[12 + i + pointValR]);
	poZE[i].addVertex(ptZEcon1);//poZE[i].addVertex(ptIntzE[16 + i + pointValR]);
	
	poZE[i].addVertex(ptIntzE[4 + i + pointValL]);
	poZE[i].addVertex(ptZEcon2); //poZE[i].addVertex(ptIntzE[8 + i + pointValL]);

	poSZE[i].addVertex(Line (ptIntzE[12 + i + pointValR], vecEZ).closestPointTo(_Pt0));
	poSZE[i].addVertex(Line (ptZEcon1, vecEZ).closestPointTo(_Pt0));
	poSZE[i].addVertex(Line (ptIntzE[4 + i + pointValL],vecEZ).closestPointTo(_Pt0));
	poSZE[i].addVertex(Line (ptZEcon2, vecEZ).closestPointTo(_Pt0));
	poSZE[i].addVertex(Line (ptIntzE[12 + i + pointValR], vecEZ).closestPointTo(_Pt0));
}


int nu = -1;
if ( zoSi == "both" || zoSi == "inside"){
	for ( int i = 0; i < 3; i++){
		Body defBody (poZI[i] , U(1000)*vecEZ, 0);
		bdZI.append ( defBody);
		SolidSubtract SoSu (bdZI[i], _kSubtract);
		Sheet aSheet[] = elToUse.sheet(i+1);
		for ( int x = 0; x < aSheet.length(); x++){
			aSheet[x].addTool(SoSu);
		}
	}
}
if ( zoSi == "both" || zoSi == "outside"){
	for ( int i = 0; i < 3; i++){
		Body defBody (poZE[i] , U(1000)*vecEZ, 0);
		bdZE.append ( defBody);
		SolidSubtract SoSu (bdZE[i], _kSubtract);
		Sheet aSheet[] = elToUse.sheet( nu);
		for ( int x = 0; x < aSheet.length(); x++){
			aSheet[x].addTool(SoSu);
		}
		nu = nu - 1;
	}
}

_Pt0 = ptIntzO[0];
Display dp1 (0);
PLine plSymbol ( _ZW);
plSymbol.addVertex( _Pt0 - vecEZ*(elToUse.zone(0).dH()/2) + vecEX*(BmW/2));
plSymbol.addVertex( _Pt0 + vecEZ*(elToUse.zone(0).dH()/2) + vecEX*(BmW/2));
plSymbol.addVertex( _Pt0 + vecEZ*(elToUse.zone(0).dH()/2) - vecEX*(BmW/2));
plSymbol.addVertex( _Pt0 - vecEZ*(elToUse.zone(0).dH()/2) - vecEX*(BmW/2));
plSymbol.addVertex( _Pt0 - vecEZ*(elToUse.zone(0).dH()/2) + vecEX*(BmW/2));
plSymbol.addVertex( _Pt0 + vecEZ*(elToUse.zone(0).dH()/2) - vecEX*(BmW/2));
plSymbol.addVertex( _Pt0 + vecEZ*(elToUse.zone(0).dH()/2) + vecEX*(BmW/2));
plSymbol.addVertex( _Pt0 - vecEZ*(elToUse.zone(0).dH()/2) - vecEX*(BmW/2));

dp1.draw( plSymbol);



#End
#BeginThumbnail


#End
