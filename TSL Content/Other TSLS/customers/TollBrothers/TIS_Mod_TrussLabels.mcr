#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 0
#MinorVersion 6
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

-------Creates labels and hanger display for trusses imported from Alpine

V0.5 17DEC2008 Initial creation
V0.6 17DEC2008 Added new group creation to copy function

                                                       cc@hsb-cad.com
<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>


//###################################################################################
//############################ Documentation #########################################
<insert>
This script is intended to be inserted during import of trusses from Alpine
</insert>

<property name="Text Color">
Sets color of displayed text
</ property >

<property name="Text Height">
Sets height of displayed text
</ property >

<property name="Bearing Condition ???">
Various alphanumeric codes can be appended to the label, selected by user
</property>

<command name="Reset Text Location">
- Repositions label to default location
</command>

<command name="Copy Truss">
- Copies all truss elements and places them on a new, unique group.
</command>

<remark>
The script can be inserted manually on any set of beams, but it's intended to be created
during importing of trusses from Alpine software. This script assumes that all components
of the truss are on a single group.
</remark>
//########################## End Documentation #########################################
//######################################################################################
*/

	Unit(1, "inch" ) ;
	Display dp(-1) ;
	Display dpTop( -1) ;
	Display dpHang( -1) ;
	dpTop.addViewDirection( _ZW) ;
	dpHang.addHideDirection( _ZW ) ;
	
	if ( _bOnInsert ) {	
		
		//__Allow beams to be manually selected for debugging
		PrEntity ssS( "\n" + T("Select Beams "),Beam());
		if (ssS.go() && ssS.set().length() > 0 )  _Beam = ssS.beamSet() ;	
		
		_Map.setInt( "iSetGrip", TRUE ) ;	
		
		
		return;
	}
	
	if ( _Beam.length() ==0 )
	{
		eraseInstance() ;
		return;
	}

//###################################################################################
//############################ Properties #########################################
	//Properties
     // Text Color
	PropInt piColor ( 0, 12, "Text Color" ) ;
	     // Text height
	PropDouble pdTextHeight ( 0, U(4), "Text Height" ) ;
	     // Number of plies
	//int iPlies[] = { 1, 2, 3, 4 } ;
	//PropInt iPlies ( 1, iPlies, "Number of Plies" ) ;
	int iFlip[] = { -1, 1 } ;
	PropInt piFlip ( 2, iFlip, "Truss Direction" ) ;
	String stCodes[] = { "CANT-HANGER  A", "HANGER-CANT B", "CANT-WAL C", "WALL-CANT D", "WALL-HANGER E", 
	"HANGER-WALL F", "WALL-WALL G", "HANGER-HANGER H", "CANT-CANT J", "CANT-NAILER K", "HANGER-NAILER M", 
	"WALL-NAILER N", "NAILER-NAILER P", "GABLE  Q" } ;
	PropString psCode ( 0, stCodes, "Bearing Code", 6 ) ;
	String stCode = psCode.right(1) ;
	
	dp.color( piColor ) ;
	dp.textHeight( pdTextHeight ) ;
	
	if ( _kNameLastChangedProp == "Text Height" ) _Map.setInt( "iSetGrip", TRUE ) ;	

//########################## End Properties #########################################
//######################################################################################




