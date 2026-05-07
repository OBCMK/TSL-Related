#Version 7
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
28.05.2009  -  version 1.1

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Calculate square meters of roofplanes
/// </summary>

/// <insert>
/// Select a set of roofplanes
/// Select a set of openings
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.01" date="28.05.2009"></version>

/// <history>
/// AS - 1.00 - 27.05.2009 - Pilot version
/// AS - 1.01 - 28.05.2009 - Update displays
/// </history>

PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropString sHatchPattern(1, _HatchPatterns, T("|Hatch pattern|"));
PropDouble dHatchScale(0, U(1), T("|Hatch scale|"));
PropInt nHatchColor(0, 3, T("|Hatch color|"));
PropDouble dHatchAngle(1, 90, T("|Hatch angle|"));
dHatchAngle.setFormat(_kAngle);

PropDouble dSawLoss(2, U(3), T("|Saw loss|"));

int nOpeningColor = 3;

//Display colors
int nColorTxt = 96;	//dpTxt

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}	
	
	//Select the roofplanes
	PrEntity ssRfPlane(T("|Select a set of roofplanes|"), ERoofPlane());
	if( ssRfPlane.go() ){
		Entity arEnt[] = ssRfPlane.set();
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			ERoofPlane rfPlane = (ERoofPlane)ent;
			if( rfPlane.bIsValid() )
				_Entity.append(rfPlane);
		}
	}
	
	//Select the openings
	PrEntity ssOpening(T("|Select roof openings|"), EntPLine());
	if( ssOpening.go() ){
		Entity arEnt[] = ssOpening.set();
		for( int i=0;i<arEnt.length();i++ ){
			Entity ent = arEnt[i];
			EntPLine entPLine = (EntPLine)ent;
			if( entPLine.bIsValid() && entPLine.color() == nOpeningColor )
				_Entity.append(entPLine);
		}
	}
	
	_Pt0 = getPoint(T("|Select point for table|"));
	
	showDialog();
	return;
}

//Check if there are entities selected
if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

//Display
//Text
Display dpTxt(nColorTxt);
dpTxt.dimStyle(sDimStyle);
dpTxt.addViewDirection(_ZW);
//Hatch
Display dpHatch(nHatchColor);
Hatch hatch(sHatchPattern,dHatchScale);
hatch.setAngle(dHatchAngle);

//Length for dimStyle
double dTxtLength = dpTxt.textLengthForStyle("100.00 m^2", sDimStyle);
double dTxtHeight = dpTxt.textHeightForStyle("100.00 m^2", sDimStyle);

//Get the roofplanes and the openings
ERoofPlane arRfPlane[0];
PLine arOpening[0];
for( int i=0;i<_Entity.length();i++ ){
	Entity ent = _Entity[i];
	//Is it a roofplane..?
	ERoofPlane rfPlane = (ERoofPlane)ent;
	if( rfPlane.bIsValid() )
		arRfPlane.append(rfPlane);
	
	//Is it a pline?
	EntPLine entPLine = (EntPLine)ent;
	if( entPLine.bIsValid() )
		arOpening.append(entPLine.getPLine());
}

