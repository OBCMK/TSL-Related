#Version 7
#BeginDescription
DE erzeugt Bemassungen im Layout
EN creates dimlines in paperspace
Version 1.18   01.10.2007   th@hsbCAD.de
DE  St‰be die nicht in Zone 0 liegen werden nun auch in der L‰nge vermaﬂt
EN Beams which are not in zone 0 are dimensioned in length
Version 1.17   16.07.2007   th@hsbCAD.de
DE  Zone 0 als Plattenzone erg‰nzt
   St‰be in Plattenzonen kˆnnen vermaﬂt werden
   HINWEIS: f¸r Instanzen, welche mit ‰lteren Versionen dieses TSL's eingef¸gt
   wurden muﬂ die Eigenschaft 'ZONE' angepaﬂt werden
EN   zone 0 added to sheeting zones
   beams in sheeting zones can be dimenioned
   NOTE: the property 'zone' must be adjusted for instances of this tsl
   which have been inserted with a previous release
Version 1.16   09.07.2007   th@hsbCAD.de
DE neues Bemassungsobjekt '÷ffnung' erg‰nzt
EN new dimension object 'opening' added
Version 1.15   05.02.2007   th@hsbCAD.de
DE  bugFix Referenzpunkte
EN  bugFix reference points
Version 1.14   10.01.2007   th@hsbCAD.de
DE neuer Objekttyp zur Blockbohlenvermaﬂung erg‰nzt
   - es werden alle Standardblockverk‰mmungen in der horizontalen Maﬂkette
     zentrisch vermaﬂt
   - Bohlen werden nun auch horizontal bemaﬂt
   - ÷ffnungsgrˆﬂen werden optional angezeigt
   - automatische Bemassungsskalierung erg‰nzt
   - neue Option zur Darstellung der Anschluﬂw‰nde
EN   new object type for log dimensioning
   - all hsbCAD standard notches will be detected and dimensioned on the
     center of the tool
   - logs will now also be dimensioned on the horizontal dimline
   - optional display of opening sizes
   - automated dimensioning scaling added
   - new option for connecting walls
Version 1.10   22.02.2006   th@hsbCAD.de
   - Leserichtung der Bemassungsketten verbessert
Version 1.9   10.02.2006   th@hsbCAD.de
   - neue Option um alle Bemassungspunkte (insbesondere bei Platten) zu bemassen
Version 1.8   04.11.2005   th@hsbCAD.de
   - die Anzeige der Maﬂketten erfordert mindestens einen Bemassungspunkt in
     der gew‰hlten Zone
   - die Maﬂkette wird immer auf Layer 0 gezeichnet
Version 1.7   04.07.2005   th@hsbCAD.de
   - Berechnung der Referenz- und Maﬂpunkte erweitert
Version 1.6   21.06.2005   th@hsbCAD.de
   - TSL-Bemassungen werden nur bei vorhandenen TSL's angezeigt
   - Exrtrempunkte werden korrekt bemaﬂt
Version 1.5   31.05.2005   th@hsbCAD.de
   - bugFix: Lesbarkeit bei gespiegelten Ansichtsfenstern
   - neue Option 'Maﬂketten' ermˆglicht die Darstellung einer Objekt- und/oder
     Gesamtmaﬂkette
   - die Option 'Ausschluﬂfarbe' wirkt sich nun auch auf die Referenzzone aus
Version 1.4   30.05.2005   th@hsbCAD.de
   - Filtergrenzen und Ausschluﬂfarbe erg‰nzt
   - Bemassungsalgorhytmus f¸r die Bemassungsseiten 'links, rechts und
     beide' ge‰ndert
Version 1.3   24.05.2005   th@hsbCAD.de
   - 'TSL-Filter' bugFix
Version 1.2   24.05.2005   th@hsbCAD.de
   - 'TSL'-Bemassungen erhalten als Beschriftung den Namen des TSL's, wenn kein
     Alias eingegeben wurde
Version 1.1   24.05.2005   th@hsbCAD.de
   - vertikale und horizontale Maﬂketten kˆnnen einzelnd dargestellt werden
   - Rahmen ist Referenzzone f¸r Plattenzonen
   - Option 'TSL' interpretiert jetzt beliebig viele Punkte des gefilterten TSL's
     Die Punkte des gefilterten TSLs m¸ssen im Map des TSL's mit der Syntax
     'ptExtraDim<n>'
     gespeichert werden (n ist der fortlaufende Z‰hler beginnend bei 0)
