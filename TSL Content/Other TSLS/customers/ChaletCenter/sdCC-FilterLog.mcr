#Version 8
#BeginDescription
/// Version 1.2   th@hsbCAD.de   16.02.2010
/// new filter mechanism



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL rejects all beams which do not match a type given by the map entry for shopdrawings.
/// </summary>

/// <remark Lang=en>
/// Do not insert to drawing, only applicable to a multipage style
/// </remark>

/// <remark Lang=en>
/// Requires hsbCAD2009+ (build 14.4.6) and hsbCAD2010 (build 15.1.26) or higher
/// </remark>

/// History 
/// Version 1.2   th@hsbCAD.de   16.02.2010
/// new filter mechanism
/// Version 1.1   th@hsbCAD.de   10.06.2009

	int bInDebug = false;
	if (bInDebug) reportNotice("\n"+scriptName()+": ");
	
if (_Entity.length()==0) {
   if (bInDebug) reportNotice("No entities in selection set.");
   return; // do not do anything
	}

// take copy of _Entity array
	Entity arAll[_Entity.length()];
	for (int i=0; i<_Entity.length(); i++) 
	   	arAll[i] = _Entity[i];

// reset content of _Entity
	_Entity.setLength(0);


// get type from map, default is _kLog
	int type = _kLog;//
	if (_Map.hasString("Beamtype"))
		type = _BeamTypes.find(_Map.getString("Beamtype"));
	
// filter the beams according to the conditions
	for (int i=0; i<arAll.length(); i++) 
	{
	   Beam bm = (Beam)arAll[i];
	   if (!bm.bIsValid()) {
	      if (bInDebug) reportNotice("Not a beam in selection set.");
	      continue; 
	   }
		if (bm.type()!=type ) 
		{
			if (bInDebug) reportNotice("Type " + bm.type() + " does not match filter type " + type);
      		continue; 
		}
		else 
		{
			if (bInDebug) reportNotice("Beam with type accepted.");
	}
	
   
// add the entities back to _Entity which need to be kept in the selection
   if (bInDebug) reportNotice("\nKeep beam: "+bm);
   _Entity.append(bm);
	}	

	if (bInDebug) reportNotice("_Entity length: "+_Entity.length());





#End
#BeginThumbnail




#End
