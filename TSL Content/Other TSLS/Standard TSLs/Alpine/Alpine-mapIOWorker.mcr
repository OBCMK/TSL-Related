#Version 8
#BeginDescription










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnMapIO && ( _kExecuteKey == "VIEWMESSAGE.SAVETRUSSDEF" || _kExecuteKey == "IMPORTEXPORTDXX.EXPORT" ) ) 
{
	ModelMap mm;

	mm.setMap( _Map); 	

	ModelMapInterpretSettings mmFlags;
	mmFlags.resolveEntitiesByHandle(TRUE); // default FALSE
	mmFlags.resolveElementsByNumber(TRUE); // default FALSE
	mm.dbInterpretMap(mmFlags);

	// report the entities imported/updated/modified
	Entity ents[] = mm.entity();
	reportMessage (T("\n|Number of entities imported:| ") + ents.length());
	
	//_Map = Map(); // reset map contents
	// do the work

	// do not call eraseInstance(), otherwise no _Map changes are accepted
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
	int nMetric = ( U(1,"mm") == 1.0 );
	
	String prompt = "Select ";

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

	Entity arExtraPlaneEnt[0];
	Entity arSelectedEntities[0];
	
	for ( int e = 0; e < _Entity.length(); e++ )
	{
		TslInst tslObj = (TslInst)_Entity[ e ];
		Beam eBeam = (Beam )_Entity[ e ];
		Wall eWall = (Wall )_Entity[ e ];
		ERoofPlane eRoofPlane = (ERoofPlane )_Entity[ e ];
	
		if ( eBeam.bIsValid() )
		{
			GenBeam egenbeam = (GenBeam)eBeam;
	
			String strhsbBeamType = egenbeam.name("type").makeUpper();
			String strTrussType = "RAFTER";
			double dChordDepth = egenbeam.dH();
			String strFloorTrussBeamType = egenbeam.material().makeUpper();
			Map mapX;
	
			if ( exporttype ==  "BeamEng" )
			{
				if ( strhsbBeamType == "RAFTER" )
				{
					strTrussType = "RAFTER";
				}
				else if ( strhsbBeamType == "MIDDLE PLATE" )
				{
					strTrussType = "PURLIN";
				}
				else if ( strhsbBeamType == "RIDGE" || strhsbBeamType == "HIP RAFTER" )
				{
					strTrussType = "HIPBOARD";
				}
				else if ( strhsbBeamType == "BEAM" )
				{
					strTrussType = "BINDER";
				}
				else if ( strhsbBeamType == "FLOOR BEAM" )
				{
					strTrussType = "FLOORJOIST";
				}
		
				if ( strFloorTrussBeamType.find( "FLOORTRUS",0 ) >= 0 ) 
				{
					int n =  strFloorTrussBeamType.find( ".",0 );
					
					if ( n > 0 )
					{
						String strChordWidth =strFloorTrussBeamType.right( strFloorTrussBeamType.length() - n - 1 );
						mapX.setDouble( "FLOORTRUSS_CHORDWIDTH", strChordWidth.atof());
					}
					
					strTrussType = "FLOORTRUSS";
				}
				else if ( strFloorTrussBeamType.find( "SPACEJOIST",0 ) >= 0 )
				{
					int n =  strFloorTrussBeamType.find( ".",0 );
					
					if ( n > 0 )
					{
						String strChordWidth =strFloorTrussBeamType.right( strFloorTrussBeamType.length() - n - 1 );
						mapX.setDouble( "FLOORTRUSS_CHORDWIDTH", strChordWidth.atof());
					}

					strTrussType = "SPACEJOIST";
				}
				else if ( strFloorTrussBeamType == "RIMBOARD" )
				{
					strTrussType = "RIMBOARD";
				}

				mapX.setString( "TRUSSTYPE", strTrussType );
				mapX.setString( "BEAMTYPE", "DESIGNCOMPONENT" );
			}
			else
			{
				reportMessage( "In here " );
				mapX.setString( "BEAMTYPE", "WALLBEAM" );
			}		
	
			_Entity[e].setSubMapX( "PROPERTIES", mapX );
			arSelectedEntities.append( _Entity[e] );
		}
		else if ( tslObj.bIsValid() )
		{
			String strScriptname =tslObj.scriptName();
			strScriptname.makeUpper();
		
			if ( strScriptname == "ALPINE-OPENING" )
			{
				Map tslMap = tslObj.map();
	
				if ( tslMap.length() > 0 )
				{
					PLine pl = tslMap.getMap("submap").getPLine( "poly" );
	
					Group existinggroup[] =_Entity[ e ].groups();
	
					if ( existinggroup.length() > 0 )
					{
						ERoofPlane plane;
	
						plane.dbCreate( pl );
	
						Entity ent( plane );
	
						Group grp;
						grp.setName( existinggroup[0].name() );
						grp.addEntity( ent );
						
						Map mapX;
						mapX.setString( "PLANETYPE",  tslObj.propString( "Type" ).makeUpper() );
						ent.setSubMapX( "PROPERTIES", mapX );
	
						arSelectedEntities.append( _Entity[e] );
						arSelectedEntities.append( ent  );
						arExtraPlaneEnt.append( ent );
					}
				}
			}
		}
		else if ( eRoofPlane.bIsValid() )
		{
			if ( eRoofPlane.code() == "A" )
			{
				Map mapX;
				mapX.setString( "PLANETYPE",  "ROOF" );
				 _Entity[e].setSubMapX( "PROPERTIES", mapX );
				
				arSelectedEntities.append( _Entity[e] );
			}
		}
		else if ( eWall.bIsValid() )
		{
			arSelectedEntities.append( _Entity[e] );
		}	
	}

	ModelMapComposeSettings mmFlags;

	// compose ModelMap
	ModelMap mpIn;
	
	mpIn.setEntities( arSelectedEntities );
	mpIn.dbComposeMap(mmFlags);

	// Now call a .NET function to write this DXI string to a file and then instruct Alpine View to 
	// import this file.
	String strAssemblyPath = _kPathHsbInstall + "\\AlpineMMLink\\ITWSoft.HsbCAD.HsbTSL.dll";
	String strType = "ITWSoft.HsbCAD.HsbTSL";

	if ( RemoteCommConnected == 1 )
	{
  		String strFunction = "RunModelMapViewImport";

		Map mpOut;
  		mpOut = callDotNetFunction2( strAssemblyPath, strType, strFunction , mpIn.map() );
	}
	else
	{
 		String strFunction = "SaveModelMapWithBrowse";

		Map mpOut;
  		mpOut = callDotNetFunction2( strAssemblyPath, strType, strFunction , mpIn.map() );
	}

	// Remove the temporary Opening planes.
	for ( int e = 0; e < arExtraPlaneEnt.length(); e++ )
	{
		arExtraPlaneEnt[ e ].dbErase();
	}
}

if (_bOnMapIO && _kExecuteKey == "ALPINE-MMEXPORT22") 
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
	
	TslInst tslTruss;
	tslTruss.dbCreate( strScriptName, vecUcsX, vecUcsY, lstBeams, _Entity, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
	tslTruss.setPropValuesFromCatalog(sCatalogName);
	//tslTruss.showDialog();
	
}










#End
#BeginThumbnail










#End
