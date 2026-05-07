#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
04.02.2010  -  version 1.0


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
/// This tsl displays the weight of an element which is attached to the element. Its displayed at the layout.
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="04.02.2010"></version>

/// <history>
/// AS - 1.00 - 04.02.2010 -	Pilot version
/// </history>

PropString sDimStyle(0,_DimStyles, T("Dimension style"));

PropString sWeightTslName(1, "HSB-Weight", T("|TSL name|"));

if( _bOnInsert ){
	_Viewport.append(getViewport(T("Select a viewport")));
	_Pt0 = getPoint(T("Select a point"));
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return; }

Viewport vp = _Viewport[0];

// check if the viewport has hsb data
if (!vp.element().bIsValid()) return;

Element el = vp.element();

String sText;
Display dp(-1);
dp.dimStyle(sDimStyle);

TslInst arTsl[] = el.tslInst();
for( int i=0;i<arTsl.length();i++ ){
	TslInst tsl = arTsl[i];
	if( tsl.scriptName() == sWeightTslName )
		sText = tsl.propDouble(T("|Weight|"));
}

dp.draw( sText + " kg", _Pt0, _XW, _YW, 0, 0);




#End
#BeginThumbnail



#End
