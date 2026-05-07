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
#MinorVersion 1
#KeyWords 
#BeginContents
if ( _bOnInsert )
{
	String strMethods[] = {"Export Walls to View directly", "Save to DXI file only"};
	String strYesNo[] = {"Yes", "No"};
	String strLevels[] = {"Prompt in View", "Ground", "First", "Second", "Third", "Forth" };


	PropString pRunMethod( 1, strMethods, "Run Method", 0 );
	PropString pIncudeBeamSupports( 2, strYesNo, "Include Beam Supports", 0 );
	PropString pFloorLevel( 3, strLevels, "Floor Level", 0 );
	
	showDialog();
	
	PrEntity ssE( "select a set of walls");

	ssE.addAllowedClass( Wall());	

	if ( pIncudeBeamSupports == (String)strYesNo[0] )
	{
		ssE.addAllowedClass( Beam());	
	}

	if ( ssE.go() )
	{
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		for ( int i = 0; i < ents.length(); i++ )
		{
			Wall eWall = (Wall)ents[i];
			Beam eBeam = (Beam)ents[i];

			if ( eWall.bIsValid() || eBeam .bIsValid() )
			{
   			_Entity.append( ents[i] );
			}
		}
	}

	String strDXIOutput;
	
	int nViewLevelIndex = 0;
	
	for ( int j = 0; j < strLevels.length(); j++ )
	{
		if ( pFloorLevel ==  strLevels[j] )
		{
			nViewLevelIndex = j;
			
			if ( nViewLevelIndex == 0 )
			{
				nViewLevelIndex = -1;
			}
		
			break;
		}
	}

   // turn the selected set into an array of elements
	for ( int i = 0; i < _Entity.length(); i++ )
	{
		Wall eWall = (Wall)_Entity[i];
		Beam eBeam = (Beam)_Entity[i];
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
		else if ( eBeam .bIsValid() )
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


		if ( eWall.bIsValid() || eBeam .bIsValid() )
		{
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
  		String  strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );
	}

	eraseInstance();
	return;
}










#End
#BeginThumbnail


















#End
