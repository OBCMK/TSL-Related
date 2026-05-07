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
#MinorVersion 3
#KeyWords 
#BeginContents
String strMethods[] = {"Export to View directly", "Save to HMM file only"};
String strYesNo[] = {"Yes", "No"};
String strSelectMethod[] = { "Skip", "Select All", "Select From Drawing"};
String strSelectMethodBeam[] = { "Skip", "Select From Drawing for Design", "Select From Drawing for Structural Support"};
String strLevels[] = {"Use Group Level", "0", "1", "2", "3", "4", "5" };

PropString pRunMethod( 1, strMethods, "Run Method", 0 );
PropString pPlaneCode( 2, "A","Roof Plane - Code" );
PropString pBeamSelectMethod( 3, strSelectMethodBeam, "Select Beams Method", 0 );
PropString pWallSelectMethod( 4, strSelectMethod, "Select Walls Method", 0 );
PropString pPlaneSelectMethod( 5, strSelectMethod, "Select Planes Method", 0 );
PropString pOpeningSelectMethod( 6, strSelectMethod, "Select Openings Method", 0 );
PropString pFloorCassettes( 7, strSelectMethod, "Select Cassettes Method", 0 );
PropString pHighestWalls( 8, strYesNo, "Highest Walls Only", 1 );
PropString pFloorLevel( 9, strLevels, "Floor Level", 0 );


int nCreateTrussLocations = true; 
int nMetric = ( U(1,"mm") == 1.0 );
Entity arSelectedEntities[0];
int nFromContextSelect = 0;

if ( _Map.hasMap( "mapOut" ) )
{
  	Map mapioworker =_Map.getMap( "mapOut" );

	setPropValuesFromCatalog( "_LastInserted" );

	nFromContextSelect = 1;

	if ( mapioworker.hasString( "BEAMEXPORTTYPE" ) )
	{
		String exporttype = mapioworker.getString( "BEAMEXPORTTYPE" );
		
		if ( exporttype == "BeamEng" )
		{
			pBeamSelectMethod.set( strSelectMethodBeam[1] );
		}
		else
		{
			pBeamSelectMethod.set( strSelectMethodBeam[2] );
		}
	}
	if ( mapioworker.hasInt( "REMOTECOMM_CONNECTED" ) )
	{
		if ( mapioworker.getInt( "REMOTECOMM_CONNECTED" ) )
		{
			pRunMethod.set( strMethods[0] );
		}
		else
		{
			pRunMethod.set( strMethods[1] );
		}
	}	
}

