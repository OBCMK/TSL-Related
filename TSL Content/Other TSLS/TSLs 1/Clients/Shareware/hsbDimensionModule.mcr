#Version 8
#BeginDescription
Dimensions the beams of a module. The origin point of the dimension is the point closest to the insertion point of this tsl. 
This tsl can be added to a shopdraw layout, modelspace or paperspace. 

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// v1.2: TH 18jun10: header descr added
// v1.0: KR 28jan08: Initial version.
//

Unit(1,"mm");

String sModelSpace = T("|model space|");
String sPaperSpace = T("|paper space|");
String sShopdrawSpace = T("|shopdraw multipage|");
String sArSpace[] = {sModelSpace , sPaperSpace , sShopdrawSpace };
PropString sSpace(0,sArSpace,T("|Drawing space|"));

String sArShowOpening[] = {
	T("|yes|"), 
	T("|no|"), 
	T("|yes|") + " + " + T("|dimension line|"), 
	T("|no|") + " + " + T("|dimension line|")
	};
PropString sShowOpening(7, sArShowOpening, T("|Opening dimension|"),1);
int iShowOpening= sArShowOpening.find(sShowOpening,0);
int bShowOpeningData = (iShowOpening==0 || iShowOpening==2);
int bShowOpeningDim = (iShowOpening==2 || iShowOpening==3);

String sArDirection[] = { T("|horizontal|"), T("|vertical|") };
PropString sDirection(1,sArDirection,T("|Dimension direction|"));
int kHorizontal=0, kVertical = 1;
int nDirection = sArDirection.find(sDirection,0);

String sArPointType[]={T("|left|"),T("|center|"),T("|right|"), T("|left and right|"), T("|maximum|")};
int nArPointType[]={_kLeft, _kCenter, _kRight, _kLeftAndRight, _kLeftAndRight};
PropString sPointType(4,sArPointType,T("|Beam points|"));
int nPointType = nArPointType[sArPointType.find(sPointType,0)];
int bPointTypeMaximum = (sArPointType.find(sPointType,0)==4);

String sAr2[] = {
	T("|delta perpendicular|"),
	T("|delta parallel|"),
	T("|running perpendicular|"),
	T("|running parallel|"), 
	T("|both perpendicular|"),
	T("|both parallel|"), 
	T("|delta parallel, running perpendicular|"), 
	T("|delta perpendicular, running parallel|")
	};
PropString s2(2,sAr2,T("|Orientation|"));
int nAr2Delta[] = {_kDimPerp, _kDimPar,0,0,_kDimPerp,_kDimPar,_kDimPar,_kDimPerp};
int nAr2Cum[] = {0,0,_kDimPerp, _kDimPar,_kDimPerp,_kDimPar,_kDimPerp,_kDimPar};
int n2Delta = nAr2Delta[sAr2.find(s2,0)];
int n2Cum = nAr2Cum[sAr2.find(s2,0)];

String sArDeltaOnTop[] = { T("|no|"), T("|yes|") };
PropString sDeltaOnTop(3, sArDeltaOnTop, T("|Delta on top|"),1);
int nDeltaOnTop= sArDeltaOnTop.find(sDeltaOnTop,0);

String sArDimStyles[0]; sArDimStyles= _DimStyles;
PropString sDimStyle(6,sArDimStyles,T("|Dimension style|"));

PropInt nDimColor(2,92,T("|Color|"));
if (nDimColor < -1 || nDimColor > 255) nDimColor.set(-1); 

// ---------------------------------------------------------

if (_bOnInsert) {
	if (insertCycleCount()>1) { eraseInstance(); return; } // only insert once
	showDialog();
  _Pt0 = getPoint(T("|Select location of dim line|")); // select point

	if (sSpace==sModelSpace) {
		Element el = getElement	();
		_Element.append(el);
	}
	else if (sSpace==sPaperSpace){
  		Viewport vp = getViewport(T("|Select the viewport from which the element is taken|")); // select viewport
		_Viewport.append(vp);
	}
	else if (sSpace==sShopdrawSpace){
		Entity ent = getShopDrawView(T("|Select the view entity from which the module is taken|")); // select ShopDrawView
		_Entity.append(ent);
	}

	return;
}