Version 1.0   24.05.2005   th@hsbCAD.de

















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 18
#KeyWords elements; dimensioning; layout
#BeginContents
// // ########################################################################
// Script			:  hsbCAD Layout-Bemassung
// Description	: creates dimlines in paperspace
// Author		: th@hsbCAD.de
// Date			: 24.05.2005
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 10.01.07	th@hsbCAD.de	log dims added
// 10.01.07	th@hsbCAD.de	opening size added
// 10.01.07	th@hsbCAD.de	automatic scaling added
// 10.01.07	th@hsbCAD.de	connecting walls added
// 05.02.07	th@hsbCAD.de	bugfix reference points
// #########################################################################




//basics and props
	Unit(1,"mm"); // script uses mm
	String sArNY[] = { T("No"), T("Yes")};	
	
	String sArDimObj[] = {T("Beams"), T("Sheets"), T("TSL"), T("Logs"), T("|Openings|")};
	PropString sDimObj(5, sArDimObj, T("objects to dim"));
	PropString sTSLName(9, "", T("TSL Name"));	
	PropString sShowOpSize(11, sArNY, T("Show size of openings"));	
	PropString sShowConnectingElements(12, sArNY, T("Show connecting elements"));
	
	String sArDimDir[] = {T("horizontal"), T("vertical"), T("Both")};
	PropString sDimDir(1,sArDimDir, T("Alignment"));

	String sArChains[] = {T("Object"), T("Extremes"), T("Both")};
	PropString sChains(10,sArChains, T("Dimlines"));
	int nChain = sArChains.find(sChains,0);
	
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(2,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(3,sArDisplayMode,T("Display mode") + " " + T("Chain"));	

	int nArDimType[] = {_kLeft, _kRight, _kLeftAndRight, _kCenter,4};
	String sArDimType[] = {T("Left"), T("Right"), T("Left & Right"), T("Center"), T("All")};
	PropString sDimType(8,sArDimType,T("collect dimpoints"));	

	String sArDimDirX[] = {T("left to right"), T("right to left")};
	PropString sDimDirX(6,sArDimDirX,T("order X-direction"));	
	String sArDimDirY[] = {T("bottom to top"), T("top to bottom")};
	PropString sDimDirY(7,sArDimDirY,T("order Y-direction"));	
			

	
	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZn(1,nArZn, T("Zone"),4);

	PropDouble dLowerMarginY(0,U(0),T("filter lower margin"));
	PropDouble dUpperMarginY(1,U(0),T("filter upper margin"));
	PropDouble dLowerMarginX(2,U(0),T("filter left margin"));
	PropDouble dUpperMarginX(3,U(0),T("filter right margin"));
	
	PropInt nExcludeColor(2,-2,T("Exclude entities with color (-2 = none)"));
	if (nExcludeColor< -2 || nExcludeColor> 255) nExcludeColor.set(-2); 
			
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));
	PropString sDescAlias(4,"",T("Description Alias"));
	PropInt nColor (0,171,T("Color"));

	
	String sNotchTypes[] = {"HSB_EWALLINTERSECTIONSTANDARD", "HSB_EWALLINTERSECTIONSTONEMILLNOTCH","HSB_EWALLINTERSECTIONLOGDOVE", "HSB_EWALLINTERSECTIONDIAGONAL","HSB_EWALLINTERSECTIONSADDLENOTCH"};	
	
	if (_bOnInsert) {
		_Pt0 = getPoint(T("insertion point")); // select point
		Viewport vp = getViewport(T("Select a viewport")); // select viewport
  		_Viewport.append(vp);
		showDialog();
  		return;
	}	


// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);





// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();	
	setDependencyOnEntity(el);

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

vx.vis(_Pt0,1);

// modelspace vars
	Point3d pt0ms = _Pt0;
	pt0ms.transformBy(ps2ms);

