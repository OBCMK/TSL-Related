#Version 8
#BeginDescription
TSL used to import Truss and Bracing data from Alpine's Layout program via the Modelmap
































#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 3
#MinorVersion 1
#KeyWords 
#BeginContents
String strMethods[] = {"Import Trusses from View directly", "Import Trusses From HMM file only"};
String strImportMethosd1[] = { "Skip", "Select All", "Select From Drawing"};
String strImportMethosd2[] = { "Skip", "Select All" };
String strYesNo[] = {"Yes", "No" };

PropString pRunMethod( 1, strMethods, "Run Method", 0 );
PropString pTrussGroupName( 2, "Trusses\Ground_Floor", "Truss Group Name", 0 );
PropString pBraceGroupName( 3, "Bracing\Ground_Floor", "Bracing Group Name", 0 );
PropString pWallGroupName( 4, "Walls\Ground_Floor", "Wall Group Name", 0 );
PropString pPlaneGroupName( 5, "Planes\Ground_Floor", "Plane Group Name", 0 );
PropString pTrussSelectMethod( 6, strImportMethosd1, "Trusses Select Method", 0 );
PropString pBraceSelectMethod( 7, strImportMethosd2, "Bracing Select Method", 0 );
PropString pWallSelectMethod( 8, strImportMethosd1, "Walls Select Method", 0 );
PropString pPlaneSelectMethod( 9, strImportMethosd1, "Planes Select Method", 0 );
PropString pPlaneCode( 11, "", "Overwrite Planes with Code", 0 );
PropString pTrussSuffix( 10, "", "Truss ID Suffix" );

setPropValuesFromCatalog(_kExecuteKey);
ModelMap mm;

if(_bOnInsert) 
{
	int nCreateTrussLocations = true; 
	int nMetric = ( U(1,"mm") == 1.0 );

	if (_kExecuteKey=="")
	{
		showDialogOnce();
	}

	String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\ITWSoft.HsbCAD.HsbTSL.dll";
   String strType = "ITWSoft.HsbCAD.HsbTSL";
	String strFunction = "RunModelMapViewExport";
	Map mapIn;
	
	String strTrussType = "NONE";
	String strWallType = "NONE";
	String strPlaneType = "NONE";
	String strBraceType = "NONE";

	if ( pTrussSelectMethod == (String)strImportMethosd1[1] )
	{
		strTrussType = "TRUSSES";
	}
	else if ( pTrussSelectMethod == (String)strImportMethosd1[2] )
	{
		strTrussType = "TRUSSSELECT";
	}

	if ( pBraceSelectMethod == (String)strImportMethosd2[1] )
	{
		strBraceType = "BRACING";
	}
	if ( pWallSelectMethod == (String)strImportMethosd1[1] )
	{
		strWallType = "WALLS";
	}
	else if ( pWallSelectMethod == (String)strImportMethosd1[2] )
	{
		strWallType = "WALLSELECT";
	}

	if ( pPlaneSelectMethod == (String)strImportMethosd1[1] )
	{
		strPlaneType = "PLANES";
	}
	else if ( pPlaneSelectMethod == (String)strImportMethosd1[2] )
	{
		strPlaneType = "PLANESELECT";
	}

	int bDirect = 0;

	if ( pRunMethod == strMethods[0] )
	{
		bDirect = 1;
	}
	
	mapIn.setString( "TRUSSSELECTMODE", strTrussType  );
	mapIn.setString( "WALLSELECTMODE", strWallType  );
	mapIn.setString( "PLANESELECTMODE", strPlaneType  );
	mapIn.setString( "BRACINGSELECTMODE", strBraceType  );
	mapIn.setString( "TRUSSGROUPNAME", pTrussGroupName );
	mapIn.setString( "BRACINGGROUPNAME", pBraceGroupName );
	mapIn.setString( "PLANEGROUPNAME", pPlaneGroupName );
	mapIn.setString( "WALLGROUPNAME", pWallGroupName );
	mapIn.setInt( "DIRECT", bDirect );
	mapIn.setString( "TAGSUFFIX", pTrussSuffix);
	
	if ( pTrussSelectMethod != strImportMethosd1[0] ||  pBraceSelectMethod != strImportMethosd1[0]
		 || pPlaneSelectMethod != strImportMethosd1[0] || pWallSelectMethod != strImportMethosd1[0]   )
	{
		Map mapRet = callDotNetFunction2( strAssemblyPath, strType, strFunction , mapIn);
		mm.setMap( mapRet  ); 	
	}
}
else
{
	mm.setMap( _Map  ); 	
}


