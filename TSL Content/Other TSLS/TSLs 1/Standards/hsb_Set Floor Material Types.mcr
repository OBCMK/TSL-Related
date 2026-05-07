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
#MinorVersion 1
#KeyWords 
#BeginContents

		String J = T("Joist");
		String GU = T("Edgebinder");
		String X = T("Full Depth Dwang");
		String GLU = T("Beam");
		String Y = T("I Full Depth Dwang");
		String B = T("Floor/Ceiling  Dwang");
		String P = T("Parition Dwang");
		String V = T("Void Web Filler");
		String S = T("Web Stiffener");
		String E = T("Edgepacker");
		String K = T("Kerto-S LVL Beam");
		String W = T("Ply Support");
		String R = T("Bridle");

		String Types[] = {J,GU,X,GLU,Y,B,P,V,S,E,K,W,R};
		PropString beamtypes(0,Types,"Select Floor Beam Type");

		PropString Grade	(1,T(" "),T("Set Grade "));
		PropString Mat	(2,T(" "),T("Set Material"));
		PropString Info	(3,T(" "),T("Set Information"));

		if (_bOnInsert) {
			showDialog();
			PrEntity ssE("select a set of beams",Beam());
			if (!ssE.go()) { // the user did cancel
				eraseInstance();
				return;
			}

			Beam arBeams[] = ssE.beamSet();
			for (int b=0; b<arBeams.length(); b++) { // loop over all beams selected
				Beam bmSource = arBeams[b]; // do this for each beam of the array

			if (beamtypes==J)		{	bmSource.setColor(32); 	bmSource.setHsbId(4101);		bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Joist");									bmSource.setInformation(Info);	}	
			if (beamtypes==GU)	{	bmSource.setColor(1); 	bmSource.setHsbId(41147);		bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Edgebinder");								bmSource.setInformation(Info);	}
			if (beamtypes==X)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000002);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Full Depth Dwang");		 bmSource.setSubLabel("Blocking");	bmSource.setInformation(Info);	}
			if (beamtypes==GLU)	{	bmSource.setColor(6); 	bmSource.setHsbId(9000006);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Beam");									bmSource.setInformation(Info);	}
			if (beamtypes==B)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000003);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Floor/Ceiling Dwang");		bmSource.setSubLabel("Blocking");	bmSource.setInformation(Info);	}
			if (beamtypes==P)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000001);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Partition Dwang");		bmSource.setSubLabel("Blocking");	bmSource.setInformation(Info);	}
			if (beamtypes==Y)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000004);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("I Full Depth Dwang");		bmSource.setSubLabel("Blocking");	bmSource.setInformation(Info);	}
			if (beamtypes==V)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000005);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Void Web Filler");							bmSource.setInformation(Info);	}
			if (beamtypes==S)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000009);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Web Stiffener");								bmSource.setInformation(Info);	}
			if (beamtypes==E)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000007);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Edgepacker" );								bmSource.setInformation(Info);	}
			if (beamtypes==K)		{	bmSource.setColor(40); 	bmSource.setHsbId(9000008);	bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Kerto-S LVL Beam" );							bmSource.setInformation(Info);	}
			if (beamtypes==W)	{	bmSource.setColor(6); 										bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Ply Support");								bmSource.setInformation(Info);	}
			if (beamtypes==R)		{	bmSource.setColor(6); 										bmSource.setGrade(Grade);		bmSource.setMaterial(Mat);		bmSource.setName("Bridle");									bmSource.setInformation(Info);	}
			}


	eraseInstance();
	return;
}




















#End
#BeginThumbnail

















#End
