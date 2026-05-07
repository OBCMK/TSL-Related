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

	PrEntity ssE("select truss to view", Beam());
	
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

	int arSelectedGroups[0];

	// Build an array of groups.
   for ( int i = 0; i < _Entity.length(); i++ )
	{
		Beam eBeam = (Beam )_Entity[i];

		Group grps[] = eBeam.groups(); 

		Map mapTruss = eBeam.subMap( "TRUSSMAP" );

		if ( mapTruss.length() > 0 )
		{
			//reportMessage("Group Name\n" + mapTruss.getString( "GROUPID" ) );
			arSelectedGroups.append( mapTruss.getInt( "TAG" ) );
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
		   for ( int i = 0; i < arSelectedGroups.length(); i++ )
			{
				if ( mapTruss.getInt( "TAG" ) == arSelectedGroups[i] )
				{
					//reportMessage( "\n setting color " + mapTruss.getString( "GROUPID" ) );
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
				for ( int i = 0; i < arSelectedGroups.length(); i++ )
				{
					if ( tslMap.getInt( "TAG" ) == arSelectedGroups[i] )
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
