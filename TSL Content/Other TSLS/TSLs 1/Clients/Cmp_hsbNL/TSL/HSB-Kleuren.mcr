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
//Properties
PropInt nColorZn0(0,32,T("Kleur balken"));
PropInt nColorZn1(1,2,T("Kleur platen zone 1"));
PropInt nColorZn2(2,1,T("Kleur platen zone 2"));
PropInt nColorZn3(3,8,T("Kleur platen zone 3"));
PropInt nColorZn4(4,4,T("Kleur platen zone 4"));
PropInt nColorZn5(5,3,T("Kleur platen zone 5"));
PropInt nColorZn6(6,5,T("Kleur platen zone 6"));
PropInt nColorZn7(7,9,T("Kleur platen zone 7"));
PropInt nColorZn8(8,10,T("Kleur platen zone 8"));
PropInt nColorZn9(9,11,T("Kleur platen zone 9"));
PropInt nColorZn10(10,7,T("Kleur platen zone 10"));

int arNZone[0];			int arNColor[0];
arNZone.append(0);		arNColor.append(nColorZn0);
arNZone.append(1);		arNColor.append(nColorZn1);
arNZone.append(2);		arNColor.append(nColorZn2);
arNZone.append(3);		arNColor.append(nColorZn3);
arNZone.append(4);		arNColor.append(nColorZn4);
arNZone.append(5);		arNColor.append(nColorZn5);
arNZone.append(-1);		arNColor.append(nColorZn6);
arNZone.append(-2);		arNColor.append(nColorZn7);
arNZone.append(-3);		arNColor.append(nColorZn8);
arNZone.append(-4);		arNColor.append(nColorZn9);
arNZone.append(-5);		arNColor.append(nColorZn10);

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
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];

	GenBeam arGBm[] = el.genBeam();
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		gBm.setColor( arNColor[arNZone.find(gBm.myZoneIndex(), 0)] );
	}
	
}	

eraseInstance();


#End
#BeginThumbnail



#End
