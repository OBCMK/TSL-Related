#Version 7
#BeginDescription
Electrical Fixtures.
V2.5













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 2
#MinorVersion 5
#KeyWords 
#BeginContents
// ##################################################################
// Script			: Electrical Fixture
// Description	: Adds elecrical fixtures to a circuit within an element.
// Author		: DRT
// Date			: May 2006
// Version		: 2.5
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
//										Routing now starts and finishes half way up one side.
// 01/03/07	2.3			DRT			Cable Routing and DXADrill.
// 29/03/07	2.4			DRT			Changed DXADrill to Drill.
//										Added milling direction property.
// 11/04/07	2.5			DRT			Added "None" value for conduit to not display conduit.
//										Changed height to reference centre of the fixture.
//										All external catalogue data moved to properties to enable TSL Catalogue use.
// 11/04/07	2.6			DRT			Added facility for round cable hole.
// ##################################################################

// ---------------------------------------------------------------------------------------------------------------------------------------
// Unit Definitions
// ---------------------------------------------------------------------------------------------------------------------------------------
Unit(1,"mm"); // script uses mm

// ---------------------------------------------------------------------------------------------------------------------------------------
// Properties
// ---------------------------------------------------------------------------------------------------------------------------------------
String arYesNo[]= {T("No"),T("Yes")};

PropDouble dHeight(0,0,"Height from base");

String arDirection[]= {T("Up"),T("Down"),T("Left"),T("Right"), T("None")};
PropString sConduitDirection1(2, arDirection, "Conduit Direction",1);
PropDouble dConduitDiameter(1, 0, "Conduit Diameter");

String arSide[]= {T("Front"),T("Back")};
PropString sWallSide(3, arSide, "Side of wall",1);

String arSTurn[]= {T("Against course"),T("With course")};
int arNTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
PropString strTurn(4,arSTurn,T("Turning direction"));
int nTurningDirectionWith= arNTurn[arSTurn.find(strTurn,0)];

int arNOShoot[]={_kNo, _kYes};
PropString strOShoot(5,arYesNo,T("Overshoot"));
int nOverShoot= arNOShoot[arYesNo.find(strOShoot,0)];

PropDouble dMillingDepth(2,0,"Milling Depth (0 = auto)");
String arSDirections[] = {T("Clockwise"),T("Anticlockwise")  };
PropString sMillingDirection(7,arSDirections, T("Milling Direction"));

String aSFixtureType[] = {"None", "Single Socket", "Double Socket", "Telephone/Data Point", "TV Aerial Point", "Single Light Switch", "Double Light Switch" };
PropString sType(8, aSFixtureType, "Fixture type", 0);

PropString sCode(9, "", "Part Code");
PropString sLabel(10, "", "Fixture Label");

PropDouble dFixtureDiameter(3, 0,"Fixture diameter");
PropDouble dFixtureWidth(4, 0,"Fixture width");
PropDouble dFixtureHeight(5, 0,"Fixture height");
PropDouble dFixtureDepth(6, 0,"Fixture depth");

PropDouble dRoutingDiameter(7, 0,"Milling diameter");
PropDouble dRoutingWidth(8, 0,"Milling width");
PropDouble dRoutingHeight(9, 0,"Milling height");

PropDouble dConduitInsideOffset(10, 0,"Cable inside offset");
PropDouble dConduitOutsideOffset(11, 0,"Cable outside offset");

PropString sCableHole(6, arYesNo, "Mill cable hole",1);
PropDouble dCableDiameter(14, 0, "Cable hole diameter");
PropDouble dCableWidth(12, 0,"Cable hole width");
PropDouble dCableHeight(13, 0,"Cable hole height");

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

	showDialog();
	Element el = _Element[_Element.length()-1];
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();

	return;
}

// No elements then ditch the TSL.
if (_Element.length() == 0){
	eraseInstance();
	return;	
}

// Get the selected element.
Element el = _Element[_Element.length()-1];

if (!_Map.hasString("CONDUIT1")){
	// Store the current conduit position in the map.
	_Map.appendString("CONDUIT1",  sConduitDirection1);
}

// Define coordinate system.
CoordSys csEl = el.coordSys();
Vector3d vx = csEl.vecX();
Vector3d vy = csEl.vecY();
Vector3d vz = csEl.vecZ();

// Workout where we should be positioned.
double x =  vx.dotProduct(_Pt0 - el.ptOrg());
double y = dHeight;
_Pt0 = el.ptOrg() +vx * x + vy * y;

Display disp(-1);



int nRoutingType = 0;

int nFixtureType = 0;