//###################################################################################
//############################ Housekeeping #########################################
     // Gather beams from default array
	Beam bmAll[0] ;
	bmAll.append( _Beam ) ;
	// Determine center of truss from beams ptCen()
	// Create Body to determine extents of truss
	Point3d ptCenters[0] ;
	Body bdTruss ;
	Point3d ptLow( U(0), U(0), U(3000) ) ;
	Vector3d vTrussDir = bmAll[0].vecX() ;
	for ( int i=0; i<bmAll.length(); i++ )
	{
		Beam bm = bmAll[i] ;
		Point3d ptBmCen = bm.ptCen() ;
		ptCenters.append( ptBmCen ) ;
		Body bd = bm.envelopeBody( 0, 1 ) ;
		if ( bd.volume() > U(6) ) bdTruss += bd ;
		if ( ptBmCen.Z() < ptLow.Z() ) ptLow = ptBmCen ;
		if ( vTrussDir.isParallelTo( _ZW) ) vTrussDir = bm.vecX() ;
	}
	Point3d ptTrussCenter ;
	ptTrussCenter.setToAverage( ptCenters ) ;
	Plane pnLow( ptLow, _ZW ) ;
	
     // Get direction vector
	vTrussDir = vTrussDir.projectVector( pnLow ) ;
	vTrussDir.normalize() ;
	double dYProjection = vTrussDir.dotProduct( _YW ) ;
	double dXProjection = vTrussDir.dotProduct( _XW ) ;
	
	// Direction _YW or _XW whichever most aligned
	Vector3d vDirApproximate = _YW ;
	if ( abs( dXProjection) > abs( dYProjection ) ) vDirApproximate = _XW ;
	if ( vDirApproximate.dotProduct( vTrussDir ) < 0 ) vTrussDir = - vTrussDir ;
	
	// Text Perp direction independant of Flip
	Vector3d vTextPerp = _ZW.crossProduct( vTrussDir ) ;
	vTextPerp.normalize() ;
	Vector3d vY = vTextPerp ;
	    
     // Get extents of truss
	Point3d ptExtents[] = bdTruss.extremeVertices( vTrussDir ) ;
	Vector3d vLeftRight = vTrussDir * piFlip ; vLeftRight.normalize() ;
	Point3d ptMin = ptExtents[0] ;
	Point3d ptMax = ptExtents[1] ;
	double dThird = (ptMax - ptMin).length() / 3 ;
	
	// ____________________Find all bottom chords
	Beam bmChords[0] ;
	Body bdChord ;
	Point3d ptChordExtents[0] ;
	//Find lowest horizontal beam
	//Beam bmLowest[0] ;
	Beam bmHorizontal[0] ;
	Plane pnFlat ( _Pt0, _ZW ) ;
	double dZLow = U(1000) ;
	for ( int i=0; i<bmAll.length() ; i++ ) 
	{
		Beam bm = bmAll[i] ;
		Vector3d vBm = bm.vecX() ;
		Vector3d vTest = vBm.projectVector( pnFlat ) ;
		if ( vTest.length() != vBm.length() ) continue;
		bmHorizontal.append(bm) ;
		if ( bm.ptCen().Z() < dZLow ) dZLow = bm.ptCen().Z() ;
	}
	
	for ( int i=0; i<bmHorizontal.length(); i++ )
	{
		Beam bm = bmHorizontal[i] ;
		double dTest = abs(dZLow - bm.ptCen().Z() ) ;
		if ( dTest < U(.25) )bdChord += bm.envelopeBody( 0, 1 )  ;
	}
	Point3d ptChordEnds[] = bdChord.extremeVertices( vLeftRight ) ;
	Point3d ptChordCen = bdChord.ptCen() ;
	Plane pnChordCen ( ptChordCen, vY ) ;
	CoordSys csMirror; csMirror.setToMirroring( pnChordCen ) ;
	Point3d ptLeft = pnChordCen.closestPointTo(ptChordEnds[0]) ;
	Point3d ptRight =  pnChordCen.closestPointTo(ptChordEnds[1]) ;	
	
	double dChordWidth = bdChord.lengthInDirection( vY) ;
	double dChordHeight = bdChord.lengthInDirection( _ZW ) ;
	pnLow.transformBy ( -_ZW * dChordHeight / 2 ) ;
	ptLeft = ptLeft.projectPoint( pnLow, 0 ) ;
	ptRight = ptRight.projectPoint( pnLow, 0 ) ;
	
	ptLeft.vis( 3 ) ;
	vLeftRight.vis( ptLeft, 4 ) ;
	
	int iPlies = 1 ;
	double dBmW = bmAll[0].dD( vY ) ;
	iPlies = dChordWidth / dBmW ;
		
