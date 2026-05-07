#Version 8
#BeginDescription
V0.5 17DEC2008 Initial creation
V0.6 17DEC2008 Added new group creation to copy function
V0.7 23DEC2008 Some final tweaks as per TIS
V0.8 24DEC2008 Write truss information to TSL _Map 
V0.9 5FEB2009 Revised MS labels, improved copy function
V1.0 6FEB2009 Removed Body function to position labels
V1.1 11FEB2009 Will now export to DXI (Randy)
V1.2 11FEB2009 Added Ply Count to the DXI Export (Photis)
V1.3 25MAR2009 Added Text for Hanger type in Plan and export (Randy)
V1.4 25MAR2009 Project to the base of the Truss
V1.5 27APR2009 added more truss hangers



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

-------Creates labels and hanger display for trusses imported from Alpine

V0.5 17DEC2008 Initial creation
V0.6 17DEC2008 Added new group creation to copy function
V0.7 23DEC2008 Some final tweaks as per TIS
V0.8 24DEC2008 Write truss information to TSL _Map
V0.9 5FEB2009 Revised MS labels, improved copy function
V1.0 6FEB2009 Removed Body function to position labels
V1.1 11FEB2009 Will now export to DXI (Randy)
V1.2 11FEB2009 Added Ply Count to the DXI Export (Photis)
V1.3 25MAR2009 Added Text for Hanger type in Plan and export (Randy)
V1.4 25MAR2009 Project to the base of the Truss (Randy)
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
Indicates different support cases as defined by TIS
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
See Lines 375 and above for details on Truss Dump information written to _Map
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
	String stCodes[] = { "-", "A CANT-HANGER", "B HANGER-CANT", "C CANT-WAL", "D WALL-CANT", "E WALL-HANGER", 
	"F HANGER-WALL", "G WALL-WALL", "H HANGER-HANGER", "J CANT-CANT", "K CANT-NAILER", "M HANGER-NAILER", 
	"N WALL-NAILER", "P NAILER-NAILER", "Q GABLE" } ;
	PropString psCode ( 0, stCodes, "Bearing Code", 0 ) ;
	String stCode = psCode.left(1) ;
	
	dp.color( piColor ) ;
	dp.textHeight( pdTextHeight ) ;
	
	if ( _kNameLastChangedProp == "Text Height" ) _Map.setInt( "iSetGrip", TRUE ) ;	
	
	String arHangerTypes[]={"HGUS210-2","HGUS210-3","HGUS26","HGUS26-2","HGUS26-3","HGUS28","HGUS28-2","HGUS28-3","HGUS412","HGUS414","HGUS48","HHUS210-4","HHUS26-2","HHUS410","HHUS48","HSUL410 LH","HSUR214-2 LH","HSUR214-2 RH","HSUR26-2","HSUR410 RH","HUS210","HUS210-2","HUS210-2 ZMAX","HUS26","HUS26-2","HUS28","LSSU-28","LSSU125","LSSU210","LSSU210-2","LSSU410","LSU26 *DNU*","LSU26 ZMAX","LSU28","LSU3510-2","LTHJL LH","LTHJR RH","LTHMA","LUS210 ZMAX","LUS210-2","LUS210-3","LUS24 ZMAX","LUS26 ZMAX","LUS26-2","LUS28 ZMAX","LUS28-2 ZMAX","SUL210 LH","SUL210-2","SUL26 ZMAX","SUL26-2 LH","SUL310 LEFT-HAND","SUL410 LH","SUL414 LH","SUR210 RH","SUR26 ZMAX","SUR26-2 RH","SUR310 RIGHT-HAND","SUR410 RH","SUR414 RH","THA29","THGB-2","THGBH-2","THGBH3","THGBH4","THJA26 HJC26","THJA26(25/BX)","U24","U26","U410","THGQH2-SDS3"};


	PropString psHangLeft ( 1, arHangerTypes, "Left Hanger" ) ;
	PropString psHangRight ( 2, arHangerTypes, "Right Hanger" ) ;	

//########################## End Properties #########################################
//######################################################################################