pt0ms.vis(3);
// some ints
	int nDimDirX = 1;
	if (sArDimDirX[1] == sDimDirX)
			nDimDirX = -1;
	int nDimDirY = 1;
	if (sArDimDirY[1] == sDimDirY)
			nDimDirY = -1;

	int nDimObj = sArDimObj.find(sDimObj);
	int nDimType = nArDimType[sArDimType.find(sDimType)];
			
	int nDispDelta = _kDimNone, nDispChain = _kDimNone;
	if (sDisplayModeDelta == sArDisplayMode[0])	
		nDispDelta = _kDimPar;
	else if (sDisplayModeDelta == sArDisplayMode[1])	
		nDispDelta = _kDimPerp;
	if (sDisplayModeChain == sArDisplayMode[0])	
		nDispChain = _kDimPar;
	else if (sDisplayModeChain == sArDisplayMode[1])	
		nDispChain = _kDimPerp;	



		
		
		
// Display
	Display dp(nColor);
	double dScale = ps2ms.scale();
	dp.dimStyle(sDimStyle,dScale);	
 	
		
// collect objects
	Beam bm[0], bmDimX[0], bmDimY[0], bmDimS[0];
	Sheet sh[0];
	Opening op[0];

	bm = el.beam();
	// Beams
	if (nDimObj == 0 || nDimObj == 3) {
		Beam bmTmp[0];
		bmTmp = vx.filterBeamsPerpendicularSort(bm);
		// exclude beams with color
		for (int i = 0; i < bmTmp.length(); i++)
			if (bmTmp[i].color() != nExcludeColor && bmTmp[i].myZoneIndex() == nZn)
				bmDimX.append(bmTmp[i]);
		
		// collect beams for vertical dim, if zone != collect all beams
		if (nZn != 0)
			bmTmp = bm;	 
		else
			bmTmp = vy.filterBeamsPerpendicularSort(bm);
			
		// exclude beams with color
		for (int i = 0; i < bmTmp.length(); i++)
			if (bmTmp[i].color() != nExcludeColor && bmTmp[i].myZoneIndex() == nZn)
				bmDimY.append(bmTmp[i]);
	}
	// Sheets
	else if (nDimObj == 1){ 
		Sheet shAux[] = el.sheet(nZn);
		// exclude sheets with color
		for (int i = 0; i < shAux.length(); i++)
			if (shAux[i].color() != nExcludeColor)
		sh.append(shAux[i]);
	}
	else if (nDimObj == 4){ // openings
		op.append(el.opening());
	}	


// declare margin bodies
	Body bdMarginX, bdMarginY;
	if (dUpperMarginY != 0 || dLowerMarginY != 0){
		bdMarginX = Body(ptOrg,vx,vz,vy, U(30000), U(2000),(dUpperMarginY - dLowerMarginY),0,0,1);
		bdMarginX.transformBy(vy * dLowerMarginY);
	}	

	if (dUpperMarginX != 0 || dLowerMarginX != 0){
		bdMarginY = Body(ptOrg,vy,vz,vx, U(30000), U(2000),(dUpperMarginX - dLowerMarginX),0,0,1);
		bdMarginY.transformBy(vx * dLowerMarginX);
	}	


// collect reference
	Beam bmRef[0];
	Point3d ptRefX[0], ptRefY[0];	
	for (int i = 0; i < bm.length(); i++)
		if (bm[i].color() != nExcludeColor){
			bmRef.append(bm[i]);
			ptRefX.append(bm[i].realBody().extremeVertices(vx));
			ptRefY.append(bm[i].realBody().extremeVertices(vy));			
		}

	//DimLine dlXExtreme(pt0ms, vx, vy);
	//DimLine dlYExtreme(pt0ms, vy, -vx);
	//ptRefX.append(dlXExtreme.collectDimPoints(bmRef, _kLeftAndRight));	
	//ptRefY.append(dlYExtreme.collectDimPoints(bmRef, _kLeftAndRight));
		
	ptRefX = Line(pt0ms,nDimDirX * vx).orderPoints(ptRefX);	
	ptRefY = Line(pt0ms,nDimDirY * vy).orderPoints(ptRefY);
		

//vis refpoints in debug
	if (_bOnDebug){
		Point3d ptRefDebug[0];
		ptRefDebug = ptRefY;
		for (int i = 0; i < ptRefDebug.length(); i++){
			ptRefDebug[i].transformBy(ms2ps);
			ptRefDebug[i].vis();
		}
	}
		
// declare dimline
	Point3d ptDimX[0], ptDimY[0];	
	DimLine dlX(_Pt0, _XW, _YW);
	DimLine dlY(_Pt0, _YW, -_XW);
	
