#Version 8
#BeginDescription
TSL to check Roof Planes from a DXI imported from Alpine's View Truss software match the Roof Planes within hsbCAD.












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
// Rev 1.0 - Intial Coding.

U(1,"mm");

if(_bOnInsert) 
{
	
	String strMethods[] = {"Import Planes from View directly", "Import Planes From DXI file only"};
	String strYesNo[] = {"Yes", "No" };

	PropString pCode( 1, "A","Roofplane code" );
	PropString pRunMethod( 2, strMethods, "Export Method", 1 );
	
	int nMetric = ( U(1) == 1.0 );
		
	showDialog();
	
	String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\HSBExport.dll";
   String strType = "hsbExport.hsbTSLExport";
 	String strInAr[0];
	String strOutAr[0];
	String strFunction;
	strInAr.append( "PLANES" );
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

	if ( strOutAr.length() > 0 )
	{
		mp.setDxContent( strOutAr[0], nMetric );
	}

	double dEps = U(0.001); // tol
	int nPlanesAdjusted = 0; 

	for ( int i = 0; i < mp.length(); i++ )
	{
		String strKey = mp.keyAt(i);

		if ( !mp.hasMap(i) )
		{
			// entry in map is not a submap
			reportNotice( "\n"+i+" not a Map: "+strKey);  
			continue;
		} 

		if ( strKey == "SURFACE" ) 
		{
			Map mpSub = mp.getMap(i);
			Point3d pnts[] = mpSub.getPoint3dXYArray( "" ); 

			Point3d ptAverageNew ;		
			ptAverageNew.setToAverage( pnts );
	
			Map mpExt = mpSub.getMap( "EXTDATA" );
		
			double dANew = mpExt.getString( "A" ).atof();
			double dBNew = mpExt.getString( "B" ).atof();
			double dCNew = mpExt.getString( "C" ).atof();
			ptAverageNew.setZ(dANew*ptAverageNew.X()+dBNew*ptAverageNew.Y()+dCNew);

			//reportNotice( " Plane Codes " + " A " + dANew + " B " + dBNew + " C " + dCNew + "\n" );
	
			Entity arModelEnt[] = Group().collectEntities( TRUE, ERoofPlane(), _kModelSpace );

			for ( int e = 0; e < arModelEnt.length(); e++ )
			{
				ERoofPlane eRoofPlane = (ERoofPlane)arModelEnt[e];
				if ( eRoofPlane.bIsValid() )
				{
					if ( eRoofPlane.code() == pCode )
					{
						Vector3d vecNRoof = eRoofPlane.coordSys().vecZ();
						if (vecNRoof.isPerpendicularTo(_ZW))
							continue;
							
						double dAExist = -vecNRoof.X()/vecNRoof.Z();
						double dBExist = -vecNRoof.Y()/vecNRoof.Z();
						
        				PLine plRoof = eRoofPlane.plEnvelope();
				   	Point3d pntsExisting[] = plRoof.vertexPoints( TRUE );
						Point3d ptAverageExist ;		
						ptAverageExist.setToAverage( pntsExisting);
			
						int bAreEqual = ( abs( dAExist-dANew ) < dEps ) && ( abs( dBExist-dBNew ) < dEps );
						if ( !bAreEqual )
							continue;


						Vector3d vecMove = ptAverageNew - ptAverageExist;

						//if (!vecMove.isParallelTo(_ZW))
						//	continue;

						if (vecMove.length()<dEps)
							break;
							

						reportNotice( " Plane adjustment needed of " + vecMove.dotProduct(_ZW)+ " units\n" );

						nPlanesAdjusted = 1; 

						eRoofPlane.transformBy(vecMove);
	
						
						//reportNotice( "ptAverageNew  !\n" + i + ptAverageNew );
						//reportNotice( "ptAverageExisting  !\n" + i + ptAverageExisting );

						//reportNotice( " Plane Codes exist " + " A " + dAExist + " B " + dBExist  + "\n" );
						//reportNotice( " 1 " + -dAExist * ptAverageExist.X() + "\n" );
							//reportNotice( " 2 " + dBExist * ptAverageExist.Y()+ "\n" );
						
					}
				}
			}

		
			//reportNotice( "\n" + pnts);
		}
	}
	
	if ( !nPlanesAdjusted )
	{
		reportNotice( " Plane adjustment not required\n" );
	}
	
}

eraseInstance();

return;











#End
#BeginThumbnail













#End
