#Version 8
#BeginDescription
/// Version 3.07   th@hsbCAD.de   03.03.2010
/// bugfix: wenn die Faserrichtung bereits gesetzt wurde wird sie nicht mehr überschrieben










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 3
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This Tsl displays and/or sets the grain direction and additional informations
/// </summary>

/// <insert=en>
/// Select one or multiple sips to insert grainDirection
/// </insert>

/// <remark=en>
/// derived from hsbGrainDirection
/// </remark>

/// History
/// Version 3.07   th@hsbCAD.de   03.03.2010
/// bugfix: wenn die Faserrichtung bereits gesetzt wurde, wird sie nicht mehr überschrieben
/// Version 3.06    christian.kriegl@storaenso.com   27.10.2009  Korrekturen bei den PropStrings
/// Version 3.05    christian.kriegl@storaenso.com   21.10.2009  Mehrfachauswahl funktioniert wieder!
/// Version 3.01   christian.kriegl@storaenso.com   21.10.2009  Verbesserungen allgemein (Ein/Aus von Text)!
/// Version 3.00   christian.kriegl@storaenso.com   20.10.2009  Sicht- und Verladeseiten werden jetzt mit angezeigt!
/// Version 1.5   th@hsbCAD.de   30.04.09
/// supports version 2009
/// - multiple insert added
/// - if tsl is called without catalog key a dialog will be shown
/// - new properties to show the finishing per side and to display the style name
/// - the tsl can be added to a shopdraw viewport to toggle the visibility of the graindirection and 
///   it's text properties




//eraseInstance();
U(1,"mm");
String sArYN[] = { "Ja", "Nein" };
String sArNY[] = { "Nein", "Ja" };
String sNJ[] = { "Nein", "Ja", "Ja (Uhrzeiger)"/*, "Welt_X", "Welt_Y", "Welt_Z"*/};																//Stora-Edit
String sarObUn[] = { "?", "Egal" , "Referenzseite" , "Gegenseite" };																				//Stora-Edit
String sarNVIVI[] = { "?", "NVI" , "VI" };																											//Stora-Edit
PropString pstrSurfaceReference(00, sarNVIVI, "Referenzseite");
pstrSurfaceReference.setReadOnly(TRUE);
PropString pstrSurfaceOpposite(01, sarNVIVI, "Gegenseite");
pstrSurfaceOpposite.setReadOnly(TRUE);
PropString pstrLoadingSide (02, sarObUn, "Unten b.Verladung");																				//Stora-Edit
pstrLoadingSide.setReadOnly(TRUE);
PropString pstrShowStyleInShopDrawingMode(03, sArYN, "ShowStyleInShopDrawing");
PropString pstrShowStyleInModelSpace(04, sArNY, "ShowStyleInModelSpace");
PropString pstrShowTextInModelSpace(05, sArYN, "ShowAllTextInModelSpace");
PropString pstrShowProjektNameInShopDrawingMode(06, sArNY, "ShowProjektInShopDrawing");
PropString pstrDimStyle(07, _DimStyles, T("Dimstyle"));
PropString pstrProjektName ( 10, "keinProjektName", "Automatikfeld" ) ;																		//Stora-Edit	
PropString psChangeDirection(11, sNJ, "Richtung ändern?" );																					//Stora-Edit
PropString psDeleteItself(12, sArNY, "Makro Löschen?" );																						//Stora-Edit
PropDouble pdScale(00,1, T("|Scale|"));
int nColor=0;
int nLL = U(85);																																	//Stora-Edit
int nLLSmal = U(50);
int nLinienLaenge = nLL +75;
Point3d ptTxt, ptTxtOp, ptTxtRefSmal, ptTxtOpSmal;
Point3d ptMode1, ptCenterMode1;

