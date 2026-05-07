#Version 7
#BeginDescription
Version 1.2   13.02.2008   th@hsbCAD.de
   - Teilungspunkte, die nicht auf der Wandgrundrißlinie gewählt werden
     führen nicht mehr zu Fehlern
Version 1.1   13.02.2008   th@hsbCAD.de
   - Verschneidung gegen Dachflächen ergänzt
Version 1.0   12.02.2008   th@hsbCAD.de
   - teilt ein Wandelement mit einem Abstand an einem beliebigen Punkt
   - ist das Teilungsmaß größer als eines der geteilten Wände kann es zu
      unerwarteten Ergebnissen kommen

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	PropDouble dGap(0, 0, T("|Gap|"));
	
	
// on insert
	if (_bOnInsert)
	{
		showDialogOnce();	
		Wall walls[0];
		walls.append(getWall());	
		_Pt0 = getPoint(T("|Split point|"));

		if (walls.length() >0)
		{
			walls.append(walls[0].dbSplit(_Pt0));
		}
		else
			eraseInstance();
			
	// declare standards	
		Vector3d vx,vy,vz;
		vx = walls[0].coordSys().vecX();
		vy = walls[0].coordSys().vecY();
		vz = walls[0].coordSys().vecZ();	
	
	// realign _Pt0 to baseline of wall
		_Pt0 = _Pt0 - vz*vz.dotProduct(_Pt0-walls[0].ptStart())- vy*vy.dotProduct(_Pt0-walls[0].ptStart());

		for (int i = 0; i < walls.length();i++)
		{
			Point3d ptStartEnd[0];
			ptStartEnd.append(walls[i].ptStart());
			ptStartEnd.append(walls[i].ptEnd());		
			
			double dDist0, dDist1;
			dDist0 = abs(vx.dotProduct(_Pt0-ptStartEnd[0]));
			dDist1 = abs(vx.dotProduct(_Pt0-ptStartEnd[1]));
			
		
			Point3d ptMid;
			ptMid.setToAverage(ptStartEnd);
			
			Vector3d  vxOff = ptMid-_Pt0;			
			vxOff.normalize();
			vxOff.vis(ptMid,i);	
				
			if (dDist0>dDist1)
				ptStartEnd[1].transformBy(vxOff*dGap/2);
			else
				ptStartEnd[0].transformBy(vxOff*dGap/2);	

			walls[i].setStartEnd(ptStartEnd[0],ptStartEnd[1]);
			
			// set roofline
			Entity ent = walls[i];
			ElementWall el = (ElementWall)ent;
			el.setWallRoofLine(true);
		}		
		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________





#End
#BeginThumbnail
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
5'S[:D2((*4$U`````$E%3D2N0F""
`

#End
