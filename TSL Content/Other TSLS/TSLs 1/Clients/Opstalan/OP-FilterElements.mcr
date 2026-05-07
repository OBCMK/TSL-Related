#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.06.2009  -  version 1.1

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// When generating shopdrawings for a module, beams are selected.
/// This filter will reject the element if it is not valid or when the quantity is set to 0
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.01" date="17.06.2009"></version>

/// <history>
/// AS - 1.00 - 16.06.2009 - Pilot version
/// AS - 1.01 - 17.06.2009 - Ignore entity if quantity is set to 0
/// </history>


// When generating shopdrawings for a module, beams are selected.
// This filter will reject the element if it is not valid or when the quantity is set to 0

int bInDebug = TRUE;
if( bInDebug )
	reportMessage("\n"+scriptName()+": ");

if (_Entity.length()==0) {
	if( bInDebug )
		reportMessage("No entities in selection set.");
	return; // do not do anything
}

Element el = (Element)_Entity[0];
if( !el.bIsValid() ){
	if( bInDebug )
		reportMessage("Not an element in selection set.");
	eraseInstance(); //Reject the selection
	return;
}

if( el.quantity() == 0 ){
	if( bInDebug )
		reportMessage(TN("|Quantity of element| ")+el.number()+T(" |is set to 0|."));
	eraseInstance(); //Reject the selection
	return;
}


#End
#BeginThumbnail


#End