//###################################################################################
//############################ Housekeeping #########################################
     // Gather beams from default array
	Beam bmAll[0] ;
	bmAll.append( _Beam ) ;
	// Determine center of truss from beams ptCen()
	
	Point3d ptCenters[0] ;
	
	Point3d ptLow( U(0), U(0), U(3000) ) ;
	Vector3d vTrussDir = bmAll[0].vecX() ;
	Point3d arPtBd[0];
	for ( int i=0; i<bmAll.length(); i++ )
	{
		Beam bm = bmAll[i] ;
		Point3d ptBmCen = bm.ptCen() ;
		ptCenters.append( ptBmCen ) ;
		arPtBd.append(bm.realBody().allVertices());
	}
	arPtBd=Line(_Pt0,_ZW).orderPoints(arPtBd);
	
	Point3d ptTrussCenter ;
	ptTrussCenter.setToAverage( ptCenters ) ;
	if(arPtBd.length()>0)ptLow=arPtBd[0];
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
	Point3d ptExtents[0]   ;
	Vector3d vLeftRight = vTrussDir * piFlip ; vLeftRight.normalize() ;
	Line lnTruss( ptTrussCenter, vLeftRight) ;
	ptExtents = lnTruss.orderPoints( ptCenters ) ;
	Point3d ptMin = ptExtents[0] ;
	Point3d ptMax = ptExtents[ ptExtents.length() -1 ] ;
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
	
	//Set grip points for Hanger type
	if(_PtG.length()==0)
	{
		_PtG.append(ptLeft+vTextPerp * (pdTextHeight + dChordWidth));
		_PtG.append(ptRight+vTextPerp * (pdTextHeight + dChordWidth));
	}
	
		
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
	
	
	// Create context menu to reset _Pt0
	addRecalcTrigger( _kContext, "Reset Truss Text Location" ) ;
	if ( _kExecuteKey == "Reset Truss Text Location" ) _Map.setInt( "iSetGrip", TRUE ) ;
	if (! _Map.hasInt( "iSetGrip" ) ) _Map.setInt( "iSetGrip", TRUE ) ;
	// Populate grips if not done yet
	if ( _Map.getInt( "iSetGrip" ) == TRUE ) _Pt0 = ptMin - vTrussDir * dThird + vTextPerp * (pdTextHeight + dChordWidth) ; 
	_Map.setInt( "iSetGrip", FALSE ) ;
	_Pt0 = _Pt0.projectPoint( pnLow, 0 ) ;
	
	// Create context menu to reset _PtGs
	addRecalcTrigger( _kContext, "Reset Hanger Text Location" ) ;
	if ( _kExecuteKey == "Reset Hanger Text Location"  )
	{
		_PtG[0]=(ptLeft+vTextPerp * (pdTextHeight + dChordWidth));
		_PtG[1]=(ptRight+vTextPerp * (pdTextHeight + dChordWidth));
		if(piFlip==iFlip[1])_PtG.swap(0,1);
	}
	
     // Get group name, assign script to groups
	_ThisInst.assignToGroups( bmAll[0] ) ;
	Group gpsBeam[] = bmAll[0].groups() ;
	Group gp = gpsBeam[0] ;
	String stLabel = gp.namePart(2) ;
	//stLabel += "-" + stCode ;
	
	if ( iPlies > 1 ) 
	{
		stLabel = "(" + iPlies + ")" + stLabel ;
	}

     // Draw text -- default to 1/3 along length
     // Grips control text location
// dp.draw( stLabel, _Pt0, vTrussDir, vTextPerp, 0,0 ) ;
//_MOved the actual drawing of text to end of script
     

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
	
	
	Point3d ptPick[0] ;


	Point3d ptBase = getPoint( "\nSelect Base Point" ) ;
	Point3d ptDest  ;
	
	
	while (1) 
	{  //-------Loop through selections until user break

   		PrPoint prpt( "\nSelect destination point", ptBase ) ;
	
		if (prpt.go()==_kOk  ) 
		{ // do the actual query
     			 ptDest = prpt.value(); // retrieve point
			break ;
		}	else break; // not selecting, break out of infinite while
     } //------Close while loop
	
	Vector3d vMove = ptDest - ptBase ;
	vMove = vMove.projectVector( pnLow ) ;
	Beam bmTruss[0] ;
	
	Entity entList[0] ;
	Point3d ptList[0]  ;
	int iList[] = { piColor, piFlip };
	double dList[] = { pdTextHeight } ;
	String stList[] = { psCode } ;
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

//#################################################################################
//######################## Save Truss Data  #########################################
//Suggested format, <BearingCode> + <TrussNumber> + "-" + <UniqueIdentifier> 
String stTrussInfo = stCode + stLabel ; 

//___Below constructs format as in original TDMP spec from TIS
//___Comment this section to enable suggested format
//____<TrussName> + <BearingCode> + "-" + <UniqueIdentifier>
int iDashIndex = stLabel.find( "-", 0 ) ;
String stTrussName = stLabel.left( iDashIndex ) ;
int iRtChars = stLabel.length() - iDashIndex ;
String stTrussNumber = stLabel.right( iRtChars ) ;
stTrussInfo = stTrussName + stCode + stTrussNumber ;
//__End TIS TDMP spec format constructor

//__Create Model Space tag
String stTag = stTrussName ;
if ( stCode != "-" ) stTag += "-" + stCode ;

if ( stCode == "-") 	stTrussInfo = stTrussName + stTrussNumber ;




/*
reportMessage( "\nstTrussName = " + stTrussName ) ;
reportMessage( "\nstTrussNumber = " + stTrussNumber ) ;
reportMessage ( "\nstLabel = " + stLabel ) ;
reportMessage( "\nstTrussInfo = " + stTrussInfo)  ;
*/

_Map.setString( "stTDMP", stTrussInfo ) ;// __This entry to be read by Option Dump

dp.draw( stTag, _Pt0, vTrussDir, vTextPerp, 0,0 ) ;

Point3d arPtHCode[0];
arPtHCode.append(_PtG);
if(piFlip==iFlip[1])arPtHCode.swap(0,1);

if( iHangRight)	
{
	dp.draw( psHangRight, arPtHCode[1], vTrussDir, vTextPerp, 0,0 ) ;
	dxaout("TrussHanger", psHangRight);
}
if( iHangLeft)
{
	dp.draw( psHangLeft, arPtHCode[0], vTrussDir, vTextPerp, 0,0 ) ;
	dxaout("TrussHanger", psHangLeft);
}


//export it to dxi
material("TRUSS HANGER");
model(psCode);
dxaout("TrussPlies", iPlies);
exportToDxi(TRUE);


//######################## End Save Truss Data  ######################################
//#################################################################################








#End
#BeginThumbnail









#End
