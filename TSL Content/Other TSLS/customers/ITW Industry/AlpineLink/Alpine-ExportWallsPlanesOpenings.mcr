#Version 8
#BeginDescription
TSL used to export wall data to Alpine's Layout program






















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
if ( _bOnInsert )
{
	String strMethods[] = {"Export Walls to View directly", "Save to DXI file only"};
	String strLevels[] = { "Ground", "First", "Second", "Third", "Forth" };
	String strYesNo[] = {"Yes", "No"};

	PropString pRunMethod( 1, strMethods, "Run Method", 0 );
	PropString pIncudeBeamSupports( 2, strYesNo, "Include Beam Supports", 0 );
	
	PropString pWallGroup1( 4, "Floor 1 Group Name", "Wall - Ground Floor", 0 );
	PropString pWallGroup2( 5, "Floor 2 Group Name", "Wall - First Floor", 0 );
	PropString pWallGroup3( 6, "Floor 3 Group Name", "Wall - Second Floor", 0 );
	PropString pWallGroup4( 7, "Floor 4 Group Name", "Wall - Third Floor", 0 );
	PropString pWallGroup5( 8, "Floor 5 Group Name", "Wall - Forth Floor", 0 );

	PropString pPlaneCode( 9, "A","Roof Plane - Code" );
	PropString pPlaneGroup1( 10, "Plane 1 Group Name", "Plane - Ground Floor", 0 );
	PropString pPlaneGroup2( 11, "Plane 2 Group Name", "Plane - First Floor", 0 );
	PropString pPlaneGroup3( 12, "Plane 3 Group Name", "Plane - Second Floor", 0 );
	PropString pPlaneGroup4( 13, "Plane 4 Group Name", "Plane - Third Floor", 0 );
	PropString pPlaneGroup5( 14, "Plane 5 Group Name", "Plane - Forth Floor", 0 );
	
	showDialog();
	
	String aFloorGroup[5];
	String aPlaneGroup[5];
	
	aFloorGroup[0] = pWallGroup1; 
	aFloorGroup[1] = pWallGroup2; 
	aFloorGroup[2] = pWallGroup3; 
	aFloorGroup[3] = pWallGroup4; 
	aFloorGroup[4] = pWallGroup5; 

	aPlaneGroup[0] = pPlaneGroup1; 
	aPlaneGroup[1] = pPlaneGroup2; 
	aPlaneGroup[2] = pPlaneGroup3; 
	aPlaneGroup[3] = pPlaneGroup4; 
	aPlaneGroup[4] = pPlaneGroup5; 

	int nPlaneLevelIndex = 1;

	//for ( int j = 0; j < strLevels.length(); j++ )
	//{
	//	if ( pPlaneLevel == strLevels[j] )
	//	{
	//		nPlaneLevelIndex = j + 1;
	//		break;
	//	}
	//}

	Entity arModelEnt[] = Group().collectEntities( TRUE, Beam(), _kModelSpace );

	if ( pIncudeBeamSupports == "Yes" )
	{
		for ( int e = 0; e < arModelEnt.length(); e++ )
		{
			Group grList[] = arModelEnt[e].groups();

			int bFound = 0;
			
			for (int g = 0; g < grList.length(); g++ )
			{
				if ( bFound )
				{
					break;
				}
				for ( int gF = 0; gF < aFloorGroup.length(); gF++ )
				{
					String strName =grList[g].namePart(0) + "\\" + grList[g].namePart(1) ;
					
					if ( strName == aFloorGroup[gF] )
					{
						_Entity.append( arModelEnt[e] );
						bFound = 1;
						break;
					}				
				}
			}
		}		
	}

	arModelEnt = Group().collectEntities( TRUE, Wall(), _kModelSpace );

	for ( int e = 0; e < arModelEnt.length(); e++ )
	{
		Group grList[] = arModelEnt[e].groups();
	
		int bFound = 0; 
		for (int g = 0; g < grList.length(); g++ )
		{
			if ( bFound )
			{
				break;
			}
			String strName =grList[g].namePart(0) + "\\" + grList[g].namePart(1) ;
	
			for (int gF = 0; gF < aFloorGroup.length(); gF++ )
			{
				if ( strName  == aFloorGroup[gF] )
				{
					_Entity.append( arModelEnt[e] );
					bFound = 1;
					break;
				}				
			}
		}
	}		

	arModelEnt = Group().collectEntities( TRUE, ERoofPlane(), _kModelSpace );

	for ( int e = 0; e < arModelEnt .length(); e++ )
	{
		ERoofPlane eRoofPlane = (ERoofPlane)arModelEnt [e];
	
		if ( eRoofPlane.bIsValid() )
		{
			if ( eRoofPlane.code() == pPlaneCode )
			{
				Group grList[] = arModelEnt[e].groups();

				int bFound = 0; 
				for (int g = 0; g < grList.length(); g++ )
				{
					if ( bFound )
					{
						break;
					}
					
					String strName =grList[g].namePart(0) + "\\" + grList[g].namePart(1) + "\\" + grList[g].namePart(2);
					
					for (int gF = 0; gF < aPlaneGroup.length(); gF++ )
					{
						if ( strName  == aPlaneGroup[gF] )
						{
							_Entity.append( arModelEnt[e] );
							bFound = 1;
							break;
						}				
					}
				}
			}
		}
	}

	arModelEnt = Group().collectEntities( TRUE, TslInst(), _kModelSpace);

	for ( int e = 0; e < arModelEnt .length(); e++ )
	{
		TslInst tslObj = (TslInst)arModelEnt [ e ];
	
		if ( tslObj.bIsValid() )
		{
			String strScriptname =tslObj.scriptName();
			strScriptname.makeUpper();

				reportMessage( "script \n" + strScriptname   );

			if ( strScriptname == "ALPINE-OPENING" )
			{


				Group grList[] = arModelEnt[e].groups();
	
				int bFound = 0; 
				for (int g = 0; g < grList.length(); g++ )
				{
					if ( bFound )
					{
						break;
					}
					
					String strName =grList[g].namePart(0) + "\\" + grList[g].namePart(1) + "\\" + grList[g].namePart(2);
						
					for (int gF = 0; gF < aPlaneGroup.length(); gF++ )
					{
						reportMessage( "group \n" + strName + "  " + aPlaneGroup[gF]  );
						if ( strName  == aPlaneGroup[gF] )
						{
							_Entity.append( arModelEnt[e] );
							bFound = 1;
							break;
						}				
					}
				}
			}
		}
	}


	String strDXIOutput;
	
   // turn the selected set into an array of elements
	for ( int i = 0; i < _Entity.length(); i++ )
	{
		Wall eWall = (Wall)_Entity[i];
		Beam eBeam = (Beam)_Entity[i];
		ERoofPlane ePlane = (ERoofPlane)_Entity[i];
		TslInst tslObj = (TslInst)_Entity[i];

		Point3d arPts[4];
		Point3d arHeights[2];
		int nLoadBearing = 1;
		double dBaseHeight = 0.0;

		if ( eWall.bIsValid() )
		{
			CoordSys cs = eWall.coordSys();

			ElementWallSF eWallSF = (ElementWallSF )_Entity[i];
			nLoadBearing = eWallSF.loadBearing();

	   		Element elWall = (Element)eWall;
			ElementWall elElemetWall = (ElementWall )_Entity[i];
			elElemetWall.setWallRoofLine(1);
			
	  	 	PLine plOutline = elWall.plOutlineWall();
	  	 	Point3d pnts[] = plOutline.vertexPoints( TRUE );
			dBaseHeight = eWall.baseHeight();

			//reportMessage( "   " + plOutline );

			if ( pnts.length() == 4 )
			{
				double dEps = U(0.001); // tol
				
				if ( Vector3d( pnts[0] - eWall.ptStart() ).length() < dEps )
				//		( int( abs( pnts[0].Y() - eWall.ptStart().Y() ) * 1000.0 ) == 0 ) )
				{
					arPts[0] = pnts[0];
					arPts[1] = pnts[1];
					arPts[2] = pnts[2];
					arPts[3] = pnts[3];
				}
				else
				{
					arPts[0] = pnts[3];
					arPts[1] = pnts[2];
					arPts[2] = pnts[1];
					arPts[3] = pnts[0];
				}
				
				arHeights[0] = arPts[0];
				arHeights[1] = arPts[0];
			}
		}
		else if ( eBeam.bIsValid() )
		{
			Point3d ptStart = eBeam.ptCen() - ( eBeam.vecX() * eBeam.dL() / 2.0 );
			Point3d ptEnd = eBeam.ptCen() + ( eBeam.vecX() * eBeam.dL() / 2.0 );

			arPts[0] = ptStart + ( eBeam.vecY() * eBeam.dW() / 2.0 );
			arPts[1] = ptEnd + ( eBeam.vecY() * eBeam.dW() / 2.0 );
			arPts[2] = ptEnd - (eBeam.vecY() * eBeam.dW() / 2.0 );
			arPts[3] = ptStart - ( eBeam.vecY() * eBeam.dW() / 2.0 );

			arHeights[0] = ptStart - ( eBeam.vecZ() * eBeam.dH() / 2.0 );
			arHeights[1] = ptEnd - ( eBeam.vecZ() * eBeam.dH() / 2.0 );
			
			dBaseHeight = eBeam.dH();
		}


		int nViewLevelIndex = -1;

		if ( eWall.bIsValid() || eBeam .bIsValid() )
		{
			Group grList[] = _Entity[i].groups();

			for (int g = 0; g < grList.length(); g++ )
			{
				if  ( nViewLevelIndex > -1 )
				{
					break;
				}
				
				for (int gF = 0; gF < aFloorGroup.length(); gF++ )
				{
					String strName =grList[g].namePart(0) + "\\" + grList[g].namePart(1) ;
	
					if ( grList[g].namePart(0) + "\\" + grList[g].namePart(1) == aFloorGroup[gF])
					{
						nViewLevelIndex = gF + 1;
						break;
					}					
				}

			}
			
			strDXIOutput = strDXIOutput + "OBJECT\nMUURICON\nSTART\nEXTDATA\n";
			strDXIOutput = strDXIOutput + "FLOORLEVEL\n" + nViewLevelIndex + "\n";
			strDXIOutput = strDXIOutput + "LOADBEARING\n" + nLoadBearing + "\nBASEHT\n" + dBaseHeight + "\n";
			strDXIOutput = strDXIOutput + "END\nEXTDATA\nSTART\nCOORD3\n";
			strDXIOutput = strDXIOutput + "Z\n" + arHeights[0].Z() + "\n";	
			strDXIOutput = strDXIOutput + "Z\n" + arHeights[0].Z() + "\n";	

			strDXIOutput = strDXIOutput + "START\nCOORD2\n";

			for ( int j = 0; j < arPts.length(); j++ )
			{
				strDXIOutput = strDXIOutput + "X\n" + arPts[j].X() + "\nY\n" + arPts[j].Y() + "\n";	
			}
			
			strDXIOutput = strDXIOutput + "END\nCOORD2\nEND\nCOORD3\nEND\nOBJECT\n";
		}
		else if ( ePlane.bIsValid() )
		{
			PLine polyline = ePlane.plEnvelope();
			CoordSys cs = ePlane.coordSys();

			Point3d pt1 = cs.ptOrg();
			Point3d pt2 = cs.ptOrg() + cs.vecX();
			Point3d pt3 = cs.ptOrg() + cs.vecY();

			Point3d pt4 = (pt2-pt1);
			Point3d pt5 = (pt3-pt1);
			Point3d ptNormal;
	
			ptNormal.setX( pt4.Y() * pt5.Z() - pt4.Z() * pt5.Y() );
			ptNormal.setY( pt4.Z() * pt5.X() - pt4.X() * pt5.Z() );
			ptNormal.setZ( pt4.X() * pt5.Y() - pt4.Y() * pt5.X() );
			ptNormal.normalize();

			double dNormalZ = ptNormal.Z();
			double dD = -ptNormal*pt1;
			double dA = 0.0, dB = 0.0, dC = 0.0;

			if ( dNormalZ != 0.0 )
			{
				dA = -( ptNormal.X() / ptNormal.Z() );
				dB = -( ptNormal.Y() /  ptNormal.Z() );
				dC = -( dD / ptNormal.Z() );
			}

			Group grList[] = _Entity[i].groups();

			for (int g = 0; g < grList.length(); g++ )
			{
				if  ( nViewLevelIndex > -1 )
				{
					break;
				}
				
				for (int gF = 0; gF < aPlaneGroup.length(); gF++ )
				{
					String strName =grList[g].namePart(0) + "\\" + grList[g].namePart(1) + "\\" + grList[g].namePart(2);

					if (strName == aPlaneGroup[gF])
					{
						nViewLevelIndex = gF + 1;
						break;
					}					
				}
			}

			strDXIOutput = strDXIOutput + "OBJECT\nSURFACE\nSTART\nEXTDATA\nVERSION\n5\n";
			strDXIOutput = strDXIOutput + "FLOORLEVEL\n" + nViewLevelIndex + "\n";
			strDXIOutput = strDXIOutput + "CODE\nA\nA\n" + dA + "\nB\n" + dB + "\nC\n" + dC + "\n";
			strDXIOutput = strDXIOutput + "END\nEXTDATA\nSTART\nCOORD2\n";
		
			Point3d arPts[] = polyline.vertexPoints( TRUE );
			for ( int p = 0; p < arPts.length(); p++ )
			{
				strDXIOutput = strDXIOutput + "X\n" + arPts[p].X() + "\nY\n" + arPts[p].Y() + "\n";	
			}

			strDXIOutput = strDXIOutput + "END\nCOORD2\nEND\nOBJECT\n";
		}
		else if ( tslObj.bIsValid() )
		{
			Map tslMap = tslObj.map();

			if ( tslMap.length() > 0 )
			{
				PLine pl = tslMap.getMap("submap").getPLine( "poly" );
				reportMessage( " poly \n" + pl.vertexPoints(1) );
				
				strDXIOutput = strDXIOutput + "OBJECT\nSURFACE\nSTART\nEXTDATA\nVERSION\n5\n";
				strDXIOutput = strDXIOutput + "FLOORLEVEL\n" + nPlaneLevelIndex + "\n";
				strDXIOutput = strDXIOutput + "PLANETYPE\n" + tslObj.propString( "Type" ).makeUpper() + "\n";
				strDXIOutput = strDXIOutput + "CODE\nA\nA\n" + 0 + "\nB\n" + 0 + "\nC\n" + 0 + "\n";
				strDXIOutput = strDXIOutput + "END\nEXTDATA\nSTART\nCOORD2\n";
		
				Point3d arPts[] = pl.vertexPoints( TRUE );
				for ( int p = 0; p < arPts.length(); p++ )
				{
					strDXIOutput = strDXIOutput + "X\n" + arPts[p].X() + "\nY\n" + arPts[p].Y() + "\n";	
				}

				strDXIOutput = strDXIOutput + "END\nCOORD2\nEND\nOBJECT\n";
			}
		}
   }

	// Now call a .NET function to write this DXI string to a file and then instruct Alpine View to 
	// import this file.
	String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\HSBExport.dll";
	String strType = "hsbExport.hsbTSLExport";

	if ( pRunMethod == (String)strMethods[0] )
	{
  		String strInAr[0];
  		String strFunction = "WriteDXIFileToTempFolder";
		strInAr.append( "WALLS" );
		strInAr.append( strDXIOutput );
  		String strOutAr[] = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );

		// Now Run the View Import routine.
  		strFunction = "RunViewImport";
		strInAr.removeAt(1);
  		strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );
	}
	else
	{
 		String strFunction = "WriteDXIFileWithBrowse";
  		String strInAr[0];
		strInAr.append( "WALLS" );
		strInAr.append( strDXIOutput );
		String strOut = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );

		reportMessage( "dll returned - " + strOut );
	}

	eraseInstance();
	return;
}





#End
#BeginThumbnail























#End
