#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
17.06.2009  -  version 1.2

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 2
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

/// <version  value="1.02" date="17.06.2009"></version>

/// <history>
/// AS - 1.00 - 16.06.2009 - Pilot version
/// AS - 1.01 - 17.06.2009 - Ignore entity if quantity is set to 0
/// AS - 1.02 - 17.06.2009 - Filter options added for different shopdrawings (ElementType [0/1/2])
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

int nElementType = -1;
if( _Map.hasString("ELEMENTTYPE") ){
	nElementType = _Map.getString("ELEMENTTYPE").atoi();
}

String sElNumber = el.number();
String sPrefix = sElNumber.token(0, "-");

if( nElementType == 0 ){//Production
	if( sPrefix == "CMB" || sPrefix == "ME" ){
		if( bInDebug )
			reportMessage(TN("|Multi-elements and combinations are ignored|."));
		eraseInstance(); //Reject the selection
		return;
	}
}
if( nElementType == 1 ){//Zaagschema
	if( sPrefix == "ME" ){
		if( bInDebug )
			reportMessage(TN("|Multi-elements are ignored|."));
		eraseInstance(); //Reject the selection
		return;
	}
}
if( nElementType == 2 ){//Segment
	if( sPrefix == "CMB" ){
		if( bInDebug )
			reportMessage(TN("|Combinations are ignored|."));
		eraseInstance(); //Reject the selection
		return;
	}
}
	
	
	
	
	

#End
#BeginThumbnail


#End
