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
String sHsbId = "4110";

//Properties
PropString sBmCode(0,"KLOS",T("Balkcode"));

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE("\nSelecteer een set van elementen",Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialog("_Default");
	return;
}

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	
	Beam arBm[] = el.beam();
	
	for( int i=0;i<arBm.length();i++ ){
		Beam bm = arBm[i];
		
		if( bm.hsbId() == sHsbId ){
			bm.setBeamCode(sBmCode);
		}
	}
}
eraseInstance();
#End
#BeginThumbnail

#End