// Constant to add to all milling dimensions.
double dMillingTolerence=0;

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
	Point3d ptPinStart = ptStartPoint-vx*U(44.5)+vy*(U(28) - dFixtureHeight/2 )+socketZ*U(13);  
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
	ptPinStart = ptStartPoint-vx*U(39)+vy*(U(49.5) - dFixtureHeight/2 )+socketZ*U(13); 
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

	Point3d ptSwitchStart = ptStartPoint - vy*U(5) - vx*U(22.5); // + socketZ*U(13); //_Pt0.projectPoint(Plane(el.ptOrg()+socketZ*dZone,socketZ),0)-vy*U(5)-vx*U(17.5)+socketZ*U(13);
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
	Point3d ptAerialStart = ptStartPoint + socketZ*U(13);// + vy*dFixtureHeight/2;
	plCircle.createCircle(ptAerialStart,socketZ,U(6));
	disp.draw(plCircle);
	plPLines.append(plCircle);

	bStandardFixture = TRUE;
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Single Socket
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sType=="Single Socket"){
	
	// Now Draw Bottom Pin Holes
	Point3d ptPinStart = ptStartPoint-vx*U(8)+vy*(U(28) - dFixtureHeight/2) +socketZ*U(13);  
	LineSeg lsPin(ptPinStart, ptPinStart-vx*U(6.5)+vy*U(4.5));
	PLine plBPin(socketZ);
	plBPin.createRectangle(lsPin, vx, vy);

	disp.draw(plBPin);
	CoordSys csMove;
	csMove.setToTranslation(vx*U(22.5));
	plBPin.transformBy(csMove);
	disp.draw(plBPin);
	
	// Top Pin Holes
	ptPinStart = ptStartPoint+vy*(U(49.5) - dFixtureHeight/2 )+socketZ*U(13); 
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

	Point3d ptSwitchStart =ptStartPoint + vy*(U(31.5) - dFixtureHeight/2) + socketZ*U(13);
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
	
	Point3d ptSwitchStart =ptStartPoint - vx*U(10) + vy*(U(31.5) - dFixtureHeight/2) + socketZ*U(13); 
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

// Display fixture type if no visualisation available.
if (!bStandardFixture){
	double nTextHeight = 0;
	//if (dFixtureHeight != 0){
	//	nTextHeight = dFixtureHeight/2;
	//} 
	//else {
	//	if (dFixtureDiameter !=0){
	//		nTextHeight = dFixtureDiameter/2;	
	//	}	
	//}
	//if (nTextHeight != 0){
		disp.textHeight(10);
		String sFixtureText = "Unspecified";
		if (sLabel!= ""){
			sFixtureText = sLabel;
		}
		disp.draw(sFixtureText, ptStartPoint + vy*nTextHeight, vx, vy,0,0);	
	//}
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Draw fixture as per specified dimensions.
// ---------------------------------------------------------------------------------------------------------------------------------------

// Rectangular fixture.
if (dFixtureDiameter == 0 && dFixtureWidth !=0 && dFixtureHeight != 0){
	// Give a default depth of 1 if none is specified.
	if (dFixtureDepth == 0){
		dFixtureDepth.set(1);	
	}

	disp.color(7);
	LineSeg lsFixture(ptStartPoint - vx*dFixtureWidth/2 - vy*dFixtureHeight/2, ptStartPoint + vx*dFixtureWidth/2 + vy*dFixtureHeight/2);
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
//	plFixture.createCircle(ptStartPoint + vy*dFixtureDiameter/2, vz, dFixtureDiameter/2);
	plFixture.createCircle(ptStartPoint, vz, dFixtureDiameter/2);
	Body bdFixture(plFixture,socketZ*dFixtureDepth,U(1));
	disp.draw(bdFixture);
	
	plPLines.append(plFixture);
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Mill Out Back Generic Box.
// ---------------------------------------------------------------------------------------------------------------------------------------

// Apply milling depth override if set; otherwise use board depth.
double dActualMillingDepth;
if (dMillingDepth > 0){
	dActualMillingDepth = dMillingDepth;	
}
else {
	dActualMillingDepth = 	dZone; //el.zone(nZone).dH();
}

if (dRoutingDiameter != 0 || (dRoutingWidth != 0 && dRoutingHeight != 0)){
	double x=0;
	double y=0;
	Point3d ptMillingCentre = _Pt0; // + vy*(dFixtureHeight / 2);
	
	x = U(dRoutingWidth/2 + dMillingTolerence);
	y = U(dRoutingHeight/2 + dMillingTolerence);

	int nMillingSide;
	int nStartZone;
	int nEndZone;
//	if (sWallSide=="Back"){
//		nStartZone = nOutSideZone;
//		nEndZone = -1;
//	}
//	else {
//		nStartZone = 1;
//		nEndZone = nOutSideZone;
//	} 
	if (sMillingDirection == "Anticlockwise"){
		nMillingSide = _kLeft;	
	}
	else
	{
		nMillingSide  = _kRight;
	}

	double nX = x;
	double nY = y;
	// Mill all but the first layer with the user specified offset.
//	if (nZone !=  nOutSideZone){
//		nX += dMillingOffset;
//		nY += dMillingOffset;
//	}
	PLine plMill(socketZ);
	if (dRoutingDiameter == 0) {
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

		// Add milling to outside layer but milling through all lower layers.
		ElemMill tool(nOutSideZone,
					    plMill,
					   dActualMillingDepth,
					    0,
					    nMillingSide,
					    nTurningDirectionWith,
					    nOverShoot);
		el.addTool(tool);
	}
	else {
		//plMill.createCircle(ptStartPoint + vy*dFixtureDiameter/2, vz, dFixtureDiameter/2);
		ElemDrill tool(nOutSideZone,
					    ptStartPoint ,
					    -socketZ,
					    dActualMillingDepth,
					    dRoutingDiameter,
					    0);
		el.addTool(tool);
	}

	//for(int nZone =nStartZone; nZone <= nEndZone; nZone++){

		// Create milling path.
		// Start half way up one side.
			
	//}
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
	fixtureMap.setPoint3dArray("COORD3", points);
}
dxaExportObject("CUSTOMITEM",fixtureMap,el,FALSE);

Beam arHorizontalBeams[] = vy.filterBeamsPerpendicularSort(el.beam());
Beam bmTopPlate, bmBottomPlate;
if (arHorizontalBeams.length()>0){
	bmTopPlate = arHorizontalBeams[arHorizontalBeams.length()-1];
	bmBottomPlate = arHorizontalBeams[0];
}

// ---------------------------------------------------------------------------------------------------------------------------------------
// Draw conduit.
// ---------------------------------------------------------------------------------------------------------------------------------------
if (sConduitDirection1 != "None"){
	PLine plLine;

	ElemZone frameZone = el.zone(0);
	Point3d ptLineStart1, ptLineEnd1;

	// Calculate adjust necessary if there are two conduits on the same side.
	double  dXAdjust = 0, dYAdjust = 0;

	// Decide where we are drawing the conduit.
	ptLineStart1  = ptStartPoint.projectPoint(Plane(frameZone.ptOrg()+vz*frameZone.dH()/2,vz),0);
	if (sConduitDirection1 == "Down") {
		ptLineStart1 = ptLineStart1 - vx*dXAdjust - vy*(dConduitInsideOffset + dFixtureHeight/2);
	//	ptLineEnd1 = ptLineStart1.projectPoint(Plane(el.ptOrg(),vy),0);
		ptLineEnd1 = ptLineStart1.projectPoint(Plane(bmBottomPlate.ptCen()-vy*bmBottomPlate.dD(vy)/2,vy),0)  + vy*dConduitOutsideOffset; ;
	}

	if (sConduitDirection1 == "Up") {
		if (bmTopPlate.bIsValid()){
			ptLineStart1 = ptLineStart1 + vy*(dFixtureHeight/2 + dConduitInsideOffset) - vx*dXAdjust;
			ptLineEnd1 = ptLineStart1.projectPoint(Plane(bmTopPlate.ptCen()+vy*bmTopPlate.dD(vy)/2,vy),0) - vy*dConduitOutsideOffset;
		}
	}

	if (sConduitDirection1 == "Left"){
		ptLineStart1 = ptLineStart1 - vx*(dFixtureWidth/2 + dConduitInsideOffset) + vy*dYAdjust  ;
		ptLineEnd1 = ptLineStart1 - vx*U(100) + vx*dConduitOutsideOffset;	
	}

	if (sConduitDirection1 == "Right"){
		ptLineStart1 = ptLineStart1 + vx*(dFixtureWidth/2 +  + dConduitInsideOffset) + vy*dYAdjust ;
		ptLineEnd1 = ptLineStart1 + vx*U(100) - vx*dConduitOutsideOffset;	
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

	if (sCableHole == "Yes" && ((dCableWidth != 0 && dCableHeight !=0) || dCableDiameter !=0)){
		Point3d ptMillingCentre = _PtG[0];
	
		if (dCableDiameter == 0) {
			int nMillingSide;
			if (sMillingDirection == "Anticlockwise"){
				nMillingSide = _kLeft;	
			}
			else
			{
				nMillingSide  = _kRight;
			}
			double nX  = dCableWidth/2;
			double nY = dCableHeight/2;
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

			// Add milling to outside layer but milling through all lower layers.
			ElemMill tool(nOutSideZone,
						    plMill,
						   dActualMillingDepth,
						    0,
						    nMillingSide,
						    nTurningDirectionWith,
						    nOverShoot);
			el.addTool(tool);
		}
		else {
			// Add cable hole.
			ElemDrill tool(nOutSideZone,
						    _PtG[0] ,
						    -socketZ,
						    dActualMillingDepth,
					    	   dCableDiameter,
					    	   0);
			el.addTool(tool);	
		}
	}

	// Create conduit drill.
	Point3d ptDrillEnd = ptLineEnd1.projectPoint(Plane(ptLineStart1,vx),0);
	Drill conduitDrill(ptLineStart1, ptDrillEnd, dConduitDiameter/2);
	Body drillBody =  conduitDrill.cuttingBody();
	Beam beamsToCut[] =drillBody.filterGenBeamsIntersect(el.beam());
	for(int b =0; b < beamsToCut.length(); b++){
		beamsToCut[b].addTool(conduitDrill);	
	}
}
return;




#End
#BeginThumbnail














#End