//store in global arrays
	Point3d ptBmX[0], ptBmY[0], ptShX[0], ptShY[0],ptElX[0], ptElY[0],ptOpX[0], ptOpY[0], ptLogX[0], ptLogY[0];
	if (nDimType == _kCenter){ // center
		ptBmX.append(dlX.collectDimPoints(bmDimX, nDimType));	
		ptBmY.append(dlY.collectDimPoints(bmDimY, nDimType));
		
		
		for (int i = 0; i < bm.length(); i++)
		{
		if (bm[i].color() != nExcludeColor && nDimObj == 3){		
			// notch dim
			Entity ents[0];
			ents = bm[i].eToolsConnected();
			for (int j = 0; j< ents.length(); j++)
			{
				//find all the entitys that have a tool asigned
				String st = ents[j].typeDxfName();
				if (sNotchTypes.find(ents[j].typeDxfName())>-1)
				{
					//Find the Midle point of the cut
					if (ents[j].bIsKindOf(ToolEnt()))
					{
						ToolEnt tEnt = (ToolEnt) ents[j];
						//Find the Midle point of the cut
						Point3d ptGrip = tEnt.ptOrg();
						if (ptGrip.length()>0)
							ptBmX.append(ptGrip);
					}
				}					
			}				
		}}		
	}
	else if (nDimType != 4){//left, right, both
		// reasign for log element dim
		if (nDimObj == 3)
			bmDimX = bm;
	
	
		for (int i = 0; i < bmDimX.length(); i++)
		{
		if (bmDimX[i].color() != nExcludeColor){
			// beam dim
			Body bdDim;
			bdDim = bmDimX[i].realBody();
			int nDim = TRUE;
			// calculate intersecting body of beam and margin
			if (dUpperMarginY != 0 || dLowerMarginY != 0)
				nDim = bdDim.intersectWith(bdMarginX);		
			if (nDim){
				Point3d ptDim[0];
				ptDim = bdDim.extremeVertices(vx);
				if (nDimType == _kLeft && ptDim.length() > 0)
					ptBmX.append(ptDim[0]);
				else if (nDimType == _kRight && ptDim.length() > 1)
					ptBmX.append(ptDim[1]);
				else
					ptBmX.append(ptDim);
			}	
		}}
		for (int i = 0; i < bmDimY.length(); i++){
			Body bdDim;
			bdDim = bmDimY[i].realBody();
			int nDim = TRUE;
			// calculate intersecting body of beam and margin
			if (dUpperMarginX != 0 || dLowerMarginX != 0)
				nDim = bdDim.intersectWith(bdMarginY);		
			if (nDim){
				Point3d ptDim[0];
				ptDim = bdDim.extremeVertices(vy);
				if (nDimType == _kLeft && ptDim.length() > 0)
					ptBmY.append(ptDim[0]);
				else if (nDimType == _kRight && ptDim.length() > 1)
					ptBmY.append(ptDim[1]);
				else
					ptBmY.append(ptDim);
			}
		}		
		
	}
	else//All
	{
		if (nDimObj == 3)// logelement
		{			
			for (int i = 0; i < bm.length(); i++)
			{
			if (bm[i].color() != nExcludeColor){
				// beam dimensions
				Body bdDim;
				bdDim = bm[i].realBody();
				int nDim = TRUE;
				// calculate intersecting body of beam and margin
				if (dUpperMarginY != 0 || dLowerMarginY != 0)
					nDim = bdDim.intersectWith(bdMarginX);		
				if (nDim){
					Point3d ptDim[0];
					ptDim = bdDim.extremeVertices(vx);
					if (nDimType == _kLeft && ptDim.length() > 0)
						ptBmX.append(ptDim[0]);
					else if (nDimType == _kRight && ptDim.length() > 1)
						ptBmX.append(ptDim[1]);
					else
						ptBmX.append(ptDim);
				}
			}}
		}	
		else
		{
			// for beams collect left and right
			ptBmX.append(dlX.collectDimPoints(bmDimX, _kLeftAndRight));	
			ptBmY.append(dlY.collectDimPoints(bmDimY, _kLeftAndRight));	
		}		
	}


	//collect sheeting
	if (nDimType == _kCenter){ // center
		ptShX.append(dlX.collectDimPoints(sh, nDimType));	
		ptShY.append(dlY.collectDimPoints(sh, nDimType));
	}
	else if (nDimType != 4){//left, right, both
		for (int i = 0; i < sh.length(); i++){
			Body bdDim;
			bdDim = sh[i].realBody();
			int nDim = TRUE;
			// calculate intersecting body of beam and margin
			if (dUpperMarginY != 0 || dLowerMarginY != 0)
				nDim = bdDim.intersectWith(bdMarginX);		
			if (nDim){
				Point3d ptDim[0];
				ptDim = bdDim.extremeVertices(vx);
				if (nDimType == _kLeft && ptDim.length() > 0)
					ptShX.append(ptDim[0]);
				else if (nDimType == _kRight && ptDim.length() > 1)
					ptShX.append(ptDim[1]);
				else
					ptShX.append(ptDim);
			}					
		}
		for (int i = 0; i < sh.length(); i++){
			Body bdDim;
			bdDim = sh[i].realBody();
			int nDim = TRUE;
			// calculate intersecting body of beam and margin
			if (dUpperMarginX != 0 || dLowerMarginX != 0)
				nDim = bdDim.intersectWith(bdMarginY);		
			if (nDim){
				Point3d ptDim[0];
				ptDim = bdDim.extremeVertices(vy);
				if (nDimType == _kLeft && ptDim.length() > 0)
					ptShY.append(ptDim[0]);
				else if (nDimType == _kRight && ptDim.length() > 1)
					ptShY.append(ptDim[1]);
				else
					ptShY.append(ptDim);
			}
		}			
	}
	else//All
	{
		for (int i = 0; i < sh.length(); i++){
			PLine plSh[] = sh[i].profShape().allRings();
			for (int r = 0; r < plSh.length(); r++)
			{
				ptShX.append(plSh[r].vertexPoints(TRUE));	
				ptShY.append(plSh[r].vertexPoints(TRUE));	
			}
		}			
		
	}	
	// collect element data
	if (sShowConnectingElements == sArNY[1] && nDimType != _kCenter)
	{
		Group gr = el.elementGroup();	
		Group grPar = gr.namePart(0) + "\\" + gr.namePart(1);
		Entity ents[0];
		PLine plOl = el.plOutlineWall();
		plOl.vis(3);
		ents = grPar.collectEntities(FALSE,ElementLog(), _kModelSpace);
		// cast to el
		for (int i = 0; i < ents.length(); i++)
		{
			Element elTmp = (Element)ents[i];
			if (el != elTmp)
			{
				PLine plOlTmp = elTmp.plOutlineWall();
				CoordSys cs;
				cs.setToAlignCoordSys(elTmp.ptOrg(), elTmp.vecX(),elTmp.vecY(),elTmp.vecZ(),elTmp.ptOrg(), elTmp.vecX() * (1+U(1)),elTmp.vecY(),elTmp.vecZ());
				plOlTmp.transformBy(cs);
				plOlTmp.transformBy(-elTmp.vecX() * U(1));
				//plOlTmp.vis(i);
				PlaneProfile pp(plOlTmp);
				PLine plPPOlTmp[]= pp.allRings();
				if (plPPOlTmp.length() > 0)
				{ 
					//plPPOlTmp[0].vis(i);
					PlaneProfile ppEl(plOl);
					ppEl.intersectWith(pp);
					ppEl.vis(i);
					LineSeg ls = ppEl.extentInDir(vx);
					ptElX.append(ls.ptStart());
					ptElX.append(ls.ptEnd());					
				}
			}	
		}
	}
	
	
