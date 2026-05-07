#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
26.04.2010  -  version 1.0





























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// -
/// </summary>

/// <insert>
/// -
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="26.04.2010"></version>

/// <history>
/// 1.00 - 26.04.2010 - 	Pilot version
/// </hsitory>

double dEps = Unit (0.1,"mm");//script uses mm

int arNZone[] = {0,1,2,3,4,5,6,7,8,9,10};
PropInt nZone(0, arNZone, T("|Zone|"));

PropInt nColor(1, 60, T("|Change into color|"));

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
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

int nZn = nZone;
if( nZn > 5 )
	nZn = 5 - nZn;

// apply numnering to the selected elements
for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	GenBeam arGBm[] = el.genBeam(nZn);
	for( int i=0;i<arGBm.length();i++ )
		arGBm[i].setColor(nColor);
}

eraseInstance();
	




#End
#BeginThumbnail






#End
