#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
23.04.2009  -  version 1.0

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
/// Used as insertion point for combinations
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="29.06.2009"></version>

/// <history>
/// AS - 1.00 - 29.06.2009 - Pilot version
/// </history>

double dEps = Unit(.01,"mm"); // script uses mm

//---------------------------------------------------------- BEGIN DIALOOGSCHERM ----------------------------------------------------------------------------------

//Space
String sPaperSpace = T("|Paper space|");
String sShopdrawSpace = T("|Shopdraw multipage|");
String sArSpace[] = {sPaperSpace , sShopdrawSpace };
PropString sSpace(0,sArSpace,T("|Drawing space|"));

//Used to set the dimensioning layout.
PropString sDimLayout(1,_DimStyles,"Dimension layout",0);

int arZoneOZ[]={1,2,3,4,5,6,7,8,9,10};
PropInt nZnOZ(0,arZoneOZ,T("Zone Dimensioning object"));
// Convert zones from -5 - 5 to 0 - 10.
int nZoneOZ = nZnOZ;
if (nZnOZ>5)nZoneOZ = -nZnOZ+5;

PropInt nDimColorOZ(1,1,T("Color Dimensioning zone"));
if (nDimColorOZ < 0 || nDimColorOZ > 255) nDimColorOZ.set(0);

int arZoneBZ[]={1,2,3,4,5,6,7,8,9,10};
PropInt nZnBZ(2,arZoneBZ,T("Zone Outline object"));
// Convert zones from -5 - 5 to 0 - 10.
int nZoneBZ = nZnBZ;
if (nZnBZ>5)nZoneBZ = -nZnBZ+5;

PropInt nDimColorBZ(3,1,T("Color Outline zone"));
if (nDimColorBZ < 0 || nDimColorBZ > 255) nDimColorBZ.set(0);


//---------------------------------------------------------- EINDE DIALOOGSCHERM ----------------------------------------------------------------------------------

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; } // only insert once
	showDialog();
	_Pt0 = getPoint(T("|Select location|")); // select point

	
	if (sSpace==sPaperSpace){
		Viewport vp = getViewport(T("|Select the viewport|")); // select viewport
		_Viewport.append(vp);
	}
	else if (sSpace==sShopdrawSpace){
		Entity ent = getShopDrawView(T("|Select the view entity|")); // select ShopDrawView
		_Entity.append(ent);
	}
	return;
}
// determine the space type depending on the contents of _Entity[0] and _Viewport[0]

if (_Viewport.length()>0)
	sSpace.set(sPaperSpace);
else if (_Entity.length()>0 && _Entity[0].bIsKindOf(ShopDrawView()))
		sSpace.set(sShopdrawSpace);
else {
	eraseInstance(); // this Tsl not allowed to be appended to model space
	return;
}
sSpace.setReadOnly(TRUE);

int bError = 0; // 0 means FALSE = no error
// set of variables that change depending on the type of space
CoordSys ms2ps; // default to identity transformation
Element elMain;
if (sSpace==sShopdrawSpace){
	ShopDrawView sv;
	if (_Entity.length()>0) sv = (ShopDrawView)_Entity[0];
	if (!bError && !sv.bIsValid()) bError = 1;
	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sv);// find the viewData for my view
	if (!bError && nIndFound<0) bError = 2; // no viewData found
	if (!bError) {
		ViewData vwData = arViewData[nIndFound];
		ms2ps = vwData.coordSys(); // transformation to view
		Entity arEnt[] = vwData.showSetDefineEntities();
		
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			Element elInView = (Element)ent;
			if( elInView.bIsValid() ){
				elMain = elInView;
				break;
			}
		}
	}
}
// If it is a viewport
else if (sSpace==sPaperSpace){
	//Is there a viewport selected?
	if (!bError && _Viewport.length()==0) bError = 3;
	
	//get the selected viewport
	if (!bError) {
		Viewport vp = _Viewport[0];
		ms2ps = vp.coordSys();
	}
}