// determine the space type depending on the contents of _Entity[0] and _Viewport[0]
{
	if (_Viewport.length()>0)
		sSpace.set(sPaperSpace);
	else if (_Entity.length()>0 && _Entity[0].bIsKindOf(ShopDrawView()))
		sSpace.set(sShopdrawSpace);
	else
		sSpace.set(sModelSpace);
	sSpace.setReadOnly(TRUE);
}

int bError = 0; // 0 means FALSE = no error

// set of variables that change depending on the type of space
CoordSys ms2ps; // default to identity transformation
GenBeam arGBeam[0];
Element el;

if (sSpace==sShopdrawSpace) 
{
	ShopDrawView sv;
	if (_Entity.length()>0) sv = (ShopDrawView)_Entity[0];
	if (!bError && !sv.bIsValid()) bError = 1;
			
	// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sv);// find the viewData for my view
	if (!bError && nIndFound<0) bError = 2; // no viewData found
	
	if (!bError) {
		ViewData vwData = arViewData[nIndFound];
		Entity arEnt[] = vwData.showSetEntities();
		
		// collect all the module beams
		for (int i = 0; i < arEnt.length(); i++){
			Entity ent = arEnt[i];
			
			if (arEnt[i].bIsKindOf(GenBeam())) { // take only genbeams
				GenBeam gbX = (GenBeam)arEnt[i];
				if (gbX .module()!="") { // take only module beams
					arGBeam.append(gbX);
					el = gbX.element();
				}
			}
		}
		
		ms2ps = vwData.coordSys(); // transformation to view
	}
}

// if it is a viewport
else if (sSpace==sPaperSpace)
{
	if (!bError && _Viewport.length()==0) bError = 3;
	if (!bError) {
		Viewport vp = _Viewport[0];
		el = vp.element();	
		GenBeam arGBeamEl[] = el.genBeam();
		
		// find all module beams
		for (int g=0; g<arGBeamEl.length(); g++) {
			GenBeam gb = arGBeamEl[g];
			if (gb.module()!="") {
				arGBeam.append(gb);
			}
		}
				
		ms2ps = vp.coordSys();
	}
}

else if (sSpace==sModelSpace)
{
	if (!bError && _Element.length()==0) bError = 4;
	if (!bError) {
		el = _Element[0];
		GenBeam arGBeamEl[] = el.genBeam();
		
		// find all module beams
		for (int g=0; g<arGBeamEl.length(); g++) {
			GenBeam gb = arGBeamEl[g];
			if (gb.module()!="") {
				arGBeam.append(gb);
			}
		}
	}
}

// ---


if (!bError && !el.bIsValid()) bError = 5;
if (!bError && arGBeam.length()==0) bError = 6;

if (_bOnDebug) reportMessage("Number of genbeams found in module "+arGBeam.length());

// coordinate system variables
CoordSys csEl = el.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();
Point3d ptEl = csEl.ptOrg();

Vector3d vxElPs = vxEl; vxElPs.transformBy(ms2ps);
Vector3d vyElPs= vyEl; vyElPs.transformBy(ms2ps);
Vector3d vzElPs= vzEl; vzElPs.transformBy(ms2ps);
Line lnElX(ptEl,vxEl);


// if modelspace, project _Pt0 onto element
if (sSpace==sModelSpace) 
	_Pt0 -= vzEl.dotProduct(_Pt0-ptEl)*vzEl;
Point3d pt0Ms = _Pt0; // _Pt0 is in fact a point in paperspace (if (sSpace==sModelSpace) ps2ms is identity transformation anyway 
pt0Ms.transformBy(ps2ms);


// direction of dim in MS
Vector3d vDimX = _XW;
Vector3d vDimY = _YW;
vDimX.transformBy(ps2ms);
vDimY.transformBy(ps2ms);
if (sSpace==sModelSpace) {
	vDimX = vxEl;
	vDimY = vyEl;
}
if (nDirection==kVertical) {
	Vector3d vTemp = vDimX;
	vDimX = vDimY;
	vDimY = -vTemp;
}

// Dimension read direction in PS
Vector3d vDimReadPS = -_XW + _YW;
if (sSpace==sModelSpace) {
	vDimReadPS = -vxEl + vyEl;
} 


