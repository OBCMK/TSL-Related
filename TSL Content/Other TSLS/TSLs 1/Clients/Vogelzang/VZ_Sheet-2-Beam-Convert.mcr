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
PropString		sZoneS		(  0  , sArJaNee	, "Zone filter",0);
PropInt			sZone			(  1  , iArZone	, "Zone",0);
PropString		sMaterialS		(  2  , sArJaNee	, "Materiaal filter",0);
PropString		sMaterial		(  3  , ""			, "Materiaal");
PropString		sLabelS		(  4  , sArJaNee	, "Label filter",0);
PropString		sLabel			(  5  , ""			, "Label");
PropString		sSublabelS	(  6  , sArJaNee	, "Sublabel filter",0);
PropString		sSublabel		(  7  , ""			, "Sublabel");
PropString		TestMode		(  10, sArJaNee	, "Test mode",0);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	showDialog();
	PrEntity ssE(T("Select one or more sheets"), Sheet());
	if( ssE.go() ){
		Sheet arSh[] = ssE.sheetSet();
		for( int i=0;i<arSh.length();i++ ){
			Sheet sh = arSh[i];
			
			int Append = FALSE;

			if ( sZoneS == "Ja" )		{ if ( sh.myZoneIndex()			== sZone )						{ Append = TRUE; } }
			if ( sMaterialS == "Ja" )	{ if ( sh.material().makeUpper()	== sMaterial.makeUpper() )	{ Append = TRUE; } }
			if ( sLabelS == "Ja" )		{ if ( sh.label().makeUpper()		== sLabel.makeUpper() )		{ Append = TRUE; } }
			if ( sSublabelS == "Ja" )	{ if ( sh.subLabel().makeUpper()	== sSublabel.makeUpper() )	{ Append = TRUE; } }

			if ( sZoneS == "Nee" && sMaterialS == "Nee" && sLabelS == "Nee" && sSublabelS == "Nee" ) { Append = TRUE; }
			
			if ( Append == TRUE ) { _Sheet.append(sh); }
		}
	}
	return;
}

if( _Sheet.length() == 0 ){
	eraseInstance();
	return;
}

for( int i=0;i<_Sheet.length();i++ ){
	Sheet sh = _Sheet[i];
	String Material = sh.material();
	String Label = sh.label();
	String SubLabel = sh.subLabel();
	String SubLabel2 = sh.subLabel2();
	Element el = sh.element();
	int Zone = sh.myZoneIndex();
	int Color = sh.color();
	
	if ( TestMode == "Ja" ) {
		reportNotice("\nMaterial : " + Material +
					   "\nLabel : " + Label +
					   "\nSubLabel : " + SubLabel +
					   "\nSubLabel2 : " + SubLabel2 +
					   "\nZone : " + Zone +
					   "\nColor : " + Color 
					 );
	} else {
		Beam bm;
		bm.dbCreate(sh.realBody());
		bm.assignToElementGroup(sh.element(), TRUE, 0, 'Z');
		bm.setName(Zone);
		bm.setBeamCode(Material);
		bm.setLabel(Label);
		bm.setSubLabel(SubLabel);
		bm.setSubLabel2(SubLabel2);
		bm.setColor(Color);

		sh.dbErase();
	}
}

eraseInstance();

#End
#BeginThumbnail


#End