//########################## End Housekeeping #######################################
//##################################################################################	
	
	
//#################################################################################
//############################ Draw Hanger  #########################################	
	int iHangLeft = FALSE , iHangRight = FALSE ;
	String stLeftCodes = "B F H M" ;
	String stRightCodes = "A E H" ;
	if ( stLeftCodes.find( stCode, 0 ) >= 0 ) iHangLeft = TRUE ;
	if ( stRightCodes.find( stCode, 0) >= 0 ) iHangRight = TRUE ;
	
	Vector3d vLeft = vLeftRight ;
	Vector3d vRight = - vLeftRight ;
	
	if ( iHangLeft)
	{
		Body bdLeft( ptLeft, vLeft, vY, _ZW, U(3), dChordWidth + U(.25), U(.125), 1, 0, -1) ;
		Point3d pt1 = ptLeft + vY * dChordWidth/2 ;
		Point3d pt2 = pt1 + vLeft * U(3) ;
		Point3d pt3 = pt1 + vLeft * U(2) + _ZW * dChordHeight ;
		Point3d pt4 = pt1 + _ZW * dChordHeight ;
		PLine plSide( pt1, pt2, pt3, pt4 ) ; plSide.addVertex( pt1 ) ;
		Body bdSide( plSide, vY * U(.125), 1 ) ;
		Body bdSide2 ; bdSide2.copyPart( bdSide ) ;
		bdSide2.transformBy( csMirror ) ;
		bdLeft += bdSide ;
		bdLeft += bdSide2 ;
		dpHang.draw( bdLeft ) ;
		
		Point3d ptPlan1 = pt1 + vY * U(4) + vLeft  ;
		Point3d ptPlan2 = ptPlan1 - vY * U(3) ;
		Point3d ptPlan3 = ptPlan2 + vLeft * U(3) ;
		PLine plPlan( ptPlan1, ptPlan2, ptPlan3 ) ;
		PLine plPlan1 = plPlan ;
		plPlan1.transformBy( csMirror ) ;
		dpTop.draw( plPlan ) ;
		dpTop.draw( plPlan1 ) ;
		
	}
		
	if ( iHangRight)
	{
		Body bdRight( ptRight, vRight, vY, _ZW, U(3), dChordWidth + U(.25), U(.125), 1, 0, -1) ;
		Point3d pt1 = ptRight + vY * dChordWidth/2 ;
		Point3d pt2 = pt1 + vRight * U(3) ;
		Point3d pt3 = pt1 + vRight * U(2) + _ZW * dChordHeight ;
		Point3d pt4 = pt1 + _ZW * dChordHeight ;
		PLine plSide( pt1, pt2, pt3, pt4 ) ; plSide.addVertex( pt1 ) ;
		Body bdSide( plSide, vY * U(.125), 1 ) ;
		Body bdSide2 ; bdSide2.copyPart( bdSide ) ;
		bdSide2.transformBy( csMirror ) ;
		bdRight += bdSide ;
		bdRight += bdSide2 ;
		dpHang.draw( bdRight ) ;
		
		Point3d ptPlan1 = pt1 + vY * U(4) + vRight  ;
		Point3d ptPlan2 = ptPlan1 - vY * U(3) ;
		Point3d ptPlan3 = ptPlan2 + vRight * U(3) ;
		PLine plPlan( ptPlan1, ptPlan2, ptPlan3 ) ;
		PLine plPlan1 = plPlan ;
		plPlan1.transformBy( csMirror ) ;
		dpTop.draw( plPlan ) ;
		dpTop.draw( plPlan1 ) ;
		
	}	 
	

//########################## End Draw Hanger #######################################
//##################################################################################



