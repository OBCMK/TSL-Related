#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
23.04.2009  -  version 1.0
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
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

/// <version  value="1.00" date="23.04.2009"></version>

/// <history>
/// AS - 1.00 - 23.04.2009 - Pilot version
/// </history>

if( _Map.hasString("FloorGroup") ){
	Group grpFloor(_Map.getString("FloorGroup"));
	grpFloor.addEntity(_ThisInst, TRUE);
}
else{
	eraseInstance();
	return;
}
#End
#BeginThumbnail

#End