// collect the openings to be dimensioned
Opening opAr[0]; // list of openings, could be none, only one, or multiple
if (sSpace==sShopdrawSpace) {
	// find an approximate center point of the opening from the centerpoints of the beams
	Point3d ptCenOpeningApprox;
	if (!bError) {
		Point3d pnts[arGBeam.length()];
		for (int g=0; g<arGBeam.length(); g++) {
			GenBeam gb = arGBeam[g];
			pnts[g] = gb.ptCen();
		}
		pnts = lnElX.orderPoints(pnts,U(0.1));
		if (pnts.length()>0) {
			Point3d pt1 = pnts[0];
			Point3d pt2 = pnts[pnts.length()-1];
			ptCenOpeningApprox= pt1 + 0.5*(pt2-pt1);
		}
		else bError = 7;
	}
	
	// find an opening that covers the approximate center (in element x direction)
	if (!bError) {
		Opening opTheOne;
		Opening arOpEl[] = el.opening();
		for (int o=0; o<arOpEl.length(); o++) {
			Opening open = arOpEl[o];
			Point3d pnts[] = open.plShape().vertexPoints(TRUE);
			pnts = lnElX.orderPoints(pnts,U(1));
			if (pnts.length()>0) {
				Point3d pt1 = pnts[0];
				Point3d pt2 = pnts[pnts.length()-1];
				// check if the point ptCenOpeningApp is in between pt1 and pt2 (use the sign of dotproducts for that)
				if (vxEl.dotProduct(ptCenOpeningApprox-pt1)*vxEl.dotProduct(ptCenOpeningApprox-pt2) < 0) { // point is in between
					opTheOne = open;
					break; // found the one, stop looking
				}
			}
		}
		if (opTheOne.bIsValid()) {
			opAr.append(opTheOne);
		}
	}
}
else { // sPaperSpace or sModelSpace
	if (!bError)
		opAr = el.opening();
}


// Display
setMarbleDiameter(U(4));// set the diameter of the 3 circles, shown during dragging

// dimstyle scale need to be set correct according to the space
double dScale = ps2ms.scale();

Display dp(nDimColor);
dp.dimStyle(sDimStyle,dScale); // dimstyle was adjusted for display in paper space, sets textHeight

// draw the opening information
if (!bError) {
	if (bShowOpeningData || bShowOpeningDim) {
	
		// check if this view can support opening data
		Vector3d vDimZ = vDimX.crossProduct(vDimY);
		if (!vDimZ.isParallelTo(vzEl)) { // report to user that properties are not compatible with view
			reportMessage(TN("|This view cannot support to show opening info. Wrong orientation.|"));
		}
		else {
			
			// orient the vDimOpX with vxEl
			Vector3d vDimOpXMs = vDimX;
			Vector3d vDimOpYMs = vDimY;
			if (abs(vDimY.dotProduct(vxEl))>abs(vDimX.dotProduct(vxEl))) {
				vDimOpXMs = vDimY;
				vDimOpYMs = vDimX;
			}
			
			Vector3d vDimOpXPs = vDimOpXMs;
			Vector3d vDimOpYPs = vDimOpYMs;
			vDimOpXPs.transformBy(ms2ps);
			vDimOpYPs.transformBy(ms2ps);
			
			for (int o=0; o<opAr .length(); o++) {
				Opening open = opAr [o];
				
				CoordSys csOp = open.coordSys();
				PLine plop = open.plShape();
				Point3d pOp[] = plop.vertexPoints(TRUE);
				//START Opening Description
				if(bShowOpeningData) {
					Vector3d vSym = pOp[2] - pOp[0];
					vSym.normalize();
					Point3d pTxt = (pOp[2] + pOp[0])/2;
					vSym.transformBy(ms2ps);
					pTxt.transformBy(ms2ps);
					dp.draw(open.height() + "/" + open.width(),      pTxt,vDimOpXPs,vDimOpYPs,0,4);
					dp.draw(T("|sill height:|") + open.sillHeight(), pTxt,vDimOpXPs,vDimOpYPs,0,7);
					dp.draw(T("|head height:|") + open.headHeight(), pTxt,vDimOpXPs,vDimOpYPs,0,10);
					
					// append detCode
					OpeningSF opSf = (OpeningSF)open;
					if (opSf.bIsValid())
					{
						dp.color(1);
						dp.draw( ElementWallSF().findDescriptionForDetCode(opSf.descrPlate()), pTxt,vDimOpXPs,vDimOpYPs,0,13);
						dp.color(nDimColor);
					}
				}
				if(bShowOpeningDim) {
				
					Point3d pOpRef[0];
					//pOpRef.append(pRef);
					pOpRef.append(pOp);
					Display dpOp(nDimColor);
					dpOp.dimStyle(sDimStyle,dScale);
					Point3d ptDimLineLocation = csOp.ptOrg() + vxEl * U(100)+ vyEl * U(100);
					{
						DimLine lnOpMs(ptDimLineLocation, vDimOpXMs, vDimOpYMs);
						Dim dimOp(lnOpMs,pOpRef,"<>","<>",TRUE,FALSE); // def in MS
						dimOp.transformBy(ms2ps); // transfrom the dim from MS to PS
						dimOp.setReadDirection(vDimReadPS);
						dimOp.setDeltaOnTop(nDeltaOnTop);
						dpOp.draw(dimOp);
					}
					{
						DimLine lnOpMs(ptDimLineLocation, vDimOpYMs, -vDimOpXMs);
						Dim dimOp(lnOpMs,pOpRef,"<>","<>",TRUE,FALSE); // def in MS
						dimOp.transformBy(ms2ps); // transfrom the dim from MS to PS
						dimOp.setReadDirection(vDimReadPS);
						dimOp.setDeltaOnTop(nDeltaOnTop);
						dpOp.draw(dimOp);
					}
				}	
			}		
		}
	}
}