// collect opening data
	for (int i = 0; i < op.length(); i++)
	{
		Point3d ptOp[] = op[i].plShape().vertexPoints(TRUE);
		
		if (ptOp.length() > 1)
		{
			
			ptOp = Line(ptOrg,nDimDirX * vx).orderPoints(ptOp);	
			if (nDimType == 0)// center
				ptOpX.append((ptOp[0]+ptOp[ptOp.length()-1])/2);	
			else// l+r
			{
				ptOpX.append(ptOp[0]);
				ptOpX.append(ptOp[ptOp.length()-1]);
			}
			
			ptOp = Line(ptOrg,nDimDirY * vy).orderPoints(ptOp);	
			if (nDimType == 0)// center
				ptOpY.append((ptOp[0]+ptOp[ptOp.length()-1])/2);	
			else// l+r
			{
				ptOpY.append(ptOp[0]);
				ptOpY.append(ptOp[ptOp.length()-1]);
			}			
		}	
		
	} 	

//vis shx points in debug
	if (_bOnDebug){
		Point3d ptRefDebug[0];
		ptRefDebug = ptShX;
		for (int i = 0; i < ptRefDebug.length(); i++){
			ptRefDebug[i].transformBy(ms2ps);
			ptRefDebug[i].vis(6);
		}
	}
		

					
