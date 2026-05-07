#Version 8
#BeginDescription
TSL used to create an Alpine type opening



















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

	String strOpeningTypes[] = { "Stairwell", "Skylight", "Dormer", "Chimney", "VoidArea", "LoadArea" };
	PropString pType( 1, strOpeningTypes,  T( "|Type|"), 0 );

	Unit(1,"mm");

	if ( _bOnInsert )
	{
		EntPLine pl = getEntPLine( T( "select polyline to create opening" ) );
		_Entity.append( pl );
		showDialog();
		
		return;
	}

	if ( _Entity.length() > 0 )
	{
		EntPLine epl = (EntPLine)_Entity[0];
		PLine pl = epl.getPLine();
		Point3d pnts[] = pl.vertexPoints(TRUE);
		Display disp(-1);

		if ( pnts.length() > 3 ) 
		{
			disp.color( 2 );
			disp.draw( pl );

			PLine lnLine1( pnts[0], pnts[2] );
			PLine lnLine2( pnts[1], pnts[3] );

			if ( pType != "LoadArea" )
			{
				disp.draw( lnLine1);
				disp.draw( lnLine2);
			}

			disp.textHeight( U(100) ); 
			disp.draw( pType,  lnLine1.ptMid(), _XU, _YU, 0 , 0 );
			
			Map myMap;
			myMap.setPLine( "poly", pl, _kAbsolute );
			
			_Map.setMap( "submap", myMap );
		}
	}


#End
#BeginThumbnail




















#End
