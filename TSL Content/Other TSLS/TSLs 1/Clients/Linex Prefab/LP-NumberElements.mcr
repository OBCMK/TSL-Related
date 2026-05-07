#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
09.03.2010  -  version 1.6










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl numbers the selected genBeams
/// </summary>

/// <insert>
/// Select a set of elements
/// </insert>

/// <remark Lang=en>
/// .
/// </remark>

/// <version  value="1.06" date="09.03.2010"></version>

/// <history>
/// AS - 1.00 - 09.03.2009 	- Pilot version
/// AS - 1.01 - 11.03.2009 	- Update with new list, catagories added and ranges extended
/// AS - 1.02 - 14.05.2009 	- Update numbering 300-359 changed in 3000-3599; 360-399 changed in 3600-3999
/// AS - 1.03 - 19.08.2009 	- Sort on beamHeight - beamWidth - Posnum
/// AS - 1.04 - 11.09.2009 	- Label is now always in format P-0000. e.g. P-0017, P2020, P0124, ...
/// AS - 1.05 - 21.09.2009 	- Extend the message when position number is missing
/// AS - 1.06 - 09.03.2010 	- Add beamcode A and B to 850-899 range
/// </history>

//Used for logging
int nLogLevel = 0;

//Epsylon value; units used in tsl are mm
double dEps = Unit(.01,"mm");

//Dimension style
PropString sDimStyle(0, _DimStyles, T("Dimension style"));

String sTriggerRequestRecalc = T("Renumber this floorgroup");
addRecalcTrigger(_kContext, sTriggerRequestRecalc );

