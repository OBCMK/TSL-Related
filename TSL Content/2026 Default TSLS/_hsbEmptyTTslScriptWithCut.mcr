#Version 8
#BeginDescription

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"mm");

reportMessage("\n\n"+"scriptName: "+scriptName());

reportMessage("\n"+"bOnInsert: "+_bOnInsert);
reportMessage("\n"+"bOnRecalc: "+_bOnRecalc);
reportMessage("\n"+"bOnDbCreated: "+_bOnDbCreated);
reportMessage("\n"+"kExecuteKey: "+_kExecuteKey);


if (_bOnDbCreated) { // only executed during append to db
	
	Vector3d vecN = _ZU;
	Vector3d vecX = _XU;
	
	PLine pl(vecN );
	pl.addVertex(_Pt0);
	pl.addVertex(_Pt0+U(200)*vecX,1);
	pl.addVertex(_Pt0+U(400)*vecX,-1);
	
	Map map;
	map.setInt("int",3);
	map.setDouble("dbl",4,_kNoUnit);
	map.setDouble("len",U(5));
	map.setDouble("Area",U(5)*U(6),_kArea);
	map.setDouble("Vol",U(5)*U(6)*U(1), _kVolume);
	map.setString("key","value");
	map.setPoint3d("pt0",_Pt0);
	map.setVector3d("vecXY",_XU+_YU);
	map.setEntity("beam0",_Beam0);
	map.setPLine("poly",pl,_kAbsolute);
	
	_Map.setMap("submapR",map);
	_Map.setInt("intR",3);
	_Map.setDouble("lenR",U(5));
	_Map.setString("keyR","value");
	_Map.setPoint3d("pt0R",_Pt0);

}

Cut ct(_Pt0,_Z1);
_Beam0.addTool(ct,1);

#End
#BeginThumbnail

#End
