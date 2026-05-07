#Version 8
#BeginDescription
Gets Min and Max points along the length of beam, declares dimension reference points, requests overall dimension, and saves data to beam subMap.

V0.1 _ 29NOV2007__Inception
V0.5 _3DEC2007__released for testing
V0.7 _24MAY2008__removed submap to beam,change to MapObject storage.
V0.8_26MAY2008__Bugfix on stereotype declaration.

#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 0
#MinorVersion 8
#KeyWords 
#BeginContents
	/*
	<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>
	
	-------Gets Min and Max points along the length of beam, declares dimension reference
	 points, requests overall dimension, and saves data to beam subMap.
	
	V0.1 _ 29NOV2007__Inception
	V0.5 _3DEC2007__released for testing
	V0.7 _24MAY2008__removed submap to beam,change to MapObject storage.
	V0.8_26MAY2008__Bugfix on stereotype declaration.
	
	                                                       cc@hsb-cad.com
	<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>
	*/
	Unit(1, "inch" ) ;
	Display dp(-1) ;
	
	///////////////////////////////////__Declare relative offsets for dimlines__//////////////////////////////////////
	double dOffsetDetUp = 1 ;
	double dOffsetDetDn = 1.25 ;
	double dOffsetIntDn = .9 ;
	double dOffsetOverall = 1.5 ;
	double dOffsetIntSimple = .5 ;
	
	
	////////////////////////////////////__Get Beam from SD engine or user__////////////////////////////////////////
	Beam bm= _Beam0; // would be valid if added to a beam in the drawing
	
	if (!bm.bIsValid() && _Entity.length()>0)
		 // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
		bm= (Beam)_Entity[0];
		
	if (!bm.bIsValid()) {
		reportMessage("\n"+scriptName() +": No beam found. Instance erased.");
		eraseInstance();
		return;
	}
	
	//////////////////////////////////__ Construct standard vectors__///////////////////////////////////
	Vector3d vX = bm.vecX() ;
	Vector3d vY = bm.vecY() ;
	Vector3d vZ = bm.vecZ() ;
	
	if ( vY.dotProduct( _ZW) > vZ.dotProduct( _ZW ) ) {
		vX = - vX ;
		Vector3d vTemp = vZ ;
		vZ = vY ;
		vY = vTemp ;
	}
	
	if ( vX.dotProduct( _ZW ) < 0 ) {
		vX = - vX ;
		vY = - vY ;
	}
	
	
	/////////////////////////////////__Find extents of beam in X direction__///////////////////////////////////////
	///////////////////////////_Real Body needed when dimline not parallel to vX_/////////////////////////
	//////////////////////////__Use Quader version for parallel dimensions__/////////////////////////////////
	Point3d ptMin, ptMax ; 
	
	//__More accurate realbody version****
	Body bdBm = bm.realBody() ;
	Point3d  ptEnds[0] ;
	ptEnds = bdBm.extremeVertices( vX ) ;
	ptMin = ptEnds[0] ;
	ptMax = ptEnds[ ptEnds.length() - 1 ] ;
	
	/*
	//__Quader version*****
	Quader qdBm = bm.quader() ;
	ptMin = qdBm.pointAt( -1, 0, 0 ) ;
	ptMax = qdBm.pointAt( 1,0,0 ) ;
	*/
	ptMin.vis( 3 ) ;
	ptMax.vis( 4) ;
	
	//////////////////////////////////__Request overall dimension for T, L, B, R views__//////////////////////
	DimRequestLinear drlFront ( "ParentKey", ptMin, ptMax, vZ*dOffsetOverall) ;
	drlFront.addAllowedView( vY) ;
	addDimRequest( drlFront ) ;
	
	DimRequestLinear drlTop ( "ParentKey", ptMin, ptMax, vY*dOffsetOverall ) ;
	drlTop.addAllowedView( -vZ) ;
	addDimRequest( drlTop ) ;
	
	DimRequestLinear drlBack ( "ParentKey", ptMin, ptMax, vZ*dOffsetOverall ) ;
	drlBack.addAllowedView( -vY) ;
	addDimRequest( drlBack ) ;
	
	DimRequestLinear drlBottom ( "ParentKey", ptMin, ptMax, -vY*dOffsetOverall ) ;
	drlBottom.addAllowedView( vZ) ;
	addDimRequest( drlBottom ) ;
	
	////////////////////////////////__Declare reference points for all views & stereotypes__///////////////////////////
	////////////////////////////////////////__"detail" is @ 1 unit out, "interior" is .5__/////////////////////////////////////////
	///////////////////////__Not using wildcard stereotype due to different chain locations__////////////////////
	//__Front View
	DimRequestPoint drpDetFrontUp( "ParentKey", ptMin, vX, vZ * dOffsetDetUp ) ;
	drpDetFrontUp.setStereotype( "detailUp" ) ;
	drpDetFrontUp.setIsChainDimReferencePoint( TRUE) ;
	drpDetFrontUp.addAllowedView( vY) ;
	addDimRequest( drpDetFrontUp ) ;
	
	DimRequestPoint drpIntFrontUp( "ParentKey", ptMin, vX, vZ * .25 ) ;
	drpIntFrontUp.setStereotype( "interiorUp" ) ;
	drpIntFrontUp.setIsChainDimReferencePoint( TRUE) ;
	drpIntFrontUp.addAllowedView( vY ) ;
	addDimRequest( drpIntFrontUp) ;
	
	DimRequestPoint drpDetFrontDown( "ParentKey", ptMin, vX, -vZ * dOffsetDetDn  ) ;
	drpDetFrontDown.setStereotype( "detailDn" ) ;
	drpDetFrontDown.setIsChainDimReferencePoint( TRUE) ;
	drpDetFrontDown.addAllowedView( vY ) ;
	addDimRequest( drpDetFrontDown ) ;
	
	DimRequestPoint drpIntFrontDown( "ParentKey", ptMin, vX, -vZ * dOffsetIntDn ) ;
	drpIntFrontDown.setStereotype( "interiorDn" ) ;
	drpIntFrontDown.setIsChainDimReferencePoint( TRUE) ;
	drpIntFrontDown.addAllowedView( vY) ;
	addDimRequest( drpIntFrontDown ) ;
	
	DimRequestPoint drpIntFrontSimple( "ParentKey", ptMin, vX, -vZ * dOffsetIntSimple ) ;
	drpIntFrontSimple.setStereotype( "InteriorSimpleDown" ) ;
	drpIntFrontSimple.setIsChainDimReferencePoint( TRUE) ;
	drpIntFrontSimple.addAllowedView( vY) ;
	addDimRequest( drpIntFrontSimple ) ;
	
	
	//___Top View
	DimRequestPoint drpDetTopUp( "ParentKey", ptMin, vX, vY * dOffsetDetUp ) ;
	drpDetTopUp.setStereotype( "detailUp" ) ;
	drpDetTopUp.setIsChainDimReferencePoint( TRUE) ;
	drpDetTopUp.addAllowedView( -vZ) ;
	addDimRequest( drpDetTopUp ) ;
	
	DimRequestPoint drpIntTopUp( "ParentKey", ptMin, vX, vY * .25 ) ;
	drpIntTopUp.setStereotype( "interiorUp" ) ;
	drpIntTopUp.setIsChainDimReferencePoint( TRUE) ;
	drpIntTopUp.addAllowedView( -vZ ) ;
	addDimRequest( drpIntTopUp) ;
	
	DimRequestPoint drpDetTopDown( "ParentKey", ptMin, vX, -vY * dOffsetDetDn  ) ;
	drpDetTopDown.setStereotype( "detailDn" ) ;
	drpDetTopDown.setIsChainDimReferencePoint( TRUE) ;
	drpDetTopDown.addAllowedView( -vZ ) ;
	addDimRequest( drpDetTopDown ) ;
	
	DimRequestPoint drpIntTopDown( "ParentKey", ptMin, vX, -vY  * dOffsetIntDn ) ;
	drpIntTopDown.setStereotype( "interiorDn" ) ;
	drpIntTopDown.setIsChainDimReferencePoint( TRUE) ;
	drpIntTopDown.addAllowedView( -vZ) ;
	addDimRequest( drpIntTopDown ) ;
	
	DimRequestPoint drpIntTopSimple( "ParentKey", ptMin, vX, -vY  * dOffsetIntSimple ) ;
	drpIntTopSimple.setStereotype( "InteriorSimpleDown" ) ;
	drpIntTopSimple.setIsChainDimReferencePoint( TRUE) ;
	drpIntTopSimple.addAllowedView( -vZ) ;
	addDimRequest( drpIntTopSimple ) ;
	
	//___Back View
	DimRequestPoint drpDetBackUp( "ParentKey", ptMax, -vX, vZ * dOffsetDetUp ) ;
	drpDetBackUp.setStereotype( "detailUpR" ) ;
	drpDetBackUp.setIsChainDimReferencePoint( TRUE) ;
	drpDetBackUp.addAllowedView( -vY) ;
	addDimRequest( drpDetBackUp ) ;
	
	DimRequestPoint drpIntBackUp( "ParentKey", ptMax, -vX, vZ * .25 ) ;
	drpIntBackUp.setStereotype( "interiorUpR" ) ;
	drpIntBackUp.setIsChainDimReferencePoint( TRUE) ;
	drpIntBackUp.addAllowedView( -vY ) ;
	addDimRequest( drpIntBackUp) ;
	
	DimRequestPoint drpDetBackDown( "ParentKey", ptMax, -vX, -vZ * dOffsetDetDn  ) ;
	drpDetBackDown.setStereotype( "detailDnR" ) ;
	drpDetBackDown.setIsChainDimReferencePoint( TRUE) ;
	drpDetBackDown.addAllowedView( -vY ) ;
	addDimRequest( drpDetBackDown ) ;
	
	DimRequestPoint drpIntBackDown( "ParentKey", ptMax, -vX, -vZ  * dOffsetIntDn ) ;
	drpIntBackDown.setStereotype( "interiorDnR" ) ;
	drpIntBackDown.setIsChainDimReferencePoint( TRUE) ;
	drpIntBackDown.addAllowedView( -vY) ;
	addDimRequest( drpIntBackDown ) ;
	
	DimRequestPoint drpIntBackSimple( "ParentKey", ptMax, -vX, -vZ  * dOffsetIntSimple ) ;
	drpIntBackSimple.setStereotype( "InteriorSimpleDownR" ) ;
	drpIntBackSimple.setIsChainDimReferencePoint( TRUE) ;
	drpIntBackSimple.addAllowedView( -vY) ;
	addDimRequest( drpIntBackSimple ) ;
	
	//___Bottom View
	DimRequestPoint drpDetBottomUp( "ParentKey", ptMin, vX, -vY * dOffsetDetUp ) ;
	drpDetBottomUp.setStereotype( "detailUp" ) ;
	drpDetBottomUp.setIsChainDimReferencePoint( TRUE) ;
	drpDetBottomUp.addAllowedView( vZ) ;
	addDimRequest( drpDetBottomUp ) ;
	
	DimRequestPoint drpIntBottomUp( "ParentKey", ptMin, vX, -vY * .25 ) ;
	drpIntBottomUp.setStereotype( "interiorUp" ) ;
	drpIntBottomUp.setIsChainDimReferencePoint( TRUE) ;
	drpIntBottomUp.addAllowedView( vZ ) ;
	addDimRequest( drpIntBottomUp) ;
	
	DimRequestPoint drpDetBottomDown( "ParentKey", ptMin, vX, vY * dOffsetDetDn   ) ;
	drpDetBottomDown.setStereotype( "detailDn" ) ;
	drpDetBottomDown.setIsChainDimReferencePoint( TRUE) ;
	drpDetBottomDown.addAllowedView( vZ ) ;
	addDimRequest( drpDetBottomDown ) ;
	
	DimRequestPoint drpIntBottomDown( "ParentKey", ptMin, vX, vY  * dOffsetIntDn ) ;
	drpIntBottomDown.setStereotype( "interiorDn" ) ;
	drpIntBottomDown.setIsChainDimReferencePoint( TRUE) ;
	drpIntBottomDown.addAllowedView( vZ) ;
	addDimRequest( drpIntBottomDown ) ;
	
	DimRequestPoint drpIntBottomSimple( "ParentKey", ptMin, vX, vY  * dOffsetIntSimple ) ;
	drpIntBottomSimple.setStereotype( "InteriorSimpleDown" ) ;
	drpIntBottomSimple.setIsChainDimReferencePoint( TRUE) ;
	drpIntBottomSimple.addAllowedView( vZ) ;
	addDimRequest( drpIntBottomSimple ) ;
	
	
	
	///////////////////////___Save out Min and Max points for use by other scripts__///////////////////
	Map mpExtremePoints ;
	mpExtremePoints.setPoint3d( "ptMin", ptMin ) ;
	mpExtremePoints.setPoint3d( "ptMax", ptMax ) ;
	
	// create a new object, or reference existing.
	String stEntry = bm.handle() ;
	String stDictionary = "ExtremePoints" ;
	MapObject mo(stDictionary ,stEntry); 
	
	//__if mo is not valid, need to create the MapObject
	if (!mo.bIsValid()) 
	{
		
		mo.dbCreate( mpExtremePoints ) ;
		reportMessage( "Created extreme points for" + stEntry ) ;

	} 
	
	//__if mo is valid, need to set data to it 
	if (mo.bIsValid())
	 {
		
		mo.setMap( mpExtremePoints ) ;

	} 


	
	
	
	

#End
#BeginThumbnail


#End
