#Version 7
#BeginDescription
Electrical Fixtures.
V2.4










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 4
#KeyWords 
#BeginContents
// ##################################################################
// Script			: Electrical Fixture
// Description	: Adds elecrical fixtures to a circuit within an element.
// Author		: DRT
// Date			: May 2006
// Version		: 2.4
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Version	Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 22/11/06	1.2			DRT			Changed x position to be a getpoint.
//										Added offset to allow milling on second layer+
//										to be bigger.
// 24/11/06	1.3			DRT			Fixed problem where height in properties was being ignored.
//										Fixed problem where fixture / milling not showing on layout.
// 27/11/06	1.4			DRT			Refactored drawing code.
//										Changed output to create a CUSTOMITEM object in the DXA file
//										containing all the drawing instructions.
//										Fixed positioning problem with radiator.
// 29/11/06	1.5			DRT			Added second conduit.
//										Split conduits as seperate CUSTOMITEMs in DXA file. 
//										Added boiler switch.
// 29/11/06	1.6			DRT			Added "CONDUIT" label to show conduit position in plan view.
// 30/11/06	1.7			DRT			Added conduit offset and calculated conduit length into DXA file.
//										Fixed conduit label directions.
// 07/12/06	1.8			DRT			Fix array index error due to accessing empty grip point array.
// 07/12/06	1.9			DRT			Milling depth override property added.
// 14/12/06	2.0			DRT			Fix error with milling not showing in layout.
// 16/01/07	2.1			DRT			Radiator now routing and a conduit.
// 30/03/07	2.2			DRT			Implemented extended catalogue including fixture and milling sizes.
// 02/04/07	2.3			DRT			Fixed problem where conduit text height was too small when fixture text displayed.
// 11/04/07	2.4			DRT			Fix routing offset problem.
// 14/04/07	2.5			DRT			Missing conduit type fixed.
// ##################################################################

// ---------------------------------------------------------------------------------------------------------------------------------------
// Unit Definitions
// ---------------------------------------------------------------------------------------------------------------------------------------
Unit(1,"mm"); // script uses mm

// ---------------------------------------------------------------------------------------------------------------------------------------
// Properties
// ---------------------------------------------------------------------------------------------------------------------------------------
String arSFixtures[0];
String arSCodes[0];
String arSTypes[0];
double arFixtureDiameters[0];
double arFixtureWidths[0];
double arFixtureHeights[0];
double arFixtureDepths[0];
double arRoutingDiameters[0];
double arRoutingWidths[0];
double arRoutingHeights[0];
double arConduitInsideOffset[0];
double arConduitOutsideOffset[0];
double arCableWidths[0];
double arCableHeights[0];

// Load library details.
Map mapLibrary;
if (_Map.hasMap("LIBRARY")) {
	mapLibrary = _Map.getMap("LIBRARY");
}
else {
	mapLibrary.readFromXmlFile(_kPathHsbWallDetail+"\..\electricallibrary.xml");
}
int i=0;	
for (i=0; i < mapLibrary.length(); i++){
	// Only add fixtures
	if (mapLibrary.keyAt(i) == "FIXTURE"){
		Map mp = mapLibrary.getMap(i);
		arSFixtures.append(mp.getString("DESCRIPTION"));
		arSCodes.append(mp.getString("CODE"));
		arSTypes.append(mp.getString("TYPE"));
		arFixtureDiameters.append(mp.getDouble("FIXTUREDIA"));
		arFixtureWidths.append(mp.getDouble("FIXTUREWIDTH"));		
		arFixtureHeights.append(mp.getDouble("FIXTUREHEIGHT"));		
		arFixtureDepths.append(mp.getDouble("FIXTUREDEPTH"));		
		arRoutingDiameters.append(mp.getDouble("ROUTINGDIA"));
		arRoutingWidths.append(mp.getDouble("ROUTINGWIDTH"));		
		arRoutingHeights.append(mp.getDouble("ROUTINGHEIGHT"));		
		arConduitOutsideOffset.append(mp.getDouble("CONDUITOUTSIDEOFFSET"));		
		arConduitInsideOffset.append(mp.getDouble("CONDUITINSIDEOFFSET"));		
		arCableWidths.append(mp.getDouble("CABLEWIDTH"));		
		arCableHeights.append(mp.getDouble("CABLEHEIGHT"));		
	}
}

