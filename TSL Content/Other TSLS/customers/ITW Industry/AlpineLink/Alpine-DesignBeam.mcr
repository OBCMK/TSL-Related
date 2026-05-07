#Version 8
#BeginDescription
TSL to create an View Alpine beam and it's supports from the hsbCAD beam object. This can then be engineered in the View design program for analysis.























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnInsert)
{

	PrEntity ssE("select truss to view", Beam());
	
	if ( ssE.go() )
	{
		Entity ents[0];
		ents = ssE.set(); 

		for ( int i = 0; i < ents.length(); i++ )
		{
			Beam eBeam = (Beam )ents[i];

			if ( eBeam.bIsValid() )
			{
	  			_Entity.append( ents[i] );
			}
		}
	}  

	String arSelectedTrussLocations[0];

	// Build an array of groups.
   for ( int nEnts = 0; nEnts  < _Entity.length(); nEnts++ )
	{
		Beam eBeam = (Beam )_Entity[ nEnts ];
		Body eBody = eBeam.realBody();
		Body eBodyEnvelope = eBeam.envelopeBody();
	
		reportMessage( "\n Designing Beam " + ( nEnts + 1 ) );
	
		GenBeam egenbeam = (GenBeam)eBeam;

		Display dp(-1);
		dp.color(2); // yellow
		//dp.draw( eBody );
				
		Plane pl( egenbeam.ptCen(), egenbeam.vecY() );
		PlaneProfile profSlice = eBody.getSlice(pl);
		PlaneProfile profSliceEnvelope = eBodyEnvelope.getSlice(pl);
		
		PLine rings[] =  profSlice.allRings();
		PLine ringsEnvelope[] =  profSliceEnvelope.allRings();
		//dp.draw( rings[0]);

		//Get the vector representing the beam.
		Point3d pts[] = rings[0].vertexPoints( false );
		Point3d ptsenvelope[] = ringsEnvelope[0].vertexPoints( false );
		
		//dp.draw( rectifiedPoint );

   		//for ( int i = 0; i < pts.length(); i++ )
		//{
		//	reportMessage( "\n pts " + pts[i]);
		//}

//---------------------

		// Now iterate around all the entities selecting any that have group name in the select group array.
		Entity arModelEnt[] = Group().collectEntities( TRUE, Wall(), _kModelSpace);
		
		Body arBeamIsects[0];
		int arBeamIsectType[0];
		PLine plSupports[0];

		for ( int e = 0; e < arModelEnt.length(); e++ )
		{
			Wall eWall = (Wall)arModelEnt[e];
			
			if ( eWall.bIsValid() )
			{
				CoordSys cs = eWall.coordSys();

				ElementWallSF eWallSF = (ElementWallSF )arModelEnt[e];
				int nLoadBearing = eWallSF.loadBearing();

				if ( nLoadBearing )
				{
				   	Element elWall = (Element)eWall;
					ElementWall elElemetWall = (ElementWall)arModelEnt[e];
					elElemetWall.setWallRoofLine(1);
			
				   	PLine plOutline = elWall.plOutlineWall();
				   	Point3d pnts[] = plOutline.vertexPoints( TRUE );
					PLine plWallEdge();
					Vector3d vecWall( pnts[3] - pnts[0] );
					
					plWallEdge.addVertex( pnts[0] );
					plWallEdge.addVertex( pnts[1] );
					
					pnts[0].setZ( pnts[0].Z() + eWall.baseHeight() + 1.0  );
					pnts[1].setZ( pnts[1].Z() + eWall.baseHeight() + 1.0  );
					plWallEdge.addVertex( pnts[1] );
					plWallEdge.addVertex( pnts[0] );

					Body bdWall( plWallEdge, vecWall, 1 );
	
			   		if ( bdWall.hasIntersection( eBody ) )
			 		{
						Body bdExtracted = bdWall - eBody;
						Body bdIsect = bdWall - bdExtracted;

						arBeamIsects.append( bdIsect );
						arBeamIsectType.append( 1 );
   					}
				}
							
			}
		}
		
		Entity arModelEnt2[] = Group().collectEntities( TRUE, Beam(), _kModelSpace);

		for ( int e = 0; e < arModelEnt2.length(); e++ )
		{
			Beam eSupBeam = (Beam)arModelEnt2[e];
			GenBeam eSupgenbeam = (GenBeam)eSupBeam ;
	
			if ( eSupBeam.bIsValid() )
			{
				if ( eSupBeam.vecY().isParallelTo( eBeam.vecY() ) == 0 &&
						( eSupgenbeam.name("type") != "Stud" && 
						  eSupgenbeam.name("type") != "SF Top Plate") )
				{
					Body eSupBody = eSupBeam.realBody();
					Display dp(-1);
					dp.color(2); // yellow

					Plane pl2( eSupgenbeam.ptCen(), eSupgenbeam .vecY() );
					PlaneProfile profSlice = eSupBody.getSlice( pl2 );
					PLine rings[] =  profSlice.allRings();

					Point3d ptStart = eSupgenbeam.ptCen();
					Point3d ptEnd = eSupgenbeam.ptCen() + eSupgenbeam.vecY()*(eSupgenbeam.dW()+0.001);
					//Point3d ptEnd = eSupgenbeam.ptCen() + eSupgenbeam.vecY()*(eSupgenbeam.dW()+2.0);
					
					Body bdSupport( rings[0], ptStart - ptEnd  , 0 );
				
			   		if ( bdSupport.hasIntersection( eBody ) )
		 			{
						//dp.draw( rings[0]);
	
						Body bdExtracted = bdSupport- eBody;
						Body bdIsect = bdSupport - bdExtracted;

						arBeamIsects.append( bdIsect );
						arBeamIsectType.append( 0 );
					}
				}
			}					
		}

		Map mapBearings[0];
	
	
		for ( int k = 0; k < arBeamIsects.length(); k++ )
		{
			Body bdIsect = arBeamIsects[k];
			dp.draw( bdIsect );

			PlaneProfile profSlice1 = bdIsect.getSlice( pl );
			PLine ring[] =  profSlice1.allRings();
			
			if ( ring.length() > 0 )
			{
				Point3d ringPts[] = ring[0].vertexPoints( false );
	
				//dp.draw( ring[0] );

				egenbeam.vecX().setZ(0.0);
				egenbeam.vecZ().setX(0.0);
						
				Point3d ptExtremeX[] = bdIsect.extremeVertices( egenbeam.vecX() );
				Point3d ptExtremeZ[] = bdIsect.extremeVertices( egenbeam.vecZ() );

				if ( ptExtremeX.length() > 1 && ptExtremeZ.length() > 1  )
				{
					ptExtremeX[0].setZ(0.0);
					ptExtremeX[1].setZ(0.0);
					ptsenvelope[3].setZ(0.0);

					// Get the closest point to the beam start.
					double dSmallistDist = 99999.0;
					double dLargestDist = -99999.0;
					
		   			for ( int i = 0; i < ringPts.length(); i++ )
					{
						ringPts[i].setZ( 0.0 );
						double dist = ( ringPts[i] - ptsenvelope[3] ).length();
						
						if ( dist < dSmallistDist  )
						{
							dSmallistDist = dist;
						}
					}
		   			for ( int i = 0; i < ringPts.length(); i++ )
					{
						ringPts[i].setZ( 0.0 );
						double dist = ( ringPts[i] - ptsenvelope[3] ).length();

						if ( dist  > dLargestDist )
						{
							dLargestDist = dist;
						}
					}
					
					double lnTop = ptExtremeZ[0].Z();
					double lnBot = ptExtremeZ[1].Z();
					PLine plTemp;

					if ( lnTop <lnBot )
					{
						lnTop =  ptExtremeZ[1].Z();
						lnBot =  ptExtremeZ[0].Z();
					}

					plTemp.addVertex( Point3d( dSmallistDist , lnTop, lnTop) );
					plTemp.addVertex( Point3d( dLargestDist , lnTop, lnTop ) );
					plTemp.addVertex( Point3d( dSmallistDist , lnBot, lnBot ) );
					plTemp.addVertex( Point3d( dLargestDist , lnBot, lnBot ) );

				   	Point3d pnts[] = plTemp.vertexPoints( TRUE );

					Map mapBearing;
					
					mapBearing.setInt( "TYPE", arBeamIsectType[k] ); 
					mapBearing.setDouble( "OFFSETX", dSmallistDist  );
					mapBearing.setPLine(  "POINTS", plTemp );

					int bAdded = false;
					
					for ( int i = 0; i < mapBearings.length(); i++ )
					{
						if ( mapBearing.getDouble( "OFFSETX" ) < mapBearings[i].getDouble( "OFFSETX" ) )
						{
							mapBearings.insertAt( i, mapBearing ); 	
							bAdded = true;
							break;	
						}
					}

					if ( !bAdded )
					{
						mapBearings.append( mapBearing ); 	
					}
					
					plSupports.append( plTemp );
					
				}
			}
			
		}

		ptsenvelope = ringsEnvelope[0].vertexPoints( false );

		//-----------------------------------------
		// BC Profile...
	
		PLine plBCFinal;
	
		Point3d ptBCLeft = ptsenvelope[3];
		Point3d ptBCRight = ptsenvelope[2];

		ptBCLeft.setZ( 0.0 );
		ptBCRight.setZ( 0.0 );
	
		Point3d dif = ptBCLeft - ptBCRight;

		ptBCLeft.setX( 0.0 );
		ptBCLeft.setY( ptsenvelope[3].Z() );
		ptBCLeft.setZ( ptsenvelope[3].Z() );

		ptBCRight.setX( dif.length() );
		ptBCRight.setY( ptsenvelope[2].Z() );
		ptBCRight.setZ( ptsenvelope[2].Z() );

		plBCFinal.addVertex( ptBCLeft );
		plBCFinal.addVertex( ptBCRight );
	
		double dPitch = atan( ( ptBCRight.Y() - ptBCLeft.Y() ) / ( ptBCRight.X() - ptBCLeft.X() ) );
		double dHeelHeight = egenbeam.dH() / cos( dPitch );

		//-----------------------------------------
		// TC Profile...
		
		PLine plTCFinal;

		double dOffset = egenbeam.dH() * tan( dPitch );

		ptsenvelope[0] = ptsenvelope[0] + egenbeam.vecX()*dOffset;

		Point3d ptTCLeft = ptsenvelope[0];
		Point3d ptTCRight = ptsenvelope[1];

		ptTCLeft.setZ( 0.0 );
		ptTCRight.setZ( 0.0 );
	
		dif = ptTCLeft - ptTCRight;

		ptTCLeft.setX( 0.0 );
		ptTCLeft.setY( ptsenvelope[0].Z() );
		ptTCLeft.setZ( ptsenvelope[0].Z() );

		ptTCRight.setX( dif.length() );
		ptTCRight.setY( ptsenvelope[1].Z() );
		ptTCRight.setZ( ptsenvelope[1].Z() );

		plTCFinal.addVertex( ptTCLeft );
		plTCFinal.addVertex( ptTCRight );
	
		
		String strAssemblyPath = _kPathHsbInstall + "\\AlpineLink\\HSBExport.dll";
		String strType = "hsbExport.hsbTSLExport";
	
		//Now test the model map.
		String	strFunction = "WriteTrussFileToTempFolder";
	
		Map mapIn;

		String strhsbBeamType = egenbeam .name("type");
		String strViewTrussType = "RAFTER";

		if ( strhsbBeamType == "Rafter" || strhsbBeamType == "Ridge" )
		{
			strViewTrussType = "RAFTER";
		}
		else if ( strhsbBeamType == "Middle Plate" )
		{
			strViewTrussType = "PURLIN";
		}
		else if ( strhsbBeamType == "Beam" )
		{
			strViewTrussType = "CEILJST";
		}
		else if ( strhsbBeamType == "Floor Beam" )
		{
			strViewTrussType = "FLOORJST";
		}

		mapIn.setString( "FILETYPE", "TRUSS" );
		mapIn.setString( "LOADCASE", "Standard" );
		mapIn.setString( "TRUSSTYPE", strViewTrussType );
		mapIn.setDouble( "HEELHEIGHT", dHeelHeight  );
		mapIn.setDouble( "WIDTH", egenbeam.dW() );
		mapIn.setDouble( "DEPTH", egenbeam.dH() );
		mapIn.setDouble( "SPAN", ptTCRight.X() );
		mapIn.setPLine( "TOPPROFILE", plTCFinal );
		mapIn.setPLine( "BOTPROFILE", plBCFinal );

		Map mapBearingCollection;
		mapBearingCollection.setInt( "NUMBEARINGS", mapBearings.length() );
		
		for ( int i = 0; i < mapBearings.length(); i++ )
		{
			mapBearingCollection.setMap( i, mapBearings[i] );
		}

		mapIn.setMap( "BEARINGS", mapBearingCollection);

		Map mapReturn = callDotNetFunction2( strAssemblyPath, strType, strFunction , mapIn);
		
		
		// Now Run the View DF import and design.
		Map mapTwo;
  		strFunction = "RunTrussImportAndDesign";
		mapTwo.setString( "FILETYPE", "TRUSS" );
		mapTwo.setInt( "SHOWVIEW", 1 );
		Map mapRet = callDotNetFunction2( strAssemblyPath, strType, strFunction , mapTwo);
	}


	eraseInstance();
	return;
}

























#End
#BeginThumbnail
























#End