if(_bOnInsert) 
{
	if ( insertCycleCount() > 1 )
	{
		eraseInstance();
		return;
	}
	if (_kExecuteKey=="")
	{
		showDialogOnce();
		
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
		if (  pFloorCassettes ==  (String)strSelectMethod[2] )
		{
			nNeedToPrompt = 1;
			ssE.addAllowedClass( ElementRoof() );	
		}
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
					if (eRoofPlane.code() == pPlaneCode )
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
		
		if ( pFloorCassettes ==  (String)strSelectMethod[1] )
		{
			Entity arModelEnt[] = Group().collectEntities( TRUE, ElementRoof(), _kModelSpace );
	
			for ( int e = 0; e < arModelEnt.length(); e++ )
			{
				_Entity.append( arModelEnt[e] );
			}		
		}
		
		Element elAll[0];
		
		if ( pHighestWalls == (String)strYesNo[0] )
		{
			//Element arWalls[0];
			
			for ( int e = 0; e < _Entity.length(); e++ )
			{
				ElementWall eWall = (ElementWall)_Entity[ e ];
				
				if ( eWall.bIsValid() )
				{
					elAll.append( eWall );
				}
			}		
		
			for ( int e = 0; e < elAll.length(); e++ )
			{
				ElementWall eWall = (ElementWall)elAll[ e ];
		
				if ( eWall.bIsValid() )
				{
					int x = _Entity.find( eWall );
					
					if ( x >= 0 )
					{
						 _Entity.removeAt( x );
					}
				}		
			}
			
	
			//Sort the elements from top to bottom
			//Sorting elements from highest to lowest. Highest wall will set if lateral timbers are needed
			
			Element elTop[0];
			Element elLB[0];
			
			for(int i=0;i< elAll.length();i++)
			{
				Element elBase=elAll[i];
				ElementWallSF elWall=(ElementWallSF) elBase;
				
				if (elWall.bIsValid())
				{
					if (elWall.loadBearing()==false) continue;
					if (elWall.exposed()==false)
					{
						elLB.append(elBase);
						continue;
					}
			
				}
				
				Vector3d vzBase=elBase.vecZ();
				
				Plane plnElBase (elBase.ptOrg(), elBase.vecY());
				PlaneProfile ppElBase(plnElBase);
				ppElBase.joinRing(elBase.plOutlineWall(), false);
				ppElBase.shrink(U(2));
				
				Element elPosibleTop=elBase;
				int nNoAbove=true;
				for(int j=0; j<elAll.length();j++)
				{
					if (i==j) continue;
						
					Element elThis=elAll[j];
					Vector3d vzThis=elThis.vecZ();
					if (abs(vzBase.dotProduct(vzThis)) > 0.99 )
					{
						Plane plnElThis (elThis.ptOrg(), elThis.vecY());
						PlaneProfile ppElThis(plnElThis);
						ppElThis.joinRing(elThis.plOutlineWall(), false);
						ppElThis.shrink(U(1));
						ppElThis.intersectWith(ppElBase);
						
						if (ppElThis.area()/U(1)*U(1) > U(5)*U(5))
						{
							if(elBase.ptOrg().Z()<elThis.ptOrg().Z())
							{
								nNoAbove=false;
								elPosibleTop=elThis;
							}
						}
					}
				}
				if (nNoAbove)
				{
					elTop.append(elBase);
				}
			}

			int nLevels[0];
			//double dElevation[0];
			int nUniqueLevels[0];
			for(int i=0; i<elTop.length(); i++)
			{
				Element el=elTop[i];
				Group gp=el.elementGroup();
				
				String sName1=gp.namePart(0);
				String sName2=gp.namePart(1);
				
				Group gp2(sName1+"\\"+sName2);
				
				int nLevel=gp2.nEquivalentStory();
				
				if (nUniqueLevels.find(nLevel, -1)== -1)
				{
					nUniqueLevels.append(nLevel);
				}
				
				nLevels.append(nLevel);
			}
			
			for (int n=0; n<nUniqueLevels.length(); n++)
			{
				Element elThisLevel[0];
				Point3d ptBaseElThisLevels[0];
				for (int i=0; i<nLevels.length(); i++)
				{
					if (nLevels[i]==nUniqueLevels[n])
					{
						elThisLevel.append(elTop[i]);
						ptBaseElThisLevels.append(elTop[i].ptOrg());
					}
				}
				
				Point3d ptAvg;
				ptAvg.setToAverage(ptBaseElThisLevels);
				Plane plnThisLevel(ptAvg+_ZW*U(200), _ZW);
				
				PlaneProfile ppThisLevel(plnThisLevel);
		
			
				int nFirst=true;
				for (int e=0; e<elThisLevel.length(); e++)
				{
					Element el=elThisLevel[e];
					
					LineSeg ls=el.segmentMinMax();
					double dElHeight=abs(el.vecY().dotProduct(ls.ptStart()-ls.ptEnd()));
					
					Body bdEl (el.plOutlineWall(), el.vecY()*dElHeight);
					PlaneProfile ppEl=bdEl.shadowProfile(plnThisLevel);
			
					if (ppEl.area()/U(1)*U(1) > U(5)*U(5))
					{
						
						ppEl.shrink(-U(5));
						if (nFirst)
							ppThisLevel.unionWith(ppEl);
						else
							ppThisLevel.unionWith(ppEl);
						
						nFirst=false;
					}
				}
				ppThisLevel.shrink(U(6));
				
				//Collect all the rings and redefine the plane profiles
				PLine plAll[]=ppThisLevel.allRings();
				int nIsOpening[]=ppThisLevel.ringIsOpening();
				
				PlaneProfile ppAreasThisLevel(plnThisLevel);
				
				for (int i=0; i<plAll.length(); i++)
				{
					if (nIsOpening[i]==true) continue;
					Point3d ptAllVertex[]=plAll[i].vertexPoints(true);
					
					PLine plNew(_ZW);
					plNew.createConvexHull(plnThisLevel, ptAllVertex);
					ppAreasThisLevel.joinRing(plNew, false);
				}
				
				for (int i=0; i<elLB.length(); i++)
				{
					Element el=elLB[i];
					
					LineSeg ls=el.segmentMinMax();
					double dElHeight=abs(el.vecY().dotProduct(ls.ptStart()-ls.ptEnd()));
					
					Body bdEl (el.plOutlineWall(), el.vecY()*dElHeight);
					PlaneProfile ppEl=bdEl.getSlice(plnThisLevel);
					
					ppEl.intersectWith(ppAreasThisLevel);
					
					if (ppEl.area()/U(1)*U(1) > U(5)*U(5))
					{
						elTop.append(el);
					
					}
					
				}
				ppAreasThisLevel.vis(2);
				
				//ppThisLevel.vis(2);
			}
	
			for( int i=0; i< elTop.length(); i++ )
			{
				_Entity.append( elTop[i] );
			}
		}
	}

	_Pt0=Point3d(0,0,0);
	return;
}

