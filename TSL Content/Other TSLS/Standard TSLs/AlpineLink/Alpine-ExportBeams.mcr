#Version 8
#BeginDescription
TSL used to export wall data to Alpine's Layout program

Version 1.1 - Mkelly@itw-industry.com 
Dak edge details are now defined as Rimboards when exported to View. 



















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
	String strMethods[] = {"Export Beam to View directly", "Save to DXI file only"};
	String strYesNo[] = {"Yes", "No"};
	String strLevels[] = {"Prompt in View", "Ground", "First", "Second", "Third", "Forth" };
	//String strFloorWebbingStyle[] = {"Solid", "FloorTrus", "SpaceJoist"};
	

	PropString pRunMethod( 1, strMethods, "Run Method", 0 );
	PropString pIncudeBeamSupports( 2, strYesNo, "Include Beam Supports", 0 );
	PropString pFloorLevel( 3, strLevels, "Floor Level", 0 );
	//PropString pWebbingStyle( 4, strFloorWebbingStyle, "Webbing Style", 0 );
	PropDouble pFloorChordDepth( 4, 47, "FloorTrus/SpaceJoist Chord Depth", 0 );
	
	showDialog();
	
	PrEntity ssE( "select a set of beams");

	ssE.addAllowedClass( Beam());	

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
			Beam eBeam = (Beam)ents[i];

			if ( eBeam .bIsValid() )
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

	// Build an array of groups.
   for ( int i = 0; i < _Entity.length(); i++ )
	{
		Beam eBeam = (Beam )_Entity[i];

		if ( eBeam.bIsValid() )
		{
			Body eBody = eBeam.realBody();
			Body eEnvelope = eBeam.envelopeBody();
		
			GenBeam egenbeam = (GenBeam)eBeam;
	
			Display dp(-1);
			dp.color(2); // yellow
					
			Plane pl( egenbeam.ptCen(), egenbeam.vecY() );
			Plane p2( egenbeam.ptCen() + ( egenbeam.vecZ() * ( egenbeam.dH() ) / 2.0 ), egenbeam.vecZ() );

			PlaneProfile profSlice = eBody.getSlice(pl);
			PLine rings[] =  profSlice.allRings();
			Point3d arPts[] = rings[0].vertexPoints( false );

			double dHighest = -999.0;
			int nHighestIndex= 0;

			// Find the highest point
			for ( int y = 0; y < arPts.length(); y++ )
			{
				if ( arPts[y].Z() > dHighest )
				{
					dHighest = arPts[y].Z();
					nHighestIndex = y;
				}
			}

			int nSecondPointIndex = -1;

			// Now find the next point the share the same vector.
			for ( int y = 0; y < arPts.length(); y++ )
			{
				if ( y != nHighestIndex )
				{
					if ( ( arPts[y] - arPts[nHighestIndex] ).isParallelTo( egenbeam.vecX() ) )
					{
						nSecondPointIndex = y;
					}
				}
			}

			Point3d ptStart;
			Point3d ptEnd;

			if ( nSecondPointIndex >= 0 )
			{
				ptStart = arPts[nHighestIndex];
				ptEnd = arPts[nSecondPointIndex];

				if ( ptStart.Z() > ptEnd.Z() )
				{
					Point3d ptTemp = ptStart;
					ptStart = ptEnd;
					ptEnd = ptTemp;
				}
			}
			else
			{
				ptStart = arPts[1];	
				ptEnd = arPts[2];	
			}

			strDXIOutput = strDXIOutput + "OBJECT\nDESIGNCOMPONENT\nSTART\nEXTDATA\n";
			strDXIOutput = strDXIOutput + "FLOORLEVEL\n" + nViewLevelIndex + "\n";
			strDXIOutput = strDXIOutput + "NUMPLIES\n" + 1 + "\n";

			String strhsbBeamType = egenbeam.name("type");
			int nTrussType = 32;
			double dChordDepth = egenbeam.dH();
			String strFloorTrussBeamType = egenbeam.material();

			if ( strhsbBeamType == "Rafter" )
			{
				nTrussType = 32;
			}
			else if ( strhsbBeamType == "Middle Plate" )
			{
				nTrussType = 84;
			}
			else if ( strhsbBeamType == "Ridge" || strhsbBeamType == "Hip Rafter" )
			{
				nTrussType = 76;
			}
				else if ( strhsbBeamType == "Dak Back Edge" || strhsbBeamType == "Dak Front Edge" || strhsbBeamType == "Dak Left Edge" || strhsbBeamType == "Dak Right Edge" )
			{
				nTrussType = 94;
			}
			else if ( strhsbBeamType == "Beam" )
			{
				nTrussType = 82;
			}
			else if ( strhsbBeamType == "Floor Beam" )
			{
				nTrussType = 83;
			}

			if ( strFloorTrussBeamType == "FloorTrus" )
			{
				dChordDepth = pFloorChordDepth;
				nTrussType = 19;
			}
			else if ( strFloorTrussBeamType == "SpaceJoist" )
			{
				dChordDepth = pFloorChordDepth;
				nTrussType = 101;
			}

			strDXIOutput = strDXIOutput + "TRUSSTYPE\n" + nTrussType  + "\n";
			
			strDXIOutput = strDXIOutput + "TCSIZE\n" + egenbeam.dW() + "x" + dChordDepth + "\n";
			strDXIOutput = strDXIOutput + "BCSIZE\n" + egenbeam.dW() + "x" + dChordDepth + "\n";
			strDXIOutput = strDXIOutput + "END\nEXTDATA\n";

			strDXIOutput = strDXIOutput + "START\nTOPPROFILE\n";

			strDXIOutput = strDXIOutput + "X\n" + ptStart.X() + "\nY\n" + ptStart.Y() + "\nZ\n" + ptStart.Z() + "\n";	
			strDXIOutput = strDXIOutput + "X\n" + ptEnd.X() + "\nY\n" + ptEnd.Y() + "\nZ\n" + ptEnd.Z() + "\n";	

			strDXIOutput = strDXIOutput + "END\nTOPPROFILE\n";

			strDXIOutput = strDXIOutput + "START\nBOTPROFILE\n";

			strDXIOutput = strDXIOutput + "X\n" + arPts[0].X() + "\nY\n" + arPts[0].Y() + "\nZ\n" + arPts[0].Z() + "\n";	
			strDXIOutput = strDXIOutput + "X\n" + arPts[arPts.length()-2].X() + "\nY\n" + arPts[arPts.length()-2].Y() + "\nZ\n" + arPts[arPts.length()-2].Z() + "\n";	
		
			strDXIOutput = strDXIOutput + "END\nBOTPROFILE\nEND\nOBJECT\n";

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
		strInAr.append( "PIECES" );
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
		strInAr.append( "PIECES" );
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
