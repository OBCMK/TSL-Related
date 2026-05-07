#Version 8
#BeginDescription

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

// basics and props

	U(1,"mm");

	// on insert
	if (_bOnInsert)
		{
		PrEntity ssE(T("Select a set of beams"), Beam());
  			if (ssE.go())
				_Beam = ssE.beamSet();
				//_Pt0 = getPoint(T("Select point"));
				_Map.setPoint3d("pt1", (getPoint("erster Punkt")));
				_Map.setPoint3d("pt2", (getPoint("zweiten Punkt")));
				_Map.setPoint3d("pt3", (getPoint("dritten Punkt")));
	 } // end of _bOnInsert
	
	
	// declare tsl props
	Beam arrBeamNew[0];
		
		Beam bm1;
		//Beam lstBeams[1];
		Point3d lstPoints[1];
		int i = 0;

		bm1 = _Beam[i];
									
		Point3d ptPick1,ptPick2,ptPick3;
		ptPick1 = _Map.getPoint3d("pt1");
		ptPick2 = _Map.getPoint3d("pt2");
		ptPick3 = _Map.getPoint3d("pt3");

		Point3d ptInt;
		ptInt = lstPoints[0] = Line(_Beam[i].ptCen(), _Beam[i].vecX()).closestPointTo(ptPick1);	
		_Pt0 = ptInt;
		
		Vector3d vecMpX, vecMpY, vecMpZ;
		vecMpX = bm1.vecX();
		vecMpY = bm1.vecY();
		vecMpZ = bm1.vecZ();
		
		// declare standards
		Vector3d vx,vy,vz;
		vx=_Beam[0].vecX();
		vy=_Beam[0].vecY();
		vz=_Beam[0].vecZ();
		
		vx.vis(_Pt0, 10);
		vy.vis(_Pt0, 2);
		vz.vis(_Pt0, 220);
		
		Vector3d vec1, vec2, vec3, vec4, vec5, vec6;
		
		ptPick1.vis(13);
		ptPick2.vis(144);
		ptPick3.vis(166);
		
		vec1 =	(ptPick2 - ptPick1);
		vec2 = (ptPick3 - ptPick2);
	
		vec1.normalize();
		vec2.normalize();
		vx.normalize();
		vy.normalize();
		vz.normalize();
		
		vec1.vis(ptPick1,200);
		
		double dbBreite, dbTiefe;
		dbTiefe = abs(2 * (vec1.dotProduct(ptPick1 - ptPick2)));
		dbBreite = abs(vec2.dotProduct(ptPick2 - ptPick3));
		
		Point3d ptSlot1,ptSlot2;
		ptSlot1 = ptPick1 - vy * dbBreite / 2;
		ptSlot2 = ptSlot1 - vx * 80;
						
		Slot sl1 (ptSlot1,vx,vy,_ZW, dbTiefe, dbBreite,_H0,0,0,0);
		Slot sl2 (ptSlot2,vx,vy,vz, dbTiefe, dbBreite,_H0,0,0,0);

		_Beam[0].addTool(sl1);
		_Beam[0].addTool(sl2);
		
	


#End
#BeginThumbnail

#End