Entity entExistingTrussEnty[] = Group().collectEntities( TRUE, TrussEntity(), _kModelSpace );
Entity entFloorCassettes[] = Group().collectEntities( TRUE, ElementRoof(), _kModelSpace );

ModelMapInterpretSettings mmFlags;
mmFlags.resolveEntitiesByHandle(TRUE); // default FALSE
mmFlags.resolveElementsByNumber(TRUE); // default FALSE
mm.dbInterpretMap(mmFlags);

Entity entscreated[] = mm.entity();
int nNumberExistingReplaced = 0;
int nNumberAttachedtoCassettes = 0;
int nNumberofImportedTrusses = 0;

String sGroupName=pTrussGroupName;
String s1=sGroupName.token(0, "\\");
String s2=sGroupName.token(1, "\\");

Group gp(s1+"\\"+s2);
//gp.setNamePart(0, s1);
//gp.setNamePart(1, s2);


// Now try and attach any floor trusses to cassettes.
for ( int e = 0; e < entscreated.length(); e++ )
{
	TrussEntity trussent = (TrussEntity)entscreated[ e ];
		
	if ( trussent.bIsValid() )
	{

		gp.addEntity(trussent, true);

		
		nNumberofImportedTrusses++;
		int nFoundFloorIndex = -1;
		ElementRoof eFloorFound;
		Map mapx = trussent.subMapX( "PROPERTIES" );

		if ( mapx.hasString( "TRUSSTYPE" ) )
		{
			String importedTrussType = mapx.getString( "TRUSSTYPE" );
			TrussDefinition cd = trussent.definition();
			Beam arBm[] = cd.beam();
			Beam arCheckChord[0];
			
			if ( arBm.length() > 0 )
			{
	  			for ( int b = 0; b < arBm.length(); b++ )
				{
					if ( arBm[b].label() == "T1" || arBm[b].label() == "B1" )
					{
						arCheckChord.append( arBm[b] );
					}
				}					
			}

			// Only consider the following "floor" type truss types.
			if ( importedTrussType == "SY42" || importedTrussType == "BINDER" ||
				 	importedTrussType == "FLOORJST" || importedTrussType == "RIMBOARD" || importedTrussType == "FLOORJST" )
			{
	  			for ( int i = 0; i < entFloorCassettes.length(); i++ )
				{
					ElementRoof eFloor= (ElementRoof)entFloorCassettes[i];
	
					if ( eFloor.bIsValid() )
					{
						PLine polyline = eFloor.plEnvelope();
						PlaneProfile PlaneProf( polyline );
						Point3d trussOrg = trussent.coordSys().ptOrg() + trussent.coordSys().vecX() * 100;
						ElemRoofEdge roofedge[] = eFloor.elemRoofEdges();
						double dDist = abs( roofedge[0].ptNode().Z() - trussOrg.Z() );
						
						// Check that the import truss is in the cassette opening file on plan.
						if ( PlaneProf.pointInProfile( trussOrg ) == 0 && dDist < U( 50 )  )
						{
							Beam floorbeam[] = eFloor.beam();

				  			for ( int k = 0; k < arCheckChord.length(); k++ )
							{
								Beam importbeam =  arCheckChord[ k ];
								Body importbody = importbeam.realBody();
								importbody.transformBy( trussent.coordSys() ); 

								// Remove any existing beams that intersect the imported beam.
					  			for ( int q = 0; q < floorbeam.length(); q++ )
								{
									if ( floorbeam[ q ].hasSubMapContainer() )
									{
										String arKeys[] = floorbeam[ q ].subMapKeys();
										if ( arKeys.find( "PROPERTIES" ) )
										{
											Map mapx = floorbeam[ q ].subMapX( "PROPERTIES" );

											if ( mapx.hasString( "TRUSSTYPE" ) )
											{
												String existingTrussType = mapx.getString( "TRUSSTYPE" );
		
												// ONLY remove existing beams that already have a submapx properties entry and 
												// match the import truss type. This ensure we only replace beams that already been exported.
												if ( ( ( existingTrussType == "FLOORTRUSS" || existingTrussType == "SPACEJOIST" ) && importedTrussType == "SY42" ) ||
															existingTrussType == importedTrussType )
												{
													Body existingbody = floorbeam[ q ].realBody();
		
													if ( importbody.hasIntersection( existingbody ) )
													{ 
														floorbeam[ q ].dbErase();
														nNumberExistingReplaced++;
													}
												}
											}
										}
									}
								}
							}
							
							nFoundFloorIndex = i;
							eFloorFound = eFloor;
							break;
						}
					}
				}

				if ( nFoundFloorIndex >= 0 )
				{
					nNumberAttachedtoCassettes++;
					trussent.assignToElementGroup( eFloorFound );
				}
			}

			// Try to remove any other clashing trussentities.
			for ( int p = 0; p < entExistingTrussEnty.length(); p++ )
			{
				TrussEntity trussentexist = (TrussEntity)entExistingTrussEnty[ p ];
						
				if ( trussentexist.bIsValid() )
				{
					CoordSys existingcoord = trussentexist.coordSys();
					Map mapx = trussentexist.subMapX( "PROPERTIES" );
		
					if ( mapx.hasString( "TRUSSTYPE" ) )
					{
						String existingTrussType = mapx.getString( "TRUSSTYPE" );
						Beam arExistCheckChord[0];

						if ( ( ( existingTrussType == "FLOORTRUSS" || existingTrussType == "SPACEJOIST" ) && importedTrussType == "SY42" ) ||
									existingTrussType == importedTrussType )
						{
							TrussDefinition cd = trussentexist.definition();
							Beam arBm[] = cd.beam();
							
							if ( arBm.length() > 0 )
							{
					  			for ( int b = 0; b < arBm.length(); b++ )
								{
									if ( arBm[b].label() == "T1" || arBm[b].label() == "B1" )
									{
										arExistCheckChord.append( arBm[b] );
									}
								}					
							}
						}
						
						int deleted = false;
						
			  			for ( int w = 0; w < arExistCheckChord.length() && !deleted; w++ )
						{
							Beam existingbeam =  arExistCheckChord[ w ];
							Body existingbody = existingbeam.realBody();
							existingbody.transformBy( existingcoord ); 
							
				  			for ( int v = 0; v < arCheckChord.length() && !deleted; v++ )
							{
								Beam importbeam =  arCheckChord[ v ];
								Body importbody = importbeam.realBody();
								importbody.transformBy( trussent.coordSys() ); 
	
								if ( importbody.hasIntersection( existingbody  ) )
								{ 
									entExistingTrussEnty[p].dbErase();
									nNumberExistingReplaced++;
									deleted = true;
									break;
								}
							}
						}
					}
				}
			}
		}
	}
	else
	{
		
		ERoofPlane roofpl = (ERoofPlane)entscreated[ e ];
		if ( roofpl.bIsValid() )
		{
			String sNewPlaneCode=pPlaneCode;
			sNewPlaneCode.trimLeft();
			sNewPlaneCode.trimRight();
			sNewPlaneCode.makeUpper();
			if (sNewPlaneCode!="")
			{
				roofpl.setCode(sNewPlaneCode);
			}
		}
	}
}

reportMessage( nNumberofImportedTrusses + " truss/beam's imported, " + nNumberAttachedtoCassettes + " of which attached to existing floor cassettes\n" );

if ( nNumberExistingReplaced > 0 )
{
	reportMessage( nNumberExistingReplaced + " hsbCAD beams replaced during import\n" );
}

eraseInstance();

return;

#End
#BeginThumbnail
































#End
