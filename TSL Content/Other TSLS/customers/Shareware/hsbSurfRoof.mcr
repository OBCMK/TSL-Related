#Version 8
#BeginDescription
Version 1.0   th@hsbCAD.de   19.05.2009


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a rafter distribution on a surface object (REGELOB)
/// </summary>

/// <insert Lang=en>
/// Select a REGELOB and give approximate direction
/// </insert>

/// <remark Lang=en>
/// Requires a surfcae mesh with an even amount of vertices
/// </remark>

/// <remark Lang=en>
/// Demo pupose only
/// </remark>

// basics and props
	U(1,"mm");

	PropDouble dDistr(0,U(650), T("|Distribution|"));
	PropDouble dWidth(1,U(80), T("|Width|"));
	PropDouble dHeight(2,U(200), T("|Height|"));
	PropString sMat(1,T("|Pine|"), T("|Material|"));
	String sArMode[]= {T("|use Object|"),T("|use Distribution Value|"), T("|Helix|")};
	PropString sMode(0,sArMode, T("|Distribution|"));

	if (_bOnInsert)
	{
		_Entity.append(getEntity());
		_Pt0 = getPoint();
		Point3d pt2 = getPoint(T("|Pick a point in the approximate distribution direction|"));
		Vector3d vxDistr = pt2-_Pt0; vxDistr.normalize();
		_Map.setVector3d("vxDistr",vxDistr );
		showDialog();
		return;	
		
	}

// ints
	int nMode = sArMode.find(sMode);

	
	Point3d ptG[] = _Entity[0].gripPoints();
	Point3d ptBot[0], ptTop[0];

// order to z
	ptG = Line(_Pt0, _ZW).orderPoints(ptG);
	
// take half of it as bottom points, the other half we assume it's the top
	for (int i=0;i<ptG.length();i++)
	{
		if (i<ptG.length()/2)
			ptBot.append(ptG[i]);
		else
			ptTop.append(ptG[i]);					
	}
		
// order to distribution vec
	Vector3d vxDistr = _Map.getVector3d("vxDistr");
	
	ptBot= Line(_Pt0, vxDistr ).orderPoints(ptBot);	
	ptTop= Line(_Pt0, vxDistr ).orderPoints(ptTop);		

// value mode
	if (nMode==1 && ptBot.length()>1 && ptTop.length()>1)
	{
			ptBot.swap(1, ptBot.length()-1);
			ptTop.swap(1, ptTop.length()-1);		
			ptBot.setLength(2);
			ptTop.setLength(2);
			
			// calc qty 
			Vector3d vxD = ptTop[1]-ptTop[0];
			double d = vxD.length();
			vxD.normalize();
			
			int n = (d-2*dWidth)/dDistr-1;	
			
			double dNewDist = d/n;
			for (int i=0;i<n;i++)	
				ptTop.append(ptTop[0]+(vxD*i*dNewDist));	
			ptTop= Line(_Pt0, vxDistr ).orderPoints(ptTop);		

			vxD = ptBot[1]-ptBot[0];
			d = vxD.length();
			vxD.normalize();
			dNewDist = d/n;
			for (int i=0;i<n;i++)	
				ptBot.append(ptBot[0]+vxD*i*dNewDist);	
			ptBot= Line(_Pt0, vxDistr ).orderPoints(ptBot);
	}


	if(nMode<2)
	{
		for (int i=0;i<ptBot.length();i++)
			ptBot[i].vis(3);
		for (int i=0;i<ptTop.length();i++)
			ptTop[i].vis(1);
			
			
	// add beams
		for (int i=0;i<ptBot.length();i++)	
		{
			if (i<ptTop.length())
			{
				double dX, dY = dWidth, dZ=dHeight;
				Vector3d 	vx,vy,vz,vyN;
				vx = ptTop[i]-ptBot[i];
				dX=vx.length();
				vx.normalize();
				vyN = vx.crossProduct(_ZW).crossProduct(-_ZW);
				
				vy = vx.crossProduct(-vyN);
				vy.normalize();
				vy.vis(_Pt0,1);
				
				vz = vx.crossProduct(-vy);
				vz.normalize();
				vz.vis(_Pt0,150);
				
				// flag first and last
				int nY = 0;
				if (i==0) nY=1;
				else if(i==ptBot.length()-1) nY=-1;
				
				Beam bm;
				bm.dbCreate((ptBot[i]+ptTop[i])/2, vx, vy, vz, dX, dY, dZ, 0, nY,-1);
				bm.addToolStatic(Cut(ptTop[i],vyN),1);
				bm.setMaterial(sMat);
				bm.setColor(20);
			}	
			
		}
	}
	
	else
	{
		for (int i=0;i<ptG.length();i++)
		{
			ptG[i].vis(1);
			ptG[i+1].vis(2);


			double dX, dY = dWidth, dZ=dHeight;
			Vector3d 	vx,vy,vz,vyN;
			vx = ptG[i]-ptG[i+1];
			vyN = vx.crossProduct(_ZW).crossProduct(-_ZW);
			
			vy = vx.crossProduct(-vyN);
			vy.normalize();
			vy.vis(_Pt0,1);
			
			vz = vx.crossProduct(-vy);
			vz.normalize();
			vz.vis(_Pt0,150);			
			
			
			dX=vx.length();
			vx.normalize();			
			Beam bm;
			bm.dbCreate((ptG[i]+ptG[i+1])/2, vx, vy, vz, dX, dY, dZ, 0, 0,1);
			//bm.addToolStatic(Cut(ptTop[i],vyN),1);
			bm.setMaterial(sMat);
			bm.setColor(20);	
			i++;			
		}	
	}
	eraseInstance();
	
	
	
	
	
			
#End
#BeginThumbnail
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
7!1110`4444`%%%%`!1110`4444`?_]E1
`

#End