//---------------------------------------------------------- BEGIN ALGEMENE INSTELLINGEN -------------------------------------------------------------------

if( bError == 2 ){
	Display dpT(1);
	PLine Plins(_XW);
	Plins.addVertex(_Pt0-_XW*5-_YW*5);
	Plins.addVertex(_Pt0+_XW*5-_YW*5);
	Plins.addVertex(_Pt0+_XW*5+_YW*5);
	Plins.addVertex(_Pt0-_XW*5+_YW*5);
	Plins.addVertex(_Pt0-_XW*5-_YW*5);
	dpT.draw(Plins);
}

CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

// set the diameter of the 3 circles, shown during dragging
setMarbleDiameter(U(4));

//display weergave instellen
Display dpOZH(253); //hatch kleur onderplaat
dpOZH.lineType("continuous");//lijntype hatch onderplaat

Display dpOZD(nDimColorOZ);//tekenen dim onderplaat
dpOZD.lineType("continuous");//lijntype dim onderplaat

Display dpOZ(nDimColorOZ);//lijnkleur onderplaat
dpOZ.lineType("continuous");//lijntype onderplaat

Display dpBZ(nDimColorBZ);//lijnkleur bovenplaat
dpBZ.lineType("continuous");//lijntype bovenplaat

Display dpHoekOZBZ(nDimColorOZ);//verbindingslijnen hoekpunten bovenplaat-onderplaat
dpHoekOZBZ.lineType("continuous");//lijntype verbindingslijnen hoekpunten

Display dpExtraB(7);//lijnkleur extra balken
dpExtraB.lineType("hidden");//lijntype extra balken

Display dpDSR(7);//lijnkleur doorstekende ribben
dpDSR.lineType("continuous");//lijntype doorstekende ribben

dpOZ.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight
dpOZD.dimStyle(sDimLayout); // dimstyle was adjusted for display in paper space, sets textHeight

//Main element
CoordSys csMain = elMain.coordSys();
Point3d ptMain = csMain.ptOrg();
Vector3d vxMain = csMain.vecX();
Vector3d vyMain = csMain.vecY();
Vector3d vzMain = csMain.vecZ();

//Find single elements (in xase its a multi-element)
//Element number
String sElNumber = elMain.number();
//Single elements
Element arElSingle[] = {elMain};
CoordSys arCsSingle[] = {csMain};
if( sElNumber.token(0, "-") == "ME" || sElNumber.token(0, "-") == "CMB"){
	TslInst arTsl[] = elMain.tslInst();
	Element arSubElements[0];
	for( int i=0;i<arTsl.length();i++ ){
		TslInst tsl = arTsl[i];
//		reportNotice(TN("TSL: ")+tsl.scriptName());
		if( tsl.scriptName() == "OP_Cmb-MultiElement" || tsl.scriptName() == "OP_Cmb-Combination"){
			arElSingle.setLength(0);
			arCsSingle.setLength(0);
			
			Map mapTsl = tsl.map();
			for( int j=0;j<mapTsl.length();j++ ){
				if( !mapTsl.hasMap(j) )continue;
				
				//Map with subelement information
				Map mapSubElement = mapTsl.getMap(j);
				
				//Sub element
				Entity ent = mapSubElement.getEntity("SingleElement");
				if( !ent.bIsValid() )continue;
				arElSingle.append((Element)ent);
			
				//Coordinate system subElement2Main
				Point3d ptSub = mapSubElement.getPoint3d("PtOrg");
				Vector3d vxSub = mapSubElement.getVector3d("VecX");
				Vector3d vySub = mapSubElement.getVector3d("VecY");
				Vector3d vzSub = mapSubElement.getVector3d("VecZ");
				arCsSingle.append(CoordSys(ptSub, vxSub, vySub, vzSub));
			}
		}
	}
}

//---------------------------------------------------------- EINDE ALGEMENE INSTELLINGEN ------------------------------------------------------------------

