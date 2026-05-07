#Version 8
#BeginDescription





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// When this tsl is part of the block that defines a layout for a shopdrawing, and it is attached to one or more 
/// View placeholders, it will modify the orientation of these view placeholders to be aligned with the grid in the drawing.
/// </summary>

/// <insert Lang=en>
/// This tsl needs to be attached to one or more View placeholders in a block for a shop draw layout.
/// </insert>

/// <remark Lang=en>
/// * If there is no grid in the drawing, this is a do nothing tsl.
/// </remark>

/// <version  value="1.0" date="1nov10" author="kr">initial version</version>
/// <version  value="1.1" date="12jan11" author="kr">bugfix for beam vecX aligned with view Y or view Z</version>
/// <version  value="1.2" date="23feb11" author="kr">from now on the orientation of the view is taken into account.
///    If needed, the view can be rotated 180 or 90 degrees (or any other angle).</version>
/// <version  value="1.3" date="24feb11" author="kr">Correct orientation of sloped views</version>


Unit(1,"mm");
int bInDebug = FALSE;

//Insert
if( _bOnInsert ){
	PrEntity ssE(T("|Select a set of shopdraw views|"), ShopDrawView());
	if (ssE.go()) {
		_Entity = ssE.set();
	}
	_Pt0 = getPoint();
	return;
}

if( _Entity.length() == 0 ){ eraseInstance(); return;}

String strChangeEntity = T("|Add additional shopdraw view|");
addRecalcTrigger(_kContext, strChangeEntity );
if (_bOnRecalc && _kExecuteKey==strChangeEntity) {
	_Entity.append(getEntity());
}

if (bInDebug)
	reportMessage("\nTsl execution: " +scriptName() + ": " + _kExecuteKey + " - " + _bOnGenerateShopDrawing );