Entity arExtraPlaneEnt[0];

for ( int e = 0; e < _Entity.length(); e++ )
{
	TslInst tslObj = (TslInst)_Entity[ e ];
	Beam eBeam = (Beam )_Entity[ e ];
	ERoofPlane eRoofPlane = (ERoofPlane)_Entity[ e ];
	Wall eWall = (Wall)_Entity[ e ];
	ElementRoof eCassette = (ElementRoof)_Entity[ e ];

	if ( eBeam.bIsValid() )
	{
		GenBeam egenbeam = (GenBeam)eBeam;

		String strhsbBeamType = egenbeam.name("type").makeUpper();

		String strTrussType = "NONE";
		double dChordDepth = egenbeam.dH();
		String strFloorTrussBeamType = egenbeam.material().makeUpper();
		Map mapX;

		if (  pBeamSelectMethod ==  (String)strSelectMethodBeam[1] )
		{
			if ( strFloorTrussBeamType == "RAFTER"	||
					strFloorTrussBeamType == "PURLIN" ||
					strFloorTrussBeamType == "HIPBOARD" ||
					strFloorTrussBeamType == "BINDER" ||
					strFloorTrussBeamType == "FLOORJOIST" ||
		   	   strFloorTrussBeamType == "CEILINGJOIST" )
			{
				strTrussType = strFloorTrussBeamType;					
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
			else if ( strFloorTrussBeamType.makeUpper().find( "WALLBEAM", 0 ) >= 0 )
			{
				strTrussType = "WALLBEAM";
			}

			mapX.setString( "TRUSSTYPE", strTrussType );

			if ( strTrussType == "WALLBEAM" )
			{
				mapX.setString( "BEAMTYPE", "WALLBEAM" );
			}
			else
			{
				mapX.setString( "BEAMTYPE", "DESIGNCOMPONENT" );
			}
			
		}
		else
		{
			mapX.setString( "BEAMTYPE", "WALLBEAM" );
			strTrussType = "WALLBEAM";
		}		

		if ( strTrussType != "NONE" )
		{
			_Entity[e].setSubMapX( "PROPERTIES", mapX );
			arSelectedEntities.append( _Entity[e] );
		}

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
	else if ( eCassette.bIsValid() )
	{
		PLine pl = eCassette.plEnvelope();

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
			mapX.setString( "PLANETYPE",  "VOIDAREA" );
			ent.setSubMapX( "PROPERTIES", mapX );

			arSelectedEntities.append( _Entity[e] );
			arSelectedEntities.append( ent  );
			arExtraPlaneEnt.append( ent );
		}
	}
	else if ( eRoofPlane.bIsValid() )
	{
		if (  pPlaneSelectMethod ==  (String)strSelectMethod[2] || eRoofPlane.code() == pPlaneCode )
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
mpIn.map().setString( "MODIFYWALLS", pHighestWalls );

if ( nFromContextSelect )
{
	mpIn.map().setInt( "CONTEXTSELECT", nFromContextSelect );
}
int nPromptForLevel = -1;

if ( pFloorLevel != strLevels[0] )
{
	nPromptForLevel = pFloorLevel.atoi();
}

mpIn.map().setInt( "LEVELINDEX", nPromptForLevel );

// Now call a .NET function to write this DXI string to a file and then instruct Alpine View to 
// import this file.
String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\ITWSoft.HsbCAD.HsbTSL.dll";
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























#End
#BeginThumbnail










































#End
