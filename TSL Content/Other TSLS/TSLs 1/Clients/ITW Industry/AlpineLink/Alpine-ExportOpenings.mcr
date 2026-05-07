#Version 8
#BeginDescription
TSL used to export roof surfaces to Alpine's Layout program.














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
if (_bOnInsert) {
	
	String strMethods[] = {"Export Openings to View directly", "Save to DXI file only"};
	String strLevels[] = {"Prompt in View", "Ground", "First", "Second", "Third", "Forth" };

	PropString pRunMethod( 1, strMethods, "Export Method", 1 );
	PropString pFloorLevel( 2, strLevels, "Floor Level", 0 );
	
	showDialog();	
	
	PrEntity ssE("select a set of Openings", TslInst());
	if ( ssE.go() )
	{
		Entity ents[0]; // the PrEntity will return a list of entities, and not elements
		// copy the list of selected entities to a local array: for performance and readability
		ents = ssE.set(); 

		// turn the selected set into an array of elements
		for ( int i = 0; i < ents.length(); i++ )
		{
			TslInst tslObj = (TslInst)ents[i];
			if ( tslObj.bIsValid() )
			{
				String strScriptname =tslObj.scriptName();
				strScriptname.makeUpper();

				if ( strScriptname == "ALPINE-OPENING" )
				{
        			_Entity.append( ents[i] );
				}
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

   for ( int i = 0; i < _Entity.length(); i++ )
	{
		TslInst tslObj = (TslInst)_Entity[i];

		if ( tslObj.bIsValid() )
		{
			Map tslMap = tslObj.map();

			if ( tslMap.length() > 0 )
			{
				PLine pl = tslMap.getMap("submap").getPLine( "poly" );
				reportMessage( " poly \n" + pl.vertexPoints(1) );
				
				strDXIOutput = strDXIOutput + "OBJECT\nSURFACE\nSTART\nEXTDATA\nVERSION\n5\n";
				strDXIOutput = strDXIOutput + "FLOORLEVEL\n" + nViewLevelIndex + "\n";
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
  		String  strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );
	}
	
	eraseInstance();
	return;
}
















#End
#BeginThumbnail















#End
