#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
12.06.2009  -  version 1.0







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
/// This tsl places an angled iron at the t-connection of the two selected beams
/// </summary>

/// <insert>
/// Select two beams
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="12.06.2009"></version>

/// <history>
/// AS - 1.00 - 12.06.2009 	- Pilot version
/// </history>

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Dimension style used
PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

//Position section
String arSPosition[] = {T("|Left|"), T("|Right|"), T("|Bottom|"), T("|Top|")};
PropString sPosition(1, arSPosition, T("|Position|"));

PropDouble dOffsetToElement(0, U(500), T("|Offset from element|"));
PropDouble dBetweenSections(1, U(100), T("|Distance between sections|"));

double dSectionDepth = U(100);

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);
//Resolve properties
int nPosition = arSPosition.find(sPosition,0);

//Insert
if( _bOnInsert ){
	if( _kExecuteKey == "" )
		showDialog();
	
	_Viewport.append(getViewport(T("|Select a viewport|"))); // select viewport
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

//Is there a viewport selected
if( _Viewport.length()==0 ){
	eraseInstance();
	return;
}
Viewport vp = _Viewport[0];

// check if the viewport has hsb data
Element el = vp.element();
if (!el.bIsValid()) return;

//Coordinate system
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
double dVpScale = ps2ms.scale();

//Element coordSys
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Lines for sorting
Line lnX(ptEl, vxEl);
Line lnY(ptEl, vyEl);

//Display
Display dp(-1);
dp.dimStyle(sDimStyle, dVpScale); // dimstyle was adjusted for display in paper space, sets textHeight

//Get all the openings
PlaneProfile ppEl = el.profNetto(0);
PLine arPlEl[] = ppEl.allRings();
int arBRingIsOpening[] = ppEl.ringIsOpening();

//Points for sections
Point3d arPtSection[0];
for( int i=0;i<arPlEl.length();i++ ){
	int bIsOpening = arBRingIsOpening[i];
	if( !bIsOpening )
		continue;
	
	PLine plEl = arPlEl[i];	
	Point3d ptOp = Body(plEl, vzEl).ptCen();
	arPtSection.append(ptOp);
}

//All genbeams
GenBeam arGBm[] = el.genBeam();

//Extremes of element outline
Point3d arPtOutline[0];
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	Body bdGBm = gBm.envelopeBody();
	arPtOutline.append(bdGBm.allVertices());
}
Point3d arPtOutlineX[] = lnX.orderPoints(arPtOutline);
Point3d arPtOutlineY[] = lnY.orderPoints(arPtOutline);
if( arPtOutlineX.length() * arPtOutlineY.length() == 0 )
	return;
Point3d ptL = arPtOutlineX[0];
Point3d ptR = arPtOutlineX[arPtOutlineX.length() - 1];
Point3d ptB = arPtOutlineY[0];
Point3d ptT = arPtOutlineY[arPtOutlineY.length() - 1];



for( int i=0;i<arPtSection.length();i++ ){
	Point3d ptSection = arPtSection[i];
	//Point in paperspace
	Point3d ptSectionPS = ptSection;
	ptSectionPS.transformBy(ms2ps);
	
	//Section in modelSpace
	CoordSys csSection;
	Point3d ptVisualization = _Pt0;
	Vector3d vxVisualization = _YW;
	Vector3d vyVisualization = _XW;
	Vector3d vzVisualization = _ZW;
	
	if( nPosition < 2 ){
		csSection = CoordSys(ptSectionPS, _YW, _ZW, _XW);
		
		//Left?
		ptVisualization = ptSection - vxEl * (vxEl.dotProduct(ptSection - ptL) + dOffsetToElement + i * dBetweenSections);
		if( nPosition == 1 ){//Right
			ptVisualization = ptSection + vxEl * (vxEl.dotProduct(ptR - ptSection) + dOffsetToElement + i * dBetweenSections);
			vyVisualization = -_XW;
		}
	}
	else{
		csSection = CoordSys(ptSectionPS, _XW, _ZW, -_YW);
		
		//Bottom?
		ptVisualization = ptSection - vyEl * (vyEl.dotProduct(ptSection - ptB) + dOffsetToElement + i * dBetweenSections);
		vxVisualization = _XW;
		vyVisualization = _YW;
		if( nPosition == 3 ){//Top
			ptVisualization = ptSection + vyEl * (vyEl.dotProduct(ptT - ptSection) + dOffsetToElement + i * dBetweenSections);
			vyVisualization = -_YW;
		}
	}
	
	ptVisualization.transformBy(ms2ps);
	ptVisualization.vis();
	
	CoordSys csVisualization(ptVisualization, vxVisualization, vyVisualization, vzVisualization);
	
	CoordSys csSectionToVisualization = csSection;
	csSectionToVisualization.invert();
	csSectionToVisualization.transformBy(csVisualization);
	
	//Transform to model
	csSection.transformBy(ps2ms);
	Vector3d vxSection = csSection.vecX();
	Vector3d vySection = csSection.vecY();
	Vector3d vzSection = csSection.vecZ();
	vxSection.normalize();
	vySection.normalize();
	vzSection.normalize();
	
	Body bdSection(ptSection, vxSection, vySection, vzSection, U(50000), U(500),dSectionDepth, 0, 0, 0);
	for( int j=0;j<arGBm.length();j++ ){
		GenBeam gBm = arGBm[j];
		Body bdGBm = gBm.realBody();
		
		if( bdGBm.hasIntersection(bdSection) ){
			bdGBm.intersectWith(bdSection);
			bdGBm.transformBy(ms2ps);
			bdGBm.transformBy(csSectionToVisualization);
			dp.color(gBm.color());
			dp.draw(bdGBm);
		}
	}
	
	
}





#End
#BeginThumbnail

#End