// Setup properties.
PropDouble dHeight(0,0,"Fixture height");
PropString sFixture=PropString(1,arSFixtures,"Fixture");
String arDirection[]= {T("Up"),T("Down"),T("Left"),T("Right")};
PropString sConduitDirection1(2, arDirection, "Conduit Direction 1",1);
String arDirection2[]= {T("None"),T("Up"),T("Down"),T("Left"),T("Right")};
PropString sConduitDirection2(8, arDirection2, "Conduit Direction 2",0);

String arSide[]= {T("Front"),T("Back")};
PropString sWallSide(3, arSide, "Side of wall",1);

PropDouble dConduitDiameter(2, 0, "Conduit Diameter");

String arConduitType[]= {T("Electrical"),T("Water")};
PropString sConduitType(9, arConduitType, "Type of Conduit",1);

PropDouble dConduitOffset(3, 50, "Conduit Offset");

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(4,arSTurn,T("Turning direction"));
int nTurningDirectionWith= arNTurn[arSTurn.find(strTurn,0)];

String arSOShoot[]= {T("No"),T("Yes")};
int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(5,arSOShoot,T("Overshoot"));
int nOverShoot= arNOShoot[arSOShoot.find(strOShoot,0)];

PropDouble dMillingOffset(1, 0, "Milling Offset");

PropDouble dMillingDepth(4,0,"Milling Depth (0 = auto)");

String arSDirections[] = {T("Clockwise"),T("Anticlockwise")  };
PropString sMillingDirection(7,arSDirections, T("Milling Direction"));

// ---------------------------------------------------------------------------------------------------------------------------------------
// On Insert....
// ---------------------------------------------------------------------------------------------------------------------------------------
if (_bOnInsert) {

	// Prompt user for the element we want to work with.
	_Element.append(getElement("Element"));
	
	if (_Element.length() == 0){
		eraseInstance();
		return;	
	}
	
	if (!_Element[0].bIsValid()){
		reportMessage("\nInvalid element selected.\n");
		eraseInstance();
		return;	
	}
	
	// Prompt user for the position of the fixture.	
	_Pt0 = getPoint("Position");

	// No library items? Lets get out of here!!
	if (arSFixtures.length()==0){
		reportMessage("\nNo Electrical Library items found.\n");
		eraseInstance();
		return;
	}
	showDialog();
	Element el = _Element[_Element.length()-1];
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();

	// Save the Library in the TSL.
	_Map=Map();
	_Map.setMap("LIBRARY",mapLibrary);	

	return;
}

// No elements then ditch the TSL.
if (_Element.length() == 0){
	eraseInstance();
	return;	
}

// No library items? Lets get out of here!!
if (arSFixtures.length()==0){
	reportMessage("\nNo Electrical Library items found.\n");
	eraseInstance();
	return;
}

// Get the selected element.
Element el = _Element[_Element.length()-1];

if (!_Map.hasString("CONDUIT1")){
	// Store the current conduit position in the map.
	_Map.appendString("CONDUIT1",  sConduitDirection1);
}
if (!_Map.hasString("CONDUIT2")){
	// Store the current conduit position in the map.
	_Map.appendString("CONDUIT2",  sConduitDirection2);
}

// Define coordinate system.
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

// Workout where we should be positioned.
double x =  vx.dotProduct(_Pt0 - el.ptOrg());
double y = dHeight;
_Pt0 = el.ptOrg() +vx * x + vy *y;

Display disp(-1);

// Type of routing requird for fixture.
// 0 = None.
// 1 = double back box (135.3 x 75.0)
// 2 = single back box (75.0 x 75.0)
int nRoutingType = 0;

int nFixtureType = 0;

// Constant to add to all milling dimensions.
double dMillingTolerence=0;

