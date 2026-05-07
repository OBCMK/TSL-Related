#Version 8
#BeginDescription
TSL used to export wall, plane and opening data to Alpine's Layout program via the Modelmap
































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
String strMethods[] = {"Export to View directly", "Save to DXX file only"};
String strYesNo[] = {"Yes", "No"};
String strSelectMethod[] = { "Skip", "Select All", "Select From Drawing"};
String strSelectMethodBeam[] = { "Skip", "Select From Drawing for Design", "Select From Drawing for Structural Support"};

PropString pRunMethod( 1, strMethods, "Run Method", 0 );
PropString pPlaneCode( 2, "A","Roof Plane - Code" );
PropString pBeamSelectMethod( 3, strSelectMethodBeam, "Select Beams Method", 0 );
PropString pWallSelectMethod( 4, strSelectMethod, "Select Walls Method", 0 );
PropString pPlaneSelectMethod( 5, strSelectMethod, "Select Planes Method", 0 );
PropString pOpeningSelectMethod( 6, strSelectMethod, "Select Openings Method", 0 );

setPropValuesFromCatalog(_kExecuteKey);

if ( _bOnInsert )
{
	int nMetric = ( U(1,"mm") == 1.0 );
	
	if (_kExecuteKey=="")
	{
		showDialogOnce();
	}	

	PrEntity ssE( "select a set of walls and planes");

	int nNeedToPrompt = 0;

	if ( pBeamSelectMethod != (String)strSelectMethod[0] )
	{
		nNeedToPrompt = 1;
		ssE.addAllowedClass( Beam());	
	}
	if (  pWallSelectMethod ==  (String)strSelectMethod[2] )
	{
		nNeedToPrompt = 1;
		ssE.addAllowedClass( Wall());	
	}
	if (  pPlaneSelectMethod ==  (String)strSelectMethod[2] )
	{
		nNeedToPrompt = 1;
		ssE.addAllowedClass( ERoofPlane());	
	}
	if (  pOpeningSelectMethod ==  (String)strSelectMethod[2] )
	{
		nNeedToPrompt = 1;
		ssE.addAllowedClass( TslInst() );	
	}

	Entity arSelectedEntities[0];

	if ( nNeedToPrompt && ssE.go() )
	{
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set();
		_Entity.append( ents );
	}

	if ( pBeamSelectMethod ==  (String)strSelectMethod[0] )
	{
		//Entity arModelEnt[] = Group().collectEntities( TRUE, Beam(), _kModelSpace );

		//for ( int e = 0; e < arModelEnt.length(); e++ )
		//{
		//	_Entity.append( arModelEnt[e] );
		//}		
	}

	if ( pWallSelectMethod ==  (String)strSelectMethod[1] )
	{
		Entity arModelEnt[] = Group().collectEntities( TRUE, Wall(), _kModelSpace );

		for ( int e = 0; e < arModelEnt.length(); e++ )
		{
			_Entity.append( arModelEnt[e] );
		}		
	}

	if ( pPlaneSelectMethod ==  (String)strSelectMethod[1] )
	{
		Entity arModelEnt[] = Group().collectEntities( TRUE, ERoofPlane(), _kModelSpace );

		for ( int e = 0; e < arModelEnt .length(); e++ )
		{
			ERoofPlane eRoofPlane = (ERoofPlane)arModelEnt [e];
		
			if ( eRoofPlane.bIsValid() )
			{
				if ( eRoofPlane.code() == pPlaneCode )
				{
					Map mapX;
					mapX.setString( "PLANETYPE",  "ROOF" );
					arModelEnt[e].setSubMapX( "PROPERTIES", mapX );
					
					_Entity.append( arModelEnt[e] );
				}
			}
		}
	}

	if ( pOpeningSelectMethod ==  (String)strSelectMethod[1] )
	{
		Entity arModelEnt[] = Group().collectEntities( TRUE, TslInst(), _kModelSpace);
		
		for ( int e = 0; e < arModelEnt .length(); e++ )
		{
			TslInst tslObj = (TslInst)arModelEnt [ e ];
		
			if ( tslObj.bIsValid() )
			{
				String strScriptname =tslObj.scriptName();
				strScriptname.makeUpper();
			
				if ( strScriptname == "ALPINE-OPENING" )
				{
					_Entity.append( arModelEnt [ e ] );
				}
			}
		}
	}
	
	Entity arExtraPlaneEnt[0];
	
	for ( int e = 0; e < _Entity.length(); e++ )
	{
		TslInst tslObj = (TslInst)_Entity[ e ];
		Beam eBeam = (Beam )_Entity[ e ];
		ERoofPlane eRoofPlane = (ERoofPlane)_Entity[ e ];
		Wall eWall = (Wall)_Entity[ e ];
	
		if ( eBeam.bIsValid() )
		{
			GenBeam egenbeam = (GenBeam)eBeam;
	
			String strhsbBeamType = egenbeam.name("type").makeUpper();

			String strTrussType = "RAFTER";
			double dChordDepth = egenbeam.dH();
			String strFloorTrussBeamType = egenbeam.material().makeUpper();
			Map mapX;
	
			if (  pBeamSelectMethod ==  (String)strSelectMethodBeam[1] )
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
			if ( eRoofPlane.code() == pPlaneCode )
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
	
	mpIn.setEntities(arSelectedEntities);
	mpIn.dbComposeMap(mmFlags);

	// Now call a .NET function to write this DXI string to a file and then instruct Alpine View to 
	// import this file.
	String strAssemblyPath = _kPathHsbInstall + "\\AlpineMMLink\\ITWSoft.HsbCAD.HsbTSL.dll";
	String strType = "ITWSoft.HsbCAD.HsbTSL";

	if ( pRunMethod == (String)strMethods[0] )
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

	eraseInstance();
	return;
}















#End
#BeginThumbnail

































#End
