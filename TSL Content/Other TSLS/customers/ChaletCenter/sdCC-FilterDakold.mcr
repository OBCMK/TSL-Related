#Version 8
#BeginDescription
Version 1.1   th@hsbCAD.de   10.06.2009

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL rejects all beams which do not match a color given by the map entry for shopdrawings.
/// </summary>

/// <remark Lang=en>
/// Do not insert to drawing, only applicable to a multipage style
/// </remark>


	int bInDebug = false;
	if (bInDebug) reportNotice("\n"+scriptName()+": ");
	if (_Entity.length()==0) 
	{
		if (bInDebug) reportNotice("No entities in selection set.");
		return; // do not do anything
	}
	Beam bm = (Beam)_Entity[0];
	if (!bm.bIsValid()) 
	{
		if (bInDebug) reportNotice("Not a beam in selection set.");
		return; // do not do anything
	}
	
// get color from map, default is 242
	int nColor = 	242;
	if (_Map.hasString("Color"))
		nColor = _Map.getString("Color").atoi();

	if (bm.color()!=nColor) 
	{
		if (bInDebug) reportNotice("Beam in module set is not parallel with vecX.");
		eraseInstance(); // reject this selection set for shopdraw generation
		return;
	}
	else 
	{
		if (bInDebug) reportNotice("Module of beam accepted.");
	}


#End
#BeginThumbnail


#End
