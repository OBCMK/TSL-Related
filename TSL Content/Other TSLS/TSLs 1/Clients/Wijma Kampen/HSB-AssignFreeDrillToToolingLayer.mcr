#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
      
	PrEntity ssE(T("Select a set of entities"), ToolEnt());
	if( ssE.go() ){
		_Entity.append(ssE.set());
	}
	
//	_Pt0 = getPoint("Select a point");

	return;
}

if( _Entity.length() == 0 ){
	eraseInstance();
	return;
}

for( int e=0;e<_Entity.length();e++ ){
	Entity ent = _Entity[e];
	String sObjectType = ent.typeName();

	if( sObjectType == "Hsb_Efree_drill" ) {
		ent.assignToLayer("0~HSB1+T0~");
	}
}

eraseInstance();
#End
#BeginThumbnail



#End