// ---------------------------------------------------------------------------------------------------------------------------------------
// Build fixtures
// ---------------------------------------------------------------------------------------------------------------------------------------
int nFixtureIndex = arSFixtures.find(sFixture,0);
String sType = arSTypes[nFixtureIndex];
String sCode = arSCodes[nFixtureIndex];
double dFixtureDiameter = arFixtureDiameters[nFixtureIndex];
double dFixtureWidth = arFixtureWidths[nFixtureIndex];
double dFixtureHeight = arFixtureHeights[nFixtureIndex];
double dFixtureDepth = arFixtureDepths[nFixtureIndex];
double dRoutingDiameter = arRoutingDiameters[nFixtureIndex];
double dRoutingWidth = arRoutingWidths[nFixtureIndex];
double dRoutingHeight = arRoutingHeights[nFixtureIndex];
double dConduitInsideOffset = arConduitInsideOffset[nFixtureIndex]; 		
double dConduitOutsideOffset = arConduitOutsideOffset[nFixtureIndex]; 		
double dCableWidth = arCableWidths[nFixtureIndex];
double dCableHeight = arCableHeights[nFixtureIndex];

if (dFixtureHeight == 0 && dFixtureDiameter != 0){
	dFixtureHeight = dFixtureDiameter;
}
if (dFixtureWidth == 0 && dFixtureDiameter != 0){
	dFixtureWidth = dFixtureDiameter;
}

// Find outside edge sheeting
double arMillingDepths[5];
int nOutSideZone, lastZone;
double dZone;
double dStartZone = 1, dEndZone = 5;
for(int i=1;i<=5;i++){
	int theZone = i;
	if (sWallSide=="Back"){
		theZone = i*-1;
	}
	dZone+=el.zone(theZone).dH();
	if (_bOnDebug){
		reportMessage("\nZone: " + theZone + "    Depth: " + el.zone(theZone).dH() + "\n");	
	}
	if (el.zone(theZone).dH()==0){
		nOutSideZone = lastZone;
		break;
	}
	lastZone = theZone;
}

assignToElementGroup(el,TRUE,0,'E');

// Calculate the point at which to start drawing the fixture.
Point3d ptStartPoint;
Vector3d socketZ; 
double dWallDepthOffset = dZone;
if (sWallSide=="Back"){
	socketZ = -vz;
}
else {
	socketZ = vz;
	dWallDepthOffset += el.zone(0).dH();
}
ptStartPoint = _Pt0.projectPoint(Plane(el.zone(0).ptOrg()+socketZ*dWallDepthOffset,vz),0);	
PLine plPLines[0];

// Set the display to draw to the outside sheeting zone.
disp.elemZone(el, nOutSideZone, 'Z');

int bStandardFixture = 0;

