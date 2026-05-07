#Version 7
#BeginDescription
Applies staple lines to walls.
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
// Script		: Space4 - Wall Stapling
// Description	: Applies staple lines to walls.
// Author		: DRT
// Date			: March 2006
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 6/7/2006		DRT			Max. staple distance logic changed to reinstate nailing lines if
//								gap of more than the max. is created.
// 6/7/2006		DRT			Fixed bug where script ended when wall could no be stapled.
// 6/7/2006    	DRT			Changed sheet material comparison to be non-case sensitive.
// 8/2/2007		DRT			Removed flat studs and noCNC studs from processing.
// 12/2/2007	DRT			Fixed zone/material comparison logic bug.
// 26/2/2007	DRT			De-Nailing logic changed.
// 27/2/2007	DRT			Fixed bug in denailing logic.	
// 02/3/2007	DRT			Including default header functionality.
// 02/8/2007	DRT			Reversed direction of nail lines.		
// 08/01/2008   DRT			Always nail outermost beams of opening modules.
// 09/04/2009   AJ				Allow to nail all the individual studs and on multiple studs together only nail the first and last one. v2.1
// 09/04/2009   AJ				Fixed bug when 2 suds are together. v2.2
// 09/04/2009   AJ				Fixed bug when 2 suds are together. v2.2
// 09/04/2009   AJ				Fixed bug no applying stapling on sheet edge
// 21/05/2009   AJ				Add a tolerance when compare the width of the beam with the width of the wall
// ##################################################################

// ---------------------------------------------------------------------------------------------------------------------------------------
// Unit Definitions
// ---------------------------------------------------------------------------------------------------------------------------------------
Unit(1,"mm"); // script uses mm

// ---------------------------------------------------------------------------------------------------------------------------------------
// Properties
// ---------------------------------------------------------------------------------------------------------------------------------------
int arUserZones[] = {10,9,8,7,6,1,2,3,4,5};
int arRealZones[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
PropInt nUserZone(0, arUserZones, "Sheeting Zone",5);
PropString sMaterial(0,"","Material");
PropDouble dStaplePitch(0, 65, "Staple pitch:");
PropDouble dSheetEdgeDistance(1, 15, "Distance from sheet edge");
PropDouble dBeamEndDistance(2, 10, "Distance from beam end");
PropDouble dBeamEdgeDistance(3, 10, "Distance from beam edge");
PropDouble dMaxStapleSpacing(4, 600, "Max. staple spacing");
PropDouble dMinNailLineLength(5, 100, "Min. nail line length");

// ---------------------------------------------------------------------------------------------------------------------------------------
// On Insert....
// ---------------------------------------------------------------------------------------------------------------------------------------
if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; }
	// the constructor of PrEntity requires a type of entity. Here we use Element()
	PrEntity ssE("\nSelect elements",Element());
	if (ssE.go()) { // let the prompt class do its job, only one run

		_Element = ssE.elementSet(); 
		
		// Make the insertion point the origin of the first element selected.
		if (_Element.length() == 0) {
			// No elements selected then blow this instance away!
			eraseInstance();
			return;
		}
	}
		// Allow user to change property values.
		//showDialog();
		return;
}	

String sMaterialUpper = sMaterial;
sMaterialUpper.makeUpper();

