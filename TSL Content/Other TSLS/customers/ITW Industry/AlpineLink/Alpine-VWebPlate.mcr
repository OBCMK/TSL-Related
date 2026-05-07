#Version 8
#BeginDescription






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// Rev 1.0 - Initial Code for modelling Spacejoist V-Webs.

	int nLength = _Map.getInt( "Length" );

	if ( _bOnDbCreated )
	{
      _ThisInst.setColor( 8 );
	}

	if ( nLength > 0 )
	{
		Vector3d VecBY(_Map.getDouble("YV_X"),_Map.getDouble("YV_Y"),_Map.getDouble("YV_Z"));
		VecBY.normalize();

		String strLabel = _Map.getString( "Label" );
		double dPlateThickness = U( 2.0, "mm" );

		PropString strPlateLabel( 1, strLabel , T("|Web Type|") );

		strPlateLabel.setReadOnly( TRUE );
		
		VecBY = VecBY + ( U( 1.0 ) * VecBY );
		
		PLine plVWeb = _Map.getPoint3dPLine( "POINTS3D" );
		Body BdVWeb( plVWeb, VecBY, 0 );

		BdVWeb.vis( 3 );

		Display dp( -1 );

		dp.draw( BdVWeb );
	}


#End
#BeginThumbnail






#End
