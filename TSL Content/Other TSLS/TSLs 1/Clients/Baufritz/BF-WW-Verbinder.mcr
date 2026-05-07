#Version 8
#BeginDescription
/// Version 1.1   th@hsbCAD.de   02.02.2009
///    - Eigenschaft Fuge für Zapfen ergänzt. Negative Werte vergrößern den Zapfen.


#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen WW-Verbinder
/// </summary>

/// <insert Lang=de>
/// Wählen Sie eine Stütze und eine Pfette.
/// </insert>

/// <remark>
/// Baufritz design copyright applies
/// </remark>

/// <version  value=”1.1” date=”02february09”></version>

/// History
/// Version 1.1   th@hsbCAD.de   02.02.2009
///    - Eigenschaft Fuge für Zapfen ergänzt. Negative Werte vergrößern den Zapfen.
/// Version 1.0   th@hsbCAD.de   21.01.2009
/// initial
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	
	PropDouble dOffsetX(2, U(0),T("|Offset X|"));
	PropDouble dOffsetY(3, U(0),T("|Offset Y|"));	
	PropDouble dDepthDrillPost(4, U(30),T("|Post|") +" "+ T("|Depth|")+" " +T("|Drill|"));
	PropDouble dDiamDrillPost(5, U(20),"   "+ T("|Diameter|")+" " +T("|Drill|"));
	PropDouble dWidthTenonPost(6, U(60),T("|Tenon|") + " " + T("|Width|") + "/" + T("|Height|"));	
	PropDouble dLength(1, U(10),"   "+ T("|Length|"));
	PropDouble dGapTenon(16, -U(1),"   "+ T("|Gap|"));
		
	PropDouble dDepthDrillPlate1(7, U(30),T("|Plate|") +" "+ T("|Depth|")+" " +T("|Drill|") + " 1");
	PropDouble dDepthDrillPlate2(8, U(35),"   "+ T("|Depth|")+" " +T("|Drill|") + " 2");
	PropDouble dDiamDrillPlate2(9, U(35),"   "+ T("|Diameter|")+" " +T("|Drill|") + " 2");
	PropDouble dDepthDrillPlate3(10, U(70),"   "+ T("|Depth|")+" " +T("|Drill|") + " 3");
	PropDouble dDiamDrillPlate3(11, U(20),"   "+ T("|Diameter|")+" " +T("|Drill|") + " 3");

	PropDouble dDepthWasher(12, U(4),T("|Washer|")+" " +T("|Thickness|"));
	PropDouble dDiamWasher(13, U(60),"   "+ T("|Diameter|"));
	PropDouble dLengthScrew(14, U(50),T("|Screw|") + " " + T("|Length|"));
	PropDouble dDiamScrew(15, U(12),"   "+ T("|Diameter|")+" " );	
	
	String sArRelief[] = {T("|not rounded|"),T("|rounded|"),T("|relief|"),T("|rounded with small diameter|"),T("|relief with small diameter|"),T("|rounded|")};
	int nArRelief[] ={_kNotRound, _kRound, _kRelief, _kRoundSmall,_kReliefSmall,_kRounded};
	PropString sRelief(1, sArRelief, T("|Tooling|"));		
	PropDouble dSnap(0, U(5),T("IntelliSelect"));
	dSnap.setDescription("Beschreibt den Bereich in welchem eine mögliche T-Verbindung liegen muss.");			

	PropString sShowPlan(2, sArNY, T("Show plan view information"));			
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,252,T("|Color|"));	

	//Hier beginnt die Definition der Verbindungsmittel  // start of hardware definition
	// um einen Eintrag zu ergänzen, in ALLEN Listen den gewünschten Eintrag ergänzen
	String sHWType[] = { T("|Screw|")};//Typ
	String sHWDesc[] = { "Spax 6x70"};//Beschreibung 
	String sHWModel[] = { "Spax"};//Model
	String sHWMaterial[] = { "silber"};//Material
	String sHWNotes[] = { "Werk"};//Notizen
	double dHWLength[] = { U(70)};//Länge
	double dHWDiam[] = { U(6)};//Durchmesser
	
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
		lstPropDouble.append(dLength);		
		lstPropDouble.append(dOffsetX);
		lstPropDouble.append(dOffsetY);
		lstPropDouble.append(dDepthDrillPost);
		lstPropDouble.append(dDiamDrillPost);		
		lstPropDouble.append(dWidthTenonPost);

		lstPropDouble.append(dDepthDrillPlate1);
		lstPropDouble.append(dDepthDrillPlate2);
		lstPropDouble.append(dDiamDrillPlate2);
		lstPropDouble.append(dDepthDrillPlate3);
		lstPropDouble.append(dDiamDrillPlate3);							
		
		lstPropDouble.append(dDepthWasher);
		lstPropDouble.append(dDiamWasher);
		lstPropDouble.append(dLengthScrew);
		lstPropDouble.append(dDiamScrew);

		lstPropDouble.append(dGapTenon);
		
				
		lstPropString.append(sDimStyle);
		lstPropString.append(sRelief);
		lstPropString.append(sShowPlan);		
		
					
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
	Point3d ptRef = _Pt0 + vz*dLength;
	ptRef.transformBy(vx * dOffsetX+ vy * dOffsetY);	
	ptRef.vis(44);

