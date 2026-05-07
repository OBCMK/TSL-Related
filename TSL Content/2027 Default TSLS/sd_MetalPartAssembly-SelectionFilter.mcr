#Version 8
#BeginDescription
This TSL rejects all tsl's which do not match the criteria of a metal part assembly tsl
Do not insert to drawing, only applicable to a multipage style


/// Version 1.0   th@hsbCAD.de   07.10.2011
/// initial
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This TSL rejects all tsl's which do not match the criteria of a metal part assembly tsl
/// </summary>

/// <remark Lang=en>
/// Do not insert to drawing, only applicable to a multipage style
/// </remark>

/// History
/// Version 1.0   th@hsbCAD.de   07.10.2011
/// initial

	int bInDebug = false;
	if (bInDebug) reportNotice("\n"+scriptName()+": ");
	
	if (_Entity.length()==0) 
	{
	   if (bInDebug) reportNotice("No entities in selection set.");
	   return; // do not do anything
	}
	
// take copy of _Entity array
	Entity arAll[_Entity.length()];
	for (int i=0; i<_Entity.length(); i++) 
	   	arAll[i] = _Entity[i];

// reset content of _Entity
	_Entity.setLength(0);

	
// filter the tsl's according to the conditions
	for (int i=0; i<arAll.length(); i++) 
	{
	   TslInst tsl = (TslInst)arAll[i];
	   if (!tsl.bIsValid() || tsl.map().hasInt("isAssembly")) 
		{
	      if (bInDebug) reportNotice("Not an assembly definition in the selection set.");
	      continue; 
	   }
		else
			_Entity.append(tsl);
	}// next i entity
		
// finally report what we have got in debug
	if (bInDebug) reportNotice("_Entity length: "+_Entity.length());



#End
#BeginThumbnail

#End