//tslFilter	
	int bDrawDim = FALSE;
	if (nDimObj == 2) {
		TslInst tslList[] = el.tslInstAttached();
		if (tslList.length()> 0)
			for (int i = 0; i < tslList.length(); i++) {
				if (tslList[i].scriptName() == sTSLName) {
					bDrawDim  = TRUE;
					setDependencyOnEntity(tslList[i]);
					if (tslList[i].map().hasPoint3d("pLayoutDimU"))
						ptDimY.append(tslList[i].map().getPoint3d("pLayoutDimU"));
					if (tslList[i].map().hasPoint3d("pLayoutDimO"))
						ptDimY.append(tslList[i].map().getPoint3d("pLayoutDimO"));					
					if (tslList[i].map().hasPoint3d("pLayoutDimM")){
						ptDimX.append(tslList[i].map().getPoint3d("pLayoutDimM"));
						ptDimY.append(tslList[i].map().getPoint3d("pLayoutDimM"));
					}
					if (tslList[i].map().hasPoint3d("pLayoutDimL"))
						ptDimX.append(tslList[i].map().getPoint3d("pLayoutDimL"));
					if (tslList[i].map().hasPoint3d("pLayoutDimR"))
						ptDimX.append(tslList[i].map().getPoint3d("pLayoutDimR"));

				for (int j = 0; j <tslList[i].map().length(); j++)
					if (tslList[i].map().hasPoint3d("ptExtraDim" + j)){
						ptDimX.append(tslList[i].map().getPoint3d("ptExtraDim" + j));	 
						ptDimY.append(tslList[i].map().getPoint3d("ptExtraDim" + j));	
					}
				}					
		}
	}
	else
		bDrawDim  = TRUE;

// append refpoints
	if (ptRefX.length() > 0 && (ptBmX.length() > 0 || ptShX.length() > 0 || ptDimX.length() > 0) || op.length() > 0){
		ptDimX.append(ptRefX[0]);
		ptDimX.append(ptRefX[ptRefX.length()-1]);
		//for (int i = 0; i < ptRefX.length(); i++){
		//	ptRefX[i].transformBy(ms2ps);
		//	ptRefX[i].vis(0);	
		//}
		
	}
	if (ptRefY.length() > 0 && (ptBmY.length() > 0  || ptShY.length() > 0 || ptDimY.length() > 0)){
		ptDimY.append(ptRefY[0]);
		ptDimY.append(ptRefY[ptRefY.length()-1]);
	
	}
		
// store dim points
	ptDimX.append(ptBmX);
	ptDimY.append(ptBmY);
	ptDimX.append(ptShX);
	ptDimY.append(ptShY);
	ptDimX.append(ptLogX);
	ptDimY.append(ptLogY);
	ptDimX.append(ptOpX);
	ptDimY.append(ptOpY);
	ptDimX.append(ptElX);
	
	ptDimX= Line(pt0ms,nDimDirX * vx).orderPoints(ptDimX);
	ptDimY= Line(pt0ms,nDimDirY * vy).orderPoints(ptDimY);
	for (int i = 0; i < ptDimX.length(); i++)
		ptDimX[i].transformBy(ms2ps);
	for (int i = 0; i < ptDimY.length(); i++)
		ptDimY[i].transformBy(ms2ps);
		
// declare dim
	Dim dimX(dlX,  ptDimX, "<>",  "<>",nDispDelta, nDispChain); 
	Dim dimY(dlY,  ptDimY, "<>",  "<>",nDispDelta, nDispChain);

	Point3d ptXExtreme[0], ptYExtreme[0];
	if (ptDimX.length() >= 2){
		ptXExtreme.append(ptDimX[0]);
		ptXExtreme.append(ptDimX[ptDimX.length()-1]);			
	}
	if (ptDimY.length() >= 2){
		ptYExtreme.append(ptDimY[0]);
		ptYExtreme.append(ptDimY[ptDimY.length()-1]);			
	}
	Dim dimXExtreme(dlX,  ptXExtreme, "<>",  "<>",nDispDelta, nDispChain); 
	Dim dimYExtreme(dlY,  ptYExtreme, "<>",  "<>",nDispDelta, nDispChain); 
	dimXExtreme.setReadDirection(-_XW + _YW);
	dimYExtreme.setReadDirection(-_XW + _YW);
	dimX.setReadDirection(-_XW + _YW);
	dimY.setReadDirection(-_XW + _YW);
		