// the tenon
	Mortise hs(ptRef, vx, vy, vz, dWidthTenonPost-dGapTenon,dWidthTenonPost-dGapTenon, dLength, 0,0,-1);
	hs.setEndType(_kMaleEnd);
	hs.setRoundType(nRelief);
	//hs.cuttingBody().vis(2);
	bm0.addTool(hs,1);
	
// drill post
	Drill drPost(ptRef,ptRef-vz*dDepthDrillPost, dDiamDrillPost/2);
	bm0.addTool(drPost);
	
// Body 
	Body bd(ptRef+vz*dDepthWasher, ptRef,dDiamWasher/2);
	bd.addPart(Body(ptRef-vz*U(5),ptRef+vz*dLengthScrew,dDiamScrew/2));	

				
// Display
	Display dp(nColor);
	dp.draw(bd);		

	
// ptref
	ptRef.transformBy(-vz*dLength);	
	
		
// drill plate
	Drill drPlate1(ptRef,ptRef+vz*dDepthDrillPost, dWidthTenonPost/2);
	bm1.addTool(drPlate1);	

	Drill drPlate2(ptRef,ptRef+vz*dDepthDrillPlate2, dDiamDrillPlate2/2);
	bm1.addTool(drPlate2);	
	
	Drill drPlate3(ptRef,ptRef+vz*dDepthDrillPlate3, dDiamDrillPlate3/2);
	bm1.addTool(drPlate3);			

// compare		
	setCompareKey(scriptName() + String (dDepthWasher)+"_"+String(dDiamWasher)+"_"+String(dLengthScrew)+"_"+String(dDiamScrew));
	model("WW-Verbinder");//Artikelnummer
	//dxaout("HSBDESC2","Schiebestüzenfuß");//Bezeichnung
	material("Stahl, verzinkt");		
	
// hardware
	for (int i=0; i< sHWType.length();i++)
		Hardware(sHWType[i], sHWDesc[i], sHWModel[i], dHWLength[i], dHWDiam[i], 1, sHWMaterial[i], sHWNotes[i]);		


	int bShowPlan = sArNY.find(sShowPlan);

// format string
	String sDesc;
	sDesc = "WW-Verbinder";
		
	
// draw information with a box and a guideline in plan view
	// requires declarations of
	//    String sDimStyle; // the dimstyle
	//    String sDesc; 	// the text to be displayed
	//    int nColor; 		// the text color be displayed	
	//		bShowPlan;			// flag if info to be shown
	// if multiple grip points are in use change index of _PtG[...]
	if (bShowPlan)
	{
		Display dpPlan(nColor);
		dpPlan.dimStyle(sDimStyle);
		dpPlan.addViewDirection(_ZW);
		if (_PtG.length() < 1)
			_PtG.append(_Pt0 + (_YW + _XW) * U(300));
		dpPlan.draw(sDesc,_PtG[0],  _XW, _YW, 1, 0, _kDevice);
		
		PLine plBox;
		double dBoxLength, dBoxHeight;
		dBoxLength = dpPlan.textLengthForStyle(sDesc,sDimStyle) * 1.2;
		dBoxHeight= dpPlan.textHeightForStyle(sDesc,sDimStyle) * 1.2;		
		plBox.createRectangle(LineSeg (_PtG[0] - (_XW * 0.1 * dBoxLength + _YW * dBoxHeight), _PtG[0] + (_XW  * dBoxLength/1.2*1.1 +_YW * dBoxHeight)), _XW, _YW);
		PLine plGuide(_Pt0, plBox.closestPointTo(_Pt0));
		dpPlan.draw(plBox);
		dpPlan.draw(plGuide);		
	}	
			

#End
#BeginThumbnail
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
)H`*`"@`H`__9
`

#End