//#################################################################################
//############################ Draw Text  #########################################
	
	
	// Create context menu to reset grips
	addRecalcTrigger( _kContext, "Reset Text Location" ) ;
	if ( _kExecuteKey == "Reset Text Location" ) _Map.setInt( "iSetGrip", TRUE ) ;
	if (! _Map.hasInt( "iSetGrip" ) ) _Map.setInt( "iSetGrip", TRUE ) ;
	// Populate grips if not done yet
	if ( _Map.getInt( "iSetGrip" ) == TRUE ) _Pt0 = ptMin + vTrussDir * dThird + vTextPerp * (pdTextHeight + dChordWidth) ;
	_Map.setInt( "iSetGrip", FALSE ) ;
	_Pt0 = _Pt0.projectPoint( pnLow, 0 ) ;
	
     // Get group name, assign script to groups
	_ThisInst.assignToGroups( bmAll[0] ) ;
	Group gpsBeam[] = bmAll[0].groups() ;
	Group gp = gpsBeam[0] ;
	String stLabel = gp.namePart(2) ;
	stLabel += "-" + stCode ;
	
	if ( iPlies > 1 ) 
	{
		stLabel = "(" + iPlies + ")" + stLabel ;
	}

     // Draw text -- default to 1/3 along length
     // Grips control text location
	dp.draw( stLabel, _Pt0, vTrussDir, vTextPerp, 0,0 ) ;
     

//########################## End Draw Text  #######################################
//##################################################################################



//#################################################################################
//######################## Copy Functionality  #########################################

addRecalcTrigger( _kContext, "Copy Truss" ) ;
if ( _kExecuteKey == "Copy Truss" ) 
{
	//__find next valid group name
	Group gpThisAll[] = _ThisInst.groups() ;
	Group gpThis = gpThisAll[0] ;
	String stEl = gpThis.namePart(2) ;
	String stElBase = stEl.spanExcluding( "-" ) ;
		
	String stFind = stElBase + "-" ;
	
	Group gpLevel( gpThis.namePart(0) + "\\" + gpThis.namePart(1) ) ;
	Group gpElAll[] = gpLevel.subGroups( false ) ;
	int iGroupCount = 0 ;
	for ( int i=0; i<gpElAll.length(); i++ )
	{
		String stGroupName = gpElAll[i].name() ;
		if ( stGroupName.find( stFind, 0 ) >= 0 ) iGroupCount ++ ;
	}
	iGroupCount ++ ;
	String stNewElGroup = stFind + iGroupCount ;
	Group gpNew( gpThis.namePart(0), gpThis.namePart(1), stNewElGroup ) ;
	gpNew.dbCreate() ;
	
	Point3d ptBase = getPoint( "\nSelect Base Point" ) ;
	Point3d ptDest = getPoint( "\nSelect Destination Point" ) ;
	Vector3d vMove = ptDest - ptBase ;
	vMove = vMove.projectVector( pnLow ) ;
	Beam bmTruss[0] ;
	
	Entity entList[0] ;
	Point3d ptList[0] ;
	int iList[0] ;
	double dList[0] ;
	String stList[0] ;
	String stTslName = _ThisInst.scriptName() ;
	for ( int i=0; i<_Beam.length(); i++ )
	{
		Beam bm ;		
		bm =  _Beam[i].dbCopy()  ;
		bm.transformBy( vMove ) ;
		bmTruss.append( bm ) ;
		gpNew.addEntity( bm, TRUE ) ;
	}			
	Group gpList[] = _ThisInst.groups() ;
	Group gp = gpList[0] ;
	Entity entTsl[] = gp.collectEntities( 0, TslInst(), _kModelSpace ) ;
	
	for ( int i=0; i<entTsl.length(); i++ )
	{
		TslInst tsl = (TslInst)entTsl[i] ;
		TslInst tslNew = tsl.dbCopy() ;
		tslNew.transformBy( vMove ) ;
		gpNew.addEntity( tslNew, TRUE ) ;
	}
	
		
	TslInst tsl ;
	tsl.dbCreate( stTslName, _XW, _YW, bmTruss, entList, ptList, iList, dList, stList ) ;
	gpNew.addEntity( tsl, TRUE ) ;
	
}



//######################### End Copy Function  #######################################
//##################################################################################
#End
#BeginThumbnail


#End
