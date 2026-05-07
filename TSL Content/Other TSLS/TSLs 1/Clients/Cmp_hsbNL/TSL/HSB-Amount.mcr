#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
07.10.2009  -  version 1.0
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
/// This tsl displays the amount of an element which is filled in at the element definition. Its displayed at the layout.
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.00" date="07.10.2009"></version>

/// <history>
/// AS - 1.00 - 07.10.2009 -	Pilot version
/// </history>

PropString sDimStyle(0,_DimStyles, T("Dimension style"));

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
String sCode = el.number();
Display dp(-1);
dp.dimStyle(sDimStyle);

dp.draw( el.quantity(), _Pt0, _XW, _YW, 0, 0);


#End
#BeginThumbnail

#End
