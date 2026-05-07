#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
10.07.2009  -  version 1.1


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Show the element number and optional the dwg location
/// </summary>

/// <insert>
/// Select a viewport
/// </insert>

/// <remark Lang=en>
/// -
/// </remark>

/// <version  value="1.01" date="10.07.2009"></version>

/// <history>
/// AS - 1.00 -  - Pilot version
/// AS - 1.01 - 10.07.2009 - Add overhang
/// </history>

PropString sDimStyle(0,_DimStyles, T("Dimension style"));

String arSYesNo[] = {T("|Yes|"), T("|No|")};
int arNYesNo[] = {_kYes, _kNo};
PropString sShowDwgName(1, arSYesNo, T("|Show dwg name|"));
int nShowDwgName = arNYesNo[arSYesNo.find(sShowDwgName)];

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

dp.draw( "Wand " + el.number(), _Pt0, _XW, _YW, -2, 0);
if( nShowDwgName )
	dp.draw( dwgFullName(), _Pt0, _XW, _YW, 1, 0);




#End
#BeginThumbnail



#End
