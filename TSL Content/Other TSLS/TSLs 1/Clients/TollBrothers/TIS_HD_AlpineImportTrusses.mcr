#Version 8
#BeginDescription
TSL to import Trusses generated from a DXI import from Alpine's View Truss software.
Comment out line 30 to disable Dialog display
Rev 1.1 - Intial Coding.
Rev 1.2 - Added SpaceJoists and subMap to assist deletion of Plates and Bearing Reactions.
Rev 1.5 - Converted for Toll specific use
Rev 1.6 - Parent group becomes deliverable










#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
// Rev 1.1 - Intial Coding.
// Rev 1.2 - Added SpaceJoists and subMap to assist deletion of Plates and Bearing Reactions.
// Rev 1.5 - Converted for Toll specific use
// Rev 1.6 - Parent group becomes deliverable

if(_bOnInsert) 
{
	if (insertCycleCount()>1) { eraseInstance(); return; }

	String strMethods[] = {"Import Trusses from View directly", "Import Trusses From DXI file only"};
	String strYesNo[] = {"Yes", "No" };
	
	PropString pRunMethod( 1, strMethods, "Run Method", 0 );
	//PropString pGroupObjectName( 2, "Trusses", "Group Object Name", 0 );
	//PropString pGroupLevelName( 3, "Ground_Floor", "Group Level Name", 0 );
	//PropString pCreateLocations( 4, strYesNo, "Create Group for each Truss location", 1 );
	
	Group gpCurrent = _kCurrentGroup ;
	String stGroupObjectName = gpCurrent.namePart(0) ;
	String stGroupLevelName = gpCurrent.namePart(1) ;
	
	reportNotice( "\n====####====\n" + "\nTrusses are imported to current group --> " + gpCurrent 
	+ "\n\n====####====" + "\n\n\n\n------------>>>  " + "Please wait...this could take 15 - 30 seconds" + "<<<----------------") ;
	
	if ( stGroupObjectName == "" ) reportError( "You must set a group current to import trusses" ) ;
	//set it deliverable
	gpCurrent.setBIsDeliverableContainer(TRUE);
	
	int nCreateTrussLocations = true; 
	int nMetric = ( U(1,"mm") == 1.0 );
		
	showDialog();// Comment out this line to disable dialog display
	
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
			mapTruss.setString( "LEVEL", stGroupLevelName );
			mapTruss.setInt( "TRUSSLOCATIONINDEX", strLocationIndex.atoi() );
			mapTruss.setInt( "TAG", strTag.atoi() );
				
			eBeam.setSubMap("TRUSSMAP", mapTruss );
			strGroup += "-" + strLocationIndex ; 	

			// This group represent the Truss discription - we need to preceed the group object and level from the property input.
			if ( strGroup != "" )
			{	
				
				Group grp;
				grp.setName( stGroupObjectName + "\\" + stGroupLevelName + "\\" + strGroup  );
				grp.addEntity( ent );
			} else continue; //safety in case no group name retreived.
			
			Map mp ;
			//__Create the map if this hasn't been done yet
			if (! _Map.hasMap( strGroup ) ) _Map.setMap( strGroup, mp ) ;
			//__Retrieve the map with existing data
			mp = _Map.getMap( strGroup ) ;
			//__Add the new beam to the map for this truss
			mp.appendEntity( "entBm", eBeam ) ;
			//__set the updated map back to the default Map
			_Map.setMap( strGroup, mp ) ;
			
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
			strGroup += "-" + strLocationIndex ; 	

			tsl.dbCreate( strName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); // create new instance

        		mpArg.setString("GROUP", strGroup );
			mpArg.setString( "LEVEL", stGroupLevelName );
        		mpArg.setInt( "TRUSSTYPE", strTrussType.atoi() );
			mpArg.setInt( "TRUSSLOCATIONINDEX", strLocationIndex.atoi() );
			mpArg.setInt( "TAG", strTag .atoi() );

			pnts.removeAt( 0 );
			mpArg.setPoint3dArray( "POINTS3D", pnts );

			tsl.setMap( mpArg );

			Entity ent = (TslInst)tsl;
			int bAlsoInSubGroups = TRUE;
			int nTrussLocationGroupDefined = 0;
			
			Group grp;
			grp.setName( stGroupObjectName + "\\" + stGroupLevelName + "\\" + strGroup );
			grp.addEntity( ent );
		}
	}
}

//__Loop through stored Maps and add truss labels to beam
Entity entList[0] ;
Point3d ptList[0] ;
int iList[0] ;
double dList[0] ;
String stList[0] ;
String stTslName = "TIS_HD_TrussLabels" ;
for ( int i=0; i<_Map.length(); i++ )
{
	if (! _Map.hasMap(i) ) continue;
	Map mp = _Map.getMap( i ) ;
	Beam bmTruss[0] ;
	
	for ( int j=0; j<mp.length(); j++)
	{
		Entity ent = mp.getEntity(j) ;
		Beam bm = (Beam)ent ;
		bmTruss.append( bm ) ;
	}
	
	TslInst tsl ;
	tsl.dbCreate( stTslName, _XW, _YW, bmTruss, entList, ptList, iList, dList, stList ) ;
}
	

eraseInstance();

return;










#End
#BeginThumbnail












#End
