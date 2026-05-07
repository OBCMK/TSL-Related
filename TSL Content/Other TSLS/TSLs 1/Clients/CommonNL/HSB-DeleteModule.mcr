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
PropInt nDefaultColor(0,32,T("Default color"));

if( _bOnInsert ){
	if( insertCycleCount() >1 ){ eraseInstance(); return; }
	PrEntity ssE(T("Select beams"),Beam());
	
	if( ssE.go()){
		_Beam.append(ssE.beamSet());
	}
	showDialogOnce("_Default");
	return;
}

for( int i=0;i<_Beam.length();i++ ){
	Beam bm = _Beam[i];
	bm.setModule("");
	bm.setColor(nDefaultColor);
}

eraseInstance();
#End
#BeginThumbnail

#End