// ---------------------------------------------------------------------------------------------------------------------------------------
// Double Socket
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="Double Socket"){

	// Now Draw Bottom Pin Holes
	Point3d ptPinStart = ptStartPoint-vx*U(44.5)+vy*U(28)+socketZ*U(13);  
	LineSeg lsPin(ptPinStart, ptPinStart-vx*U(6.5)+vy*U(4.5));
	PLine plBPin;
	plBPin.createRectangle(lsPin, vx, vy);
	disp.draw(plBPin);
	plPLines.append(plBPin);
	
	CoordSys csMove;
	csMove.setToTranslation(vx*U(22.5));
	plBPin.transformBy(csMove);
	disp.draw(plBPin);
	plPLines.append(plBPin);

	csMove.setToTranslation(vx*U(50.5));
	plBPin.transformBy(csMove);
	disp.draw(plBPin);
	plPLines.append(plBPin);

	csMove.setToTranslation(vx*U(22.5));
	plBPin.transformBy(csMove);
	disp.draw(plBPin);
	plPLines.append(plBPin);
	
	// Top Pin Holes
	ptPinStart = ptStartPoint-vx*U(39)+vy*U(49.5)+socketZ*U(13); 
	lsPin = LineSeg(ptPinStart, ptPinStart+vx*U(5)+vy*U(8));
	PLine plTPin;
	plTPin.createRectangle(lsPin, vx, vy);
	disp.draw(plTPin);
	plPLines.append(plTPin);

	csMove.setToTranslation(vx*U(73));
	plTPin.transformBy(csMove);
	disp.draw(plTPin);
	plPLines.append(plTPin);

	bStandardFixture = TRUE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Data and Telephone Socket
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="Telephone/Data Point"){

	Point3d ptSwitchStart = ptStartPoint + vy*(dFixtureHeight/2 - U(5)) - vx*U(22.5); // + socketZ*U(13); //_Pt0.projectPoint(Plane(el.ptOrg()+socketZ*dZone,socketZ),0)-vy*U(5)-vx*U(17.5)+socketZ*U(13);
	LineSeg lsSwitch = LineSeg(ptSwitchStart, ptSwitchStart+vx*U(12.5)+vy*U(10));
	PLine plSwitch(vz);
	plSwitch.createRectangle(lsSwitch, vx, vy);
	disp.draw(plSwitch);
	plPLines.append(plSwitch);

	// Draw second socket.	
	CoordSys csMove;
	csMove.setToTranslation(vx*U(35));
	plSwitch.transformBy(csMove);
	disp.draw(plSwitch);
	plPLines.append(plSwitch);

	bStandardFixture = TRUE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// TV Ariel Point.
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="TV Aerial Point"){

	PLine plCircle(socketZ);
	Point3d ptAerialStart = ptStartPoint + vy*dFixtureHeight/2 + socketZ*U(13);
	plCircle.createCircle(ptAerialStart,socketZ,U(6));
	disp.draw(plCircle);
	plPLines.append(plCircle);

	bStandardFixture = TRUE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Wall Light
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="Wall Light"){

	PLine plLight(socketZ);
	plLight.createCircle(ptStartPoint + vy*U(43) + socketZ*U(13),socketZ,U(125));
	Body bdLight(plLight,socketZ*U(25),1);
	disp.draw(bdLight);
	
	PLine plLight2(socketZ);	
	plLight2.createCircle(ptStartPoint+socketZ*25,socketZ,U(150));
	Body bdLight2(plLight2,socketZ*U(50),1);
	disp.draw(bdLight2);
	plPLines.append(plLight2);

	bStandardFixture = TRUE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Single Socket
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="Single Socket"){
	
	// Now Draw Bottom Pin Holes
	Point3d ptPinStart = ptStartPoint-vx*U(8)+vy*U(28)+socketZ*U(13);  
	LineSeg lsPin(ptPinStart, ptPinStart-vx*U(6.5)+vy*U(4.5));
	PLine plBPin(socketZ);
	plBPin.createRectangle(lsPin, vx, vy);

	disp.draw(plBPin);
	CoordSys csMove;
	csMove.setToTranslation(vx*U(22.5));
	plBPin.transformBy(csMove);
	disp.draw(plBPin);
	
	// Top Pin Holes
	ptPinStart = ptStartPoint+vy*U(49.5)+socketZ*U(13); 
	lsPin = LineSeg(ptPinStart-vx*U(2.25), ptPinStart+vx*U(2.25)+vy*U(8));
	PLine plTPin(socketZ);
	plTPin.createRectangle(lsPin, vx, vy);

	disp.draw(plTPin);

	bStandardFixture = TRUE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Single Light Switch
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="Single Light Switch"){

	Point3d ptSwitchStart =ptStartPoint + vy*U(31.5) + socketZ*U(13);
	LineSeg lsSwitch(ptSwitchStart-vx*U(5), ptSwitchStart+vx*U(5)+vy*U(25));
	PLine plSwitch;
	plSwitch.createRectangle(lsSwitch, vx, vy);
	disp.draw(plSwitch);

	bStandardFixture = TRUE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Double Light Switch
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="Double Light Switch"){
	
	Point3d ptSwitchStart =ptStartPoint - vx*U(10) + vy*U(31.5) + socketZ*U(13); 
	LineSeg lsSwitch(ptSwitchStart-vx*U(5), ptSwitchStart+vx*U(5)+vy*U(25));
	PLine plSwitch;
	plSwitch.createRectangle(lsSwitch, vx, vy);

	disp.draw(plSwitch);
	CoordSys csMove;
	csMove.setToTranslation(vx*U(20));
	plSwitch.transformBy(csMove);
	disp.draw(plSwitch);

	bStandardFixture = TRUE;
}

