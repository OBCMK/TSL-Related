#Version 8
#BeginDescription
TSL to erase all Trusses and related objects ( plates and bearing reactions) for input Level .

















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// Rev 1.0 - Initial Coding.

	String strLevel = _Map.getString( "LEVEL" );

	if ( strLevel == "" )
	{
		strLevel = "First_Floor";
	}

	if(_bOnInsert) 
	{
		PropString pDeleteExistingTrusses( 3, strLevel, "Delete all trusses from this level", 0 );
	
		pDeleteExistingTrusses.set( strLevel );
	
		showDialog();
		
		strLevel = pDeleteExistingTrusses;
	}
	
	Entity arModelEnt[] = Group().collectEntities( TRUE, Beam(), _kModelSpace );

	for ( int e = 0; e < arModelEnt.length(); e++ )
	{
		Beam eBeam = (Beam )arModelEnt[e];
		Map mapTruss = eBeam.subMap( "TRUSSMAP" );

		if ( mapTruss.length() > 0 && mapTruss.getString( "LEVEL" ) == strLevel )
		{
			arModelEnt[e].dbErase();
		}
	}

	Entity arTSLEnt[] = Group().collectEntities( TRUE, TslInst(), _kModelSpace);

	for ( int e=0; e< arTSLEnt.length(); e++ )
	{
		TslInst tslObj = (TslInst)arTSLEnt[ e ];
	
		String strScriptname =tslObj.scriptName();
		strScriptname.makeUpper();
		
		if ( strScriptname == "ALPINE-BEARINGREACTION" || strScriptname == "ALPINE-NAILPLATE" || strScriptname == "ALPINE-VWEBPLATE" )
		{
			Map tslMap = tslObj.map();

			if ( tslMap.length() > 0 && tslMap.getString( "LEVEL" ) == strLevel )
			{
				Entity ent = tslObj;
				ent.dbErase();
				}
		}
	}
	
	eraseInstance();




















#End
#BeginThumbnail



















#End
