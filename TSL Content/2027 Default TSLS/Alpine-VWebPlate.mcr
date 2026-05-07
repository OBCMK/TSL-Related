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
#MinorVersion 1
#KeyWords 
#BeginContents
// Rev 1.0 - Initial Code for modelling Spacejoist V-Webs.

	if ( _bOnDbCreated )
	{
      _ThisInst.setColor( 8 );
	}

	Vector3d VecBZ (_Map.getDouble("YV_X"),_Map.getDouble("YV_Y"),_Map.getDouble("YV_Z"));
	VecBZ .normalize();
	double vecZOffset= 0.0;

	// If no vectors definded in map then we are using the new modelmap. Vector are in the coord sys.
	if ( _Map.getDouble("YV_X") == 0.0 &&_Map.getDouble("YV_Y") == 0.0 && _Map.getDouble("YV_Z") == 0.0 )
	{
		CoordSys coord = _ThisInst.coordSys();
		VecBZ = coord.vecZ();
		vecZOffset= _Map.getDouble("vecZOffset") / 2.0;
	}

	String strLabel = _Map.getString( "Label" );
	double dPlateThickness = U( 2.0, "mm" );

	PropString strPlateLabel( 1, strLabel , T("|Web Type|") );

	strPlateLabel.setReadOnly( TRUE );
	
	VecBZ = VecBZ + ( U( 1.0 ) * VecBZ );
	
	PLine plVWeb = _Map.getPoint3dPLine( "POINTS3D" );
	Display dp( -1 );

	if ( vecZOffset> 0.0 )
	{
		Body BdVWebLeft( plVWeb, VecBZ, 0 );
		BdVWebLeft.transformBy( vecZOffset* VecBZ );
		BdVWebLeft.vis( 3 );
		dp.draw( BdVWebLeft);

		Body BdVWebRight( plVWeb, VecBZ, 0 );
		BdVWebRight.transformBy( -vecZOffset* VecBZ );
		BdVWebRight.vis( 3 );
		dp.draw( BdVWebRight);
	}
	else
	{
		Body BdVWeb( plVWeb, VecBZ, 0 );
		BdVWeb.vis( 3 );
		dp.draw( BdVWeb );
	}


#End
#BeginThumbnail







#End
