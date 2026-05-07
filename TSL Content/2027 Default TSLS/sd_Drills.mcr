#Version 7
#BeginDescription
-------SD routine to dimension drill locations
	
V0.1 _ 13MARCH2008__Initial version.
V0.4__24MAY2008__Changed to MapObject data storage
V0.5__26MAY2008__Bugfix on stereotype declaration
V0.6__15JUNE2008_Converted to data storage in subMap of entCollector
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 6
#KeyWords 
#BeginContents
	/*
	<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>
	
	-------SD routine to dimension drill locations
	
	V0.1 _ 13MARCH2008__Initial version.
	V0.4__24MAY2008__Changed to MapObject data storage
	V0.5__26MAY2008__Bugfix on stereotype declaration
	V0.6__15JUNE2008_Converted to data storage in subMap of entCollector
	
	                                                       cc@hsb-cad.com
	<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>
	*/
	Unit(1, "inch" ) ;
	Display dp(-1) ;
	//__Some constants
	double dChainOffset = .5 ; //_a ratio applied against the offset of the MP Style
	double dFaceOffset = .1 ; //_used to locate dimensions across face.
	String stStereotype = "Drill" ;
	String stStereotypeR = "DrillR" ;
	
	String stDrillDiam ;
	//stDrillDiam.format( "%c", "%%c") ;
	
	AnalysedTool tools[0] ;
	Beam bm = _Beam0 ;
	
	Map submap = _Map.getMap("__HsbShopDraw");
	
	if( bm.bIsValid() ) {//_This is the case when manually inserted by the user.
		PLine plHandle ;
		plHandle.createCircle( _Pt0, bm.vecX(), U(1) ) ;
		dp.draw( plHandle ) ;
	}
	
	if ( ! bm.bIsValid() ) {
		tools  = AnalysedTool().convertFromSubMap(_Map,_kAnalysedTools,0); 
	}
	else tools = bm.analysedTools() ;
	
	AnalysedDrill adrAll[] = AnalysedDrill().filterToolsOfToolType( tools ) ;
	int nIndClosest = AnalysedDrill().findClosest(adrAll,_Pt0);
	AnalysedDrill adr = adrAll[nIndClosest];
	
	GenBeam gb  = adr.genBeam() ;
	Quader qdGenBeam = 	adr.genBeamQuader() ;
	//######################_Create Standard vectors_################################
	Vector3d vX = qdGenBeam.vecX() ;
	Vector3d vY = qdGenBeam.vecY() ;
	Vector3d vZ = qdGenBeam.vecZ() ;
	
	if ( vX.dotProduct( _ZW ) < 0 ) {
		vX = - vX ;
		vY = - vY ;
	}
	
	if ( vY.dotProduct( _ZW) > vZ.dotProduct( _ZW ) ) {
		vX = - vX ;
		Vector3d vTemp = vZ ;
		vZ = vY ;
		vY = vTemp ;
	}
	
	//#######################_Find edges of Beam Quader_###########################
	Line lnTopBack = qdGenBeam.lnEdgeD( vZ, vY ) ;
	Line lnTopFront = qdGenBeam.lnEdgeD( vZ, -vY) ;
	Line lnBottomFront = qdGenBeam.lnEdgeD( -vZ, -vY ) ;
	
	
	//#######################_Get extreme points of beam _#########################
	Point3d ptMin, ptMax ; 
		
	Map mpExtremePoints ;	

	Map mpGenerator = _Map.getMap("Generation");
	Entity entCollector = mpGenerator.getEntity("entCollector");
	if (!entCollector.bIsValid())
	 {
		 reportMessage("\n"+scriptName()+": No entCollector found.");
		Body bdBm = bm.realBody() ;
		Point3d  ptEnds[0] ;
		ptEnds = bdBm.extremeVertices( vX ) ;
		ptMin = ptEnds[0] ;
		ptMax = ptEnds[ ptEnds.length() - 1 ] ;
	} else
	{
		mpExtremePoints  = entCollector.subMap( "mpExtremePoints" );
	 	ptMin = mpExtremePoints.getPoint3d( "ptMin" ) ;
		ptMax = mpExtremePoints.getPoint3d( "ptMax" ) ;
	}
	
	ptMin.vis( 2 ) ;
	ptMax.vis( 2 ) ;
	
	
	//####################_Locate Start and End Points of drill_#########################
	//_Find Top, Back, Bottom, Front planes
	Plane pnTop, pnBack, pnBottom, pnFront ;
	pnTop = qdGenBeam.plFaceD( vZ ) ;
	pnBack = qdGenBeam.plFaceD( -vY ) ;
	pnBottom = qdGenBeam.plFaceD( -vZ ) ;
	pnFront = qdGenBeam.plFaceD( vY ) ;
	
	//_Find Start point, End Point
	Point3d ptDrillStart = adr.ptStart() ;
	Point3d ptDrillEnd = adr.ptEndExtreme() ;
	
	ptDrillStart.vis( 3 ) ;
	ptDrillEnd.vis( 3 ) ;
	
	vX.vis(ptDrillStart, 2 ) ;
	vY.vis( ptDrillStart, 2 ) ;
	vZ.vis( ptDrillStart, 2 ) ;
	
	//#######################_Determine which plane contains drill points.
	Point3d ptStartTest, ptEndTest ;
	String stStartPlane, stEndPlane ;
	double dStartDist, dEndDist ;
	
	///_______________Test for Top plane_####################
	ptStartTest= pnTop.closestPointTo( ptDrillStart ) ;
	ptEndTest = pnTop.closestPointTo( ptDrillEnd ) ;
	
	dStartDist = (ptStartTest - ptDrillStart).length() ;
	dEndDist = (ptEndTest - ptDrillEnd).length() ;
	
	if ( dStartDist < U(.1) ) stStartPlane = "Top" ;
	if ( dEndDist < U(.1) ) stEndPlane = "Top" ;
	
	//___________________Test for  Back plane_###############
	ptStartTest = pnBack.closestPointTo( ptDrillStart ) ;
	ptEndTest = pnBack.closestPointTo( ptDrillEnd ) ;
	
	dStartDist = (ptStartTest - ptDrillStart).length() ;
	dEndDist = (ptEndTest - ptDrillEnd).length() ;
	
	if ( dStartDist < U(.1) ) stStartPlane = "Back" ;
	if ( dEndDist < U(.1) ) stEndPlane = "Back" ;
	
	///___________________Test for Bottom plane_##############
	ptStartTest = pnBottom.closestPointTo( ptDrillStart ) ;
	ptEndTest = pnBottom.closestPointTo( ptDrillEnd ) ;
	
	dStartDist = (ptStartTest - ptDrillStart).length() ;
	dEndDist = (ptEndTest - ptDrillEnd).length() ;
	
	if ( dStartDist < U(.1) ) stStartPlane = "Bottom" ;
	if ( dEndDist < U(.1) ) stEndPlane = "Bottom" ;
	
	//_____________________Test for Front plane_##############
	ptStartTest = pnFront.closestPointTo( ptDrillStart ) ;
	ptEndTest = pnFront.closestPointTo( ptDrillEnd ) ;
	
	dStartDist = (ptStartTest - ptDrillStart).length() ;
	dEndDist = (ptEndTest - ptDrillEnd).length() ;
	
	if ( dStartDist < U(.1) ) stStartPlane = "Front" ;
	if ( dEndDist < U(.1) ) stEndPlane = "Front" ;
	
	
	//###########################__Make Dim Requests_############################
	String stSymb ;
	stSymb.format( "%c", 248 ) ;
	stDrillDiam  =  stSymb + adr.dDiameter() ;
	DimRequestPoint drpMinStart, drpMinEnd, drpStart, drpEnd ;
	DimRequestLinear drlStart, drlEnd ;
	int iStartDone, iEndDone ; iStartDone=iEndDone= FALSE ;
	
	
	//_________________________Do Top Plane_###############
	if ( stStartPlane == "Top" ) {
		//_Length location
		drpStart =  DimRequestPoint ( "ParentKey", ptDrillStart, vX, vY * dChainOffset ) ;
		drpMinStart = DimRequestPoint  ( "ParentKey", ptMin, vX, vY * dChainOffset ) ;	
		drpStart.addAllowedView( -vZ ) ;
		drpMinStart.addAllowedView( -vZ ) ;	
		
		//_Dim across face
		Point3d ptRef = lnTopBack.closestPointTo( ptDrillStart) ;
		drlStart = DimRequestLinear  ( "ParentKey", ptDrillStart, ptRef, -vX*dFaceOffset ) ;
		drlStart.addAllowedView( -vZ ) ;	
		ptRef.vis(7) ;
	}
	
	if ( stEndPlane == "Top" ) {
		drpEnd =  DimRequestPoint ( "ParentKey", ptDrillEnd, vX, vY * dChainOffset ) ;
		drpMinEnd = DimRequestPoint  ( "ParentKey", ptMin, vX, vY * dChainOffset ) ;	
		drpEnd.addAllowedView( -vZ ) ;
		drpMinEnd.addAllowedView( -vZ ) ;	
		
		//_Dim across face
		Point3d ptRef = lnTopBack.closestPointTo( ptDrillEnd) ;
		drlEnd = DimRequestLinear  ( "ParentKey", ptDrillEnd, ptRef, -vX*dFaceOffset ) ;
		drlEnd.addAllowedView( -vZ ) ;	
	}
	
	
	//_____________________Do Back Plane_##############
	if ( stStartPlane == "Back" ) {
		drpStart =  DimRequestPoint ( "ParentKey", ptDrillStart, -vX, vZ * dChainOffset ) ;
		drpMinStart = DimRequestPoint  ( "ParentKey", ptMax, -vX, vZ * dChainOffset ) ;	
		drpStart.addAllowedView(-vY ) ;
		drpMinStart.addAllowedView( -vY ) ;	
		
		//_Dim across face
		Point3d ptRef = lnTopBack.closestPointTo( ptDrillStart) ;
		drlStart = DimRequestLinear  ( "ParentKey", ptDrillStart, ptRef, vX*dFaceOffset ) ;
		drlStart.addAllowedView( -vY ) ;
		
		//_Back plane differs from other views,needs special stereotype
		drpStart.setNodeTextCumm( stDrillDiam ) ;				
		drpStart.setStereotype( stStereotypeR ) ;		
		drpMinStart.setStereotype(stStereotypeR ) ;
		drpMinStart.setIsChainDimReferencePoint( TRUE ) ;	
		
		iStartDone = TRUE ;
		
	}
	
	if ( stEndPlane == "Back" ) {
		drpEnd =  DimRequestPoint ( "ParentKey", ptDrillEnd, -vX, vZ * dChainOffset ) ;
		drpMinEnd = DimRequestPoint  ( "ParentKey", ptMax, -vX, vZ * dChainOffset ) ;	
		drpEnd.addAllowedView( -vY ) ;
		drpMinEnd.addAllowedView( -vY ) ;	
		
		//_Dim across face
		Point3d ptRef = lnTopBack.closestPointTo( ptDrillEnd) ;
		drlEnd = DimRequestLinear  ( "ParentKey", ptDrillEnd, ptRef, vX*dFaceOffset ) ;
		drlEnd.addAllowedView( -vY ) ;
		
		//_Back plane differs from other views,needs special stereotype
		drpEnd.setNodeTextCumm( stDrillDiam ) ;
		drpEnd.setStereotype( stStereotypeR ) ;
		drpMinEnd.setStereotype(stStereotypeR ) ;
		drpMinEnd.setIsChainDimReferencePoint( TRUE ) ;	
		
		iEndDone = TRUE ;
	}
	
	
	//______________________Do Bottom Plane_################
	if ( stStartPlane == "Bottom" ) {
		drpStart =  DimRequestPoint ( "ParentKey", ptDrillStart, vX, -vY * dChainOffset ) ;
		drpMinStart = DimRequestPoint  ( "ParentKey", ptMin, vX, -vY * dChainOffset  ) ;	
		drpStart.addAllowedView(vZ ) ;
		drpMinStart.addAllowedView( vZ ) ;	
		
		//_Dim across face
		Point3d ptRef = lnBottomFront.closestPointTo( ptDrillStart) ;
		drlStart = DimRequestLinear  ( "ParentKey", ptDrillStart, ptRef, -vX*dFaceOffset ) ;
		drlStart.addAllowedView( vZ ) ;
	}
	
	if ( stEndPlane == "Bottom" ) {
		drpEnd =  DimRequestPoint ( "ParentKey", ptDrillEnd, vX, -vY * dChainOffset ) ;
		drpMinEnd = DimRequestPoint  ( "ParentKey", ptMin, vX, -vY * dChainOffset ) ;	
		drpEnd.addAllowedView( vZ ) ;
		drpMinEnd.addAllowedView( vZ ) ;	
		
		//_Dim across face
		Point3d ptRef = lnBottomFront.closestPointTo( ptDrillEnd) ;
		drlEnd = DimRequestLinear  ( "ParentKey", ptDrillEnd, ptRef, -vX*dFaceOffset ) ;
		drlEnd.addAllowedView( vZ ) ;
	}
	
	
	//_________________________Do Front Plane_################
	if ( stStartPlane == "Front" ) {
		drpStart =  DimRequestPoint ( "ParentKey", ptDrillStart, vX, vZ * dChainOffset ) ;
		drpMinStart = DimRequestPoint  ( "ParentKey", ptMin, vX, vZ * dChainOffset  ) ;		
		drpStart.addAllowedView(vY ) ;
		drpMinStart.addAllowedView( vY ) ;	
		
		//_Dim across face
		Point3d ptRef = lnTopFront.closestPointTo( ptDrillStart) ;
		drlStart = DimRequestLinear  ( "ParentKey", ptDrillStart, ptRef, -vX*dFaceOffset ) ;
		drlStart.addAllowedView( vY ) ;
	}
	
	if ( stEndPlane == "Front" ) {
		drpEnd =  DimRequestPoint ( "ParentKey", ptDrillEnd, vX, vZ * dChainOffset ) ;
		drpMinEnd = DimRequestPoint  ( "ParentKey", ptMin, vX, vZ * dChainOffset ) ;		
		drpEnd.addAllowedView( vY ) ;
		drpMinEnd.addAllowedView( vY ) ;	
		
		//_Dim across face
		Point3d ptRef = lnTopFront.closestPointTo( ptDrillEnd) ;
		drlEnd = DimRequestLinear  ( "ParentKey", ptDrillEnd, ptRef, -vX*dFaceOffset ) ;
		drlEnd.addAllowedView( vY ) ;
	}
	
	//reportMessage( "\nStart point is on " + stStartPlane + "\nEnd point is on " + stEndPlane ) ;
	
	if (! iStartDone ) {	
		drpStart.setNodeTextCumm( stDrillDiam ) ;
		drpStart.setStereotype( stStereotype ) ;
		drpMinStart.setStereotype(stStereotype ) ;
		drpMinStart.setIsChainDimReferencePoint( TRUE ) ;
	}
	
	if (! iEndDone ) {
		drpEnd.setNodeTextCumm( stDrillDiam ) ;
		drpEnd.setStereotype( stStereotype ) ;	
		drpMinEnd.setStereotype(stStereotype ) ;
		drpMinEnd.setIsChainDimReferencePoint( TRUE ) ;
	}
	
		
		
	
	addDimRequest( drpStart ) ;
	addDimRequest( drpEnd ) ;
	addDimRequest( drpMinStart ) ;
	addDimRequest( drpMinEnd ) ;
	addDimRequest( drlStart ) ;
	addDimRequest( drlEnd ) ;
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
#End
#BeginThumbnail

#End