if (!bStandardFixture){
	double nTextHeight;
	if (dFixtureHeight != 0){
		nTextHeight = dFixtureHeight/2;
	} 
	else {
		if (dFixtureDiameter !=0){
			nTextHeight = dFixtureDiameter/2;	
		}	
	}
	if (nTextHeight != 0){
		disp.textHeight(10);
		disp.draw(sType, ptStartPoint + vy*nTextHeight, vx, vy,0,0);	
	}
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Draw fixture as per specified dimensions.
// ---------------------------------------------------------------------------------------------------------------------------------------

// Rectangular fixture.
if (dFixtureDiameter == 0 && dFixtureWidth !=0 && dFixtureHeight != 0){
	// Give a default depth of 1 if none is specified.
	if (dFixtureDepth == 0){
		dFixtureDepth = 1;	
	}

	disp.color(7);
	LineSeg lsFixture(ptStartPoint - vx*dFixtureWidth/2, ptStartPoint + vx*dFixtureWidth/2 + vy*dFixtureHeight);
	PLine plFixture;
	plFixture.createRectangle(lsFixture, vx, vy);
	
	// Draw Socket
	Body bdFixture(plFixture,socketZ*dFixtureDepth,U(1));
	disp.draw(bdFixture);
	
	plPLines.append(plFixture);
}

// Circular fixture.
if (dFixtureDiameter !=0 && dFixtureDepth !=0){
	PLine plFixture;
	plFixture.createCircle(ptStartPoint + vy*dFixtureDiameter/2, vz, dFixtureDiameter/2);
	Body bdFixture(plFixture,socketZ*dFixtureDepth,U(1));
	disp.draw(bdFixture);
	
	plPLines.append(plFixture);
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Mill Out Back Generic Box.
// ---------------------------------------------------------------------------------------------------------------------------------------

if (dRoutingDiameter != 0 || (dRoutingWidth != 0 && dRoutingHeight != 0)){
	double x=0;
	double y=0;
	Point3d ptMillingCentre = _Pt0 + vy*(dFixtureHeight / 2);
	
	x = U(dRoutingWidth/2 + dMillingTolerence);
	y = U(dRoutingHeight/2 + dMillingTolerence);

	int nMillingSide;
	int nStartZone;
	int nEndZone;
	if (sWallSide=="Back"){
		nStartZone = nOutSideZone;
		nEndZone = -1;
	}
	else {
		nStartZone = 1;
		nEndZone = nOutSideZone;
	} 
	if (sMillingDirection == "Anticlockwise"){
		nMillingSide = _kLeft;	
	}
	else
	{
		nMillingSide  = _kRight;
	}

	if (dRoutingDiameter == 0) {
		for(int nZone =nStartZone; nZone <= nEndZone; nZone++){
			double nX = x;
			double nY = y;
			
			// Mill all but the first layer with the user specified offset.
			if (nZone !=  nOutSideZone){
				nX += dMillingOffset;
				nY += dMillingOffset;
			}

			PLine plMill(socketZ);
			plMill.addVertex(ptMillingCentre - vx*nX);
			plMill.addVertex(ptMillingCentre - vx*nX + vy*nY);
			plMill.addVertex(ptMillingCentre + vx*nX + vy*nY);
			plMill.addVertex(ptMillingCentre + vx*nX - vy*nY);
			plMill.addVertex(ptMillingCentre - vx*nX - vy*nY);
			plMill.addVertex(ptMillingCentre - vx*nX);	
			if (sMillingDirection == "Anticlockwise" && sWallSide=="Front" || 
			     sMillingDirection == "Clockwise" && sWallSide=="Back"){
				plMill.reverse();	
			}
			
			// Apply milling depth override if set; otherwise use board depth.
			double dActualMillingDepth;
			if (dMillingDepth > 0){
				dActualMillingDepth = dMillingDepth;	
			}
			else {
				dActualMillingDepth = 	el.zone(nZone).dH();
			}

			// Add milling to outside layer but milling through all lower layers.
			ElemMill tool(nZone,
						    plMill,
						   dActualMillingDepth,
						    0,
						    nMillingSide,
						    nTurningDirectionWith,
						    nOverShoot);
			el.addTool(tool);
		}		
	}
	else {
		// Apply milling depth override if set; otherwise use board depth.
		double dActualMillingDepth;
		if (dMillingDepth > 0){
			dActualMillingDepth = dMillingDepth;	
		}
		else {
			dActualMillingDepth = 	dZone;
		}
		//plMill.createCircle(ptStartPoint + vy*dFixtureDiameter/2, vz, dFixtureDiameter/2);
		ElemDrill tool(nOutSideZone,
					    ptStartPoint + vy*dFixtureDiameter/2,
					    -socketZ,
					    dActualMillingDepth,
					    dRoutingDiameter,
					    0);
		el.addTool(tool);
	}
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Store details of the Electrical Fixture in the DXA file.
// ---------------------------------------------------------------------------------------------------------------------------------------
Map extDataMap1 = Map();
extDataMap1.setString("NAME", "ELECTRICALFIXTURE");
extDataMap1.setInt("ZONE", nOutSideZone);
extDataMap1.setString("DESCRIPTION", sType);
extDataMap1.setString("CODE",  sCode);

// Setup conversion between world and element coordinate systems.
CoordSys align;
align.setToAlignCoordSys(el.ptOrg(), vx, vy, vz,Point3d(0,0,0), _XW, _YW, _ZW);

Point3d ptCentre = _Pt0.projectPoint(Plane(el.ptOrg()+socketZ*dZone,socketZ),0);
ptCentre.transformBy(align);
extDataMap1.setPoint3d("LOCATION",ptCentre );

Map fixtureMap = Map();
fixtureMap.appendMap("EXTDATA", extDataMap1);

for(int i = 0; i < plPLines.length(); i++){
	plPLines[i].convertToLineApprox(0.1);
	Point3d points[] = align.transformPoints(plPLines[i].vertexPoints(FALSE));
	fixtureMap.setPoint3dArray("PLINE"+i, points);
}
dxaExportObject("CUSTOMITEM",fixtureMap,el,FALSE);

Beam arHorizontalBeams[] = vy.filterBeamsPerpendicularSort(el.beam());
Beam bmTopPlate;
if (arHorizontalBeams.length()>0){
	bmTopPlate = arHorizontalBeams[arHorizontalBeams.length()-1];
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Draw first conduit.
// ---------------------------------------------------------------------------------------------------------------------------------------
PLine plLine;

ElemZone frameZone = el.zone(0);
Point3d ptLineStart1, ptLineEnd1;

// Calculate adjust necessary if there are two conduits on the same side.
double  dXAdjust = 0, dYAdjust = 0;
if (sConduitDirection2  == sConduitDirection1) {
	dXAdjust = dFixtureWidth / 4;
	dYAdjust = dFixtureHeight / 4;
}

// Decide where we are drawing the conduit.
ptLineStart1  = ptStartPoint.projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);
if (sConduitDirection1 == "Down") {
	ptLineStart1 = ptLineStart1 - vx*dXAdjust - vy*dConduitOffset;
	ptLineEnd1 = ptLineStart1.projectPoint(Plane(el.ptOrg(),vy),0);
}

if (sConduitDirection1 == "Up") {
	if (bmTopPlate.bIsValid()){
		ptLineStart1 = ptLineStart1 + vy*(dFixtureHeight + dConduitOffset) - vx*dXAdjust;
		ptLineEnd1 = ptLineStart1.projectPoint(Plane(bmTopPlate.ptCen()+vy*bmTopPlate.dD(vy)/2,vy),0);
	}
}

if (sConduitDirection1 == "Left"){
	ptLineStart1 = ptLineStart1 - vx*(dFixtureWidth/2 + dConduitOffset) + vy*(dYAdjust + dFixtureHeight/2);
	ptLineEnd1 = ptLineStart1 - vx*U(100);	
}

if (sConduitDirection1 == "Right"){
	ptLineStart1 = ptLineStart1 + vx*(dFixtureWidth/2 +  + dConduitOffset) + vy*(dYAdjust + dFixtureHeight/2);
	ptLineEnd1 = ptLineStart1 + vx*U(100);	
}

// Make sure the conduit is going down the centre of the wall.
ptLineStart1 = ptLineStart1.projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);
ptLineEnd1 = ptLineEnd1.projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);

// See if the direction of the conduit has changed.
if (_Map.getString("CONDUIT1")  != sConduitDirection1){
	_PtG.removeAt(0);	
	_Map.setString("CONDUIT1", sConduitDirection1);
	_PtG.insertAt(0, ptLineEnd1);
}
else {
	if (_PtG.length() == 0){
		_PtG.append(ptLineEnd1);
	}else{
		_PtG[0] = _PtG[0].projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);
		ptLineEnd1 = _PtG[0];	
	}
}