if (_bOnInsert)
{
	pstrShowStyleInShopDrawingMode.set("Nein");
	pstrShowStyleInModelSpace.set("Ja");
	pstrDimStyle.set("HSB klein");																												//Stora-Edit
	pdScale.set(1);
	if (insertCycleCount()>1) 
	{ 
		reportMessage("\nHallo! Ich loesch mich jetzt!!!");																						//Stora-Edit
		eraseInstance(); 
		return; 
	}
// show the dialog if no catalog in use
//	if (_kExecuteKey == "")
//		showDialog();
// set properties from catalog
//	else	
//		setPropValuesFromCatalog(_kExecuteKey);	
	Entity ents[0];
	PrEntity ssE(T("|Select panels or a Shopdraw View|"), Sip());
	ssE.addAllowedClass(ShopDrawView());
	if (ssE.go())
		ents = ssE.set();		
// declare the tsl props
	TslInst tslNew;
	Beam bmAr[0];
	Entity entAr[0];
	Point3d ptAr[1];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	dArProps.append( pdScale );
	sArProps.append( pstrSurfaceReference );	
	sArProps.append( pstrSurfaceOpposite );	
	sArProps.append( pstrLoadingSide );																											//Stora-Edit
	sArProps.append( pstrShowStyleInShopDrawingMode );
	sArProps.append( pstrShowStyleInModelSpace );
	sArProps.append( pstrShowTextInModelSpace );
	sArProps.append( pstrShowProjektNameInShopDrawingMode );
	sArProps.append( pstrDimStyle );	
// 	cast entities to array of other sips or get the shopdrawview
	//reportMessage("\nAnzahl im ents: " +ents.length());
	for (int i = 0;i <ents.length();i++)
	{
		//reportMessage("Hallo");
		if ( ents[i].bIsKindOf( Sip() ) )
		{
			entAr.setLength(0);
			Sip sip = (Sip)ents[i];	
			ptAr[0] =  sip.ptCen();
			entAr.append(sip);			
			Element el = sip.element();
			// th version 3.07, don't set the graindirection if already set
			if (el.bIsValid() && sip.woodGrainDirection().bIsZeroLength())
			{
				sip.setWoodGrainDirection( el.vecX() );																	//Stora-Edit
				entAr.append( el );	
			}
			else if(sip.woodGrainDirection().bIsZeroLength())
			{
				//tb 20.12.07, vecD on certain panels might fail
				sip.setWoodGrainDirection(sip.vecX());																	//Stora-Edit
			}
			// create tsl
			tslNew.dbCreate( scriptName(), sip.vecX(),sip.vecY(),bmAr, entAr, ptAr, nArProps, dArProps, sArProps); // create new instance	
		}	
		else 
			if(ents[i].bIsKindOf(ShopDrawView()))
			{
				_Entity.append( ents[i] );
				_Map.setInt( "mode", 1);
				_Pt0 = getPoint();
				break;
			}
	}	
	if ( !_Map.getInt("mode") )
	{
		//reportMessage("\nAusführendes Macro wird gelöscht.");
		eraseInstance();
	}
	return;
}
//end on insert________________________________________________________________________________



// the string to dispaly the finishing
	String sFinish[2];
	Point3d ptGriffpunktLabel;																															//Stora-Edit
	Point3d ptVisSipVec;
	// mode 0= panel mode, 1 = shopdraw mode
	int nMode = _Map.getInt("mode");
	// ints
	// Displays
	Display dpText(0);																																	//Stora-Edit
	int nTextHoehe = 50 * pdScale;																													//Stora-Edit
		dpText.textHeight( nTextHoehe );																												//Stora-Edit
	Display dpTextSmalRef(0);																														//Stora-Edit
	int nTextHoeheSmalRef = 35 *pdScale;																											//Stora-Edit
		dpTextSmalRef.textHeight( nTextHoeheSmalRef );																							//Stora-Edit
	Display dpTextSmalOp(0);																														//Stora-Edit
	int nTextHoeheSmalOp = 35 * pdScale;																											//Stora-Edit
		dpTextSmalOp.textHeight( nTextHoeheSmalOp );																							//Stora-Edit
	Display dp( nColor );
	Display dpThis( nColor ),	dpOpposite( nColor );
		dp.dimStyle( pstrDimStyle );
		dpThis.dimStyle( pstrDimStyle );
		dpThis.textHeight( 60 *pdScale );
		dpOpposite.dimStyle( pstrDimStyle );
		dpOpposite.textHeight( 60 * pdScale );
	// declare the sip and the refernce point for display
	Sip sip;
	Point3d ptRefDisplay;
	Vector3d vx,vy,vz;
	String strStyle, strPureSipStyle;																													//Stora-Edit
	Map mapSubProperties;