//---------------------------------------------------------- BEGIN INLEZEN EN VERWERKEN PLATEN------------------------------------------------------
for( int e=0;e<arElSingle.length();e++ ){
	//Element
	Element el = arElSingle[e];
	CoordSys csInMulti = arCsSingle[e];
	Point3d ptInMulti = csInMulti.ptOrg();
	Vector3d vxInMulti = csInMulti.vecX();
	Vector3d vyInMulti = csInMulti.vecY();
	Vector3d vzInMulti = csInMulti.vecZ();
	
//	reportNotice(TN("element ")+(e+1)+ " of "+arElSingle.length() +" with number: "+el.number()) ;
	
	//Coordsys element
	CoordSys csEl = el.coordSys();
	Point3d ptEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
//	reportNotice(TN("coordsys")+csInMulti);

	//Transformation single to main
	CoordSys csSingle2Main;
	csSingle2Main.setToAlignCoordSys(
		ptEl, vxEl, vyEl, vzEl, 
		ptInMulti, vxInMulti, vyInMulti, vzInMulti
	);
	//Main to single
	CoordSys csMain2Single = csSingle2Main;
	csMain2Single.invert();

	//Lines used to filter points
	Line lnElX(ptEl, vxEl);
	Line lnElY(ptEl, vyEl);
	Line lnElZ(ptEl, vzEl);

	Point3d pEl[0];
	Point3d ptsOZTemp[0];
	Point3d ptsBZTemp[0];
	Point3d pElBZ[0];
	//loop 2x uitvoeren
	//platen verzamelen
	//punten verzamelen
	//punten ordenen (bubblesort)

	//actie 2x uitvoeren voor bovenplaat en onderplaat
	for(int i=0;i<2;i++){
		Sheet ShSelect;
		double dMinX = 5000000;
		double dMaxX = -5000000;
		double dMinY = 5000000;
		double dMaxY = -5000000;
		double dMinZ = 5000000;
		double dMaxZ = -5000000;
		
		if(i==0){
			Sheet arSheetTemp[]=el.sheet(nZoneOZ);
			if (arSheetTemp.length()==0) return;
			ShSelect=arSheetTemp[0];
		}else{
			Sheet arSheetTemp[]=el.sheet(nZoneBZ);
			if (arSheetTemp.length()==0) return;
			ShSelect=arSheetTemp[0];
		}
		
		PlaneProfile plPP = ShSelect.profShape(); //plPP kan worden gebruikt voor de arcering
		
		//punten van de plaat vastleggen	
		PLine plEnv = ShSelect.plEnvelope();
		Point3d pSheet[]=plEnv.vertexPoints(TRUE);
		Point3d pts[] = plEnv.vertexPoints(TRUE);

	
		Point3d ptsMinX[0];
		Point3d ptsMaxX[0];
		Point3d ptsMinY[0];
		Point3d ptsMaxY[0];
	
	  	for (int j=0;j<pts.length();j++){
		
			//Place all points in the same plane
			double dCorr = vzEl.dotProduct(pts[j]-el.ptOrg());
	    		pts[j] = pts[j]-dCorr*vzEl;
	
			int boundXSet = FALSE;  
			int boundYSet = FALSE;
	   
			//Bepalen in welk kwadrant een punt van de plaat valt
			double dDist = vxEl.dotProduct(pts[j]-el.ptOrg());
			if(!boundXSet){
	      		boundXSet = TRUE;
	      		dMinX = dDist;
	      		dMaxX = dDist;
	      		ptsMinX.append(pts[j]);
	      		ptsMaxX.append(pts[j]);
	    		}
	    		else{
	      		if( (dDist - dMinX)<=0.05 && (dDist - dMinX)>=-0.05 ){ //is dDist between -0.05 and 0.05?
	        			ptsMinX.append(pts[j]);
	      		}
	      		else if( (dDist - dMaxX)<=0.05 && (dDist -dMaxX)>=-0.05 ){
	        			ptsMaxX.append(pts[j]);
	      		}
	      		else if( (dDist - dMinX)<-0.05 ){
	        			dMinX = dDist;
	        			ptsMinX.setLength(0);
	        			ptsMinX.append(pts[j]);
	      		}
	      		else if( (dDist - dMaxX)>0.05 ){
	        			dMaxX = dDist;
	        			ptsMaxX.setLength(0);
	        			ptsMaxX.append(pts[j]);
	      		}
	      		else{
	      		}
			}
	  
	    		dDist = vyEl.dotProduct(pts[j]-el.ptOrg());
	    		if(!boundYSet){
				boundYSet = TRUE;
			      dMinY = dDist;
			      dMaxY = dDist;
			      ptsMinY.append(pts[j]);
			      ptsMaxY.append(pts[j]);
			}
	    		else{
	      		if( (dDist - dMinY)<=0.05 && (dDist - dMinY)>=-0.05 ){
	        			ptsMinY.append(pts[j]);
	      		}
	      		else if( (dDist - dMaxY)<=0.05 && (dDist - dMaxY)>=-0.05 ){
	        			ptsMaxY.append(pts[j]);
	      		}
	      		else if( (dDist - dMinY)<-0.05 ){
	        			dMinY = dDist;
					ptsMinY.setLength(0);
					ptsMinY.append(pts[j]);
	      		}
	      		else if( (dDist - dMaxY)>0.05 ){
	        			dMaxY = dDist;
	        			ptsMaxY.setLength(0);
	        			ptsMaxY.append(pts[j]);
	      		}
	      		else{
	      		}
			}
		}
	
		//X en Y Min en Max van plaat vastleggen
		Point3d ptMinXMinY;
		Point3d ptMinXMaxY;
	
		double dMin;
		double dMax;
	 
		int boundSet = FALSE;
		for(int j=0;j<ptsMinX.length();j++){
	  		double dDist = ptsMinX[j].dotProduct(vyEl);
	  		if(!boundSet){
	    			boundSet = TRUE;
	    			dMin = dDist;
	    			dMax = dDist;
	    			ptMinXMinY = ptsMinX[j];
				ptMinXMaxY = ptsMinX[j];
			}
			else{
				if(dDist<dMin){
					dMin = dDist;
					ptMinXMinY = ptsMinX[j];
				}
				else if(dDist>dMax){
					dMax = dDist;
					ptMinXMaxY = ptsMinX[j];
				}
				else{
				}
			}
		}
	
		Point3d ptMaxXMinY;
		Point3d ptMaxXMaxY; 
		boundSet = FALSE;
		for(int j=0;j<ptsMaxX.length();j++){
			double dDist = ptsMaxX[j].dotProduct(vyEl);
			if(!boundSet){
				boundSet = TRUE;
				dMin = dDist;
				dMax = dDist;
				ptMaxXMinY = ptsMaxX[j];
				ptMaxXMaxY = ptsMaxX[j];
			}
			else{
				if(dDist<dMin){
					dMin = dDist;
					ptMaxXMinY = ptsMaxX[j];
				}
				else if(dDist>dMax){
					dMax = dDist;
					ptMaxXMaxY = ptsMaxX[j];
				}
				else{
				}
			}
		}
	
		Point3d ptMinYMinX;
		Point3d ptMinYMaxX;
		boundSet = FALSE;
		for(int j=0;j<ptsMinY.length();j++){
			double dDist = ptsMinY[j].dotProduct(vxEl);
			if(!boundSet){
				boundSet = TRUE;
				dMin = dDist;
				dMax = dDist;
				ptMinYMinX = ptsMinY[j];
				ptMinYMaxX = ptsMinY[j];
			}
			else{
				if(dDist<dMin){
					dMin = dDist;
					ptMinYMinX = ptsMinY[j];
				}
				else if(dDist>dMax){
					dMax = dDist;
					ptMinYMaxX = ptsMinY[j];
				}
				else{
				}
			}
		}
	
		Point3d ptMaxYMinX;
		Point3d ptMaxYMaxX;
		boundSet = FALSE;
		for(int j=0;j<ptsMaxY.length();j++){
			double dDist = ptsMaxY[j].dotProduct(vxEl);
			if(!boundSet){
				boundSet = TRUE;
				dMin = dDist;
				dMax = dDist;
				ptMaxYMinX = ptsMaxY[j];
				ptMaxYMaxX = ptsMaxY[j];
			}
			else{
				if(dDist<dMin){
					dMin = dDist;
					ptMaxYMinX = ptsMaxY[j];
				}
				else if(dDist>dMax){
					dMax = dDist;
					ptMaxYMaxX = ptsMaxY[j];
				}
				else{
				}
			}
		}
		
	
		if (i==0){	//minX, maxX, minY, maxY van onderplaat vastleggen
			pEl.append(ptsMinX);
			pEl.append(ptsMinY);
			pEl.append(ptsMaxX);
			pEl.append(ptsMaxY);
			
			for (int j =0;j<pts.length();j++){
				ptsOZTemp.append(pts[j]);
			}
		}
		else {
			pElBZ.append(ptsMinX);
			pElBZ.append(ptsMinY);
			pElBZ.append(ptsMaxX);
			pElBZ.append(ptsMaxY);
	
			
			for (int j =0;j<pts.length();j++){
				ptsBZTemp.append(pts[j]);
			}
	
		}
	}
	// einde 2x uitvoeren
	
//	PLine plEl = el.plEnvelope();
//	Point3d arPtEl[] = plEl.vertexPoints(TRUE);
//	Point3d arPtElY[] = lnElY.orderPoints(arPtEl);
//	if( arPtElY.length() < 2 ){
//		reportMessage(TN("|Not enough points found in element outline!|"));
//		return;
//	}
//	Point3d arPtElMinMaxY[] = {arPtElY[0], arPtEl[arPtElY.length() - 1]};
	
//	Point3d pElLijn[]=plElemLijn.vertexPoints(TRUE);
//	Point3d pElLijnMinMax[2];
//	double dMinYel = 5000000;
//	double dMaxYel = -5000000;
//	
//	for (int i=0;i<pElLijn.length();i++){ //MinY bepalen
//		if(vyEl.dotProduct(pElLijn[i]-pEl[0])-dMinYel <0.05){
//			dMinYel =vyEl.dotProduct(pElLijn[i]-pEl[0]);
//			pElLijnMinMax[0]=pElLijn[i];
//		}
//	}
//	
//	for (int i=0;i<pElLijn.length();i++){ //MaxY bepalen
//		if(vyEl.dotProduct(pElLijn[i]-pEl[0])-dMaxYel >0.05){
//			dMaxYel =vyEl.dotProduct(pElLijn[i]-pEl[0]);
//			pElLijnMinMax[1]=pElLijn[i];
//		}
//	}
	
	double dXX = 5000000;
	double dYY = 5000000;
	
	Point3d ptsOZTemp2[ptsOZTemp.length()];
	Point3d ptsBZTemp2[ptsBZTemp.length()];
	
	Point3d ptsOZ[ptsOZTemp.length()];
	Point3d ptsBZ[ptsBZTemp.length()];
	
	int indexOZ;
	int indexBZ;
	
	pEl[0].vis();
	
	// de hoekpunten van bovenplaat en onderplaat uitlijnen
	for (int i=0;i<ptsOZTemp.length();i++){ //X-coordinaten uitlijnen
		if(vxEl.dotProduct(ptsOZTemp[i]-pEl[0])-dXX<0.05){
			dXX=vxEl.dotProduct(ptsOZTemp[i]-pEl[0]);
			indexOZ=i;
		}
	}
	
	//reportNotice("\n indexOZ 1: "+ indexOZ);
	for (int i=0;i<ptsOZTemp.length();i++){ //tijdelijk uitsorteren
		if (i<indexOZ){
			ptsOZTemp2[ptsOZTemp.length()+i-indexOZ]=ptsOZTemp[i];
		}else{
			ptsOZTemp2[i-indexOZ]=ptsOZTemp[i];
		}	
	}
	
	dXX = 5000000;
	dYY = 5000000;
	
	for (int i=0;i<ptsOZTemp2.length();i++){ //X en y coordinaten uitlijnen
		if(vxEl.dotProduct(ptsOZTemp2[i]-pEl[0])-dXX<0.05){
			dXX=vxEl.dotProduct(ptsOZTemp2[i]-pEl[0]);
			if(vyEl.dotProduct(ptsOZTemp2[i]-pEl[1])-dYY<0.05){
				dYY=vyEl.dotProduct(ptsOZTemp2[i]-pEl[1]);
				indexOZ=i;
			}
		}
	}
	//reportNotice("\n indexOZ 2: "+ indexOZ);
	for (int i=0;i<ptsOZTemp2.length();i++){ //definitief uitlijnen
		if (i<indexOZ){
			ptsOZ[ptsOZTemp2.length()+i-indexOZ]=ptsOZTemp2[i];
		}else{
			ptsOZ[i-indexOZ]=ptsOZTemp2[i];
		}	
	}
	
	dXX = 5000000;
	dYY = 5000000;
	
	for (int i=0;i<ptsBZTemp.length();i++){ //X-coordinaten uitlijnen
		if(vxEl.dotProduct(ptsBZTemp[i]-pEl[0])-dXX<0.05){
			dXX=vxEl.dotProduct(ptsBZTemp[i]-pEl[0]);
			indexBZ=i;
		}
	}
	//reportNotice("\n indexBZ 1: "+ indexBZ);
	for (int i=0;i<ptsBZTemp.length();i++){ //tijdelijk uitsorteren
		if (i<indexBZ){
			ptsBZTemp2[ptsBZTemp.length()+i-indexBZ]=ptsBZTemp[i];
		}else{
			ptsBZTemp2[i-indexBZ]=ptsBZTemp[i];
		}	
	}
	
	dXX = 5000000;
	dYY = 5000000;
	
	for (int i=0;i<ptsBZTemp2.length();i++){ //X en y coordinaten uitlijnen
		if(vxEl.dotProduct(ptsBZTemp2[i]-pEl[0])-dXX<0.05){
			dXX=vxEl.dotProduct(ptsBZTemp2[i]-pEl[0]);
			if(vyEl.dotProduct(ptsBZTemp2[i]-pEl[1])-dYY<0.05){
				dYY=vyEl.dotProduct(ptsBZTemp2[i]-pEl[1]);
				indexBZ=i;
			}
		}
	}
	//reportNotice("\n indexBZ 2: "+ indexBZ);
	for (int i=0;i<ptsBZTemp2.length();i++){ //definitief uitlijnen
		if (i<indexBZ){
			ptsBZ[ptsBZTemp2.length()+i-indexBZ]=ptsBZTemp2[i];
		}else{
			ptsBZ[i-indexBZ]=ptsBZTemp2[i];
		}	
	}
	// einde hoekpunten van bovenplaat en onderplaat uitlijnen
	
	//hoekpunten bovenplaat en onderplaat verbinden
	for (int i=0;i<ptsBZTemp.length();i++){
		
		PLine plnPts(_XW);
		plnPts.addVertex(ptsBZ[i]);
		plnPts.addVertex(ptsOZ[i]);
		plnPts.transformBy(csSingle2Main);
		plnPts.transformBy(ms2ps);
		dpHoekOZBZ.draw(plnPts);
	}
	
	PLine pOZ;
	for(int i=0;i<ptsOZ.length();i++){
		pOZ.addVertex(ptsOZ[i]);
	}
	
	pOZ.addVertex(ptsOZ[0]);
	pOZ.transformBy(csSingle2Main);
	pOZ.transformBy(ms2ps);
	dpOZ.draw(pOZ);
	
	PlaneProfile plPP(pOZ);
	Hatch plhatchNET("SOLID",U(1));
	dpOZH.draw(plPP,plhatchNET);
	
	PLine pBZ;
	for(int i=0;i<ptsBZ.length();i++){
		pBZ.addVertex(ptsBZ[i]);
	}
	
	pBZ.addVertex(ptsBZ[0]);
	pBZ.transformBy(csSingle2Main);
	pBZ.transformBy(ms2ps);
	dpBZ.draw(pBZ);

}

