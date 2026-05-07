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
	
	String strMethods[] = {"Export Planes to View directly", "Save to DXI file only"};
	String strLevels[] = {"Prompt in View", "Ground", "First", "Second", "Third", "Forth" };

	PropString pCode( 1, "A","Roofplane code" );
	PropString pRunMethod( 2, strMethods, "Export Method", 1 );
	PropString pFloorLevel( 3, strLevels, "Floor Level", 0 );
	
	showDialog();	
	
	PrEntity ssE("select a set of roof planes", ElementRoof());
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
		ElementRoof eRoofPlane = (ElementRoof)_Entity[i];

		if ( eRoofPlane.bIsValid() )
		{
			PLine polyline = eRoofPlane.plEnvelope();
			CoordSys cs = eRoofPlane.coordSys();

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

			strDXIOutput = strDXIOutput + "OBJECT\nSURFACE\nSTART\nEXTDATA\nVERSION\n5\n";
			strDXIOutput = strDXIOutput + "FLOORLEVEL\n" + nViewLevelIndex + "\n";
			strDXIOutput = strDXIOutput + "PLANETYPE\n" + "VOID\n";
			strDXIOutput = strDXIOutput + "CODE\nA\nA\n" + dA + "\nB\n" + dB + "\nC\n" + dC + "\n";
			strDXIOutput = strDXIOutput + "END\nEXTDATA\nSTART\nCOORD2\n";
		
			Point3d arPts[] = polyline.vertexPoints( TRUE );
			for ( int p = 0; p < arPts.length(); p++ )
			{
				strDXIOutput = strDXIOutput + "X\n" + arPts[p].X() + "\nY\n" + arPts[p].Y() + "\n";	
			}

			strDXIOutput = strDXIOutput + "END\nCOORD2\nEND\nOBJECT\n";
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
		strInAr.append( "PLANES" );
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
		strInAr.append( "PLANES" );
		strInAr.append( strDXIOutput );
  		String  strOutAr = callDotNetFunction1( strAssemblyPath, strType, strFunction, strInAr );
	}
	
	eraseInstance();
	return;
}















#End
#BeginThumbnail














#End
