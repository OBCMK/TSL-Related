#Version 8
#BeginDescription
TSL to import Trusses generated from a DXI import from Alpine's View Truss software.











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// Rev 1.1 - Intial Coding.
// Rev 1.2 - Added SpaceJoists and subMap to assist deletion of Plates and Bearing Reactions.


if(_bOnInsert) 
{
	
	String strMethods[] = {"Import Cassettes from View directly", "Import Cassettes From DXI file only"};
	String strYesNo[] = {"Yes", "No" };

	PropString pRunMethod( 1, strMethods, "Run Method", 0 );
	
	int nCreateTrussLocations = true; 
	int nMetric = ( U(1,"mm") == 1.0 );

	showDialog();
		
	PrEntity ssE("select a set of floors to import View Beams/Trusses into", ElementRoof());
	if ( ssE.go() )
	{
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for ( int i = 0; i < ents.length(); i++ )
		{
			ElementRoof eRoofPlane = (ElementRoof)ents[i];
			if ( eRoofPlane.bIsValid() )
			{
      			_Entity.append( ents[i] );
			}
		}
	}  
	
	String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\HSBExport.dll";
   String strType = "hsbExport.hsbTSLExport";
 	String strInAr[0];
	String strOutAr[0];
	String strFunction;
	strInAr.append( "PIECES" );
	strInAr.append( "" );
	
	if ( pRunMethod == (String)strMethods[0] )
	{
  		strFunction = "RunViewExport";
  		strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );
		strFunction = "ReadDXIFileFromTempFolder";
	}
	else
	{
		strFunction = "ReadDXIFileWithBrowse";
	}
	
	strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );

	Map mp;

	if(strOutAr.length()>0)
	{
		mp.setDxContent( strOutAr[0], nMetric );
	}

	for(int i=0; i<mp.length(); i++)
	{
		String strKey = mp.keyAt(i);

		if ( !mp.hasMap(i) )
		{
			// entry in map is not a submap
			//reportNotice("\n"+i+" not a Map: "+strKey);  
			continue;
		}

		if ( strKey=="SOLID" ) 
		{
			Map mpSub = mp.getMap(i);
			Entity ent;
			ElementRoof eFloorFound;
			int nFoundFloorIndex = -1;
			Point3d ptOrigin;

			ptOrigin = ( mpSub.getMap( "EXTDATA" ).getPoint3d( "ORG" ) );

   			for ( int i = 0; i < _Entity.length(); i++ )
			{
				ElementRoof eFloor= (ElementRoof)_Entity[i];

				if ( eFloor.bIsValid() )
				{
					PLine polyline = eFloor.plEnvelope();
					
					PlaneProfile PlaneProf( polyline );
					
					if ( PlaneProf.pointInProfile( ptOrigin ) == 0 )
					{
						nFoundFloorIndex = i;
						eFloorFound = eFloor;
						break;
					}
				}
			}

			if ( nFoundFloorIndex == -1 )
			{
				continue;
			}
		
			ent.dbCreate( "SOLID", mpSub );
			ent.assignToElementGroup( eFloorFound );
			
			String strTrussFamily = mpSub.getMap( "EXTDATA" ).getString( "TrussFamily" );
			int nColor = 32;
			
			if ( strTrussFamily == "Trusses" )
			{
				nColor = 32;
			}
			else if ( strTrussFamily == "Infill"  )
			{
				nColor = 134;
			}
			else if ( strTrussFamily == "Valley" )
			{
				nColor = 86;
			}
			else if ( strTrussFamily == "GableLadder" )
			{
				nColor = 55;
			}
			
			ent.setColor( nColor );

			String strGroup = mpSub.getMap( "EXTDATA" ).getString( "Group" );
			String strTrussType = mpSub.getMap( "EXTDATA" ).getString( "TRUSSTYPE" );
			String strLocationIndex = mpSub.getMap( "EXTDATA" ).getString( "TRUSSLOCATIONINDEX" );
			String strTag = mpSub.getMap( "EXTDATA" ).getString( "TAG" );

			Beam eBeam = (Beam)ent;

			Map mapTruss;
	      	mapTruss.setString( "GROUP", strGroup );
         	mapTruss.setInt( "TRUSSTYPE", strTrussType.atoi() );
			mapTruss.setInt( "TRUSSLOCATIONINDEX", strLocationIndex.atoi() );
			mapTruss.setInt( "TAG", strTag.atoi() );
				
			eBeam.setSubMap("TRUSSMAP", mapTruss ); 	

			// This group represent the Truss discription - we need to preceed the group object and level from the property input.
			if ( !ent.bIsValid() )
			{
				//reportNotice( "\n"+i+": Beam not created." );
			}
		}
		else if ( strKey=="TSL" )
		{
			Map mpSub = mp.getMap(i);
			Map mpExtData = mpSub.getMap( "EXTDATA" );
			String strName = mpExtData.getString( "NAME" );
			String strArg = mpExtData.getString( "ARGUMENT" );
			Map mpArg; // need a constructor from a ; separated list
			String strMapKey, strMapVal;
			String strArg2;
			int nTokenCount = 0;
			ElementRoof eFloorFound;
			int nFoundFloorIndex = -1;

			do
			{
				strMapKey = strArg.token( nTokenCount++ );
				strMapVal = strArg.token( nTokenCount++ );

				if ( strMapKey != "" ) 
				{
					strArg2 += strMapKey + "\n"+ strMapVal + "\n";
				}
			} while ( strMapKey != "" );

			mpArg.setDxContent( strArg2,TRUE );
			Point3d pnts[] = mpSub.getPoint3dArray( "" ); 
			Point3d pt0;

			if ( pnts.length() > 0 ) 
			{
				pt0 = pnts[0];
			}

   			for ( int i = 0; i < _Entity.length(); i++ )
			{
				ElementRoof eFloor= (ElementRoof)_Entity[i];

				if ( eFloor.bIsValid() )
				{
					PLine polyline = eFloor.plEnvelope();
					
					PlaneProfile PlaneProf( polyline );
					
					if ( PlaneProf.pointInProfile( pt0 ) == 0 )
					{
						nFoundFloorIndex = i;
						eFloorFound = eFloor;
						break;
					}
				}
			}

			if ( nFoundFloorIndex == -1 )
			{
				continue;
			}

			//reportNotice("\n"+i+": "+strKey+ " " + strName + " " + mpArg.length()+ " " + pt0); 
			Vector3d vecUcsX(1,0,0);
			Vector3d vecUcsY(0,1,0);
			Beam lstBeams[0];
			Element lstElements[0];
			Point3d lstPoints[0];
			int lstPropInt[0];
			double lstPropDouble[0];
			String lstPropString[0];
			lstPoints.append(pt0);
			TslInst tsl;

			String strGroup = mpSub.getMap( "EXTDATA" ).getString( "GROUP" );
			String strTrussType = mpSub.getMap( "EXTDATA" ).getString( "TRUSSTYPE" );
			String strLocationIndex = mpSub.getMap( "EXTDATA" ).getString( "TRUSSLOCATIONINDEX" );
			String strTag = mpSub.getMap( "EXTDATA" ).getString( "TAG" );

			tsl.dbCreate( strName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance

         	mpArg.setString("GROUP", strGroup );
         	mpArg.setInt( "TRUSSTYPE", strTrussType.atoi() );
			mpArg.setInt( "TRUSSLOCATIONINDEX", strLocationIndex.atoi() );
			mpArg.setInt( "TAG", strTag .atoi() );

			pnts.removeAt( 0 );
			mpArg.setPoint3dArray( "POINTS3D", pnts );

			tsl.setMap( mpArg );

			Entity ent = (TslInst)tsl;
			
			ent.assignToElementGroup( eFloorFound );

			int bAlsoInSubGroups = TRUE;
			int nTrussLocationGroupDefined = 0;

			if ( !tsl.bIsValid() )
			{
				reportNotice("\n"+i+": Tsl not created.");
			}
		}
	}
}

eraseInstance();

return;










#End
#BeginThumbnail












#End
