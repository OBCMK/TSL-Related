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
Unit(1,"mm");

int		iArZone[]	= {-5,-4,-3,-2,-1,0,1,2,3,4,5};
String	sArJaNee[]	= {"Ja","Nee"};

// Propertie settings of the component
PropString		TestMode		(  10, sArJaNee	, "Test mode",0);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	showDialog();
	PrEntity ssE(T("Select one or more sheets"), Beam());
	if( ssE.go() ){
		Beam arBm[] = ssE.beamSet();
		for( int i=0;i<arBm.length();i++ ){
			Beam bm = arBm[i];
			
			int Append = FALSE;
			if ( bm.name() != "-5" ) { Append = TRUE; }
			if ( bm.name() != "-4" ) { Append = TRUE; }
			if ( bm.name() != "-3" ) { Append = TRUE; }
			if ( bm.name() != "-2" ) { Append = TRUE; }
			if ( bm.name() != "-1" ) { Append = TRUE; }
			if ( bm.name() != "1" ) { Append = TRUE; }
			if ( bm.name() != "2" ) { Append = TRUE; }
			if ( bm.name() != "3" ) { Append = TRUE; }
			if ( bm.name() != "4" ) { Append = TRUE; }
			if ( bm.name() != "5" ) { Append = TRUE; }
				
			if ( Append == TRUE ) { _Beam.append(bm); }
		}
	}
	return;
}

if( _Beam.length() == 0 ){
	eraseInstance();
	return;
}

for( int i=0;i<_Beam.length();i++ ){
	Beam bm = _Beam[i];
	String Material = bm.material();
	String Label = bm.label();
	String SubLabel = bm.subLabel();
	String SubLabel2 = bm.subLabel2();
	Element el = bm.element();
	int Zone = bm.name().atoi();
	int Color = bm.color();
	
	if ( TestMode == "Ja" ) {
		reportNotice("\nMaterial : " + Material +
					   "\nLabel : " + Label +
					   "\nSubLabel : " + SubLabel +
					   "\nSubLabel2 : " + SubLabel2 +
					   "\nZone : " + Zone +
					   "\nColor : " + Color 
					 );
	} else {
		Sheet sh;
		Body bd = bm.realBody();
		PlaneProfile ppShBm;
		double dShThickness = 0;

		if ( bm.dW() <= bm.dH() ) {
			ppShBm = bd.getSlice( Plane( bm.ptCen(), bm.vecY() ) );
			dShThickness = bm.dW();
		}
		else {
			ppShBm = bd.getSlice( Plane( bm.ptCen(), bm.vecZ() ) );
			dShThickness = bm.dH();
		}
		sh.dbCreate( ppShBm, dShThickness, 0 );

		sh.assignToElementGroup(bm.element(), TRUE, Zone, 'Z');
		sh.setMaterial(Material);
		sh.setLabel(Label);
		sh.setSubLabel(SubLabel);
		sh.setSubLabel2(SubLabel2);
		sh.setColor(Color);

		bm.dbErase();
	}
}

eraseInstance();

#End
#BeginThumbnail

#End
