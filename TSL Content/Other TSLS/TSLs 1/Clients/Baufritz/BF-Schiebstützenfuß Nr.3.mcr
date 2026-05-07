#Version 8
#BeginDescription
Version 1.3   th@hsbCAD.de   19.08.2008
   - erzeugt den Schiebestützenfuß Nr. 3

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	PropDouble dHeight(1, U(100),T("Height"));
	PropDouble dOffsetX(2, U(0),T("|Offset X|"));
	PropDouble dOffsetY(3, U(0),T("|Offset Y|"));	
	String sArRelief[] = {T("|not rounded|"),T("|rounded|"),T("|relief|"),T("|rounded with small diameter|"),T("|relief with small diameter|"),T("|rounded|"),T("|relief|") + " " + "K1"};
	int nArRelief[] ={_kNotRound, _kRound, _kRelief, _kRoundSmall,_kReliefSmall,_kRounded,_kNotRound };
	PropString sRelief(1, sArRelief, T("|Tooling|"));		
	PropDouble dSnap(0, U(5),T("IntelliSelect"));
	dSnap.setDescription("Beschreibt den Bereich in welchem eine mögliche T-Verbindung liegen muss.");			
			
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));	

	//Hier beginnt die Definition der Verbindungsmittel  // start of hardware definition
	// um einen Eintrag zu ergänzen, in ALLEN Listen den gewünschten Eintrag ergänzen
	String sHWType[] = { T("|Screw|")};//Typ
	String sHWDesc[] = { "Spax 8x100"};//Beschreibung 
	String sHWModel[] = { "Spax"};//Model
	String sHWMaterial[] = { "silber"};//Material
	String sHWNotes[] = { "Werk"};//Notizen
	double dHWLength[] = { U(100)};//Länge
	double dHWDiam[] = { U(8)};//Durchmesser
	
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		PrEntity ssE(T("|Select beams|"), Beam());
		Beam bm[0];
		if (ssE.go()) {
			bm= ssE.beamSet();
			reportMessage (bm.length() + " " + T("beams selected"));
		}	
		
		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XW;
		Vector3d vUcsY = _YW;
		Beam lstBeams[2];			// T-connection will be always made with 2 beams
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		// remove comments and add properties with correct enumeration
		//lstPoints.append(ptYourPoint);
		lstPropInt.append(nColor );
		
		lstPropDouble.append(dSnap);
		lstPropDouble.append(dHeight);		
		lstPropDouble.append(dOffsetX);
		lstPropDouble.append(dOffsetY);
				
		lstPropString.append(sDimStyle);
		lstPropString.append(sRelief);
					
		for (int i = 0; i < bm.length(); i++)
		{
			Beam bmFemale[0];
			//T connection
			int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
			double dRange = dSnap;		//ExtendDistanceAllowed
			
			// query all possible t-connections
			bmFemale = bm[i].filterBeamsTConnection(bm,dRange,bOverWriteExisting);
	
			//for each beam that makes contact, insert the local instance of this tsl
			lstBeams[0] = bm[i];
			for (int j = 0; j < bmFemale.length();j++)
			{
				lstBeams[1] = bmFemale[j];	
				// create new instance	
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString ); 		
			}// next j	
		}// next i
		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________
	
// start code here
	dSnap.setReadOnly(TRUE);
	int nRelief = nArRelief[sArRelief.find(sRelief)];
		
// Vectors
	Vector3d  vx, vy, vz;
	vx = _X1;
	vz = _Z1;
	vy = vz.crossProduct(vx);
	vz.vis(_Pt0,2);
	
// Beams
	Beam bm0,bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];	
	
// ref point 
	Point3d ptRef = _Pt0 - vz*dHeight;
	ptRef.transformBy(vx * dOffsetX+ vy * dOffsetY);
		
// Cut
	Cut ct(ptRef,vz);
	bm0.addTool(ct,1);
	
// drill post
	Drill drPost(ptRef-vx*U(20)+vz*U(10),ptRef-vx*U(20)-vz*U(2), U(20));
	drPost.transformBy(-vz*U(7));	
	drPost.cuttingBody().vis(2);	
	bm0.addTool(drPost);	
	
// relief for K1
	if (sRelief == sArRelief[6])
	{
		Drill drRelief(ptRef,ptRef-vz*U(7), U(20));
		drRelief.transformBy(-vx*U(37)-vy*U(37));	
		bm0.addTool(drRelief);		
		drRelief.transformBy(vx*U(74));	
		bm0.addTool(drRelief);			
		drRelief.transformBy(vy*U(74));	
		bm0.addTool(drRelief);	
		drRelief.transformBy(-vx*U(74));	
		bm0.addTool(drRelief);					
	}


// drill plate
	Drill drPlate(ptRef+vz*dHeight,ptRef+vz*(dHeight+U(2)), U(20));
	bm1.addTool(drPlate);	

// House
	if (1)
	{
		House hs(ptRef, vx, vy, -vz, U(100),U(100), U(7), 0,0,1);
		hs.setEndType(_kFemaleEnd);
		hs.setRoundType(nRelief);
		bm0.addTool(hs);
	}
	
	
// Body 
	Body bd(ptRef+vz*dHeight, ptRef,U(20));
	bd.addPart(Body(ptRef+vz*dHeight,vx,vy,vz,U(100),U(100),U(8),0,0,-1));	
	bd.addPart(Body(ptRef,ptRef+vz*U(8),U(39)));	
	bd.addPart(Body(ptRef,vx,vy,vz,U(100),U(100),U(8),0,0,-1));
	Body bd1(ptRef+vz*U(20),vx,vy,vz,U(20),U(100),U(6),0,0,-1);
	bd1.transformBy(vx*U(40));
	bd.addPart(bd1);
	bd1.transformBy(-vx*U(80));
	bd.addPart(bd1);
	Body bd2(ptRef,vx,vy,vz,U(6),U(100),U(20),0,0,1);
	bd2.transformBy(vx*U(47));
	bd.addPart(bd2);
	bd2.transformBy(-vx*U(94));
	bd.addPart(bd2);	
				
// Display
	Display dp(nColor);
	dp.draw(bd);	
	
// compare		
	setCompareKey(scriptName() + String (dHeight));
	model("Schiebestüzenfuß Nr.3");//Artikelnummer
	//dxaout("HSBDESC2","Schiebestüzenfuß");//Bezeichnung
	material("Stahl, verzinkt");		
	
// hardware
	for (int i=0; i< sHWType.length();i++)
		Hardware(sHWType[i], sHWDesc[i], sHWModel[i], dHWLength[i], dHWDiam[i], 1, sHWMaterial[i], sHWNotes[i]);		
			

#End
#BeginThumbnail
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
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
A%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!__9
`


#End
