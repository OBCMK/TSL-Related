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
				Map mapTruss = eBeam.subMap( "TRUSSMAP" );

				if ( mapTruss.length() > 0 )
				{
	  				_Entity.append( ents[i] );
				}
			}
		}
	}  

	String arSelectedGroups[0];
	Entity selectedEntity;

	// Build an array of groups.
   for ( int i = 0; i < _Entity.length(); i++ )
	{
		selectedEntity = _Entity[i];
		break;
	}

	Beam selectedBeam = (Beam)selectedEntity;
	
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;

	lstBeams.append( selectedBeam ); 

	tsl.dbCreate( "Alpine-EraseTrussesInGroup", vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance

	Entity ent = (TslInst)tsl;
	ent.dbErase();

	// Now iterate around all the entities selecting any that have group name in the select group array.
	Entity arModelEnt[0];
	//Entity arModelEnt[] = Group().collectEntities( TRUE, Beam(), _kModelSpace);


	//reportMessage( "model entities" + arModelEnt.length() );
	//reportMessage( "groups" + arSelectedGroups.length() );
	
	eraseInstance();
	return;
}


















#End
#BeginThumbnail

















#End
