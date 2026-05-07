#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
09.03.2010  -  version 1.1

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
/// Set the beam code of specific hsbId's
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.01" date="09.03.2010"></version>

/// <history>
/// AS - 1.00 - 23.01.2010	- Pilot version
/// AS - 1.01 - 09.03.2010	- hsbId as array
/// </history>

PropString sBmCode(0, "KLOS", T("|Beam code|"));
String arSHsbId[] = {
	"4109",
	"4110",
	"Add new ID's to this list if you like"
};

if( _bOnInsert ){
	if( insertCycleCount()>1){
		eraseInstance();
		return;
	}
	
	PrEntity ssE(T("|Select a set of elements|"), Element());
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	Beam arBm[] = el.beam();
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		if( arSHsbId.find(bm.hsbId()) != -1 )
			bm.setBeamCode(sBmCode);
	}
}

#End
#BeginThumbnail


#End
