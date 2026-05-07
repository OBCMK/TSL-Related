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
PropInt nColorModule(0, 2, T("Color of module"));

if( _bOnInsert ){
	if( insertCycleCount() >1 ){ eraseInstance(); return; }
	PrEntity ssE(T("Select beams"),Beam());
	
	if( ssE.go()){
		_Beam.append(ssE.beamSet());
	}
}

int nNrOfSelectedBeams = _Beam.length();
Beam arBmModule[0];
arBmModule.append(_Beam);
	
if( _bOnInsert ){
	PrEntity ssE(T("Select beams:\nTo add these to an existing module select a beam of the module (enter=create new module)"),Beam());
	
	if( ssE.go()){
		_Beam.append(ssE.beamSet());
	}
}

String sModuleName = _Beam[0].handle();
if( _Beam.length() != nNrOfSelectedBeams ){
	sModuleName = _Beam[_Beam.length() - 1].module();
}

if( _bOnInsert ){
	showDialogOnce("_Default");
}

for( int i=0;i<arBmModule.length();i++ ){
	Beam bm = arBmModule[i];
	bm.setModule(sModuleName);
	bm.setColor(nColorModule);
}

eraseInstance();

#End
#BeginThumbnail



#End
