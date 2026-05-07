#Version 8
#BeginDescription


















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
//if (_bOnInsert) {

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
   for ( int i = 0; i < _Entity.length(); i++ )
	{
		Beam eBeam = (Beam )_Entity[i];
		Body eBody = eBeam.realBody();
		Body eEnvelope = eBeam.envelopeBody();
	
		GenBeam egenbeam = (GenBeam)eBeam;

		Display dp(-1);
		dp.color(2); // yellow
				
		Plane pl( egenbeam.ptCen(), egenbeam.vecY() );
		PlaneProfile profSlice = eEnvelope.getSlice(pl);
		PLine rings[] =  profSlice.allRings();
		dp.draw( rings[0]);

		//Get the vector representing the beam.
		Point3d pts[] = rings[0].vertexPoints( false );

		// Now iterate around all the entities selecting any that have group name in the select group array.
		Entity arModelEnt[] = Group().collectEntities( TRUE, Wall(), _kModelSpace);

		//reportMessage( "model entities" + arModelEnt.length() );
		
		Body arBeamIsects[0];
		int arBeamIsectType[0];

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
					
					//reportMessage( " Type " + eSupgenbeam.name("type") );
					
					Body eSupBody = eSupBeam.realBody();
					Display dp(-1);
					dp.color(2); // yellow

					Plane pl2( eSupgenbeam.ptCen(), eSupgenbeam .vecY() );
					PlaneProfile profSlice = eSupBody.getSlice( pl2 );
					PLine rings[] =  profSlice.allRings();

					Point3d ptStart = eSupgenbeam.ptCen();
					//Point3d ptEnd = eSupgenbeam.ptCen() + eSupgenbeam.vecY()*(eSupgenbeam.dW()+2.0);
					Point3d ptEnd = eSupgenbeam.ptCen() + eSupgenbeam.vecY()*(eSupgenbeam.dW()+0.001);
					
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

	
		for ( int k = 0; k < arBeamIsects.length(); k++ )
		{
			Body bdIsect = arBeamIsects[k];
			dp.draw( bdIsect );

			PlaneProfile profSlice1 = bdIsect.getSlice( pl );
			PLine ring[] =  profSlice1.allRings();
			
			if ( ring.length() > 0 )
			{
				//dp.draw( ring[0] );

				egenbeam.vecX().setZ(0.0);
				egenbeam.vecZ().setX(0.0);
						
				Point3d ptExtremeX[] = bdIsect.extremeVertices( egenbeam.vecX() );
				Point3d ptExtremeZ[] = bdIsect.extremeVertices( egenbeam.vecZ() );

				for ( i = 0; i < ptExtremeX.length(); i++ )
				{
					ptExtremeX[i].setZ(0.0);
					pts[0].setZ(0.0);
					//reportMessage( "\n Points Pro X " + ( ptExtremeX[i] - pts[0] ).length() );
							
				}
				for ( i = 0; i < ptExtremeZ.length(); i++ )
				{
					//reportMessage( "\n Points Z " + ptExtremeZ[i] );
				}
			}
			
		}
	}
	
	//eraseInstance();
	//return;
//}



















#End
#BeginThumbnail


















#End