// there is one centerpoint taken to descide between top and bottom points for the dimension line
Point3d ptOpeningCenter; 
if (!bError) {
	if (opAr.length()>0) {
			Opening opTheOne = opAr[0];
			Point3d pnts[] = opTheOne.plShape().vertexPoints(TRUE);
			ptOpeningCenter.setToAverage(pnts);
	}
	else
		bError = 8;
}


// filter out the beams that are on the correct side of the ptOpeningCenter point
GenBeam arGBeamDim[0];
if (!bError) {
	if (nDirection==kVertical) {
		// don not filter any beams, just dimension all
		arGBeamDim= arGBeam;
	}
	else { // must be top or bottom
		Vector3d vecOk = vyEl;
		if (vecOk.dotProduct(ptOpeningCenter-pt0Ms)<0) vecOk = -vecOk;
		
		// descide upon the end points of the beam
		for (int b=0; b<arGBeam.length(); b++) {
			Beam bm = (Beam) arGBeam[b];
			if (!bm.bIsValid()) continue;
			Point3d ptL = bm.ptCen()+0.5*bm.dL()*bm.vecX();
			Point3d ptR = bm.ptCen()-0.5*bm.dL()*bm.vecX();
			if ((vecOk.dotProduct(ptL-ptOpeningCenter)<0)||(vecOk.dotProduct(ptR-ptOpeningCenter)<0)) {
				arGBeamDim.append(bm);
			}
		}
	}
	
}

// draw the dimension line to dimension the beams
if (!bError) 
{
	// need to orient the points from the insertion point pt0Ms on.
	// also use the ptOpeningCenter to decide direction
	Vector3d vecOrient = vDimX;
	if (vecOrient.dotProduct(ptOpeningCenter-pt0Ms)<0) 
		vecOrient = -vecOrient;
			
	DimLine lnMs(pt0Ms, vDimX, vDimY );// dimline in model space	
	Point3d pntsMs[] = lnMs.collectDimPoints(arGBeamDim,nPointType);
	
	// project points on XY plane
	Vector3d vDimZ = vDimX.crossProduct(vDimY);
	pntsMs = Plane(pt0Ms,vDimZ).projectPoints(pntsMs);
	
	Line lnOrder(pt0Ms, vecOrient);
	pntsMs = lnOrder.orderPoints(pntsMs,U(0.1));
	
	// if dimension only min max, then replace the array of points with just the first and last one
	if (bPointTypeMaximum && pntsMs.length()>2) {
		Point3d ptMM[0];
		ptMM.append(pntsMs[0]);
		ptMM.append(pntsMs[pntsMs.length()-1]);
		pntsMs = ptMM;
	}

	Dim dim(lnMs,pntsMs,"<>","<>",n2Delta,n2Cum); // def in MS
	dim.transformBy(ms2ps); // transfrom the dim from MS to PS
	dim.setReadDirection(vDimReadPS);
	dim.setDeltaOnTop(nDeltaOnTop);
	dp.draw(dim);

}

if (bError) {
	Vector3d vX = _XU, vY = _YU;
	if (nDirection==kVertical) { vX = _YU; vY = -_XU; }
	dp.draw(scriptName() + " has error code: "+ bError, _Pt0, vX, vY, 1,1);
}


#End
#BeginThumbnail


#End
