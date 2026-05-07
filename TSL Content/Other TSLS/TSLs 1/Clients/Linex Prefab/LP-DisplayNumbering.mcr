#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
17.02.2010  -  version 1.0


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl displays the P-Numbers
/// </summary>

/// <insert>
/// Select an insertion point and a shopdraw view placeholder
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="17.02.2010"></version>

/// <history>
/// AS - 1.00 - 17.02.2010 	- Pilot version
/// </history>

PropString sDimStyle(0, _DimStyles, T("|Dimension style|"));
PropInt nColor(0, -1, T("|Color|"));

PropDouble dTxtHeight(0, U(10), T("|Text height|"));

String arSAlignment[] = {
	T("|Aligned with entity|"),
	T("|Horizontal|"),
	T("|Vertical|"),
	T("|Custom angle|")	
};
PropString sAlignment(1, arSAlignment, T("|Alignment|"));
PropDouble dCustomAngle(1, 270, T("|Custom angle|"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("|Select a viewport|")));
	return;
}

if( _Viewport.length() == 0 ){
	eraseInstance();
	return;
}
// get the viewport
Viewport vp = _Viewport[0];
Element el = vp.element();

// check if viewport has hsbData
if( !el.bIsValid() )
	return;

int nAlignment = arSAlignment.find(sAlignment,0);

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps

Display dp(nColor);
dp.dimStyle(sDimStyle, ps2ms.scale()); // dimstyle was adjusted for display in paper space, sets textHeight
dp.textHeight(dTxtHeight);

GenBeam arGBm[] = el.genBeam();

for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	
	Vector3d vxTxt = gBm.vecX();
	vxTxt.transformBy(ms2ps);
	Vector3d vyTxt = gBm.vecY();
	vyTxt.transformBy(ms2ps);
	if( nAlignment == 1 ){ // horizontal
		vxTxt = _XW;
		vyTxt = _YW;
	}
	else if( nAlignment == 2 ){ // vertical
		vxTxt = _YW;
		vyTxt = -_XW;
	}
	else if( nAlignment == 3 ){ // custom angle
		vxTxt = _XW.rotateBy(dCustomAngle, _ZW);
		vyTxt = _ZW.crossProduct(vxTxt);
	}
	
	Point3d ptTxt = gBm.ptCen();
	ptTxt.transformBy(ms2ps);
	
	String sTxt = gBm.name("posnumandtext");
	String sTxtNumber = sTxt.token(1,"-");
	while( sTxtNumber.getAt(0) == '0' )
		sTxtNumber.trimLeft("0");
	
		
	dp.draw("P-"+sTxtNumber, ptTxt, vxTxt, vyTxt, 0, 0, _kDevice);
}


#End
#BeginThumbnail

#End