// draw
	//Grippoints
	if (nChain == 0) 
		_PtG.setLength(0);
	else{
		if (_PtG.length() <= 0){
			_PtG.append(_Pt0 - _YW * U(15));	
			_PtG.append(_Pt0 - _XW * U(15));	
		}
		//relocate
		_PtG[0] = _PtG[0] - _XW * _XW.dotProduct(	_PtG[0] - _Pt0);
		_PtG[1] = _PtG[1] - _YW * _YW.dotProduct(	_PtG[1] - _Pt0);
	}

	if (bDrawDim && (sDimDir == sArDimDir[0] || sDimDir == sArDimDir[2]))	{
		if (ptDimX.length() >= 2){
			// Extremes or Both
			if (nChain > 0) { 
				//dimXExtreme.transformBy(ms2ps);
				dimXExtreme.transformBy(_PtG[0] - _Pt0);
				dp.draw(dimXExtreme);
			}
			// Object or Both
			if (nChain == 0 || nChain == 2){
				//dimX.transformBy(ms2ps);
				dp.draw(dimX);			
			}
		}
	}
	if (bDrawDim && (sDimDir == sArDimDir[1] || sDimDir == sArDimDir[2]))	{	
		if (ptDimY.length() >= 2){
			// Extremes or Both
			if (nChain > 0) { 
				//dimYExtreme.transformBy(ms2ps);
				dimYExtreme.transformBy(_PtG[1] - _Pt0);
				dp.draw(dimYExtreme);
			}
			// Object or Both
			if (nChain == 0 || nChain == 2){			
				//dimY.transformBy(ms2ps);
				dp.draw(dimY);	
			}	
		}
	}

// Description
	String sDesc = sDescAlias;
	int nDescZn = nZn;
	if (nDimObj == 0)
			nDescZn  = 0;
	else if (nDimObj == 2)
		if (sDesc == "")
			sDesc  = sTSLName;	
	if (sDesc == "")
		if (el.zone(nDescZn).material() != "")
			sDesc =  el.zone(nDescZn).material();
		else
		sDesc = sDimObj;	
	if ((bDrawDim || _bOnDebug) && (ptDimX.length() > 0 || ptDimY.length() > 0))
		dp.draw(sDesc, _Pt0, _XW, _YW,0,0);	
	
// show opening size
	if (sShowOpSize == sArNY[1])
	{
		Opening op[0];
		op = el.opening();
		for (int i = 0; i < op.length(); i++)
		{
			Point3d ptOpMid;
			ptOpMid.setToAverage(op[i].plShape().vertexPoints(TRUE));
			ptOpMid.transformBy(ms2ps);
			ptOpMid.vis(3);

			dp.draw(op[i].description(),ptOpMid,_XW,_YW,0,1.5);
			dp.draw(op[i].width() + "x" + op[i].height(),ptOpMid,_XW,_YW,0,-1.5);
			dp.draw(T("Sill h.") + ":" + (op[i].sillHeight() - ptOrg.Z()) ,ptOpMid,_XW,_YW,0,-4.5);
			dp.draw(T("Head h.") + ":" + (op[i].headHeight() - ptOrg.Z()) ,ptOpMid,_XW,_YW,0,-7.5);
		}
	}

// show margins in debug mode
	if (_bOnDebug){
		bdMarginX.transformBy(ms2ps);
		bdMarginX.vis(2);
		bdMarginY.transformBy(ms2ps);
		bdMarginY.vis(1);
	}


// assigning
   assignToLayer("0");









#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`G09-`#"2W
MJ!^50V583;[M_P!]&E=@&WW;_OHT78!M]V_[Z-%V`;?=O^^C1=@&WW;_`+Z-
M%V`;?=O^^C1=@2UH2%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M`%H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
>`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*``/_9
`














#End
