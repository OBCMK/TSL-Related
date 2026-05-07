#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
13.03.2009  -  version 1.00

This tsl displays information for the openings in the layouts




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
/// This tsl hatches insulation
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="13.03.2009"></version>

/// <history>
/// AS - 1.00 - 13.03.2009 - Pilot version
/// </history>


//Script uses mm
double dEps = U(.01,"mm");

String sInsulationScriptName = "Myr-SingleInsulation";

PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));

PropString sHatch(1, _HatchPatterns, T("|Hatch Style|"));
PropDouble dHatch(0,  U(5), T("|Hatch Scale|"));
PropInt nColor(0, 1, T("Hatch Color"));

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
Element el = vp.element();

//If invalid no element is set to this viewport: return.
if( !el.bIsValid() )return;

//Coordsys of element
CoordSys csEl = el.coordSys();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Transformation matrices
CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();

//ViewportScale
double dVpScale = ps2ms.scale();

//Display
Display dp(nColor);
dp.dimStyle(sDimStyle, dVpScale);

Hatch hatch(sHatch, dHatch);

//Sheets from zone 5
Sheet arShZn5[] = el.sheet(5);

//Find angled Tilelaths
Sheet arShZn5Angled[0];
Sheet arShZn5Horizontal[0];

for( int i=0;i<arShZn5.length();i++ ){
	Sheet sh = arShZn5[i];
	Vector3d vxSh = sh.vecX();
	
	if( !vxSh.isParallelTo(vyEl) )
		arShZn5Angled.append(sh);
	else if( vxSh.isParallelTo(vyEl) )
		arShZn5Horizontal.append(sh);
}

//Order horizontal sheets
for(int s1=1;s1<arShZn5Horizontal.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vyEl.dotProduct(arShZn5Horizontal[s11].ptCen() - arShZn5Horizontal[s2].ptCen()) < 0  ){
			arShZn5Horizontal.swap(s2, s11);
			
			s11=s2;
		}
	}
}

//Find area to hatch
for( int i=0;i<arShZn5Angled.length();i++ ){
	Sheet shAngled = arShZn5Angled[i];
	
	//X-axis of angled sheet
	Vector3d vxSh = shAngled.vecX();
	//Centre point of the angled sheet
	Point3d ptShAngled = shAngled.ptCen();
	
	//Plane
	Plane pnShAngled(ptShAngled, vxSh);

	//Body	to hatch
	Body bdHatch = shAngled.realBody();
	
	//Hatch area centre point
	Point3d ptHatch;
	
	//find closest horizontal tile
	for( int j=(arShZn5Horizontal.length()-1);j>-1;j-- ){
		Sheet shHorizontal = arShZn5Horizontal[j];
		
		//Find horizontal just under the middel of th angled one
		if( vyEl.dotProduct(ptShAngled - shHorizontal.ptCen()) > 0 ){
			bdHatch.addPart(shHorizontal.realBody());
			
			Line lnHorizontal(shHorizontal.ptCen(), vxEl);
			ptHatch = lnHorizontal.intersect(pnShAngled,0);
			
			break;
		}
		
	}
	
	Body bdHatchArea(ptHatch, vxEl, vyEl, vzEl, U(500), U(500), U(1000));
	bdHatch.intersectWith(bdHatchArea);
	
	PlaneProfile ppSh = bdHatch.shadowProfile(Plane(csEl.ptOrg(), vzEl));
	ppSh.transformBy(ms2ps);
	
	dp.draw(ppSh, hatch);
}

#End
#BeginThumbnail


#End
