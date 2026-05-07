#Version 8
#BeginDescription
















#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 3
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnMapIO && _kExecuteKey == "VIEWMESSAGE.SAVETRUSSDEF111" ) 
{
	ModelMap mm;

	mm.setMap( _Map); 	

	ModelMapInterpretSettings mmFlags;
	mmFlags.resolveEntitiesByHandle(TRUE); // default FALSE
	mmFlags.resolveElementsByNumber(TRUE); // default FALSE
	mm.dbInterpretMap(mmFlags);

	return;
}

if (_bOnMapIO && ( _kExecuteKey == "IMPORTEXPORTDXX.EXPORT" || _kExecuteKey == "VIEWMESSAGE.SAVETRUSSDEF" ) ) 
{
	String strScriptName = "ALPINE-MMIMPORT";
	Vector3d vecUcsX;
	Vector3d vecUcsY;
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Point3d ptTruss;
	String sCatalogName="";
	TslInst tslTruss;
	
	tslTruss.dbCreate( strScriptName, vecUcsX, vecUcsY, lstBeams, _Entity, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, _Map);
	return;
}

if (_bOnMapIO && _kExecuteKey == "VIEWMESSAGE.EDITTRUSS") 
{
	Entity ent = _Map.getEntity("Entity");
	TrussEntity truss = (TrussEntity)ent;
	if (!truss.bIsValid()) {
		eraseInstance(); // returns false to caller
		return;
	}
	
	String strTag = truss.definition() ;
	
	_Map = Map(); // empty the existing one
	_Map.setString("trusstag",strTag );
	
	return;
}

if (_bOnMapIO && _kExecuteKey == "ALPINE-MMEXPORT") 
{
	String strScriptName = "ALPINE-MMEXPORT"; // name of the script
	Vector3d vecUcsX;
	Vector3d vecUcsY;
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTsl;
	
	Point3d ptTruss;
	
	String sCatalogName="";//Fill here the catalog name
	
	Map entmap = _Map.getMap( "Entities" );
	Map optionsmap = _Map.getMap( "Options" );

	String exporttype = optionsmap.getString( "BEAMEXPORTTYPE" );
	double floortruss_width = optionsmap.getDouble( "FLOORTRUSS_CHORDWIDTH" );
	int RemoteCommConnected = optionsmap.getInt( "REMOTECOMM_CONNECTED" );

	reportMessage( " Length " + entmap.length() );

	for (int i=0; i< entmap.length(); i++)
	 {
		_Entity.append( entmap.getEntity(i) );
	}
	
	mapTsl.setMap( "mapOut", optionsmap );
	
	reportMessage (T("\n|Number of entities exported:|\n ") + _Entity.length());
	
	TslInst tslTruss;
	tslTruss.dbCreate( strScriptName, vecUcsX, vecUcsY, lstBeams, _Entity, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
	return
}

if (_bOnMapIO && _kExecuteKey == "ALPINE-DELETEENTITY") 
{
	Map entmap = _Map.getMap( "Entities" );
	int nNumTrussesDeleted = 0;

	for ( int i = 0; i < entmap.length(); i++ )
	 {
		Entity ent = entmap.getEntity( i );
		TrussEntity trussent = (TrussEntity)ent;
		
		if ( trussent.bIsValid() )
		{
			nNumTrussesDeleted++;
		}
		
		if ( ent.bIsValid() )
		{
			ent.dbErase();
		}
	}
	
	reportMessage( " Deleted " + nNumTrussesDeleted + " trusses from drawing\n" );
}



#End
#BeginThumbnail
















#End