//************************************************************************************************************************************************************************************
//--------------------------------------------------------------------------------------------------------------------------PANELMODE------------------------------------------------------------------------------------------------------------------------------
//************************************************************************************************************************************************************************************
if (nMode == 0)			//	Panel Mode
{	
// check entities & sips
	if(_Entity.length()<1)
	{
		eraseInstance();
		return;	
	}			
// cast to sips
	for(int i = 0;i <_Entity.length();i++)
	{
		Entity ent = _Entity[i];
		if (ent.bIsKindOf(Sip()))
			_Sip.append((Sip)ent);
		else if (ent.bIsKindOf(Element()))
			_Element.append((Element)ent);
	}// next i
// check sips
	if(_Sip.length()<1)
	{
		eraseInstance();
		return;	
	}
	sip = _Sip[0];
	GenBeam gbSip = sip;																														//Stora-Edit		
	mapSubProperties = gbSip.subMap ( "SipProperties" );
	if ( pstrSurfaceReference == "" || pstrSurfaceReference == "?"  )		pstrSurfaceReference.set(mapSubProperties.getString( "SurfaceReference" ) );
	if ( pstrSurfaceReference == "" )											pstrSurfaceReference.set("?");
	if ( pstrSurfaceOpposite == "" || pstrSurfaceOpposite == "?")			pstrSurfaceOpposite.set(mapSubProperties.getString( "SurfaceOpposite" ) );
	if ( pstrSurfaceOpposite == "") 											pstrSurfaceOpposite.set("?");
	if ( pstrProjektName == "" || pstrProjektName == "keinProjektName" )	pstrProjektName.set(mapSubProperties.getString( "ProjektName" ) );
	if ( pstrProjektName == "" || pstrProjektName == "keinProjektName" )	pstrProjektName.set( "keinProjektName" );
	else																		pstrProjektName.setReadOnly(TRUE);
	if ( pstrLoadingSide == "" || pstrLoadingSide == "?" )					pstrLoadingSide.set( mapSubProperties.getString( "LoadingSide" ) );	
	if ( pstrLoadingSide == ""  )												pstrLoadingSide.set( "?" );
	Point3d ptGripPoints[] = sip.gripPoints();																										//Stora-Edit	
	int nStelleGriffPunktLabel = ( ptGripPoints.length()-2 );																						//Stora-Edit		
	ptGriffpunktLabel = ptGripPoints[ nStelleGriffPunktLabel ];																					//Stora-Edit		
	ptVisSipVec = ptGripPoints[ nStelleGriffPunktLabel + 1 ];																					//Stora-Edit		
	Point3d ptOrg;
	vx=sip.vecX();
	// th version 3.07, use the graindirection if already set
	if (!sip.woodGrainDirection().bIsZeroLength())	
		vx = sip.woodGrainDirection();
	vz=sip.vecZ();
	ptOrg = sip.ptCen() - vx * U(200);
//	vx.vis(ptOrg, 1);
//	vy.vis(ptOrg, 3);
//	vz.vis(ptOrg, 150);
// 	set view directions
	dpThis.addViewDirection(-vz);			dpOpposite.addViewDirection(vz);
	dpTextSmalRef.addHideDirection(vz);	dpTextSmalRef.addHideDirection(-vz);
	dpTextSmalOp.addHideDirection(vz);		dpTextSmalOp.addHideDirection(-vz);
	dpText.addHideDirection(vz);				dpText.addHideDirection(-vz);
// add triggers
	String sTrigger[] = {T("|Change grain direction|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
	// grain direction 
	vy = vx.crossProduct(-vz);
	if ( _bOnRecalc &&  _kExecuteKey==sTrigger[0]) 												//Stora-Edit Recalc führt zu ungewuenschten Richtungsaenderungen
	{
		sip.setWoodGrainDirection(vy);
		vx = sip.woodGrainDirection();
		vy = vx.crossProduct(-vz);
	}
	if ( psChangeDirection == "Ja")  																												//Stora-Edit
	{ 																																				//Stora-Edit
		sip.setWoodGrainDirection(vy);																											//Stora-Edit
		vx = sip.woodGrainDirection();																											//Stora-Edit
		vy = vx.crossProduct(-vz);																												//Stora-Edit
		psChangeDirection.set("Nein");																											//Stora-Edit
	}																																				//Stora-Edit
	if ( psChangeDirection == "Ja (Uhrzeiger)" )																									//Stora-Edit
	{ 																																				//Stora-Edit
		sip.setWoodGrainDirection(-vy);																											//Stora-Edit
		vx = sip.woodGrainDirection();																											//Stora-Edit
		vy = vx.crossProduct(-vz);																												//Stora-Edit
		psChangeDirection.set("Nein");																											//Stora-Edit
	}													
	if ( psDeleteItself == "Ja" )																													//Stora-Edit
		eraseInstance();																															//Stora-Edit
// realignment	
// make sure the symbol appears completely inside the sip shape
	PlaneProfile pp = sip.envelopeBody().shadowProfile(Plane(sip.ptCen(),vz));//(sip.plEnvelope());	//Stora-Edit Realbody führt zu Problemen 
	PLine plRings[]=pp.allRings();
	PLine plMax;
	int bIsOp[] = pp.ringIsOpening();
	for(int i = 0;i <plRings.length();i++)
		if (!bIsOp[i] && plMax.area()<plRings[i].area())
			plMax = plRings[i];		
	pp = PlaneProfile(pp);
	PlaneProfile ppShrink = pp;
	ppShrink.shrink(nLL);
	pp.vis(2);
	plRings = ppShrink.allRings();
	if (plRings.length()<1)						// if no rings can be calculated retry with smaller offset
	{
		ppShrink = pp;
		ppShrink .shrink(nLL/5);
		plRings = ppShrink.allRings(); 
	}
	if (plRings.length()<1)						// if no rings can be calculated redo it to the entire shape (symbol might overlap with contour)
		plRings = pp.allRings(); 	
	int nIsOp[] = pp.ringIsOpening();
	if (pp.pointInProfile(_Pt0) == _kPointOutsideProfile && plRings.length()>0)
	{
		PLine plOuter;
		double dMin = U(20000);
		for (int i = 0; i < plRings.length(); i++)
		{
			Point3d ptClosest = plRings[i].closestPointTo(_Pt0);
			double dDist = Vector3d( ptClosest-_Pt0 ).length();
			if (dDist<dMin)
			{
				dMin = dDist;
				plOuter = plRings[i];	
			}	
		}
		_Pt0 = plOuter.closestPointTo(_Pt0);
		// snap to next pline
	}
// relocate
	_Pt0 = _Pt0 - vz * vz.dotProduct( _Pt0 - ( sip.ptCen() + vz * 0.5 * sip.realBody().lengthInDirection( vz ) ) );
	ptRefDisplay = _Pt0;
// the strings of finishing
	sFinish[0] = pstrSurfaceReference;
	sFinish[1] = pstrSurfaceOpposite;	
// group assignment via entity
	if (1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
	{
		Entity ent = sip; // assign your entity here
		Group grEnt[0];
		grEnt = ent.groups();
		for (int g = 0; g < grEnt.length(); g++)	
			grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),'T');// define the sublayer by using 'T', 'D' etc
	}
	//sip.setXAxisDirectionInXYPlane(vx);																											//Stora-Edit
	sip.setWoodGrainDirection(vx);																												//Stora-Edit
}										// end panel mode
//************************************************************************************************************************************************************************************	
//------------------------------------------------------------------------------------------------------------------SHOPDRAWINGMODE-----------------------------------------------------------------------------------------------------------------------
//************************************************************************************************************************************************************************************
if (nMode == 1)
{
// the view		
	ShopDrawView sdv;
	for (int i=0; i<_Entity.length(); i++)
	{
		if (_Entity[i].bIsKindOf(ShopDrawView()))
		{
			sdv = (ShopDrawView)_Entity[i];
			break;	
		}
	}
// check if it has a genbeam entity
	GenBeam gb;
// get view data		
	int bError = 0; 																	// 0 means FALSE = no error
	CoordSys ms2ps, ps2ms, csViewData;
	if ( !bError && !sdv.bIsValid() ) 
		bError = 1;
// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	ViewData vdFound;
	int nIndFound = ViewData().findDataForViewport( arViewData, sdv );			// find the viewData for my view
	if (!bError && nIndFound<0) 
		bError = 2; 																// no viewData found
	if (!bError)
	{
		vdFound = arViewData[nIndFound];

		ms2ps = vdFound.coordSys(); 												// transformation to view
// collect the entities of the view
		Entity entSdv[] = vdFound.showSetDefineEntities();
		for (int i=0;i<entSdv.length();i++)
		{
			if (entSdv[i].bIsKindOf(GenBeam()))
			{
				gb = (GenBeam)entSdv[i];
				break;	
			}
		}
	}
// return if GenBeam is invalid
	if (!gb.bIsValid())
	{
		reportMessage("\invalid Genbeam!");
		dp.color(nColor);
		dp.dimStyle("HSB klein");
		dp.draw(scriptName(),_Pt0,_XW ,_YW,0,3);
//		dp.draw(T("|Show Style|") + ": " + pstrShowStyleInShopDrawingMode,_Pt0+_YW*500,_XW ,_YW,0,0);
//		dp.draw(T("|Scale|")+ ": " + pdScale,_Pt0, _XW ,_YW,0,-3);	
		return;
	}	
// return if genBeam is not of type sip
	Sip sip = (Sip)gb;

	Vector3d vx,vy,vz;
	if ( !sip.bIsValid() )
	{
		reportMessage("\nNot a type of SIP");
		return;
	}
// grain direction 
	Map mapSipSub = (GenBeam ( sip )).subMap("SipProperties");
	vz = sip.vecZ();
	vx = sip.vecX();
	vy = sip.vecY();
	vx.transformBy(ms2ps);
	vy.transformBy(ms2ps);
	Point3d ptarGripPointsView[] = sdv.gripPoints();		
//	if ( (( ptarGripPointsView[0] - ptarGripPointsView[ 1 ] ) .Y()) > (( ptarGripPointsView[0] - ptarGripPointsView[ 1 ] ) .X()) )
//	double dSipLengthInX = sip.realBody().lengthInDirection(vx);
//	double dLinY = bdSDV.lengthInDirection(vy);
	if ( vx.isParallelTo( _XW)  == TRUE ) //dSipLengthInX > 2951)
		ptMode1 = ptarGripPointsView[3] - _XW * ( ptarGripPointsView[2] - ptarGripPointsView[ 0 ] ).X() -
		 _YW * (( ptarGripPointsView[2] - ptarGripPointsView[ 0 ] ).Y()/2) + _XW * 1500 *2+ _YW * 340;
	else
		ptMode1 = ptarGripPointsView[0] - _YW * ( ( ptarGripPointsView[0] - ptarGripPointsView[ 1 ] ) .Y() - 40 ) + _XW * 1500 *2 + _YW * 300;		// orginal
	Point3d ptMiddleShopDrawingView = ptarGripPointsView[0] - _XW * ( ( ptarGripPointsView[0] - ptarGripPointsView[ 1 ] ) .X());
//	ShopDrawView sdvNow = sdv;
//	CoordSys csSDV = sdvNow.coordSys();
//	csSDV.setToRotation ( 90, _ZW, ptRotateSip );
//	sdv.transformBy( csSDV );
	_Pt0 = mapSipSub.getPoint3d("PointZero");
	Point3d ptCenOld = mapSipSub.getPoint3d("CenterPoint");
	ptTxtOpSmal = mapSipSub.getPoint3d("TxtOpSmal");
	ptTxtRefSmal = mapSipSub.getPoint3d("TxtRefSmal");
	Vector3d vecUnterschied = _Pt0 - ptCenOld;
	double dUnterschied = vecUnterschied.length();
	Point3d ptCenNew = sip.ptCen();
	ptTxtOpSmal.transformBy( ms2ps );
	ptTxtRefSmal.transformBy( ms2ps );
	ptTxtOpSmal = ptTxtOpSmal + vx * 150;
	ptTxtRefSmal = ptTxtRefSmal + vx * 150;
	ptCenNew.transformBy( vecUnterschied );
	ptCenNew.transformBy( ms2ps );
	_Pt0 = ptCenNew; 
	String strProjektName = mapSipSub.getString( "ProjektName" );
	pstrShowStyleInShopDrawingMode.set( mapSipSub.getString( "ShowInShopDrawing" ) );
	nColor = mapSipSub.getInt( "Color" );
	dpThis.color(nColor);
	dpOpposite.color(nColor);
	{
		sFinish[0] = mapSipSub.getString( "SurfaceReference" );
		sFinish[1] = mapSipSub.getString( "SurfaceOpposite" );
	}
// the inverse transformation
	ps2ms = ms2ps;
	ps2ms.invert();
	dpTextSmalOp.dimStyle("HSB klein");
	dpTextSmalRef.textHeight(150);
	dpTextSmalOp.textHeight(150);
	dpThis.textHeight(150);
	if ( ps2ms.vecZ().isCodirectionalTo(vz) )
		sFinish.swap(0,1);
	strStyle = mapSipSub.getString( "SipStyle");
	if ( pstrShowStyleInShopDrawingMode == "Ja" )
		dpThis.draw( strStyle, ptMode1, -vy, vx, 1, 0, 0 );																						//Stora-Edit
	if ( sFinish[0] != "" || sFinish[1] != "")
	{
		if ( vx.isParallelTo( _XW ) == TRUE )
			dpThis.draw( sFinish[0]+" ("+sFinish[1]+")",ptMode1 + vy * pdScale * nLL, -vx, -vy, 1, 0, 0);										//Stora-Edit
		else
		{ 	
			if ( vx.isParallelTo( _YW ) == TRUE )
				dpThis.draw( sFinish[0]+" ("+sFinish[1]+")",ptMode1 - vx * pdScale * nLL, -vy, vx, 1, 0, 0);										//Stora-Edit
			else
			{
//				dpTextSmalRef.draw(sFinish[0]+" ("+sFinish[1]+")", ptTxtRefSmal - vx * pdScale * nLLSmal, +vy, vx, 1, 0, 0);					//Stora-Edit
				dpTextSmalOp.draw(sFinish[1]+" ("+sFinish[0]+")", ptTxtOpSmal - vx * pdScale * nLLSmal , -vy, vx, 1, 0, 0);					//Stora-Edit
	}	}	}						
	String sLoadingSide = mapSipSub.getString( "LoadingSide");	
	if( sLoadingSide != "")
	{
		String sLoadingSideOpposite, sLoadingSideReference;
		if ( sLoadingSide == "Referenzseite")	{	sLoadingSideOpposite = "Oben";	sLoadingSideReference = "Unten";	}
		else	{	if ( sLoadingSide == "Gegenseite")	{	sLoadingSideOpposite = "Unten";	sLoadingSideReference = "Oben";	}
					else	{	if ( sLoadingSide == "Egal" )	{	sLoadingSideOpposite = "Egal";	sLoadingSideReference = "Egal";	}	}	}
		if ( vx.isParallelTo( _XW ) == TRUE )
			dpThis.draw("Ansicht bei Verladung: " + sLoadingSideOpposite, ptMode1  + vy * pdScale * nLL*2, -vx, -vy, 1, 0, 0 );					//Stora-Edit
		else
		{
			if ( vx.isParallelTo( _YW ) == TRUE )
				dpThis.draw("Ansicht bei Verladung: " + sLoadingSideOpposite, ptMode1  - vx * pdScale * nLL*2, -vy, vx, 1, 0, 0 );				//Stora-Edit
			else
			{
//				dpTextSmalRef.draw("Verladung: " + sLoadingSideReference, ptTxtRefSmal - vx * pdScale * nLLSmal*2, +vy, vx, 1, 0, 0);			//Stora-Edit
				dpTextSmalOp.draw("Verladung: " + sLoadingSideOpposite, ptTxtOpSmal - vx * pdScale * nLLSmal*2, -vy, vx, 1, 0, 0);				//Stora-Edit
	}	}	}
	pstrProjektName.set( mapSipSub.getString( "ProjektName" ) );
	if ( pstrProjektName == "" || pstrProjektName == "keinProjektName" )
		pstrProjektName.set( "keinProjektName" );																								//Stora-Edit
	if ( nColor == U(0) )
		dp.color(1);
	PLine pl(vz);																																	//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( vx * .5 * nLinienLaenge + - vy * nLinienLaenge / 5 ) );													//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( vx * nLinienLaenge ) );																					//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( -vx * nLinienLaenge ) );																					//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( -vx * .5 * nLinienLaenge + vy * nLinienLaenge / 5 ) );													//Stora-Edit
	dp.draw(pl);
	if ( pstrShowProjektNameInShopDrawingMode == "Ja" )
		dpOpposite.draw( pstrProjektName , _Pt0  - vx *pdScale*220 , -vy , vx , 0,0,0);	
}
// 	end if showpdraw mode
//***********************************************************************************************************************************************************************************	
//------------------------------------------------------------------------------------------------------------------------PANELMODE------------------------------------------------------------------------------------------------------------------------------
//***********************************************************************************************************************************************************************************
if ( nMode == 0)
{
// Suchen von inkorrekten Bauteilkanten (kleiner als 1 oder 5mm und aufeinanderfolgende parallele Seitenflächen)
	String strFehler;																																//Stora-Edit
	SipEdge seSipNow[] = sip.sipEdges();																										//Stora-Edit
	int nAnzahlSipEdges = seSipNow.length();																									//Stora-Edit
	PLine plSipOpenings[] = sip.plOpenings();																									//Stora-Edit
	int nAnzahlSipOpenings = plSipOpenings.length();																							//Stora-Edit
	if ( nAnzahlSipOpenings != 0 )																													//Stora-Edit
		for ( int i=0; i < nAnzahlSipOpenings; i++)																								//Stora-Edit
			nAnzahlSipEdges = nAnzahlSipEdges - plSipOpenings[i].vertexPoints(1).length();													//Stora-Edit
//	reportMessage("\nAnzahl Edges: " +nAnzahlSipEdges);																						//Stora-Edit
	for ( int i=0; i < nAnzahlSipEdges; i++ )																										//Stora-Edit
	{																																				//Stora-Edit
		Vector3d vecNow = ( seSipNow[i].ptStart() - seSipNow[i].ptEnd() );																		//Stora-Edit
		double dSELength = vecNow.length();																									//Stora-Edit
/*		if ( dSELength < 1 )																														//Stora-Edit
		{																																			//Stora-Edit
			reportNotice("\n\n\n\n\nAchtung! Bauteil " + sip.label() + " hat eine Bauteilkante die kuerzer als 1mm ist!!!!!!!");					//Stora-Edit
			strFehler = "InkorrekteSeite";																											//Stora-Edit
			nColor = 6;																																//Stora-Edit
		}																																			//Stora-Edit
		else 																																		//Stora-Edit
		{
			if ( dSELength < U(5) )																													//Stora-Edit						
			{																																		//Stora-Edit
				reportNotice("\n\n\n\n\nAchtung! Bauteil " + sip.label() + " hat eine Bauteilkante die kuerzer als 5mm ist!!!!!!!");					//Stora-Edit
				strFehler = "kurzeSeite";																											//Stora-Edit
				nColor = 2;																															//Stora-Edit	
			}
		}																																			//Stora-Edit
*/	}																																				//Stora-Edit
	int nAnzahlPoints = ( PLine ( sip.plEnvelope() ) ).vertexPoints(1).length();																	//Stora-Edit
//	reportMessage("\nAnzahl on PLine "+nAnzahlPoints);																						//Stora-Edit
/*	if ( nAnzahlPoints != nAnzahlSipEdges && nAnzahlSipEdges != U(0))																		//Stora-Edit
	{																																				//Stora-Edit
		reportNotice("\n\n\n\n\nAchtung! Bauteil " + sip.label() 																					//Stora-Edit
		+ " hat zwei aufeinanderfolgende Bauteilkanten die sich gegenseitig verlaengern!!!!!!!");												//Stora-Edit
		strFehler = "ParalleleSeiten";																												//Stora-Edit
		nColor = 4;																																	//Stora-Edit
	}
*/																																					//Stora-Edit
// draw the symbol	 // Ueberpruefung ob die Maximalbreite von 2950mm eingehalten wird.
	strPureSipStyle = sip.style();
	if ( strPureSipStyle.left(1) == "_" &&  sip.realBody().lengthInDirection(vx) > U(2950) )														//Stora-Edit
	{																																				//Stora-Edit
			reportNotice("\n\n\n\n\nAchtung! Wand-Bauteil " + sip.label() + " ist breiter als 2950mm!!!!!!!");									//Stora-Edit
			strFehler = "SeiteGroeszer2950";																										//Stora-Edit
			nColor = 3;																																//Stora-Edit
	}																																				//Stora-Edit
	else																																			//Stora-Edit
		if ( strPureSipStyle.left(1) != "_" && sip.realBody().lengthInDirection(vy) > 2950 )														//Stora-Edit
		{
			reportNotice("\n\n\n\n\nAchtung! Decken-Bauteil " + sip.label() + " ist breiter als 2950mm!!!!!!!");									//Stora-Edit
			strFehler = "SeiteGroeszer2950";																										//Stora-Edit
			nColor = 3;																																//Stora-Edit
		}
	if ( strFehler == "" )																															//Stora-Edit
	{
		nColor = 0;																																	//Stora-Edit
		dp.color( 1 );					// kein Fehler, das Symbol wird rot gefaerbt																//Stora-Edit
	}
	else
		dp.color( nColor );																															//Stora-Edit
	dpThis.color( nColor );																															//Stora-Edit
	dpOpposite.color( nColor );	
	Vector3d vecProjektName = ( ptGriffpunktLabel - ptVisSipVec ) * -1 ;																			//Stora-Edit
	vecProjektName.normalize();																													//Stora-Edit
	vecProjektName.vis( ptGriffpunktLabel , 5 );																									//Stora-Edit
	Point3d ptEfPText = _Pt0  - vx * 220*pdScale;																								//Stora-Edit
	ptGriffpunktLabel.vis(12);																														//Stora-Edit
	ptEfPText.vis(14);																																//Stora-Edit
	double dSipLengthInX = sip.realBody().lengthInDirection(vx);
	double dSipLengthInY = sip.realBody().lengthInDirection(vy);
	double dSipLengthInZ = sip.realBody().lengthInDirection(vz);
	ptTxtOp = sip.ptCen() - vx * ( dSipLengthInX / 2 ) - vx * 80 +  vy * ( dSipLengthInY / 2 );														//Stora-Edit
	ptTxt = sip.ptCen() - vx * ( dSipLengthInX / 2) - vx * 80 -  vy * ( dSipLengthInY / 2 );															//Stora-Edit
	ptTxtOpSmal = sip.ptCen() + vz * ( dSipLengthInZ / 2 ) - vx * ( dSipLengthInX / 2) + vx * 150 +  vy * ( dSipLengthInY / 2 ) - vy * U(20);			//Stora-Edit
	ptTxtRefSmal = sip.ptCen() - vz * ( dSipLengthInZ / 2 ) - vx * ( dSipLengthInX / 2) + vx * 150 -  vy * ( dSipLengthInY / 2 ) + vy * U(20);			//Stora-Edit
	vy.normalize();
	vx.normalize();
// draw the style	
	strStyle = sip.material();																														//Stora-Edit
	if ( strStyle == "" )																																//Stora-Edit
		strStyle = sip.style();																														//Stora-Edit
	if ( pstrShowStyleInModelSpace  == "Ja" &&  pstrShowTextInModelSpace == "Ja")
	{
		dpOpposite.draw( strStyle, ptTxtOp, -vy, vx, 1, 0, 0);																						//Stora-Edit
		dpThis.draw( strStyle, ptTxt, +vy, vx, 1, 0, 0);																							//Stora-Edit
		dpTextSmalOp.draw( strStyle, ptTxtOpSmal, -vy, vx, 1, 0, 0);
		dpTextSmalRef.draw( strStyle, ptTxtRefSmal, +vy, vx, 1, 0, 0);
	}
	if (pstrSurfaceReference != "" && pstrShowTextInModelSpace != "Nein" || pstrSurfaceOpposite!= "" && pstrShowTextInModelSpace != "Nein")
	{
		if (pstrSurfaceReference == "VI" && pstrSurfaceOpposite == "VI")		{	sFinish[0] = "VI";	sFinish[1] = "VI";	}
		if (pstrSurfaceReference == "NVI" && pstrSurfaceOpposite == "VI")		{	sFinish[0] = "NVI";	sFinish[1] = "VI";	}
		if (pstrSurfaceReference == "VI" && pstrSurfaceOpposite == "NVI")		{	sFinish[0] = "VI";	sFinish[1] = "NVI";	}
		if (pstrSurfaceReference == "NVI" && pstrSurfaceOpposite == "NVI")	{	sFinish[0] = "NVI";	sFinish[1] = "NVI";	}		
		dpOpposite.draw(sFinish[1]+" ("+sFinish[0]+")",ptTxtOp - vx * pdScale * nLL , -vy, vx, 1, 0, 0);											//Stora-Edit
		dpThis.draw(sFinish[0]+" ("+sFinish[1]+")",ptTxt - vx * pdScale * nLL , +vy, vx, 1, 0, 0);												//Stora-Edit
		dpTextSmalRef.draw(sFinish[0]+" ("+sFinish[1]+")", ptTxtRefSmal - vx * pdScale * nLLSmal , +vy, vx, 1, 0, 0);						//Stora-Edit
		dpTextSmalOp.draw(sFinish[1]+" ("+sFinish[0]+")", ptTxtOpSmal - vx * pdScale * nLLSmal , -vy, vx, 1, 0, 0);							//Stora-Edit
	}
	if( pstrLoadingSide != ""  && pstrShowTextInModelSpace != "Nein" )
	{	
		String sLoadingSideOpposite, sLoadingSideReference;
		if ( pstrLoadingSide == "Referenzseite")	{	sLoadingSideOpposite = "Oben";	sLoadingSideReference = "Unten";	}
		else	{	if ( pstrLoadingSide == "Gegenseite")	{	sLoadingSideOpposite = "Unten";	sLoadingSideReference = "Oben";	}
			else	{	if ( pstrLoadingSide == "Egal" )	{	sLoadingSideOpposite = "Egal";	sLoadingSideReference = "Egal";	}	}	}
		dpOpposite.draw("Ansicht=Verladung: "+ sLoadingSideOpposite, ptTxtOp - vx * pdScale * nLL*2, -vy, vx, 1, 0, 0);					//Stora-Edit
		dpThis.draw("Ansicht=Verladung: "+ sLoadingSideReference, ptTxt - vx * pdScale * nLL*2, +vy, vx, 1, 0, 0);							//Stora-Edit
		dpTextSmalRef.draw("Verladung: " + sLoadingSideReference, ptTxtRefSmal - vx * pdScale * nLLSmal*2, +vy, vx, 1, 0, 0);				//Stora-Edit
		dpTextSmalOp.draw("Verladung: " + sLoadingSideOpposite, ptTxtOpSmal - vx * pdScale * nLLSmal*2, -vy, vx, 1, 0, 0);					//Stora-Edit
	}
	PLine pl(vz);																																	//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( vx * .5 * nLinienLaenge - vy * nLinienLaenge / 5 ) );													//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( vx * nLinienLaenge ) );																					//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( -vx * nLinienLaenge ) );																					//Stora-Edit
		pl.addVertex( _Pt0 + pdScale * ( -vx * .5 * nLinienLaenge + vy * nLinienLaenge / 5 ) );													//Stora-Edit
	dp.draw(pl);																																	//Stora-Edit
	dpOpposite.draw( pstrProjektName, ptEfPText, - vy, vx, 0, 0, 0);																				//Stora-Edit
	dpThis.draw( pstrProjektName, ptEfPText, + vy, vx, 0, 0, 0);																					//Stora-Edit
	dpText.draw( pstrProjektName, ptEfPText - vx*100, vy, vx, 0, 0, 2);
}
vx.vis(sip.ptCen(), 1);																																//Stora-Edit
vy.vis(sip.ptCen(), 3);																																//Stora-Edit
vz.vis(sip.ptCen(), 150);																															//Stora-Edit

// Schreiben der Daten ins Submap
if ( nMode == 0)
{	
	GenBeam gbSip = sip;																														//Stora-Edit
	Map mapSubProperties = gbSip.subMap("SipProperties");																					//Stora-Edit
//		mapSubProperties.setInt("SipMode", nMode );																							//Stora-Edit
//		mapSubProperties.setString("ProjektName", pstrProjektName );
		mapSubProperties.setString("SipStyle", strStyle );
		mapSubProperties.setString("PureSipStyle", strPureSipStyle );																			//Stora-Edit
		mapSubProperties.setString( "ShowInShopDrawing", pstrShowStyleInShopDrawingMode );
//		mapSubProperties.setString("SipSurface", sFinish[0]+" ("+sFinish[1]+")");																//Stora-Edit
//		mapSubProperties.setString("SipLoadingSide", sLoadingSide);																			//Stora-Edit
		mapSubProperties.setPoint3d("PointZero", _Pt0);
		mapSubProperties.setPoint3d("CenterPoint", sip.ptCen());
		mapSubProperties.setPoint3d("TxtOpSmal", ptTxtOpSmal);
		mapSubProperties.setPoint3d("TxtRefSmal", ptTxtRefSmal);
		mapSubProperties.setVector3d("SipVectorX", vx);																						//Stora-Edit
		mapSubProperties.setVector3d("SipVectorY", vy);																						//Stora-Edit
		mapSubProperties.setVector3d("SipVectorZ", vz);																						//Stora-Edit
		mapSubProperties.setInt( "Color", nColor );
	gbSip.setSubMap("SipProperties", mapSubProperties);																						//Stora-Edit
}





#End
#BeginThumbnail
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
4>,L21D@\&G/:1,JEAGZXI#N?_]D!
`

#End
