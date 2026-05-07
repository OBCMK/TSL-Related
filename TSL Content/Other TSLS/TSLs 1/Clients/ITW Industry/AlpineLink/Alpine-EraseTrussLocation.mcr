#Version 8
#BeginDescription

















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnInsert) {

	PrEntity ssE("select truss location to delete", Beam());
	
	if ( ssE.go() )
	{
		Entity ents[0];
		ents = ssE.set(); 

		for ( int i = 0; i < ents.length(); i++ )
		{
			Beam eBeam = (Beam )ents[i];

			if ( eBeam.bIsValid() )
			{
	  			_Entity.append( ents[i] );
			}
		}
	}  

	String arSelectedTrussLocations[0];

	// Build an array of groups.
   for ( int i = 0; i < _Entity.length(); i++ )
	{
		Beam eBeam = (Beam )_Entity[i];

		Group grps[] = eBeam.groups(); 

		Map mapTruss = eBeam.subMap( "TRUSSMAP" );

		if ( mapTruss.length() > 0 )
		{
			String strLoc;
			strLoc.format( "%i", mapTruss.getInt( "TRUSSLOCATIONINDEX" ) );  
			
			String strLocation = mapTruss.getString( "GROUP" ) + strLoc;
			
			arSelectedTrussLocations.append( strLocation  );
		}
	}
	
	// Now iterate around all the entities selecting any that have group name in the select group array.
	Entity arModelEnt[] = Group().collectEntities( TRUE, Beam(), _kModelSpace);

	//reportMessage( "model entities" + arModelEnt.length() );
	//reportMessage( "groups" + arSelectedGroups.length() );

	for ( int e = 0; e < arModelEnt.length(); e++ )
	{
		Beam eBeam = (Beam )arModelEnt[e];

		Map mapTruss = eBeam.subMap( "TRUSSMAP" );
	
		if ( mapTruss.length() > 0 )
		{
		   for ( int i = 0; i < arSelectedTrussLocations.length(); i++ )
			{
				String strLoc;
				strLoc.format( "%i", mapTruss.getInt( "TRUSSLOCATIONINDEX" ) );  
			
				String strLocation = mapTruss.getString( "GROUP" ) + strLoc;
			
				if ( strLocation == arSelectedTrussLocations[i] )
				{
					//reportMessage( "\n Truss Location Index " + mapTruss.getInt( "TRUSSLOCATIONINDEX" ) );
					arModelEnt[e].dbErase();
					//arModelEnt[e].setColor( 5 );
				}
			}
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

			if ( tslMap.length() > 0 )
			{			
				for ( int i = 0; i < arSelectedTrussLocations.length(); i++ )
				{
					String strLoc;
					strLoc.format( "%i", tslMap.getInt( "TRUSSLOCATIONINDEX" ) );  
			
					String strLocation = tslMap.getString( "GROUP" ) + strLoc;
					
					if ( strLocation == arSelectedTrussLocations[i] )
					{
						Entity ent = tslObj;
						ent.dbErase();
					}
				}
			}
		}
	}
	
	eraseInstance();
	return;
}


















#End
#BeginThumbnail

















#End
