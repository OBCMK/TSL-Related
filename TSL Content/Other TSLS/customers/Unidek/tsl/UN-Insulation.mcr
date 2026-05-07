#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
08.09.2009  -  version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl takes care of the insulation for elements. Milling along the side of the element is available through the OPM
/// </summary>

/// <insert>
/// Select a set of element(s). The tsl will insert itself for each element
/// </insert>

/// <command name="regenerate" Lang=en>
/// Regenerates the insulation
/// </command>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.00" date="08.09.2009"></version>

/// <history>
/// AS - 1.00 - 08.09.2009 - Pilot version
/// </history>

// epsilon in mm
double dEps = U(.01, "mm");

// 0 = insert
// 1 = normal
int nExecutionMode = 1;

// milling offset
PropDouble dOffsetMill(0, U(35), T("|Offset milling|"));
// milling size
PropDouble dMillDepth(1, U(50), T("|Depth milling|"));
PropDouble dMillHeight(2, U(25), T("|Height milling|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

// insert
if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
		showDialog();
	
	//Select beam(s) and insertion point
	PrEntity ssE(T("|Select one or more elements|"), Element());
	if (ssE.go()) {
		Element arSelectedElements[] = ssE.elementSet();

		String strScriptName = "UN-Insulation"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
		mapTsl.setInt("executionMode",0);// 0 = insert
		
		for( int i=0;i<arSelectedElements.length();i++ ){
			Element selectedEl = arSelectedElements[i];
			lstElements[0] = selectedEl;
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
		
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

// check if this tsl is in insert mode
if( _Map.hasInt("executionMode") ){
	nExecutionMode = _Map.getInt("executionMode");
}

// display used for visualizations
Display dp(-1);

// get the selected element
if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
Element el = _Element[0];
// assign to element layer; information zone 10
assignToElementGroup(el, TRUE, -5, 'I');

// coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
_Pt0 = ptEl;

// create a visualization for this tsl
dp.textHeight(U(25));
dp.draw(scriptName(), _Pt0, vxEl, vyEl, 1, -10, _kDevice);

// only run on insert and on custom actin; regenerate
// add triggers
String sTrigger[] = {T("|Regenerate|")};
for (int i = 0; i < sTrigger.length(); i++)
	addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: 
if( _kExecuteKey==sTrigger[0] || nExecutionMode == 0 ){
	// reference point at the back of zone -1
	CoordSys csReference = el.zone(-2).coordSys();
	Point3d ptReference = csReference.ptOrg();
	ptReference.vis(5);
	
	// coordsys for creation of the insulation
	CoordSys csInsulation = el.zone(-1).coordSys();
	Point3d ptInsulation = csInsulation.ptOrg();
	Vector3d vxInsulation = csInsulation.vecX();
	Vector3d vyInsulation = csInsulation.vecY();
	Vector3d vzInsulation = csInsulation.vecZ();
	csInsulation.vis(3);
	
	// plane used for the shadowprofile of the beams
	Plane pnZ(ptInsulation, vzInsulation);
	
	// lines to order points
	Line lnX(ptEl, vxEl);
	Line lnY(ptEl, vyEl);
	
	// get the planeprfile of zone 10; insulation
	PlaneProfile ppInsulation(csInsulation);
	ppInsulation.unionWith(el.profNetto(1));
	ppInsulation.unionWith(el.profNetto(-1));
	
	// get the grip-points to calculate the extremes
	Point3d arPtGrip[] = ppInsulation.getGripVertexPoints();
	
	// order points.. needed to find the extremes
	Point3d arPtGripX[] = lnX.orderPoints(arPtGrip);
	if( arPtGripX.length() < 2 ){
		reportWarning(TN("|Not enough points found!|"));
		eraseInstance();
		return;
	}
	
	// find the extremes
	// left....
	Point3d arPtLeft[] = {arPtGripX[0]};
	Point3d ptLeft = arPtLeft[0];
	for( int i=1;i<arPtGripX.length();i++ ){
		Point3d pt = arPtGripX[i];
		// on the same side?
		if( abs(vxEl.dotProduct(pt-ptLeft)) < dEps )
			arPtLeft.append(pt);
		else
			break;
	}
	
	// ....and right
	Point3d arPtRight[] = {arPtGripX[arPtGripX.length() - 1]};
	Point3d ptRight = arPtRight[0];
	for( int i=(arPtGripX.length() - 2);i>0;i-- ){
		Point3d pt = arPtGripX[i];
		// on the same side?
		if( abs(vxEl.dotProduct(pt-ptRight)) < dEps )
			arPtRight.append(pt);
		else
			break;
	}
	
	// order the extreme points. check if the element has sides. milling is only done at the sides
	Point3d arPtLeftY[] = lnY.orderPoints(arPtLeft, dEps);
	Point3d arPtRightY[] = lnY.orderPoints(arPtRight, dEps);
	
	// flags for milling on sides
	int bMillLeft = FALSE;
	if( arPtLeftY.length() > 1 )
		bMillLeft = TRUE;
	int bMillRight = FALSE;
	if( arPtRightY.length() > 1 )
		bMillRight = TRUE;
	
	// subtract beams from the planeprofile... create insulation form the new profile
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		// ignore beams which are not inside the frame of the element
		Point3d ptBm = bm.ptCen();
		double dBm = vzEl.dotProduct(ptBm - ptEl);
		if( dBm > 0 || abs(dBm) > el.zone(0).dH() )
			continue;	
		
		// coordinate system
		CoordSys csBm = bm.coordSys();
		Vector3d vxBm = csBm.vecX();
		
		// get the body of the beam
		Body bdBm = bm.envelopeBody();
		// get the shadowprofile of the envelope body of this beam
		PlaneProfile ppBm = bdBm.shadowProfile(pnZ);
		
		// make the profile just a little bit bigger
		ppBm.shrink(-U(0.001));
		
		// subtract profile
		ppBm.transformBy(vxBm * U(10));
		int bSubtracted = ppInsulation.subtractProfile(ppBm);
		ppBm.transformBy(-vxBm * U(20));
		bSubtracted = ppInsulation.subtractProfile(ppBm);
	}
	
	// create planeprofiles for new sheeting
	PLine arPlInsulation[] = ppInsulation.allRings();
	int arBRingIsOpening[] = ppInsulation.ringIsOpening();
	PlaneProfile arPPSh[0];
	for( int i=0;i<arPlInsulation.length();i++ ){
		PLine pl = arPlInsulation[i];
		int bRingIsOpening = arBRingIsOpening[i];
		
		// is it an opening.. subtract it from the profiles
		if( bRingIsOpening ){
			for( int j=0;j<arPPSh.length();j++ ){
				PlaneProfile pp = arPPSh[j];
				pp.joinRing(pl, _kSubtract);
				arPPSh[j] = pp;
			}
		}
		else{ // add new profile
			PlaneProfile ppSh(csInsulation);
			ppSh.joinRing(pl, _kAdd);
			arPPSh.append(ppSh);
		}
	
	}
	
	// first delete the sheeting in zone 10
	Sheet arShZn10[] = el.sheet(-5);
	for( int i=0;i<arShZn10.length();i++ ){
		Sheet sh = arShZn10[i];
		sh.dbErase();
	}
	reportMessage("\n" + arShZn10.length() + T(" |sheets removed|"));
	arShZn10.setLength(0);
	
	// create sheets from planeprofiles
	for( int i=0;i<arPPSh.length();i++ ){
		PlaneProfile ppSh = arPPSh[i];
		Sheet sh;
		sh.dbCreate(ppSh, el.zone(0).dH(), -1);
		sh.assignToElementGroup(el, TRUE, -5, 'Z');
		sh.setColor(7);
		
		arShZn10.append(sh);	
	}
	reportMessage("\n" + arShZn10.length() + T(" |sheets created|"));
	
	// apply milling
	if( (dMillDepth * dMillHeight) > 0 ){
		if( bMillLeft ){
			Point3d ptBmCut = ptReference + vxEl * (vxEl.dotProduct(ptLeft - ptReference) + dMillDepth);
			ptBmCut += vzEl * dOffsetMill;
			ptBmCut.vis(1);
			
			BeamCut bmCut(ptBmCut, vyEl, -vxEl, vzEl, U(10000), 2 * dMillDepth, dMillHeight, 0, 1, 1);
			Body bdBmCut = bmCut.cuttingBody();
			for( int i=0;i<arShZn10.length();i++ ){
				Sheet sh = arShZn10[i];
				Body bdSh = sh.envelopeBody();
				if( bdSh.hasIntersection(bdBmCut) ){
					// add tool static
					sh.addToolStatic(bmCut);
				}
			}
		}
		
		if( bMillRight ){
			Point3d ptBmCut = ptReference + vxEl * (vxEl.dotProduct(ptRight - ptReference) - dMillDepth);
			ptBmCut += vzEl * dOffsetMill;
			ptBmCut.vis(1);
			
			BeamCut bmCut(ptBmCut, vyEl, vxEl, -vzEl, U(10000), 2 * dMillDepth, dMillHeight, 0, 1, -1);
			Body bdBmCut = bmCut.cuttingBody();
			for( int i=0;i<arShZn10.length();i++ ){
				Sheet sh = arShZn10[i];
				Body bdSh = sh.envelopeBody();
				if( bdSh.hasIntersection(bdBmCut) ){
					// add tool static
					sh.addToolStatic(bmCut);
				}
			}
		}
	}
	
	// set the execution mode to 1
	_Map.setInt("executionMode", 1);
}
















#End
#BeginThumbnail

#End
