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
// Rev 1.1 - Initial Coding.


	int nLength = _Map.getInt("Length");

	if ( _bOnDbCreated )
	{
      _ThisInst.setColor( 8 );
	}

	if ( nLength > 0 )
	{
		Display dp( -1 );
	
		Vector3d VecBX(_Map.getDouble("XV_X"),_Map.getDouble("XV_Y"),_Map.getDouble("XV_Z"));
		Vector3d VecBY(_Map.getDouble("YV_X"),_Map.getDouble("YV_Y"),_Map.getDouble("YV_Z"));
		Vector3d VecBZ(_Map.getDouble("ZV_X"),_Map.getDouble("ZV_Y"),_Map.getDouble("ZV_Z"));

		int nDepth = _Map.getInt("Width");
		String strGauge = _Map.getString("Gauge");
		String strLabel = _Map.getString("Label");

		if ( nLength > 0 )
		{
			double dPlateThickness = U(2.0,"mm");

			PropString strPlateGauge( 1, strGauge, T( "|Plate Gauge|") );
			PropString strPlateLabel( 2, strLabel, T( "|Plate Label|") );
			PropInt nPlateLength( 3, nLength, T("|Plate Length|") );
			PropInt nPlateHeight( 4, nDepth, T("|Plate Height|") );

			nPlateLength.setReadOnly( TRUE );
			nPlateHeight.setReadOnly( TRUE );
			strPlateGauge.setReadOnly( TRUE );
			strPlateLabel.setReadOnly( TRUE );

			VecBX.normalize();
			VecBY.normalize();
			VecBZ.normalize();

			Body BdPlate( _Pt0, VecBX, VecBY, VecBZ, (double)nLength ,dPlateThickness, (double)nDepth  );

			BdPlate.vis(3);

			dp.draw(BdPlate);
		}
	}









#End
#BeginThumbnail









#End
