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
	
	String strMethods[] = {"Import Trusses from View directly", "Import Trusses From DXI file only"};
	String strYesNo[] = {"Yes", "No" };

	PropString pRunMethod( 1, strMethods, "Run Method", 0 );
	PropString pGroupObjectName( 2, "Trusses", "Group Object Name", 0 );
	PropString pGroupLevelName( 3, "Ground_Floor", "Group Level Name", 0 );
	PropString pCreateLocations( 4, strYesNo, "Create Group for each Truss location", 1 );
	PropString pBraceObjectName( 5, "Roof Bracing", "Roof Bracing Object Name", 0 );
	PropString pBraceLevelName( 6, "Ground_Floor", "Roof Bracing Level Name", 0 );
	
	int nCreateTrussLocations = true; 
	int nMetric = ( U(1,"mm") == 1.0 );
		
	showDialog();
	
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

			ent.dbCreate( "SOLID", mpSub );
			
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
			mapTruss.setString( "LEVEL", pGroupLevelName );
			mapTruss.setInt( "TRUSSLOCATIONINDEX", strLocationIndex.atoi() );
			mapTruss.setInt( "TAG", strTag.atoi() );
				
			eBeam.setSubMap("TRUSSMAP", mapTruss ); 	

			// This group represent the Truss discription - we need to preceed the group object and level from the property input.
			if ( strGroup != "" )
			{	
				// Make sure we have at least have a group object and level name - in case user blanks out the input.
				if ( pGroupObjectName == "" )
				{
					pGroupObjectName.set( "Trusses" );
				}
				if ( pGroupLevelName == "" )
				{
					pGroupLevelName.set( "Ground_Floor" );
				}

				int nTrussLocationGroupDefined = 0;

				if ( pCreateLocations == strYesNo[0] )
				{
					String strLocationIndex = mpSub.getMap( "EXTDATA" ).getString( "TRUSSLOCATIONINDEX" );

					if ( strLocationIndex != "" )
					{
						String strLocationGroup = strGroup + "-" + strLocationIndex;
						
						Group grp( pGroupObjectName + "\\" + pGroupLevelName + "\\" + strLocationGroup );
						grp.addEntity( ent );
						nTrussLocationGroupDefined = 1;
					}
				}
				
				Group grp;
				if ( nTrussLocationGroupDefined )
				{
					grp.setName( pGroupObjectName + "\\" + strGroup );
				}
				else
				{
					grp.setName( pGroupObjectName + "\\" + pGroupLevelName + "\\" + strGroup );
					
				}

				grp.addEntity( ent );
			}
			
			if ( !ent.bIsValid() )
			{
				//reportNotice( "\n"+i+": Beam not created." );
			}
		}
		else if ( strKey == "ROOFBRACE" ) 
		{
			Map mpSub = mp.getMap(i);
			String strBraceType = mpSub.getMap( "EXTDATA" ).getString( "BRACETYPE" );
			Map mpExt = mpSub.getMap( "EXTDATA" );

			Point3d ptBraceStart( mpExt.getDouble("BRACEPT1X"), mpExt.getDouble("BRACEPT1Y"), mpExt.getDouble("BRACEPT1Z"));
			Point3d ptBraceEnd( mpExt.getDouble("BRACEPT2X"), mpExt.getDouble("BRACEPT2Y"), mpExt.getDouble("BRACEPT2Z"));

			Point3d ptPlane1(mpExt.getDouble("PLANEPT1X"),mpExt.getDouble("PLANEPT1Y"),mpExt.getDouble("PLANEPT1Z"));
			Point3d ptPlane2(mpExt.getDouble("PLANEPT2X"),mpExt.getDouble("PLANEPT2Y"),mpExt.getDouble("PLANEPT2Z"));
			Point3d ptPlane3(mpExt.getDouble("PLANEPT3X"),mpExt.getDouble("PLANEPT3Y"),mpExt.getDouble("PLANEPT3Z"));

			LineSeg braceSeg( ptBraceStart, ptBraceEnd );
			Vector3d vX( ptBraceEnd - ptBraceStart );
			vX.normalize();
			
			Vector3d vZ = Plane( ptPlane1, ptPlane2, ptPlane3 ).normal();
			if (vZ.dotProduct(_ZW)<0) // make sure the vZ is pointing up
				vZ = -vZ;
			vZ.normalize();

			// create vector vY perpendicular to both vX and vZ
			Vector3d vY = vZ.crossProduct(vX);

			if ( strBraceType == "RAFTER" )
			{
				double dDepth = U(25);
				Vector3d vMove = -0.5*dDepth*vZ;
		
				braceSeg.transformBy(vMove);
			}
			else if ( strBraceType == "WEB" || strBraceType == "LONGITUDINAL" || strBraceType == "CHORD" || strBraceType == "STRONGBACK" )
			{
				double dWidth = U(100);
				Vector3d vMove = 0.5*dWidth*vY;
		
				braceSeg.transformBy(vMove);
			}

			Beam bmBrace;
	
			bmBrace.dbCreate( braceSeg.ptMid(), vX, vY , vZ, Vector3d(ptBraceStart-ptBraceEnd).length(), 100.0 , 25.0 );
			//bmBrace.vis(3);
			Entity ent(bmBrace);

			ent.setColor( 8 );
			
			Map mapBrace;
        	mapBrace.setString( "BRACETYPE", strBraceType );
			mapBrace.setString( "LEVEL", pBraceLevelName );
				
			bmBrace.setSubMap("BRACEMAP", mapBrace ); 	

			// This group represent the Truss discription - we need to preceed the group object and level from the property input.
			if ( strBraceType != "" )
			{	
				// Make sure we have at least have a group object and level name - in case user blanks out the input.
				if ( pBraceObjectName == "" )
				{
					pBraceObjectName.set( "Roof Bracing" );
				}
				if ( pBraceLevelName == "" )
				{
					pBraceLevelName.set( "Ground_Floor" );
				}
				
				Group grp;
				grp.setName( pBraceObjectName + "\\" + pBraceLevelName + "\\" + strBraceType );
				grp.addEntity( ent );
			}
			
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
			mpArg.setString( "LEVEL", pGroupLevelName );
         mpArg.setInt( "TRUSSTYPE", strTrussType.atoi() );
			mpArg.setInt( "TRUSSLOCATIONINDEX", strLocationIndex.atoi() );
				mpArg.setInt( "TAG", strTag .atoi() );

			pnts.removeAt( 0 );
			mpArg.setPoint3dArray( "POINTS3D", pnts );

			tsl.setMap( mpArg );

			Entity ent = (TslInst)tsl;
			int bAlsoInSubGroups = TRUE;
			int nTrussLocationGroupDefined = 0;

			if ( pCreateLocations == strYesNo[0] )
			{
				String strLocationIndex = mpSub.getMap( "EXTDATA" ).getString( "TRUSSLOCATIONINDEX" );

				if ( strLocationIndex != "" )
				{
					String strLocationGroup = strGroup + "-" + strLocationIndex;
						
					Group grp( pGroupObjectName + "\\" + pGroupLevelName + "\\" + strLocationGroup );
					grp.addEntity( ent );
					nTrussLocationGroupDefined = 1;
				}
			}
				
			Group grp;
			if ( nTrussLocationGroupDefined )
			{
				grp.setName( pGroupObjectName + "\\" + strGroup );
				}
			else
			{
				grp.setName( pGroupObjectName + "\\" + pGroupLevelName + "\\" + strGroup );
			}

			grp.addEntity( ent );
	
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
