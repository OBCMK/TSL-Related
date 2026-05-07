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
PropString sBmLayer(0, "Regelwerk", "Naam layer zone 0");
PropString sShLayer1(1, "Buitenplaat", "Naam layer zone 1");
PropString sShLayer4(2, "Tengels", "Naam layer zone 4");
PropString sShLayer5(3, "Panlatten", "Naam layer zone 5");
PropString sShLayer6(4, "Binnenplaat", "Naam layer zone 6");
PropString sShLayer10(5, "Isolatie", "Naam layer zone 10");

if( _bOnInsert ){
	PrEntity ssE("Select one or two elements", Element());
	
	if( ssE.go() ){
		Entity arEnt[] = ssE.set();

	
		for( int i=0;i<arEnt.length();i++ ){
			ERoofPlane rfPln = (ERoofPlane)arEnt[i];
			if( rfPln.bIsValid() )continue;
		
			_Element.append( (Element)arEnt[i] );
		}
	}
	
	showDialogOnce();
}

if( _Element.length() ==0 ){eraseInstance(); return;}

for( int i=0;i<_Element.length();i++ ){
	Element el = _Element[i];
	
	Beam arBm[] = el.beam();
	for( int j=0;j<arBm.length();j++ ){
		Beam bm = arBm[j];
		bm.assignToLayer(sBmLayer);
	}
		
	Sheet arSh[] = el.sheet();
	for( int j=0;j<arSh.length();j++ ){
		Sheet sh = arSh[j];
		if( sh.myZoneIndex() == 1 ){
			sh.assignToLayer(sShLayer1);
		}
		else if( sh.myZoneIndex() == 4 ){
			sh.assignToLayer(sShLayer4);
		}
		else if( sh.myZoneIndex() == 5 ){
			sh.assignToLayer(sShLayer5);
		}
		else if( sh.myZoneIndex() == -1 ){
			sh.assignToLayer(sShLayer6);
		}
		else if( sh.myZoneIndex() == -5 ){
			sh.assignToLayer(sShLayer10);
		}
	}
}
#End
#BeginThumbnail

#End