//Draw roof
double arDArea[arRfPlane.length()];
for( int i=0;i<arRfPlane.length();i++ ){
	ERoofPlane rfPlane = arRfPlane[i];
	
	//CoordSys
	CoordSys csRfPlane = rfPlane.coordSys();
	Point3d ptRfPlane = csRfPlane.ptOrg();
	Vector3d vxRfPlane = csRfPlane.vecX();
	Vector3d vyRfPlane = csRfPlane.vecY();
	Vector3d vzRfPlane = csRfPlane.vecZ();
	
	//Plane
	Plane pnRfPlane(ptRfPlane, vzRfPlane);
	
	//Create plane profile
	PLine plRfPlane = rfPlane.plEnvelope();
	PlaneProfile ppRfPlane(csRfPlane);
	ppRfPlane.joinRing(plRfPlane, _kAdd);
	
	//Subtract openings
	for( int j=0;j<arOpening.length();j++ ){
		PLine plOpening = arOpening[j];
		plOpening.projectPointsToPlane(pnRfPlane, _ZW);
		ppRfPlane.joinRing(plOpening, _kSubtract);
	}
	
	//Store square meters
	double dAreaRfPlane = ppRfPlane.area()/1000000;//m^2
	arDArea[i] = dAreaRfPlane;
	
	//Draw square meters
	//Area
	String sAreaRfPlane;
	sAreaRfPlane.formatUnit(dAreaRfPlane, 2, 2);
	sAreaRfPlane += " m^2";
	dpHatch.draw(ppRfPlane);
	
	//Draw text
	//Center point txt
	Body bdRfPlane(plRfPlane,vzRfPlane);
	//Coordsys txt
	Point3d ptCenRfPlane = bdRfPlane.ptCen();
	CoordSys csTxt(ptCenRfPlane, vxRfPlane, _ZW.crossProduct(vxRfPlane), _ZW);
	Point3d ptTxt = csTxt.ptOrg();
	Vector3d vxTxt = csTxt.vecX();
	Vector3d vyTxt = csTxt.vecY();
	Vector3d vzTxt = csTxt.vecZ();
	//Draw txt
	dpTxt.draw(sAreaRfPlane, ptTxt, vxTxt, vyTxt, 0, 0, _kDevice);
	
	//No hatch at text location
	LineSeg lnSeg(ptCenRfPlane - vxTxt * .6 * dTxtLength - vyTxt * .6 * dTxtHeight, ptCenRfPlane + vxTxt * .6 * dTxtLength + vyTxt * .6 * dTxtHeight);
	PLine plTxt(_ZW);
	plTxt.createRectangle(lnSeg, vxTxt, vyTxt);
	plTxt.projectPointsToPlane(pnRfPlane, _ZW);
	ppRfPlane.joinRing(plTxt, _kSubtract);
		
	//Draw roofplane
	dpHatch.draw(ppRfPlane, hatch);
}

double dTotalAreaRfPlane;
Point3d ptArea = _Pt0;

//Text sizes
dTxtLength = dpTxt.textLengthForStyle("100.00", sDimStyle);
dTxtHeight = dpTxt.textHeightForStyle("100.00", sDimStyle);

//Create table
for( int i=0;i<arDArea.length();i++ ){
	double dAreaRfPlane = arDArea[i];
	dTotalAreaRfPlane += dAreaRfPlane;
	
//	String sAreaRfPlane;
//	sAreaRfPlane.formatUnit(dAreaRfPlane, 2, 2);	
//	
//	ptArea -= _YW * .6 * dTxtHeight;
//	dpTxt.draw(sAreaRfPlane, ptArea + _XW * 1.2 * dTxtLength, _XW, _YW, -1, 0);
//	dpTxt.draw("m^2", ptArea + _XW * 1.4 * dTxtLength, _XW, _YW, 1, 0);
//	ptArea -= _YW * .6 * dTxtHeight;
}


String sTotalAreaRfPlane;
sTotalAreaRfPlane.formatUnit(dTotalAreaRfPlane, 2, 2);
dpTxt.draw("Brutto oppervlak: " + sTotalAreaRfPlane, ptArea + _XW * 1.2 * dTxtLength, _XW, _YW, -1, -1.4);
dpTxt.draw("m^2", ptArea + _XW * 1.4 * dTxtLength, _XW, _YW, 1, -1.4);
ptArea -= _YW * 1.4 * dTxtHeight;

double dLoss = dTotalAreaRfPlane * dSawLoss/100;
String sLoss;
sLoss.formatUnit(dLoss, 2, 2);
dpTxt.draw("Zaagverlies ("+dSawLoss+" %): " + sLoss, ptArea + _XW * 1.2 * dTxtLength, _XW, _YW, -1, -1.4);
dpTxt.draw("m^2", ptArea + _XW * 1.4 * dTxtLength, _XW, _YW, 1, -1.4);
ptArea -= _YW * 1.4 * dTxtHeight;

double dResult = dTotalAreaRfPlane + dLoss;
String sResult;
sResult.formatUnit(dResult, 2, 2);
dpTxt.draw("Netto oppervlak: " + sResult, ptArea + _XW * 1.2 * dTxtLength, _XW, _YW, -1, -1.4);
dpTxt.draw("m^2", ptArea + _XW * 1.4 * dTxtLength, _XW, _YW, 1, -1.4);



#End
#BeginThumbnail


#End
