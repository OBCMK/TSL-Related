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
#MinorVersion 0
#KeyWords 
#BeginContents
if(_bOnInsert) 
{
	
	String strMethods[] = {"Import Trusses from View directly", "Import Trusses From DXI file only"};
	String strYesNo[] = {"Yes", "No" };

	PropString pRunMethod( 1, strMethods, "Run Method", 0 );
	PropString pGroupObjectName( 2, "Trusses", "Group Object Name", 0 );
	PropString pGroupLevelName( 3, "Ground_Floor", "Group Level Name", 0 );
	PropString pCreateLocations( 4, strYesNo, "Create Group for each Truss location", 1 );
	PropString pDeleteExistingTrusses( 5, pGroupLevelName, "Delete all trusses from this level", 0 );
	
	int nCreateTrussLocations = true; 
		
	showDialog();

	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	TslInst tsl;
	Map mpArg;
	
	lstPropString.append( pDeleteExistingTrusses );
	
	mpArg.setString( "LEVEL", pGroupLevelName );
	tsl.setMap(mpArg);

	tsl.dbCreate( "Alpine-EraseAllTrussesInLevel", vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance

	Entity ent = (TslInst)tsl;
	ent.dbErase();
		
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
		mp.setDxContent(strOutAr[0],TRUE);
	}

	String strCurrentGroup = "";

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
			int nNewGroup = 0;

			if ( strCurrentGroup != strGroup )
			{
				nNewGroup = 1;			
			}

			Beam eBeam = (Beam)ent;
			String strTrussType = mpSub.getMap( "EXTDATA" ).getString( "TRUSSTYPE" );
			
			Map mapTruss;
			
			if ( nNewGroup )
			{
	         mapTruss.setString("GROUP", "-99" );
			}
			else
			{
	         mapTruss.setString("GROUP", strGroup );
			}
			
         mapTruss.setInt( "TRUSSTYPE", strTrussType.atoi() );
			mapTruss.setString( "LEVEL", pGroupLevelName );
			eBeam.setSubMap("TRUSSMAP", mapTruss ); 	
 
			// Now erase any coincident trusses.
			
			if ( nNewGroup )
			{
				Vector3d vecUcsX(1,0,0);
				Vector3d vecUcsY(0,1,0);
				Beam lstBeams[0];
				Element lstElements[0];
				Point3d lstPoints[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];
				TslInst tsl;

				lstBeams.append( eBeam ); 

				//tsl.dbCreate( "Alpine-EraseTrussesInGroup", vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance

				//Entity ent = (TslInst)tsl;
				//ent.dbErase();
				
				Map mapTruss = eBeam.subMap( "TRUSSMAP" );

				reportMessage( " New Group\n" );

				if ( mapTruss.length() )
				{
		         mapTruss.setString("GROUP", strGroup );
					eBeam.setSubMap("TRUSSMAP", mapTruss ); 	
				}

				strCurrentGroup = strGroup;
			}
			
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
				reportNotice( "\n"+i+": Beam not created." );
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

			tsl.dbCreate( strName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance

			String strGroup = mpSub.getMap( "EXTDATA" ).getString( "GROUP" );
			String strTrussType = mpSub.getMap( "EXTDATA" ).getString( "TRUSSTYPE" );
			
         mpArg.setString("GROUP", strGroup );
			mpArg.setString( "LEVEL", pGroupLevelName );
         mpArg.setInt( "TRUSSTYPE", strTrussType.atoi() );

			pnts.removeAt( 0 );
			mpArg.setPoint3dArray( "POINTS3D", pnts );

			tsl.setMap(mpArg);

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
				//reportNotice("\n"+i+": Tsl not created.");
			}
		}
	}
}

eraseInstance();

return;









#End
#BeginThumbnail











#End