//Insert
if( _bOnInsert || _kExecuteKey == sTriggerRequestRecalc ){
	if( _bOnInsert && insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
//P1 - P299: Balkhout in de kap
	int arNZoneP1_P299[] = {
		0
	};
	String arSBmCodeP1_P299[] = {
		"",
		"RB1",
		"B1",
		"KL",
		"OV"
	};
	GenBeam arGBmP1_P299[0];
	
//P3000 - P3599: Kopplaten aan de goot/verholen goot
	int arNZoneP3000_P3599[0];
	String arSBmCodeP3000_P3599[] = {
		"M"
	};
	GenBeam arGBmP3000_P3599[0];
	
//P3600- P3999: Kopplaten aan de nok
	int arNZoneP3600_P3999[0];
	String arSBmCodeP3600_P3999[] = {
		"H"
	};
	GenBeam arGBmP3600_P3999[0];
	
//P400 - P499: Gootbeugelplanken
	int arNZoneP400_P499[0];
	String arSBmCodeP400_P499[] = {
		"G"
	};
	GenBeam arGBmP400_P499[0];
	
//P5000 - P5999: Tengels
	int arNZoneP5000_P5999[] = {
		4
	};
	String arSBmCodeP5000_P5999[] = {
		"TENGEL",
		"T"
	};
	GenBeam arGBmP5000_P5999[0];
	
//P6000 - P6999: Panlatten
	int arNZoneP6000_P6999[] = {
		5
	};
	String arSBmCodeP6000_P6999[] = {
		"P"
	};
	GenBeam arGBmP6000_P6999[0];
	
//P700 - P799: Binnenplaten
	int arNZoneP700_P799[] = {
		-2
	};
	String arSBmCodeP700_P799[] = {
		"DK"
	};
	GenBeam arGBmP700_P799[0];
	
//P7500 - P7999: Buitenplaten
	int arNZoneP7500_P7999[] = {
		2
	};
	String arSBmCodeP7500_P7999[0];
	GenBeam arGBmP7500_P7999[0];
	
//P800 - P849: Hoekkeperregel
	int arNZoneP800_P849[0];
	String arSBmCodeP800_P849[] = {
		"X"
	};
	GenBeam arGBmP800_P849[0];
	
//P850 - P899: Kilkeperregel en ander geprofileerd hout
	int arNZoneP850_P899[0];
	String arSBmCodeP850_P899[] = {
		"Y",
		"A",
		"B"
	};
	GenBeam arGBmP850_P899[0];
	
//P2000: Stuikregels
	int arNZoneP2000[0];
	String arSBmCodeP2000[] = {
		"S"
	};
	GenBeam arGBmP2000[0];
	
//P2200: Knieschotregels
	int arNZoneP2200[0];
	String arSBmCodeP2200[] = {
		"K"
	};
	GenBeam arGBmP2200[0];
	
//P2400: Drukbalken
	int arNZoneP2400[0];
	String arSBmCodeP2400[] = {
		"D"
	};
	GenBeam arGBmP2400[0];
	
//P2600: Scharnierlatten
	int arNZoneP2600[0];
	String arSBmCodeP2600[] = {
		"N"
	};
	GenBeam arGBmP2600[0];

//P8000 - P8499: PE-folie
	int arNZoneP8000_P8499[] = {
		-1
	};
	String arSBmCodeP8000_P8499[0];
	GenBeam arGBmP8000_P8499[0];

//P8500 - P8999: Spinvliesfolie
	int arNZoneP8500_P8999[] = {
		1
	};
	String arSBmCodeP8500_P8999[0];
	GenBeam arGBmP8500_P8999[0];
	
//Unknown
	GenBeam arGBmUnknown[0];
	
	Group floorGroup;
	if( _bOnInsert ){
		int bFloorGroupIsCurrent = FALSE;
		if( (_kCurrentGroup.namePart(1) != "") && (_kCurrentGroup.namePart(2) == "") ){
			bFloorGroupIsCurrent = TRUE;
			_Map.setString("FloorGroup", _kCurrentGroup.name());
		}
		if( !bFloorGroupIsCurrent ){
			reportWarning("\nSet floorgroup current!");
			eraseInstance();
			return;
		}
		floorGroup = _kCurrentGroup;
	}
	else{
		if( _Map.hasString("FloorGroup") ){
			floorGroup = Group(_Map.getString("FloorGroup"));
			floorGroup.addEntity(_ThisInst, TRUE);
			
			_Map.removeAt("FloorGroup", TRUE);
		}
		else{
			Group arGrp[] = _ThisInst.groups();
			for( int i=0;i<arGrp.length();i++ ){
				floorGroup= arGrp[0];
				break;
			}
		}
	}
	
	Entity arEntGBm[] = floorGroup.collectEntities(TRUE, GenBeam(), _kModelSpace);
	
	//Show a message with the number of elements to number
	reportMessage("\n"+arEntGBm.length()+" possible beams and sheets to number");
	
	//Select an insertion point..
	if( _bOnInsert ){
		_Pt0 = getPoint(T("Select a point"));
	
		//Make this tsl 'The one and only!'..
		Entity arEntTslInst[] = _kCurrentGroup.collectEntities(TRUE, TslInst(), _kModelSpace);
		for( int i=0;i<arEntTslInst.length();i++ ){
			TslInst tsl = (TslInst)arEntTslInst[i];
			if( !tsl.bIsValid() )continue;
			
			//check if there is already a tsl with this name. Erase that one
			if( tsl.scriptName() == "LP-NumberElements" ){
				//Erase tsl which has the same name
				tsl.dbErase();
			}
		}
		//This tsl is 'The one and only!'
	}

	String arSSortKey[0];
	for( int i=0;i<arEntGBm.length();i++ ){
		Entity ent = arEntGBm[i];
		
		//beam
		Beam bm = (Beam)ent;
		int bIsABm = FALSE;
		if( bm.bIsValid() )
			bIsABm = TRUE;
		
		//sheet
		Sheet sh = (Sheet)ent;
		int bIsASh = FALSE;
		if( sh.bIsValid() )
			bIsASh = TRUE;
		
		if( !(bIsABm || bIsASh) ){
			reportWarning(T("|Invalid entity found!|"));
			return;
		}
		
		double dEntityH;
		double dEntityW;
		
		//Only add this information for the beams
		if( bIsABm ){
			dEntityH = bm.dH();
			dEntityW = bm.dW();
			
			if( dEntityW > dEntityH ){
				double dTmp = dEntityW;
				dEntityW = dEntityH;
				dEntityH = dTmp;
			}
		}		
		
		//Create sortkey
		String sEntityH;
		sEntityH.formatUnit(U(9999) - dEntityH, 2, 0);
		while( sEntityH.length() < 4 )
			sEntityH = "9"+sEntityH;
		String sEntityW;
		sEntityW.formatUnit(dEntityW, 2, 0);
		while( sEntityW.length() < 4 )
			sEntityW = "9"+sEntityW;
		String sPosnum = ((GenBeam)ent).posnum();
		while( sPosnum.length() < 5 )
			sPosnum = "9"+sPosnum;

		arSSortKey.append(sEntityH + "-" + sEntityW + "- " + sPosnum);
	}
	
	//Order the genbeams on posnum
	for(int s1=1;s1<arEntGBm.length();s1++){
		int s11 = s1;
		for(int s2=s1-1;s2>=0;s2--){
//			int bSort = ((GenBeam)arEntGBm[s11]).posnum() < ((GenBeam)arEntGBm[s2]).posnum();
			int bSwap = arSSortKey[s11] < arSSortKey[s2];
			if( bSwap ){
				arEntGBm.swap(s2, s11);
				arSSortKey.swap(s2, s11);
				
				s11=s2;
			}
		}
	}

	//Sort the genBeams by type/P-number catagory
	for( int i=0;i<arEntGBm.length();i++ ){
		Entity ent = arEntGBm[i];
		
		if( nLogLevel == 2 )
			reportNotice("\n"+arSSortKey[i]);
		
		//genBeam
		GenBeam gBm = (GenBeam)ent;
		
		//beam
		Beam bm = (Beam)ent;
		int bIsABm = FALSE;
		if( bm.bIsValid() )
			bIsABm = TRUE;
		
		//sheet
		Sheet sh = (Sheet)ent;
		int bIsASh = FALSE;
		if( sh.bIsValid() )
			bIsASh = TRUE;
		
		if( !(bIsABm || bIsASh) )
			continue;
		
		//posnum
		int nPosnum = gBm.posnum();
		
		if( nPosnum == -1 ){
			reportWarning(TN("|Some entities are not numbered|!")+TN("|Apply hsbCAD numbering first|"));
			reportNotice(TN("|This entity was found at |")+gBm.ptCen());
			if( bIsASh ){
				reportNotice(TN(" and is a sheet found in zone: ") +gBm.myZoneIndex());
			}
			else{
				reportNotice(TN(" and is a beam found in zone: ") +gBm.myZoneIndex());
			}
			eraseInstance();
			return;
		}
		
		//Search criteria
		int nZone = gBm.myZoneIndex();
		String sBmCode = gBm.beamCode().token(0);
				
//P1-P299
		if( arNZoneP1_P299.find(nZone) != -1 && arSBmCodeP1_P299.find(sBmCode) != -1 )
			arGBmP1_P299.append(gBm);
//P3000-P3599
		else if( arSBmCodeP3000_P3599.find(sBmCode) != -1 )
			arGBmP3000_P3599.append(gBm);
//P3600-P3999
		else if( arSBmCodeP3600_P3999.find(sBmCode) != -1 )
			arGBmP3600_P3999.append(gBm);
//P400-499
		else if( arSBmCodeP400_P499.find(sBmCode) != -1 )
			arGBmP400_P499.append(gBm);
//P5000-5999
		else if( arNZoneP5000_P5999.find(nZone) != -1 || arSBmCodeP5000_P5999.find(sBmCode) != -1 )
			arGBmP5000_P5999.append(gBm);
//P6000-6999
		else if( arNZoneP6000_P6999.find(nZone) != -1 || arSBmCodeP6000_P6999.find(sBmCode) != -1 )
			arGBmP6000_P6999.append(gBm);
//P700-P799
		else if( arNZoneP700_P799.find(nZone) != -1 || arSBmCodeP700_P799.find(sBmCode) != -1 )
			arGBmP700_P799.append(gBm);
//P7500-P7999
		else if( arNZoneP7500_P7999.find(nZone) != -1 )
			arGBmP7500_P7999.append(gBm);
//P800-P849
		else if( arSBmCodeP800_P849.find(sBmCode) != -1 )
			arGBmP800_P849.append(gBm);
//P850-P899
		else if( arSBmCodeP850_P899.find(sBmCode) != -1 )
			arGBmP850_P899.append(gBm);
//P2000
		else if( arSBmCodeP2000.find(sBmCode) != -1 )
			arGBmP2000.append(gBm);
//P2200
		else if( arSBmCodeP2200.find(sBmCode) != -1 )
			arGBmP2200.append(gBm);
//P2400
		else if( arSBmCodeP2400.find(sBmCode) != -1 )
			arGBmP2400.append(gBm);
//P2600
		else if( arSBmCodeP2600.find(sBmCode) != -1 )
			arGBmP2600.append(gBm);
//P8000-P8499
		else if( arNZoneP8000_P8499.find(nZone) != -1 )
			arGBmP8000_P8499.append(gBm);
//P8500-P8999
		else if( arNZoneP8500_P8999.find(nZone) != -1 )
			arGBmP8500_P8999.append(gBm);
//Unknown
		else
			arGBmUnknown.append(gBm);
	}
	
	//Number the beams
	int nNrOfGenBeamsNumbered = 0;
//P1-P299
	int nNumber = 0;
	String sNumber = "";
	int nMaximumNumber = 299;
	int nPreviousPosnum = -1;
	for( int i=0;i<arGBmP1_P299.length();i++ ){
		int nCategory = 10;
		GenBeam gBm = arGBmP1_P299[i];
		int nPosnum = gBm.posnum();
		
		sNumber = nNumber;
		while( sNumber.length() < 4 )
			sNumber = "0"+sNumber;

		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			sNumber = nNumber;
			while( sNumber.length() < 4 )
				sNumber = "0"+sNumber;
			
			gBm.setLabel("P-"+sNumber);
		}
		else{
			gBm.setLabel("P-"+sNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P3000-P3599	
	nNumber = 2999;
	nMaximumNumber = 3599;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP3000_P3599.length();i++ ){
		int nCategory = 20;
		GenBeam gBm = arGBmP3000_P3599[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P3600-P3999
	nNumber = 3599;
	nMaximumNumber = 3999;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP3600_P3999.length();i++ ){
		int nCategory = 30;
		GenBeam gBm = arGBmP3600_P3999[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P400-P499	
	nNumber = 399;
	nMaximumNumber = 499;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP400_P499.length();i++ ){
		int nCategory = 40;
		GenBeam gBm = arGBmP400_P499[i];
		int nPosnum = gBm.posnum();
		
		sNumber = nNumber;
		while( sNumber.length() < 4 )
			sNumber = "0"+sNumber;
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			sNumber = nNumber;
			while( sNumber.length() < 4 )
				sNumber = "0"+sNumber;

			gBm.setLabel("P-"+sNumber);
		}
		else{
			gBm.setLabel("P-"+sNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P5000-P5999	
	nNumber = 4999;
	nMaximumNumber = 5999;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP5000_P5999.length();i++ ){
		int nCategory = 50;
		GenBeam gBm = arGBmP5000_P5999[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P6000-P6999
	nNumber = 5999;
	nMaximumNumber = 6999;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP6000_P6999.length();i++ ){
		int nCategory = 60;
		GenBeam gBm = arGBmP6000_P6999[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P700-P799	
	nNumber = 699;
	nMaximumNumber = 799;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP700_P799.length();i++ ){
		int nCategory = 70;
		GenBeam gBm = arGBmP700_P799[i];
		int nPosnum = gBm.posnum();
		
		sNumber = nNumber;
		while( sNumber.length() < 4 )
			sNumber = "0"+sNumber;

		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			sNumber = nNumber;
			while( sNumber.length() < 4 )
				sNumber = "0"+sNumber;
			
			gBm.setLabel("P-"+sNumber);
		}
		else{
			gBm.setLabel("P-"+sNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P7500-P7999	
	nNumber = 7499;
	nMaximumNumber = 7999;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP7500_P7999.length();i++ ){
		int nCategory = 80;
		GenBeam gBm = arGBmP7500_P7999[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P800-P849
	nNumber = 799;
	nMaximumNumber = 849;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP800_P849.length();i++ ){
		int nCategory = 90;
		GenBeam gBm = arGBmP800_P849[i];
		int nPosnum = gBm.posnum();
		
		sNumber = nNumber;
		while( sNumber.length() < 4 )
			sNumber = "0"+sNumber;

		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			sNumber = nNumber;
			while( sNumber.length() < 4 )
				sNumber = "0"+sNumber;
			
			gBm.setLabel("P-"+sNumber);
		}
		else{
			gBm.setLabel("P-"+sNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P850-P899
	nNumber = 849;
	nMaximumNumber = 899;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP850_P899.length();i++ ){
		int nCategory = 100;
		GenBeam gBm = arGBmP850_P899[i];
		int nPosnum = gBm.posnum();
		
		sNumber = nNumber;
		while( sNumber.length() < 4 )
			sNumber = "0"+sNumber;

		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			sNumber = nNumber;
			while( sNumber.length() < 4 )
				sNumber = "0"+sNumber;
			
			gBm.setLabel("P-"+sNumber);
		}
		else{
			gBm.setLabel("P-"+sNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P2000
	nNumber = 1999;
	nMaximumNumber = 2199;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP2000.length();i++ ){
		int nCategory = 110;
		GenBeam gBm = arGBmP2000[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P2200
	nNumber = 2199;
	nMaximumNumber = 2399;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP2200.length();i++ ){
		int nCategory = 120;
		GenBeam gBm = arGBmP2200[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P2400
	nNumber = 2399;
	nMaximumNumber = 2599;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP2400.length();i++ ){
		int nCategory = 130;
		GenBeam gBm = arGBmP2400[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P2600
	nNumber = 2599;
	nMaximumNumber = 9999;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP2600.length();i++ ){
		int nCategory = 140;
		GenBeam gBm = arGBmP2600[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P8000-P8499	
	nNumber = 7999;
	nMaximumNumber = 8499;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP8000_P8499.length();i++ ){
		int nCategory = 150;
		GenBeam gBm = arGBmP8000_P8499[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}
//P8500-P8999	
	nNumber = 8499;
	nMaximumNumber = 8999;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmP8500_P8999.length();i++ ){
		int nCategory = 160;
		GenBeam gBm = arGBmP8500_P8999[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Add a submap with info to this gBm
		Map mapPNumber;
		mapPNumber.setString("PNumber", gBm.label());
		mapPNumber.setInt("Category", nCategory);
		mapPNumber.setInt("Posnum", gBm.posnum());
		gBm.setSubMap("PNumber", mapPNumber);
		
		//Check if number doenst exceed the maximum number
		if( nNumber >= nMaximumNumber )
			reportMessage(TN("|Maximum number exceeded|!\tNumber: ") + nNumber);
		
		nNrOfGenBeamsNumbered++;
	}	
//Unknown
	nNumber = 9999;
	nMaximumNumber = 10000;
	nPreviousPosnum = -1;
	for( int i=0;i<arGBmUnknown.length();i++ ){
		int nCategory = 170;
		GenBeam gBm = arGBmUnknown[i];
		int nPosnum = gBm.posnum();
		
		if( nPosnum != nPreviousPosnum ){
			nPreviousPosnum = nPosnum;
			nNumber++;
			gBm.setLabel("P-"+nNumber);
		}
		else{
			gBm.setLabel("P-"+nNumber);
		}
		
		//Report unknown beams
		if( nNumber >= nMaximumNumber )
			reportMessage( TN("|Unknown genBeam in zone|: "+gBm.myZoneIndex() + T(", |with beamCode| ") + gBm.beamCode()) );
			
		nNrOfGenBeamsNumbered++;
	}
		
	//Add time of insertion
	String sInsertionTime;
	sInsertionTime.formatTime("%B %d, %Y, %H:%M:%S");
	_Map.setString("InsertionTime", sInsertionTime);
	
	//Number of genbeams numbered
	_Map.setInt("NrOfGenBeamsNumbered", nNrOfGenBeamsNumbered);
	
	if( _bOnInsert )
		return;
}

Group grpFloor = Group();
if( _Map.hasString("FloorGroup") ){
	grpFloor = Group(_Map.getString("FloorGroup"));
	grpFloor.addEntity(_ThisInst, TRUE);
	
	_Map.removeAt("FloorGroup", TRUE);
}
else{
	Group arGrp[] = _ThisInst.groups();
	for( int i=0;i<arGrp.length();i++ ){
		grpFloor = arGrp[0];
		break;
	}
}

//Display
Display dp(-1);
dp.dimStyle(sDimStyle);
dp.textHeight(U(150));

//Draw insertion time
String sInsertionTime;
sInsertionTime = _Map.getString("InsertionTime");
dp.draw("Floorgroup: " + grpFloor.name(), _Pt0, _XW, _YW, 1, 3);
dp.draw(_Map.getInt("NrOfGenBeamsNumbered") + " beams and sheets are last numbered at:", _Pt0, _XW, _YW, 1, 0);
dp.draw(sInsertionTime, _Pt0, _XW, _YW, 1, -3);








#End
#BeginThumbnail








#End