// Draw perpendicular lines between the points.
double dXDistance = vx.dotProduct(ptLineEnd1 - ptLineStart1);
double dYDistance = vy.dotProduct(ptLineEnd1 - ptLineStart1);
plLine = PLine(vz);
plLine.addVertex(ptLineStart1);
plLine.addVertex(ptLineStart1 + vx*dXDistance);
plLine.addVertex(ptLineEnd1);

// Actually draw the conduit on the screen.
disp.color(3);
disp.draw(plLine);

PLine arPLConduit1[0];
arPLConduit1.append(plLine);

// Draw label to conduit.
if (dConduitDiameter > 0){
	double dRadius = dConduitDiameter/2;
	PLine plLine1 = PLine(ptLineEnd1 - vz * dRadius, ptLineEnd1 + vz * dRadius);
	PLine plLine2 = PLine(ptLineEnd1 - vx * dRadius, ptLineEnd1 + vx * dRadius);
	PLine plCircle;
	plCircle.createCircle(ptLineEnd1, vy, dRadius);
	disp.draw(plLine1);
	disp.draw(plLine2);
	disp.draw(plCircle);
	
	// Draw label text
	PLine plTextLine(ptLineEnd1, ptLineEnd1 - socketZ * 100);
	disp.textHeight(50);
	disp.draw(plTextLine);
	if (sWallSide !="Back"){
		disp.draw("Conduit", ptLineEnd1- socketZ * 100, -socketZ, -vx,1,0);
	}
	else {
		disp.draw("Conduit", ptLineEnd1- socketZ * 100, socketZ, -vx,-1,0);
	}

	arPLConduit1.append(plLine1);
	arPLConduit1.append(plLine2);
	arPLConduit1.append(plCircle);
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Store details of the Conduits in the DXA file.
// ---------------------------------------------------------------------------------------------------------------------------------------
Map extDataMap2 = Map();
extDataMap2.setString("NAME", "CONDUIT");
extDataMap2.setInt("ZONE", nOutSideZone);
extDataMap2.setString("TYPE", sConduitType);
extDataMap2.setString("DIAMETER", dConduitDiameter);
extDataMap2.setString("LENGTH", abs(dXDistance) + abs(dYDistance));

ptCentre = _PtG[0];
ptCentre.transformBy(align);
extDataMap2.setPoint3d("LOCATION",ptCentre );

Map conduitMap = Map();
conduitMap.appendMap("EXTDATA", extDataMap2);

for(int i = 0; i < arPLConduit1.length(); i++){
	arPLConduit1[i].convertToLineApprox(0.1);
	Point3d points[] = align.transformPoints(arPLConduit1[i].vertexPoints(FALSE));
	conduitMap.setPoint3dArray("PLINE"+i, points);
}
dxaExportObject("CUSTOMITEM",conduitMap,el,FALSE);

// ---------------------------------------------------------------------------------------------------------------------------------------
// Draw second conduit.
// ---------------------------------------------------------------------------------------------------------------------------------------
// Get rid of second grip point if no second conduit.
if (sConduitDirection2 == "None" && _PtG.length() > 1)  {
	_PtG.removeAt(1);
}
if (sConduitDirection2 != "None") {

	PLine plLine;

	ElemZone frameZone = el.zone(0);
	Point3d ptLineStart2, ptLineEnd2;

	// Calculate adjust necessary if there are two conduits.
	double  dXAdjust = 0, dYAdjust = 0;
	if (sConduitDirection2  == sConduitDirection1) {
		dXAdjust = dFixtureWidth / 4;
		dYAdjust = dFixtureHeight / 4;
	}

	// Decide where we are drawing the conduit.
	ptLineStart2  = ptStartPoint.projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);
	if (sConduitDirection2 == "Down") {
		ptLineStart2 = ptLineStart2 + vx * dXAdjust - vy*dConduitOffset; 
		ptLineEnd2 = ptLineStart2.projectPoint(Plane(el.ptOrg(),vy),0);
	}
	
	if (sConduitDirection2 == "Up") {
		if (bmTopPlate.bIsValid()){
			ptLineStart2 = ptLineStart2 + vy*(dFixtureHeight + dConduitOffset) + vx * dXAdjust;
			ptLineEnd2 = ptLineStart2.projectPoint(Plane(bmTopPlate.ptCen()+vy*bmTopPlate.dD(vy)/2,vy),0);
		}
	}
	
	if (sConduitDirection2 == "Left"){
		ptLineStart2 = ptLineStart2 - vx*(dFixtureWidth/2 + dConduitOffset) + vy*(dYAdjust + dFixtureHeight/2);
		ptLineEnd2 = ptLineStart2 - vx*U(100);	
	}

	if (sConduitDirection2 == "Right"){
		ptLineStart2 = ptLineStart2 + vx*(dFixtureWidth/2 +dConduitOffset)  + vy*(dYAdjust + dFixtureHeight/2);
		ptLineEnd2 = ptLineStart2 + vx*U(100);	
	}

	// Make sure the conduit is going down the centre of the wall.
	ptLineStart2 = ptLineStart2.projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);
	ptLineEnd2 = ptLineEnd2.projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);

	// See if the direction of the conduit has changed.
	if (_Map.getString("CONDUIT2")  != sConduitDirection2){
		_PtG.removeAt(1);	
		_Map.setString("CONDUIT2", sConduitDirection2);
	}
	if (_PtG.length() == 1){
		_PtG.append(ptLineEnd2);	
	}
	else {
		_PtG[1] = _PtG[1].projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);
		ptLineEnd2 = _PtG[1];	
	}

	// Draw perpendicular lines between the points.
	double dXDistance = vx.dotProduct(ptLineEnd2 - ptLineStart2);
	double dYDistance = vy.dotProduct(ptLineEnd2 - ptLineStart2);
	plLine = PLine(vz);
	plLine.addVertex(ptLineStart2);
	plLine.addVertex(ptLineStart2 + vx*dXDistance);
	plLine.addVertex(ptLineEnd2);

	// Actually draw the conduit on the screen.
	disp.color(4);
	disp.draw(plLine);

	PLine arPLConduit2[0];
	arPLConduit2.append(plLine);

	// Draw label to conduit.
	if (dConduitDiameter > 0){
		double dRadius = dConduitDiameter/2;
		PLine plLine1 = PLine(ptLineEnd2 - vz * dRadius, ptLineEnd2 + vz * dRadius);
		PLine plLine2 = PLine(ptLineEnd2- vx * dRadius, ptLineEnd2 + vx * dRadius);
		PLine plCircle;
		plCircle.createCircle(ptLineEnd2, vy, dRadius);
		disp.draw(plLine1);
		disp.draw(plLine2);
		disp.draw(plCircle);

		// Draw label text
		PLine plTextLine(ptLineEnd2, ptLineEnd2 - socketZ * 100);
		disp.textHeight(50);
		disp.draw(plTextLine);
		if (sWallSide !="Back"){
			disp.draw("Conduit", ptLineEnd2- socketZ * 100, -socketZ, -vx,1,0);
		}
		else {
			disp.draw("Conduit", ptLineEnd2- socketZ * 100, socketZ, -vx,-1,0);
		}

		arPLConduit2.append(plLine1);
		arPLConduit2.append(plLine2);
		arPLConduit2.append(plCircle);
	}

	// ---------------------------------------------------------------------------------------------------------------------------------------
	// Store details of the Conduits in the DXA file.
	// ---------------------------------------------------------------------------------------------------------------------------------------
	Map extDataMap3 = Map();
	extDataMap3.setString("NAME", "CONDUIT");
	extDataMap3.setInt("ZONE", nOutSideZone);
	extDataMap3.setString("TYPE", sConduitType);
	extDataMap3.setString("DIAMETER", dConduitDiameter);
	extDataMap3.setString("LENGTH", abs(dXDistance) + abs(dYDistance));
	
	ptCentre = _PtG[1];
	ptCentre.transformBy(align);
	extDataMap3.setPoint3d("LOCATION",ptCentre );

	Map conduitMap2 = Map();
	conduitMap2.appendMap("EXTDATA", extDataMap3);

	for(int i = 0; i < arPLConduit2.length(); i++){
		arPLConduit2[i].convertToLineApprox(0.1);
		Point3d points[] = align.transformPoints(arPLConduit2[i].vertexPoints(FALSE));
		conduitMap2.setPoint3dArray("PLINE" + i, points);
	}
	dxaExportObject("CUSTOMITEM",conduitMap2,el,FALSE);
}

// Draw Element in debug.
if (_bOnDebug){
	GenBeam arGBm[] = el.genBeam();
	Display dpDebug(-1);
	for(int i=0;i<arGBm.length();i++){
		GenBeam gBm = arGBm[i];
		dpDebug.color(gBm.color());
		dpDebug.draw(gBm.realBody());
	}
}











#End
#BeginThumbnail











#End