//---------------------------------------------------------- EINDE INLEZEN EN VERWERKEN PLATEN ------------------------------------------------------

//---------------------------------------------------------- BEGIN TEKENEN BALKEN ------------------------------------------------------

for( int e=0;e<arElSingle.length();e++ ){
	//Element
	Element el = arElSingle[e];
	CoordSys csInMulti = arCsSingle[e];
	Point3d ptInMulti = csInMulti.ptOrg();
	Vector3d vxInMulti = csInMulti.vecX();
	Vector3d vyInMulti = csInMulti.vecY();
	Vector3d vzInMulti = csInMulti.vecZ();
	
//	reportNotice(TN("element")+e +" with number: "+el.number()) ;
	
	//Coordsys element
	CoordSys csEl = el.coordSys();
	Point3d ptEl = csEl.ptOrg();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
//	reportNotice(TN("coordsys")+csInMulti);

	//Transformation single to main
	CoordSys csSingle2Main;
	csSingle2Main.setToAlignCoordSys(
		ptEl, vxEl, vyEl, vzEl, 
		ptInMulti, vxInMulti, vyInMulti, vzInMulti
	);
	//Main to single
	CoordSys csMain2Single = csSingle2Main;
	csMain2Single.invert();

	//Lines used to filter points
	Line lnElX(ptEl, vxEl);
	Line lnElY(ptEl, vyEl);
	Line lnElZ(ptEl, vzEl);
	
	//balken tekenen met een balkcode
	Plane pnEl(csEl.ptOrg(), vzEl);
	Beam arBm[] = el.beam();
	PlaneProfile ppEl(csEl);
	int nRings;
		
	for( int i=0;i<arBm.length();i++ ){
		if (arBm[i].beamCode()!=""){
			Beam bm = arBm[i];
			PlaneProfile ppBmBottomFace = bm.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(Plane(el.ptOrg() - vzEl * U(500), vzEl), U(1000));
			ppBmBottomFace.transformBy(csSingle2Main);
			ppBmBottomFace.transformBy(ms2ps);
			dpExtraB.draw(ppBmBottomFace);
		}
	}
	
	//doorstekende ribben tekenen
	String sbeamcut="";
	double dLengte=0;
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
			
		if (bm.beamCode()==""){
			if (bm.dL()>dLengte){
				if (bm.strCutN().right((bm.strCutN().length()-1)-bm.strCutN().find(">",0))=="0.00"){
					dLengte=bm.dL();
					sbeamcut=bm.strCutN();
					sbeamcut=sbeamcut.left(sbeamcut.find(">",0));
				}
			}
		}
	
		double Zd=bm.dD(vzEl)-0.01;
		double Zds;
		Sheet sOz[] = el.sheet(nZoneOZ);
		Sheet sBz[] = el.sheet(nZoneBZ);
		PlaneProfile ppBmFace;
		PlaneProfile ppBmFace2;
	
		for(int j=0;j<sOz.length();j++){
			ppBmFace = sOz[j].profShape(); 
		}
		for(int j=0;j<sBz.length();j++){
			ppBmFace2 = sBz[j].profShape(); 
		}
			
		int suc1 = ppBmFace.unionWith(ppBmFace2);
		PlaneProfile ppBmBottomFace = bm.envelopeBody(TRUE, TRUE).extractContactFaceInPlane(Plane(el.ptOrg() - vzEl * U(500), vzEl), U(1000));
		
		int suc2 = ppBmBottomFace.subtractProfile(ppBmFace);
	
		if (ppBmBottomFace.numRings()>0){
			nRings=ppBmBottomFace.numRings();

			ppBmBottomFace.transformBy(csSingle2Main);
			ppBmBottomFace.transformBy(ms2ps);
			dpDSR.draw(ppBmBottomFace);
		}
	}
}
//---------------------------------------------------------- EINDE TEKENEN BALKEN ------------------------------------------------------





#End
#BeginThumbnail

#End
