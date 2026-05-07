#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
09.12.2009  -  version 1.02

This tsl hatches the wooden plates in the layout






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
/// <summary Lang=en>
/// This tsl hatches plates
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.02" date="09.12.2009"></version>

/// <history>
/// AS - 1.00 - 17.03.2009 - Pilot version
/// AS - 1.01 - 17.03.2009 - Added outline and a range property
/// AS - 1.02 - 09.12.2009 - Also hatch beams of type 'sheeting'
/// </history>


//Script uses mm
double dEps = U(.01,"mm");

PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropString sHatch(1, _HatchPatterns, T("|Hatch Style|"));
PropDouble dHatch(0,  U(100), T("|Hatch Scale|"));
PropInt nColor(0, 40, T("Hatch Color"));

String arSRange[] = {T("|Selected element|"), T("|Floorgroup|")};
PropString sRange(2, arSRange, T("|Range|"));
int nRange = arSRange.find(sRange,0);

if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	
	showDialog();
	return;
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}

//Selected viewport
Viewport vp = _Viewport[0];
//Element in viewport
Element arEl[0];
if( nRange == 0 ){
	arEl.append(vp.element());
}
else if( nRange == 1 ){
	Group grpElem = vp.element().elementGroup();
	Group grpFloor(grpElem.namePart(0), grpElem.namePart(1),"");
	Entity arEntFloor[] = grpFloor.collectEntities(TRUE, Element(), _kModelSpace);
	for( int i=0;i<arEntFloor.length();i++ ){
		Element el = (Element)arEntFloor[i];
		if( el.bIsValid() ){
			arEl.append(el);
		}
	}
}

//Transformation matrices
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
//Scale
double dVpScale = ps2ms.scale();

//Vectors
//PS
Vector3d vxPs = _XW;
Vector3d vyPs = _YW;
Vector3d vzPs = _ZW;
//MS
Vector3d vxMs = vxPs;vxMs.transformBy(ps2ms);vxMs.normalize();
Vector3d vyMs = vyPs;vyMs.transformBy(ps2ms);vyMs.normalize();
Vector3d vzMs = vzPs;vzMs.transformBy(ps2ms);vzMs.normalize();

//Go over the elements
for( int e=0;e<arEl.length();e++ ){
	Element el = arEl[e];
	
	//If invalid no element is set to this viewport: return.
	if( !el.bIsValid() )return;
	
	//Coordsys of element
	CoordSys csEl = el.coordSys();
	Vector3d vxEl = csEl.vecX();
	Vector3d vyEl = csEl.vecY();
	Vector3d vzEl = csEl.vecZ();
	
	//Line
	Line lnZ(el.ptOrg(), vzMs);
	
	//Find extreme points
	Beam arBm[] = el.beam();
	Point3d arPtBm[0];
	for( int i=0;i<arBm.length();i++ )
		arPtBm.append(arBm[i].realBody().allVertices());
	
	//Order points
	Point3d arPtBmZ[] = lnZ.orderPoints(arPtBm);
	
	//Plane pnView
	Plane pnView(arPtBmZ[arPtBmZ.length() - 1] + vzMs * U(100), vzMs);
	
	//Display
	Display dp(-1);
	dp.dimStyle(sDimStyle, dVpScale);
	dp.color(nColor);
	
	//Sheets
	GenBeam arGBm[] = el.genBeam();
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		
		// is it a sheet in zone 0....
		Sheet sh = (Sheet)gBm;
		int bGenBeamIsValid = FALSE;
		if( sh.bIsValid() && sh.myZoneIndex() == 0 )
			bGenBeamIsValid = TRUE;
		
		// or is it a beam with type 'sheeting'
		Beam bm = (Beam)gBm;
		if( bm.bIsValid() && bm.type() == _kSheeting )
			bGenBeamIsValid = TRUE;
		
		// do the check
		if( !bGenBeamIsValid )
			continue;// no....!
		// yes...!
		
		// get body
		Body bdGBm = gBm.realBody();
		// create and transform the shadowprofile
		PlaneProfile ppGBm = bdGBm.shadowProfile(pnView);
		ppGBm.transformBy(ms2ps);
		// draw the profile
		dp.draw(ppGBm);
		// with a hatch
		dp.draw(ppGBm, Hatch(sHatch, dHatch/dVpScale));
	}
}


#End
#BeginThumbnail




#End