addRecalcTrigger(_kShopDrawEvent, _kShopDrawViewDataShowSet );
if (_bOnGenerateShopDrawing && _kExecuteKey==_kShopDrawViewDataShowSet ) 
{
	// for debugging export map
	if (bInDebug)
		_Map.writeToDxxFile(_kPathDwg+"\\"+scriptName() + "-" + _kShopDrawViewDataShowSet +"_Pre.dxx",FALSE);

	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,2); // 2 means verbose
	
	// loop over all the entities. Each of them should be a ShopDrawView.
	for (int indexEnt = 0; indexEnt<_Entity.length(); indexEnt++) {

		ShopDrawView sdv = (ShopDrawView)_Entity[indexEnt];
		if (!sdv.bIsValid())
			continue;
			
		int nIndFound = ViewData().findDataForViewport(arViewData, sdv);// find the viewData for my view
		if (nIndFound<0) {
			reportMessage("\nError in "+scriptName()+": entity attached is not a ShopDrawView.");
			continue;
		}
		
		Entity entDefine;
		ViewData vwData = arViewData[nIndFound]; // my entView its viewdata is found at index nIndFound
		Entity ents[] = vwData.showSetDefineEntities();
		if (ents.length()==1) // in case there is only one entity
			entDefine = ents[0];
		CoordSys csMs2Ps = vwData.coordSys();
		CoordSys csPs2Ms = csMs2Ps;
		csPs2Ms.invert();
		
		if (!entDefine.bIsValid()) {
			reportMessage("\nError in "+scriptName()+": no define set entity found.");
			continue;
		}
		GenBeam gbm = (GenBeam)entDefine;
		if (!gbm.bIsValid()) {
			reportMessage("\nError in "+scriptName()+": define set entity is not a genbeam.");
			continue;
		}
		
		// KR: version 1.2: use the coordSysPS instead of world coordsys as reference
		CoordSys csVwDataPs = vwData.coordSysPS();
		//Vector3d vecXW = _XW;
		//Vector3d vecYW = _YW;
		//Vector3d vecZW = _ZW;
		Vector3d vecXW = csVwDataPs.vecX();
		Vector3d vecYW = csVwDataPs.vecY();
		Vector3d vecZW = csVwDataPs.vecZ();
		Point3d ptW = vwData.ptCenPS();
		
		// transform from PS to model
		// these are the vectors that are currently in action, if nothing is changed
		vecXW.transformBy(csPs2Ms);
		vecYW.transformBy(csPs2Ms);
		vecZW.transformBy(csPs2Ms);
		ptW.transformBy(csPs2Ms);
		
		
		CoordSys csBm = gbm.coordSys();
		Grid grd = gbm.grid();
		if (!grd.bIsValid())
			continue;
		CoordSys csBO = grd.flipAxisToOptimalGridOrientation(csBm);
		
		// decide how view is aligned with beam
		int bViewXisAl = (vecXW.isParallelTo(csBm.vecX()) || vecXW.isParallelTo(csBm.vecY()) || vecXW.isParallelTo(csBm.vecZ()));
		int bViewYisAl = (vecYW.isParallelTo(csBm.vecX()) || vecYW.isParallelTo(csBm.vecY()) || vecYW.isParallelTo(csBm.vecZ()));
		int bViewZisAl = (vecZW.isParallelTo(csBm.vecX()) || vecZW.isParallelTo(csBm.vecY()) || vecZW.isParallelTo(csBm.vecZ()));
		int bViewIsAlignedWithBeam = bViewXisAl && bViewYisAl && bViewZisAl;

		if (bInDebug) {
			reportMessage("\ncsBm: "+csBm);
			reportMessage("\ncsBO: "+csBO);
			CoordSys cvViewL(ptW,vecXW,vecYW,vecZW);
			reportMessage("\ncvViewL: "+cvViewL);
			
			reportMessage("\nbViewXisAl: "+bViewXisAl );
			reportMessage("\nbViewYisAl: "+bViewYisAl );
			reportMessage("\nbViewZisAl: "+bViewZisAl );
		}
		
		if (bViewIsAlignedWithBeam) {
		
			// check if the beam xas is along view x axis
			Vector3d vecXBmView = csBm.vecX();
			if (vecXW.isParallelTo(csBm.vecX())) {
				if (vecXW.isCodirectionalTo(csBm.vecX()))
					vecXW = csBO.vecX(); // instead of taking csBm.vecX() take csBO.vecX
				else
					vecXW = -csBO.vecX(); 
			}
			else if (vecXW.isParallelTo(csBm.vecY())) {
				if (vecXW.isCodirectionalTo(csBm.vecY()))
					vecXW = csBO.vecY();
				else
					vecXW = -csBO.vecY(); 
			}
			else if (vecXW.isParallelTo(csBm.vecZ())) {
				if (vecXW.isCodirectionalTo(csBm.vecZ()))
					vecXW = csBO.vecZ(); 
				else
					vecXW = -csBO.vecZ(); 
			}
			if (vecZW.isParallelTo(csBm.vecX())) {
				if (vecZW.isCodirectionalTo(csBm.vecX()))
					vecZW = csBO.vecX(); // instead of taking csBm.vecX() take csBO.vecX
				else
					vecZW = -csBO.vecX(); 
			}
			else if (vecZW.isParallelTo(csBm.vecY())) {
				if (vecZW.isCodirectionalTo(csBm.vecY()))
					vecZW = csBO.vecY(); // instead of taking csBm.vecY() take csBO.vecY
				else
					vecZW = -csBO.vecY(); 
			}
			else if (vecZW.isParallelTo(csBm.vecZ())) {
				if (vecZW.isCodirectionalTo(csBm.vecZ()))
					vecZW = csBO.vecZ(); // instead of taking csBm.vecZ() take csBO.vecZ
				else
					vecZW = -csBO.vecZ(); 
			}
	
			vecYW = vecZW.crossProduct(vecXW);
		}
		else // bViewIsAlignedWithBeam is FALSE
		{ 
			// take new x axis, and keep y axis of view
			CoordSys cvViewO(ptW,vecXW,vecYW,vecZW);
			CoordSys csViewN = grd.flipAxisToOptimalGridOrientation(cvViewO);
			vecXW = csViewN.vecX();
			vecZW = vecXW.crossProduct(vecYW);
		}
		
		
		vecXW.normalize();
		vecYW.normalize();
		vecZW.normalize();

		if (bInDebug) {
			CoordSys cvViewL(ptW,vecXW,vecYW,vecZW);
			reportMessage("\ncvViewP: "+cvViewL);
		}

		// Compose map for view to adjust the coordSys set for the view
		Map mpViewData;
		
		// add view identification
		String strViewHandle = sdv.handle();
		mpViewData.setString("ViewHandle",strViewHandle);
		
		// add a modified orientation of the view window
		mpViewData.setVector3d("vecXW",vecXW);
		mpViewData.setVector3d("vecYW",vecYW);
		mpViewData.setVector3d("vecZW",vecZW);
		// add a modified location of the view window
		//Point3d ptW = gbm.ptCenSolid();
		mpViewData.setPoint3d("ptOrgW",ptW);
		
		// add a pline to the database to visualize where the view should be looking at
		//PLine pl(ptW+U(200)*vecYW, ptW, ptW+U(400)*vecXW);
		//EntPLine entPLine;
		//entPLine.dbCreate(pl);
		//entPLine.setColor(4);
			
		// now add ViewData[]\\ViewData to _Map
		// append a map to _Map for each ShopDrawView
		String strViewData = "ViewData";
		_Map.appendMap(_kShopDrawViewDataShowSet + "\\" + strViewData + "[]" + "\\" + strViewData, 
			mpViewData); // add to _Map with special key

	}
	
	// for debugging export map
	if (bInDebug)
		_Map.writeToDxxFile(_kPathDwg+"\\"+scriptName() + "-" + _kShopDrawViewDataShowSet +"_Post.dxx",FALSE);
}

// do not draw anything during shopdraw generation
if (_bOnGenerateShopDrawing==TRUE) { 
	return;
}

// display in normal block mode
Display dp(-1);
dp.textHeight(U(100));
dp.draw(scriptName(), _Pt0, _XU, _YU, 1.2,1.2,_kDevice );




#End
#BeginThumbnail





#End