// Assign to the element group.
//assignToElementGroup(_Element[0],TRUE,0,'E');
for(int k = 0; k < _Element.length(); k++)
{
	Element el = _Element[k];
	// Define coordinate system.
	CoordSys csEl = el.coordSys();
	Vector3d vx = csEl.vecX();
	Vector3d vy = csEl.vecY();
	Vector3d vz = csEl.vecZ();
	_Pt0=csEl.ptOrg();
	
	Beam arNailedBeams[0];
	Beam arBeamsToNail[0];
	Beam arBeams[] = el.beam();
	int nZone = arRealZones[arUserZones.find(nUserZone)];
	Sheet sheets[0];
	Sheet allSheets[] = el.sheet(nZone);
	for(int s=0; s < allSheets.length();s++){
		Sheet sh = 	allSheets[s];
		String sSheetMaterialUpper = sh.material();
		sSheetMaterialUpper.makeUpper();
		if (sSheetMaterialUpper == sMaterialUpper){
			sheets.append(sh);		
		}
	}
	
	// No sheets then nothing to do.
	if (sheets.length()==0){
		reportMessage("\nElement: "+el.number()+" - No sheeting of material '"+sMaterialUpper+"' on zone "+nUserZone+"\n");
		continue;
	}

	// Remove all current nail lines from the selected zone.
	NailLine arCurrentNailLines[] = el.nailLine(nZone);
	for(int i = 0; i < arCurrentNailLines.length();i++){
		arCurrentNailLines[i].dbErase();	
	}

	// Find the list of opening modules in the wall and identify the outermost studs.
	// Get the list of modules.
	String modules[0];
	for(int b =0; b < arBeams.length(); b++){
		Beam bm = arBeams[b];
		if (bm.module() != ""){
			if (modules.find(bm.module()) == -1){
				modules.append(bm.module());
			}
		}
	}
	// Now find outer most studs.
	Beam leftMostBeam[0];
	Beam rightMostBeam[0];
	for(int m = 0; m < modules.length(); m++){
		double minDistance = 9999999;
		double maxDistance = -9999999;
		Beam minBeam, maxBeam;
		for(int b =0; b < arBeams.length(); b++){
			Beam bm = arBeams[b];
			if (bm.module() == modules[m]){
				double dDistance = abs(vx.dotProduct(bm.ptCen() - el.ptOrg()));
				if (dDistance > maxDistance) {
			      	maxDistance = dDistance;
					maxBeam = bm;
				}
				if (dDistance < minDistance) {
					minDistance = dDistance;
					minBeam = bm;	
				}
			}
		}
		leftMostBeam.append(minBeam);
		rightMostBeam.append(maxBeam);
	}
	
	// Now see if these beams are part of an opening. If they are the  create new list of beam handles.
	Opening openings[] = el.opening();
	String leftMostBeamHandles[0], rightMostBeamHandles[0];
	for(int o; o < openings.length(); o++){
		Opening op = openings[o];
		for	(int b = 0; b < leftMostBeam.length(); b++){
			// See if the opening centre point is positioned between the left and right most module beams.
			// We assume from this that the module is for this opening.
			if (vx.dotProduct(op.coordSys().ptOrg() - leftMostBeam[b].ptCen()) *
			    vx.dotProduct(rightMostBeam[b].ptCen() - op.coordSys().ptOrg()) > 0){
				leftMostBeamHandles.append(leftMostBeam[b].handle());
				rightMostBeamHandles.append(rightMostBeam[b].handle());
			}
		}
	}
	
	// Create array of beams that can be stapled.	
	arBeamsToNail  = arBeams;				
	
	// Remove specific types of beam to be excluded from nailing operation.
	double nWallDepth = el.zone(0).dH();
	int b = 0;
	int nBeamsToExclude[] = {58}; //18
	while(b < arBeamsToNail.length()){
		Beam bm = arBeamsToNail[b];

		// Exclude headers.
		if (nBeamsToExclude.find(bm.type())!=-1){
			arBeamsToNail.removeAt(b);
			continue;	
		}
		
		// Exclude beams that are marked for no CNC operations.
		String sBeamCode = bm.beamCode();
		sBeamCode.makeUpper();
		String noCNC  = sBeamCode.token(8);
		if (noCNC == "NO"){
			arBeamsToNail.removeAt(b);
			continue;	
		}
		
		// Exlude flat studs...
		// Any beams that are not the full depth of zone 0..except headers.
		if (abs(bm.dD(vz) - nWallDepth) > U(1) && bm.type() != 18){
			arBeamsToNail.removeAt(b);
			reportMessage("\nType = "+bm.type()+"\n");
			continue;
		}

		// Move onto the next beam.
		b++;				
	}

	// Make sure there are beams to nail then NailLine functions to do the nailing.
	if (arBeamsToNail.length() == 0) {
		reportMessage("\nElement: "+el.number()+" - No beams found to staple.\n");
		continue;	
	}
	
	// ....we'll need to remove nailing on multistuds but we'll worry about that later.
	// Create nail lines over all sheet for the Beams in the arBeamsToNail array.
	int nColorIndex = 4; // cyan
	int nSide = 1;
	if (nZone<0) nSide = -1;	
	// get coordSys of the back of zone 1 or -1, the surface of the beams
	CoordSys csBeam = el.zone(nSide).coordSys();
	// get the coordSys of the back of the zone to nail
	CoordSys csSheet = el.zone(nZone).coordSys();
	// Nailing parameters.
	Plane planeBeam(csBeam.ptOrg(), csBeam.vecZ());
	double dTolDistPlaneBeam = U(3);
	double dShrinkDistBeam = dBeamEdgeDistance;
	Plane planeSheet(csSheet.ptOrg(), csSheet.vecZ());
	double dTolDistPlaneSheet = U(3);
	double dShrinkDistSheet = dSheetEdgeDistance;
	int bAllowSheetsToMerge = FALSE;
	double dShrinkDistNailLine =dBeamEdgeDistance;

	// calculate the nailing lines
	LineSeg arSeg[] = NailLine().calculateAllowedNailLineSegments(
	arBeamsToNail, planeBeam, dTolDistPlaneBeam, dShrinkDistBeam,
	sheets, planeSheet, dTolDistPlaneSheet, dShrinkDistSheet,
	bAllowSheetsToMerge, dShrinkDistNailLine );
	// now add nailing lines
	for (int n=0; n<arSeg.length(); n++) {
		Point3d ptStart = arSeg[n].ptStart();
		Point3d ptEnd = arSeg[n].ptEnd();	
		// make ElemNail tool to be used in the construction of a nailing line
		int nToolIndex = 0;
		ElemNail enl(nZone, ptEnd,  ptStart, dStaplePitch, nToolIndex);
		// add the nailing line to the database
		NailLine nl;
		nl.dbCreate(el, enl);
	}

	// Remove nailing lines from banks of two or more studs.
	// First, lets get a list of the nailing lines which are close to the edge of a board so we don't accidently remove one of these!!
	NailLine arNailLines[] = el.nailLine(nZone);
	NailLine arSheetEdgeNailLines[] = NailLine().filterNailLinesCloseToSheetingEdge(arNailLines, sheets, 38);
	Beam arVerticalBeams[] = vx.filterBeamsPerpendicularSort(arBeams);
	// Create array of only full height studs.
	double dFullHeight =arVerticalBeams[0].solidLength() * 0.75;
	Beam arFullHeightBeams[0];
	for(int b = 0;  b < arVerticalBeams.length(); b++){
		Beam bm = arVerticalBeams[b];
		String sBeamCode = bm.beamCode();
		sBeamCode.makeUpper();
		String noCNC  = sBeamCode.token(8);
		//double dAux=bm.solidLength();
		//double dAux2=bm.dD(vz);
		if (bm.solidLength() >= dFullHeight && abs(bm.dD(vz)-nWallDepth) <=U(1) && noCNC != "NO"){
			arFullHeightBeams.append(bm);
		}
	}
	
	
	// Now read through beams and make sure there is a nailing line every 600mm.
	// Get list of vertical beams.
	Beam bmLastNailedBeam, bmLastBeamRemoved;
	NailLine arNailLinesToRemove[0];
	int nSheetEdgeFound = FALSE;
	int nRollBackAttempts = 0;
	int bLastBeamRemoved = FALSE;
	arFullHeightBeams=vx.filterBeamsPerpendicularSort(arFullHeightBeams);
	
	int nNumberOfBmTogetter=1;
	int nRemove=FALSE;
	for(int b = 0; b < arFullHeightBeams.length(); b++){
		Beam bm1 = arFullHeightBeams[b];
		
		// See if this beam has any naillines.
		NailLine nlLine;
		Beam arTempBeams[] = {bm1};
		for(int i = 0; i < arNailLines.length(); i++){
			Beam arNailedBeams[] = arNailLines[i].filterGenBeamsBeingNailed(arTempBeams, planeBeam, 3);
			if (arNailedBeams.length()>0){
				nlLine = arNailLines[i];
				break;
			}
		}
		
		
		// If the nailline is on a board edge then ignore it but register as last nailed beam.
		if (nlLine.bIsValid()){
			if (b==0)
			{
				bmLastNailedBeam=bm1;
			}
			
			//Remove the nail line when the beams are together //AJ
			if (b>0 && b<arFullHeightBeams.length()-1)
			{
				Beam bm=arFullHeightBeams[b]; bm.realBody().vis(1);
				Beam bmPrev=arFullHeightBeams[b-1]; bmPrev.realBody().vis(2);
				Beam bmNext=arFullHeightBeams[b+1]; bmNext.realBody().vis(3);
				double d1=abs(vx.dotProduct(bmLastNailedBeam.ptCen()-bm.ptCen()));	//Distance between bmLastNailedBeam and Actual Beam 
				double d2=abs(vx.dotProduct(bmNext.ptCen()-bm.ptCen()));	//Distance between Next beam and Actual Beam 
				
				if (((bmPrev.dD(vx)*0.5+bm.dD(vx)*0.5)+U(.1))>abs(vx.dotProduct(bmPrev.ptCen()-bm.ptCen()))) //beam bm and beam Previous are together
				{
					nNumberOfBmTogetter++;
				
					
					if (((bmNext.dD(vx)*0.5+bm.dD(vx)*0.5)+U(.1))>abs(vx.dotProduct(bmNext.ptCen()-bm.ptCen()))) //beam bm and beam Next are together
					{
						if (nNumberOfBmTogetter==2 && nRemove==TRUE)
						{
							//double dAux=abs(vx.dotProduct(bmNext.ptCen()-bmPrev.ptCen()));
							//if (dAux>dMaxStapleSpacing)
							//{
								arNailLinesToRemove.removeAt(arNailLinesToRemove.length()-1);
								bmLastNailedBeam=bmPrev;
							//}
							nRemove=FALSE;	
						}
						
						bmLastNailedBeam=bmPrev;
						if (arSheetEdgeNailLines.find(nlLine, -1) == -1 && leftMostBeamHandles.find(bm1.handle(), -1) == -1 && rightMostBeamHandles.find(bm1.handle(), -1) == -1)
						{
							bmLastNailedBeam=bmPrev;
							arNailLinesToRemove.append(nlLine);
						}
						else
						{
							bmLastNailedBeam=bm1;
						}
					}
					else
					{
						if (nNumberOfBmTogetter==2 && nRemove==FALSE) // 1
						{
							double dAux=abs(vx.dotProduct(bmNext.ptCen()-bmPrev.ptCen()));
							if (dAux<=dMaxStapleSpacing)
							{
								if (arSheetEdgeNailLines.find(nlLine, -1) == -1 && leftMostBeamHandles.find(bm1.handle(), -1) == -1 && rightMostBeamHandles.find(bm1.handle(), -1) == -1)
								{
									bmLastNailedBeam=bmPrev;
									arNailLinesToRemove.append(nlLine);
								}
							}
						}
						
					}
				}
				else
				{
					bmLastNailedBeam=bm1;
					nNumberOfBmTogetter=1;
					nRemove=FALSE;
					if (((bmNext.dD(vx)*0.5+bm.dD(vx)*0.5)+U(.1))>abs(vx.dotProduct(bmNext.ptCen()-bm.ptCen()))) //beam bm and beam Next are together
					{
						double dAux=abs(vx.dotProduct(bmNext.ptCen()-bmPrev.ptCen()));
						dAux-=U(0.01);
						if (nNumberOfBmTogetter==1 && dAux<=dMaxStapleSpacing) // 1
						{
							int xc=arSheetEdgeNailLines.find(nlLine, -1);
							if (arSheetEdgeNailLines.find(nlLine, -1) == -1 && leftMostBeamHandles.find(bm1.handle(), -1) == -1 && rightMostBeamHandles.find(bm1.handle(), -1) == -1)
							{

								nRemove=TRUE;
								bmLastNailedBeam=bmPrev;
								arNailLinesToRemove.append(nlLine);
							}
						}
					}
				}
			}
			

			
			/*
			if (bmLastNailedBeam.bIsValid()){
				// Otherwise check the distance between this beam and the last nailed beam.
				double dDistance = abs(vx.dotProduct(bm1.ptCen() - bmLastNailedBeam.ptCen()));
				// If the distance is greater than the max. distance then put last staple line back in.
				if (dDistance > dMaxStapleSpacing &&
				     arNailLinesToRemove.length()>0 &&
				    nRollBackAttempts == 0 && bLastBeamRemoved){
					//arNailLinesToRemove.removeAt(arNailLinesToRemove.length()-1);	//AJ
					bmLastNailedBeam = bmLastBeamRemoved;			
					// Recalculate the distance because we have just put a nail line back in.
					dDistance = abs(vx.dotProduct(bm1.ptCen() - bmLastNailedBeam.ptCen()));
					nRollBackAttempts++;
				} else {
					nRollBackAttempts = 0;	
				}
				
				bLastBeamRemoved = FALSE;
				// We have to keep nail lines on the sheet edges and also keep nail lines on beams
				// on the outermost edge of a module.
				if (arSheetEdgeNailLines.find(nlLine) != -1 || 
				    leftMostBeamHandles.find(bm1.handle()) != -1 ||
   					          rightMostBeamHandles.find(bm1.handle()) != -1){
				    bmLastNailedBeam = bm1;
				}
				else {
					// But any other beams are fair game.
					if (dDistance < dMaxStapleSpacing && b < arFullHeightBeams.length()-1 ){
						//arNailLinesToRemove.append(nlLine);	//AJ
						bmLastBeamRemoved = bm1;
						bLastBeamRemoved = TRUE;
						nRollBackAttempts = 0;
					}
					else {
						bmLastNailedBeam = bm1;
					}
				}
			}
			else {
				bmLastNailedBeam = bm1;
			}
			*/
		}	
	}
	
	// Physically remove nail lines.
	for(int d = 0; d < arNailLinesToRemove.length(); d++){ 
		arNailLinesToRemove[d].dbErase();
	}

	// Finally remove small nail lines.
	arNailLines = el.nailLine(nZone);
	int i = 0;
	while (i < arNailLines.length()){
		Point3d points[] = arNailLines[i].line().vertexPoints(FALSE);
		Vector3d nlVector = Vector3d(points[1] - points[0]);
		if (nlVector.length() < dMinNailLineLength){
			arNailLines[i].dbErase();
			arNailLines.removeAt(i);
			continue;
		}
		i++;
	}
}

eraseInstance();
return;
















#End
#BeginThumbnail




#End
