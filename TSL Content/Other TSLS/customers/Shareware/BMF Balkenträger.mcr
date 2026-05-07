#Version 8
#BeginDescription
/// Version 2.2   th@hsbCAD.de   1.12.2009
/// supports now sloped connections

#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt einen BMF-Balkenträger als T-Verbindung
/// </summary>

/// History
/// Version 2.2   th@hsbCAD.de   1.12.2009
/// supports now sloped connections
/// 13.12.06	th@hsbCAD.de	completely revised
/// 19.12.06	th@hsbCAD.de	parameter for cut back of male beam added

// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sArHouseAlign[] = { T("|Bottom|"), T("|Centered|"), T("|Top|")};	
	String sArHouse[] = { T("|Male beam|"), T("|Female beam|"), T("|None|")};

// metalpart
	double dMpThick=U(3);
	double dMpWidth=U(46);	
	double dMpWidth2=U(103);
	
// parameters
	int nArArticle[]={-1,34409,34412,34416,34420,34424,34090,34120,34160,34200,34240};
	String sArType[]={T("|Auto detect|"),"90-4","120-4","160-4","200-4","240-4","90-2/4","120-2/4","160-2/4","200-2/4","240-2/4"};
	int nDrills[] = {0,12,14,20,26,32, 16, 20, 28, 36, 44};
	int nPegs[] = {0,2,3,4,5,6, 2,3,4,5,6};
	double dMpHeight[] = {0,U(90), U(120), U(160), U(200), U(240), U(90), U(120), U(160), U(200), U(240)};
	double dDiamNail[] = {0,U(8.5),U(13),U(13),U(13),U(13), U(8.5),U(13),U(13),U(13),U(13)}; 
	
	PropString sType(0,sArType,T("|BMF Type|"));
	PropString sHouseIn(1,sArHouse,T("|House milling|"));	
	sHouseIn.setDescription(T("|Option to define the beam of the beamcut|"));
	PropString sHouse(2,sArHouseAlign,"   " + T("|House open|"));
	sHouse.setDescription(T("|Option to define the location of the beamcut|"));
	PropDouble dGapHouse(4,U(2),"   " + T("|House gap|"));	
	dGapHouse.setDescription(T("|Describes the gap around the metalpart of the beamcut|"));
	PropDouble dExtraHouseDepth(0,U(2),"   " + T("|Extra house depth|"));
	dExtraHouseDepth.setDescription(T("|Describes the additional depth of the beamcut|"));

	String sArSlot[] = { T("|Top|"), T("|Bottom|"), T("|Full height|")};
	PropString sSlot(3,sArSlot,T("|Slot|"));
	sSlot.setDescription(T("|Describes the location of the slot|"));
	PropDouble dGapSlotX(1,U(20),"   " + T("|Slot gap|") + " (X)");
	dGapSlotX.setDescription(T("|Describes the additional length of the slot|"));
	PropDouble dGapSlotY(2,U(2),"   " + T("|Slot gap|") + " (Y)");
	dGapSlotX.setDescription(T("|Describes the additional width of the slot|"));
	PropDouble dGapSlotZ(3,U(20),"   " + T("|Slot gap|") + " (Z)");
	dGapSlotX.setDescription(T("|Describes the additional height of the slot|"));
		
	//PropDouble dDepthDr(10,U(0),T("|Drill depth|") + " " + T("|(0 = complete)|"));	
	PropDouble dOffsetX(5,U(1),T("|Drill offset X|"));
	dOffsetX.setDescription(T("|Moves the Drills in negative connection direction to create mounting tension|")); 

	PropDouble dXOff(9, dMpThick,T("|Offset|") + " X");
	dXOff.setDescription(T("|This parameter is only active if|") + " " + T("|House milling|") + "=" + T("|None|")); 
	PropDouble dYOff(7, U(0),T("|Offset|") + " Y");
	dGapSlotX.setDescription(T("|Describes the offset of the  location of the metalpart in|") + " " + T("|Y-direction|"));
	PropDouble dZOff(8, U(0),T("|Offset|") + " Z");	
	dGapSlotX.setDescription(T("|Describes the offset of the  location of the metalpart in|") + " " + T("|Z-direction|"));
	
	PropDouble dSnap(6, U(20),T("|IntelliSelect|"));
	dSnap.setDescription(T("|Describes the range where a valid T-Connection could be found|"));
		
	PropString sInfo(4, "", T("|Info|"));	
	sInfo.setDescription(T("|Additional Text information (optional)|"));
	PropString sShowPlan(5, sArNY, T("|Show plan view information|"));
	sShowPlan.setDescription(T("|Show plan view information|"));	
	PropString sDimStyle(6,_DimStyles,T("|Dimstyle|"));

	PropInt nColor (0,251,T("|Color|"));
	
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		PrEntity ssE(T("|Select beams|"), Beam());
		Beam bm[0];
		if (ssE.go()) {
			bm= ssE.beamSet();
			reportMessage (bm.length() + " " + T("|beams selected|"));
		}	
		
		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX = _XU;
		Vector3d vUcsY = _YU;
		Beam lstBeams[2];			// T-connection will be always made with 2 beams
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		
		//lstPoints.append(ptYourPoint);
		lstPropInt.append(nColor);
		
		lstPropDouble.append(dExtraHouseDepth);
		lstPropDouble.append(dGapSlotX);
		lstPropDouble.append(dGapSlotY);
		lstPropDouble.append(dGapSlotZ);
		lstPropDouble.append(dGapHouse);
		lstPropDouble.append(dOffsetX);
		lstPropDouble.append(dSnap);	
		lstPropDouble.append(dYOff);
		lstPropDouble.append(dZOff);
		lstPropDouble.append(dXOff);
		//lstPropDouble.append(dDepthDr);


		lstPropString.append(sType);
		lstPropString.append(sHouseIn);
		lstPropString.append(sHouse);
		lstPropString.append(sSlot);
		lstPropString.append(sInfo);		
		lstPropString.append(sShowPlan);
		lstPropString.append(sDimStyle);	
								
		for (int i = 0; i < bm.length(); i++)
		{
			Beam bmFemale[0];
			//T connection
			int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
			double dRange = dSnap;		//ExtendDistanceAllowed, use a property to allow user to control the intelliSelect behaviour
			
			// query all possible t-connections
			bmFemale = bm[i].filterBeamsTConnection(bm,dRange,bOverWriteExisting);


			//for each beam that makes contact, insert the local instance of this tsl
			lstBeams[0] = bm[i];
			for (int j = 0; j < bmFemale.length();j++)
			{
				// make sure it's not the same beam
				if (bmFemale[j] == bm[i])
					continue;
				lstBeams[1] = bmFemale[j];	
				
				if (lstBeams[1].vecX().isPerpendicularTo(lstBeams[0].vecX()))
					// create new instance	
					tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstElements, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString ); 		
			}// next j	
		}// next i
		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(253);	
	int bShowPlan = sArNY.find(sShowPlan);

// vecs
	Vector3d vx,vy,vz;
	vx = _Z1;
	vy = _Y0;
	vz = vx.crossProduct(vy);
	
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);		
	
// Beams
	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];	
	double dH = bm0.dD(vz);
	
// invalid alignment	
	if (!bm0.vecX().isPerpendicularTo(bm1.vecX()))
	{
		reportNotice("\n*****************************************************************\n" + 
		scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
		T("|Beams must be perpendicular|") + "\n" + 
		T("|Tool will be deleted|") + "\n" +
		"*****************************************************************");
		eraseInstance();
		return;
	}
	


// set type
	int nType = sArType.find(sType);
	// auto detect
	if (nType == 0)
	{
		if (dH >= U(130) && dH < U(160))
			nType = 1; 	
		else if (dH >= U(200) && dH < U(240))
			nType = 2;
		else if (dH >= U(240) && dH < U(280))
			nType = 3;
		else if (dH >= U(280))
			nType = 4;								
		else
			nType = -1;
	}	
	
// ints
	int nSlot= sArSlot.find(sSlot);		
	int nHouseIn = sArHouse.find(sHouseIn);
	int nHouse = sArHouseAlign.find(sHouse);

// ref points
	Point3d ptRef = _Pt0 + vy * dYOff + vz * dZOff;
	Point3d ptRefSlot;

	if (nHouseIn == 1)// female
		ptRef.transformBy(vx * (dMpThick + dExtraHouseDepth));
		
// Display
	Display dp(nColor);	
	dp.dimStyle(sDimStyle);

// Cut
	Cut ct;
	if (nHouseIn == 2) ct = Cut(_Pt0 - vx * dXOff, _Z1);
	else ct = Cut(_Pt0, _Z1);
	bm0.addTool(ct,1);
	
// err display
	if (nType < 0)//)
	{
		double dErrDiam = U(30);
		dp.color(1);
		PLine plErr(_ZW);
		plErr.createCircle(_Pt0, _ZW, dErrDiam);
		PlaneProfile ppErr(plErr);
		plErr.createRectangle(LineSeg(_Pt0 - (_XW * dErrDiam *.8 +_YW*dErrDiam *.25),_Pt0 + (_XW * dErrDiam *.8+_YW*dErrDiam *.25)), _XW, _YW);
		ppErr.subtractProfile(PlaneProfile(plErr));
		dp.draw(ppErr, _kDrawFilled);
		dp.color(255);
		dp.draw(PlaneProfile(plErr), _kDrawFilled);
		dp.color(1);
		dp.textHeight(dErrDiam *.1);
		dp.draw(T("|Not valid|"), _Pt0, _XW,_YW,0,1.5);
		dp.draw(scriptName(), _Pt0, _XW,_YW,0,-1.5);
		return;	
	}

	ptRef.vis(2);

// the body
	Body bd(ptRef, vx, vy, vz, dMpThick, dMpWidth, dMpHeight[nType], -1, 0,0);	
	bd.addPart(Body(ptRef-vx * dMpThick, vx, vy, vz, dMpWidth2, 2*dMpThick, dMpHeight[nType], -1, 0,0));	
	bd.vis(4);

// TOOLS
// Slot
	int nSlotDir = 1;
	if (nSlot== 1)// bottom
		nSlotDir  *=-1;
	ptRefSlot = _Pt0 + nSlotDir * vz * 0.5 * bm0.dD(vz)+ vy * dYOff;	
	
	// calc slot length
	double dSlotLength = dMpThick + dMpWidth2 + dGapSlotX;
	PlaneProfile ppBody = bd.shadowProfile(Plane(_Pt0,_Z0));
	LineSeg ls = ppBody.extentInDir(_X0);
	Point3d ptMinMax[0];
	ptMinMax.append(ls.ptStart());
	ptMinMax.append(ls.ptEnd());
	ptMinMax = _L0.orderPoints(ptMinMax);

	if (ptMinMax.length()>0)
	{
		dSlotLength= abs(_X0.dotProduct(ptRefSlot -ptMinMax[0]))+dGapSlotX;	
		ptMinMax[0].vis(5);
		ppBody.vis(5);		
	}


	if (nHouseIn == 1)// female
		ptRefSlot.transformBy(vx * (dMpThick + dExtraHouseDepth));

	double dSlotDepth = nSlotDir * vz.dotProduct(ptRefSlot-ptRef) + 0.5 * dMpHeight[nType] + dGapSlotZ;	
	if (nSlot== 2)// full height
		dSlotDepth = bm0.dD(vz)*1.1;
		
	ptRefSlot.vis(2);
	
	Slot sl(ptRefSlot, _X0, _Y0, nSlotDir * -_Z0, dSlotLength, 2*dMpThick + dGapSlotY, dSlotDepth  , -1,0,1);
	sl.cuttingBody().vis(1);	
	bm0.addTool(sl);

// House
	if (nHouseIn == 0)// male
	{
		double dHsHeight = dMpHeight[nType] + dGapHouse;
		Point3d ptHs = ptRef;
		if (nHouse != 1)
			dHsHeight = dMpHeight[nType] + bm0.dD(vz);
		if (nHouse == 0)
			ptHs = ptHs - vz * 0.5 * 	bm0.dD(vz);
		else if (nHouse == 2)
			ptHs = ptHs + vz * 0.5 * 	bm0.dD(vz);
		House hs(ptHs , vy, vz, -vx, dMpWidth + dGapHouse, dHsHeight , dMpThick+dExtraHouseDepth,0,0,1);
		hs.setEndType(_kFemaleEnd);
		hs.setRoundType(_kReliefSmall);
		bm0.addTool(hs);
	}
	else if (nHouseIn == 1)// female	
	{
		double dHsHeight = dMpHeight[nType] + dGapHouse;
		Point3d ptHs = ptRef-vx * (dMpThick+dExtraHouseDepth);
		if (nHouse != 1)
			dHsHeight = dMpHeight[nType] + bm0.dD(vz);
		if (nHouse == 0)
			ptHs = ptHs - vz * 0.5 * 	bm0.dD(vz);
		else if (nHouse == 2)
			ptHs = ptHs + vz * 0.5 * 	bm0.dD(vz);
		House hs(ptHs , vy, vz, vx, dMpWidth + dGapHouse, dHsHeight , dMpThick+dExtraHouseDepth,0,0,1);
		hs.setEndType(_kFemaleSide);
		hs.setRoundType(_kReliefSmall);
		bm1.addTool(hs);
	}
	
		


// drills
	Point3d ptDr = ptRef - vx * U(86) - vz * (0.5 * dMpHeight[nType]-U(20));
	if (nType == 1)
		ptDr.transformBy(-vx * U(4));
	
	for(int i = 0; i < nPegs[nType]; i++)
	{
		ptDr.vis(2);
		// drill body
		Drill dr(ptDr - vy * bm0.dD(vy), ptDr + vy * bm0.dD(vy),dDiamNail[nType]/2);
		bd.addTool(dr);
		if (nType == 1)
		{
			dr = Drill (ptDr +vx * U(40)- vy * bm0.dD(vy), ptDr +vx * U(40)+ vy * bm0.dD(vy),dDiamNail[nType]/2);
			bd.addTool(dr);			
		}
		
		// drill beam
		double dDiamDr= U(12);
		if (nType == 1)
			dDiamDr= U(8);
		Drill drBm(ptDr - vx * dOffsetX - vy * bm0.dD(vy), ptDr - vx * dOffsetX  + vy * bm0.dD(vy),dDiamDr/2);
		bm0.addTool(drBm);	
		if (nType == 1)
		{
			drBm = Drill (ptDr -vx * (dOffsetX - U(40))- vy * bm0.dD(vy), ptDr -vx * (dOffsetX - U(40))+ vy * bm0.dD(vy),dDiamDr/2);
			bm0.addTool(drBm);			
		}		
		ptDr.transformBy(vz * U(40));		
	}	

// draw the body
	dp.draw(bd);
	dp.textHeight(U(8));
	dp.draw("BMF " + nArArticle[nType],ptRef - vy * 0.25 * dMpWidth, vz,vy,0,0);
	//dp.draw(scriptName(), _Pt0, _XW,_YW,0,0);

// output
	model(T("BMF Balkenträger") + " " +sArType[nType] + " " + T("|Type|") + " " + nArArticle[nType]);//Artikelnummer
	material(T("|Steel, zincated|"));
	
	if (nType == 1)
	{
		Hardware( T("|Nail|"), T("|Nail|"), T("Kammnägel"), U(60), U(4), nDrills[nType], T("|Steel, zincated|"), "");
		Hardware( T("|Peg|"), T("|Peg|"), T("|Peg|"), bm0.dD(vy), U(8), nPegs[nType]*2, T("|Steel, zincated|"), "");
	}
	else
	{
		Hardware( T("|Nail|"), T("|Nail|"), T("Kammnägel"), U(60), U(4), nDrills[nType], T("|Steel, zincated|"), "");
		Hardware( T("|Peg|"), T("|Peg|"), T("|Peg|"), bm0.dD(vy), U(12), nPegs[nType], T("|Steel, zincated|"), "");
	}

//export to dxa if linked to element
	Element el;
	el = _Beam1.element();
	if (el.bIsValid()){
		assignToElementGroup(el, TRUE, 0, 'E');
		exportWithElementDxa(el);
		Map mapSub;
		mapSub.setString("Name", scriptName());
		mapSub.setInt("Qty", 1);
		mapSub.setDouble("Width", dMpWidth);
		mapSub.setDouble("Length", dMpWidth2);
		mapSub.setDouble("Height", dMpHeight[nType]);				
		mapSub.setString("Mat", T("|Steel|"));
		mapSub.setString("Grade", "");
		mapSub.setString("Info", "");
		mapSub.setString("Volume", "");						
		mapSub.setString("Profile", "");	
		mapSub.setString("Label", "");					
		mapSub.setString("Sublabel", "");	
		mapSub.setString("Type", "BMF " + nArArticle[nType] );						
		_Map.setMap("TSLBOM", mapSub);
	}

// draw information with a box and a guideline in plan view

	if (bShowPlan)
	{
		String sDesc = sInfo;
		if (sInfo == "")
			sDesc = "BMF " + nArArticle[nType];
		Display dpPlan(nColor);
		dpPlan.dimStyle(sDimStyle);
		dpPlan.addViewDirection(_ZW);
		if (_PtG.length() < 1)
			_PtG.append(_Pt0 + (vy + vz) * U(300));
		dpPlan.draw(sDesc ,_PtG[0],  _XW, _YW, 1, 0, _kDevice);
		
		PLine plBox;
		double dBoxLength, dBoxHeight;
		dBoxLength = dpPlan.textLengthForStyle(sDesc ,sDimStyle) * 1.2;
		dBoxHeight= dpPlan.textHeightForStyle(sDesc ,sDimStyle) * 1.2;		
		plBox.createRectangle(LineSeg (_PtG[0] - (_XW * 0.1 * dBoxLength + _YW * dBoxHeight), _PtG[0] + (_XW  * dBoxLength/1.2*1.1 +_YW * dBoxHeight)), _XW, _YW);
		PLine plGuide(_Pt0, plBox.closestPointTo(_Pt0));
		dpPlan.draw(plBox);
		dpPlan.draw(plGuide);		
	}



#End
#BeginThumbnail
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
M-E9AG8-P%<)KFI2W&A_;86(CM(%.X*#AR0H_4]_2@#C];"#7;_RV)7[0_5<<
MYY[GOG_ZW2J--0Y04ZNY;'`]PHHHH$%%%%`!3M,M]^JK*5RL;KU[$]/Y&FUH
MVSF'2D+)E3=[U;Z*,^W<5%38TIZNQT5%`.0#14E!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`53;-/K
M5D@)'FG9G'3_`",_E7?Z';)::A>6\0Q'$B(,XR>O)KA)+@6MW93$$A9P3CT[
MUWNAO)/?ZA,R;0'"9]<9_P#K5C4W-J>QMOQ&WT-9?AS`TE`!C!-:<J+)$Z,`
M592"#TQ6/X8N!-I[*HP$8BH-#<HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#,UV40Z1.2&
M.1@!17G^IM]A\!ZI9203&XDEBW$)PH)!R?094CZD>M=CXM9EL8@C%2S@'![5
MA^*(0+?6HV!*FUW!<XSM8$'\*:W$]CS*/B,4^D7[HI:[4<`4444`%%%%`!5E
M"TFG2)OPL+AE'NPP?_01^55J='(?*N8`,;U5LYZ8;']:F?PEP?O(ZV!M\"'.
M>.M25!9JRV<0888*,U/4%A1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`9VHDBXMADXR>.V:[OP7=">TN
M%8DR[@6).<]OSXS^-<-J)_>VP`).XGVQ79>!T=6O24`5B"#GD]O\:RF:TV=B
M0""#T-8'AA&C@NHF;<4G9<],@&N@K%T'Y7O5Q@_:'./QK,U-JBBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`,;Q';B;3L[6)5@0%KF?%J/<16LD$FW[9$4`/H4[_`(UU>N2B
M'36;&><8_2N3\2WD=EI%F59=T%NK*K+D$[<#I[D4T!YLOW12TU?NBG5VGGA1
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
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@"EJW_(+GXS\M>6>-KY(M(TC3U/[]HEDD(!'RX^7Z_\`V/O7I7B$D:6P!(.X
M=*X+Q[H9EN+6:"-MT<0C7`^\`,XP._I]:J.Y,KVT.)7[HI:1?NBEKL.$****
M`"BBB@!.@R>*?H,_EZT5W<29Q5>XR(N/7FJD-P;2^@G49V-G'K[5,UH5!ZGH
ME%':BH-`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`([@9MI1_L'^5='X&@<*TV_<GEXY)ZG!X_SZ5ST
M@#1L#T((-=%\/Y"]K<+P%`7`'XC/Z5G4-:9VM<_;;4\5W2NC"1@&0XXQ@"N@
MK#N<IXIMS&A+-"`YQT&361J;E%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`8_B.0)II`;#Y
M!%87C5Y$MK5X3B48P#TSU%;7B6V$^G!BQ&Q@1@XYSWK"\9;I]/A:!CN>']V0
M<<D8'/:@#RU#E`:=3(_]6M/KN1P,****!!1110`A`8$$9%4((!-J4,1&Y=X!
M[9'?]*OG[IIFCQ";7(%?!"_-UQR!D?KBIEV+AW.W'2BBBH+"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`CN)!%;2R$9VJ3BNC^'00Z;='(\P2!2@Z*,<?GS7*ZG_P`@^0=N,_G76^`H
MEAM9@%VLRJS#UZX/Y5E4-:1V=8$<QD\73J%(5(E7/8GK_6M^L&V9X?%5Y$R\
M2JK@Y[8Q_2LS4WJ***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`HZN<:3<$''R&N-O0\^CZ<D
MH&45D(`R."0.GX?E7=7(_P!'DXSA2:X+5I8X=#@EE<)&I<D_\"/_`.J@#A=5
M>%]5N3!&R)OP0W]X?>_\>S52G23?:)I)]NWS'+X],G--KMCHD<$MPHHHIB"B
MBB@!*AT9Q#K\9;)^<KQ[Y`_G4]9H9K?4"R-AE(93Z'K4RZ%1ZGHM%%%0:!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`0W2[K28?[!_E73^`G\RVF8H$_=Q``#J,'G\ZYFY=8[:0N2%Q
M@D5U?AF-8-3*PM^YFMRZ@-D=1650UI'7U@WI(\36F#@&,#Z\G_"MZL)2USXI
MD)3]U!&J@^_)S^M9FINT444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!%<?\`'O)_NFO.-:T^
M75]&M[&U.Z=)&^16PK$?-@D^QS]:])DVB)]_W<'/TKB8;RTL]1%U++'#;13N
MQ8]!\O;%-;B:NM3RJW.8\>E34ZYFBFU*\E@4K%),[HK=0I8D`TVNR.QPRW"B
MBBF(****`"L_RC/JBQ(0"[!1GUZ5H52M9%@U>"2=?E5P6]O?C\ZF143T"BBB
MH-`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***$
M2::810IN(&3P3_(&DW;<:5]`HJ4:=JDKJEO8R2$G#$J5"_7(%5%E9+A[:=?+
MG3JI[\GI^5)23&XM$U%%%42%%%%`%34\?8'R,C(S^==;X.\QGB\Q=ICMVVC_
M`&2P(KF+D`VLH/38?Y5T'@ZY,]S:'<.+5D('L0.?R%95#6D=U6#I*>5K6HAL
M`LY./J21^E;U<W`2GC*ZW+L!12,]^,5F:G24444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110!%
M/_Q[R_[I_E7E>O1B.QOHW;'EMQ@<$EEX_+)_"O5+CBVD_P!TUYKXD$:>'YY;
MHN!*79=F,[N`OT&0,_C3CNB9?"S@(CNE=ATJ:HX5VQBI*[%L<3W"BBBF(***
M*`"J4T1FOX(EP&<A03ZGBKM6-%BMKCQ%;I=2^5&O(;;G!_SS^%3-V1<%=G5T
M445!84444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%;
M?@V(7-]/,S96`G:H)ZD#G'X&L-AE2`<<=:ZSP4(HK%X-H$IPY;NX_P#K'^=9
MU'H:4]SJJ\QUK2;^XUG4;Q5C:>&0L%!PS1CICMP,=?>O3JPM<7[+<6U\AVG<
M(WXSD<D5FG8U:N<'#*)4]&'!!Z@U)6AXFTV+3]3M[RW`2&Y&"@XP>N:SZVB[
MHPE&S"BBBJ)(+QUCLY2QP-I'YUN^`E2.;!`+E7Q@=!\M<[J3,EJ,#(+`'BNC
M\%[AK##@H83C`Z'Y<_TK.>QI3.^K"U^%XI+348CCR'Q(`H)*G_Z_\ZW:R/$A
M*Z#<L#@C:0<X[BLC8TXG\R)'Z9`-252TDDZ9`2225[U=H`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@"&Y_X]I/]TUYEXH??X6=&!01.<YYYW`_S.*]2/W37DWBR>!HM4@5B!E<
M!S@[MV?Y#]*:W$]F<=']P<8I]1PG,8J2NU;'"]PHHHH$%%%%`!3+.0IK,`5@
M"7QD^XQ3ZKVR,=>M0`3^]4_@#4SV+AN=W1114%A1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`5LZ#F"ZM9][8,QCVCI@@=OJ<UC4P
M:C<Z9=Q301JR[E+9/H<_Y_\`K5$UH7!VD>L5SOBC5[*STV6)Y`\H*YC3DCD?
ME3+>75=47?'=PI`P8?NU*L#[YYXJ_:Z%901%98EF8G+>8-P)_'ZUB;G)>*+F
M/4M%TF]A4^0'VL3P4;!X/Y&LT=!BMWQ/`NE63CRE:RF8`QGH".X],`5SEJV^
MUC;.<C.:UIOH95.Y-1116AD5=1XLG/H1_.MOP%.6U26)L9$!?\R/\!65/'YU
MO)%G&Y2,T_P1>FVUXK(O+?N".XR1C]0/PJ)HN#L>K5DZ^!)IOD`9:5P%'KCG
M^E:U8-TINO$\$3D;(8@P&.<G.?Z?E6)N:MC#]GLHHN?E7OUJS110`4444`%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`#)&"1LQZ`9KP_Q9?B6^G@15*[S)N[\\`8[<<_B*]EU:8P:=*P
MR&Q@8KR/QCHC67EW8!,C1!KG)[DC&!^('^350M<B=[:'/1?ZL4^F1?ZM?I3Z
M[$<;"BBB@04444`%26%J9[^21)0CV\)F&>^"!C]:CK6\(QF3Q9:)@[25R>>,
M,#_2HJ?":4E>1N`Y4&EHHJ2@HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`*"`1@C(HHH`V-.U)+,QW0P'3$<D8/+KCJ,]^.?I[UW"
M3Q21JZR*589!R.E>7,NY2,X]QVIL8FC4@39ST^4<?I64H=C6-32S.G\821W)
M6V)_U:JX^;`8ENP[\"N:50JA5``'0"H8+<PDDRNY)S\S$U/5Q5D1*7,]`HHH
MJB0J7P;:1OXOGD9`=BE@,9`/'-15H^$9(AXD<97>T9'RX`R#T]S@?6HGL:4]
MST2N?N]]OXKMI``5GBVY)Z8/./S%=!6%J3!M?L(QG*J2?H?3\JQ-C=HH'`Q1
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`'.^*\_88@&927'0XSSTK*\4R"6>*S*X,D97(/W@5
MP1]<5M>(XDG6SB<$AIU''4<CI7.>,IGMM5CG2%96AB9PK8QD#N/2@#SRZM?L
M5Y/:[]_D2-'NQC.#C.*BI!P*6NX\]A1110`4444`%:OANZ-EJXN%7+QC(^NU
ML9]JRJZKP"GVK78HMPQ`S2X[C@"LZOPFM%>\6:*5B&<D*%!.0HS@>W-)2&%%
M%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`444
M4`%%%%`!1110`R:3RH))/[JDU<\#6C'6A<Y!8[V;/7&,<?BPK.OE#V,P(S\I
M-;WPZ99)]0..5"8/USG^59SV-*9W]8-L3<^)[ISM*0JJ#GGC_P"OFMZL30E!
MFOI&3$WG,K'U^8UD;&W1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`
M4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`&'XCWI!;S*&Q#,KG:.
MP.:Y'XA7@@O$``(>!E';)(Q_(D_A76>)5:2*UC4LH>=5)7T)P:Y+XD6P,\!4
M$N4)'H`,$_H*<=T*6S.!I:2EKM.`****`"BBB@`KH/`]Y'INKWMT2#+Y!5%S
MU.1C(S_D`US]3:*'&N$J,KMY/IQ45%H:4G9G6T445)04444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`#9,
M>4^<8P<YK<^',2I;W<@(/F8.,=,$BN<OWV64ON-OY\5U'@R*.)X/+4C=:L6X
MQD[QG^59U#6GN=M6#IY6+Q!?QJ`-S@XSZC)-;U85FJ#Q'?%@-^1MXYZ<UD:F
M[1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`&)XEMDGTW<W.Q@P&>M<U\0($E;2P[[#)E&E;
MH@.,G]:Z3Q/<+#IVUU)#'&1VKF?&LZ"X47(86]O$`1_>R.1Z\C`^M"$SSBEI
M!TI:[C@"BBB@`HHHH`*U=#MS),74@/\`,>WS!0"1^`)-95=$MI-IWA_3II4"
M-=7#.IQ@["N.<^NTGZ$5G4V-*2NS1HI%.5!'2EI%!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`4=1;B
M&//#/R/4"NN\&'%TZ<\1-C/^\/\`/X5RUY$T@A"$!O,4#/3GC^M=GX>MUM=8
M>)&W*MO@GU.1D_G64S6F=76%:PD^)KN4,>,`C\*W:P=,'D:[J,9;.Y]PX]><
M5F:F]1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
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
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`9&JZ!8ZM$PEB"2D<2J,$'W]>G>O/M0T/4]`D#%1);,<`@Y4GK
MQZ=^U>L5'+%'-&8Y45T/56&0?PJE*Q+BF>317L$C;2VQ_P"ZW!JQ73ZEX'M+
MIBUM((1MXC()&1[YSC\ZPYO!6MV4):UGBEVX_=AR2?S`%:*:,N1E2BJLEV]I
M*\-[`T,B'#=ZLHZR*&1@RGN#5)W):L+1113$%%%%`!1110!I#5HX;.*1W\JY
MMO\`5OM^4KQ@']?;'O6\WC?1A#O26:9P.4CC.<_C@5QSHLB%&&5(P14$5C;0
M_<A4?A6;A<T52RLRUK6M76N:I&5A:WM4X57ZG'//;G(_*FTU8T0Y50/I3JJ*
MLK$RE=A1115$E+5`3:@@9`<$UTW@FV2YN9;O"D1?*#D]<#''Y_G7.:B/]#;Z
MC^==1\/IML=Y;>9D%A(!CV`/]*SGL:4SMZP=;D:#4=/<*&&2O/X5O5AW?F3>
M([:)3F.)`Q''!)/]*R-C;'04M%%`!1110`4444`%%%%`!1110`4444`%%%%`
M!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`&!X@
MT%=6C\U`/M"+@`]''7'L??\`R/.Y;>?2;AP8F5?XHV&"/SKV.J&IZ5:ZK;>3
M=(2`<JR\,OTJXRL1*%SS>.1)8P\;!E/0BG5<U;PU<:+/OL%EN;=^L?5@?4>M
M90OH@YCE#0R`X*R#&#6BDF9.+19HH!STHJB0HHHH`****`"BBB@`HHHH`AO$
M#V<H/]TFM3P#^\UB1P=H$!XSUY'^-9\BAXG4]""*L_#R1H]<GCSE)+<G''4,
M,?UJ)[&E/<].KG;<G_A+;L.S%L+M&>`NVNBKG[81GQ5=,TA\S@!>V-HK$V.@
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`#`JA>Z38ZC$8[FW1P<\XY&
M:OT4`>3:GH]]X?O#&FZ2V))0L>&&?7L?6H;>]28A&4QR?W6KUF>"&=`L\22J
M#D!U!&?QK"U'PAIEY%(T4`@N&R5D4G`;L<9_2M%,S<+G&T51D&H:>[Q3('\M
MBI7N"..HJ>"[AG!V.,CJ#P16ES*Q/1113$%%%%`!1110!%=.([65B<84UJ_#
MRRE_M"XNV<;!#Y8&.3E@<_3C%8NH#-FP/0D?SK>\%7:IJSV8?`,3$9/7D<?7
MJ>_>LYFE/<]!KGY52U\6(X49N(QG'KR,_H*Z"L"_V_\`"3V(YW;!CZ9-9&QO
MT444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1
M110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%
M%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444
M`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`(0",$9%<GKG
M@RTODDFLXQ!<8^XN`K?X']./QKK:*:=A-7/'9K"^LG9!)(K+C*2`Y]>]2VMU
MYV4<;)5ZCU]Q7H>LZ*-41'201S1@@$KD,/0]^O\`,\5S5SX&NFB-Q'<QK=(?
ME502"/K^?&*T4T9.#,FBJ_V@V\K6]ZOD7"<,K'`S5@'/2K3N1:P4444Q%342
M1:$#IN&3Z5K>#K5AXE29F"J$;;S]XXZ?D<UDZEQ82'TQ_.NDT.V\B+2K]2NZ
M64[@<Y`/R_T)K.;-*:N=Y7/ZNT=OKVGSL&)8%<CV/_UZZ"L#5%BN]?LK?+>9
M$I<[>P/_`.JLC8WZ*0#`Q2T`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110!CZOX>L-:VFX1ED7I)&0&QZ?2L%O`8@+FVOI0N/E0X
MZ_\`ZZ[:BG=B:3/+M3L-0T;:UQ`TL'0S+U''<?6J\-Q%.N8W!]NXKU.XMH;J
M!X)XUDB<896[UYOK_AF33+@2P,PB)_=R#U]#[_SK2,F]&93@EJC.U([=.FX!
MX[_6MOPK-+?W=I9G=Y=I^]!7`XYX/XXKF;BXGCMY(;E00R$!U]:ZOX=I&+>^
MOI`J8<1^86]`"11-A31W]8*LY\82JRX`@7;[CG^N:EG\162;TM]]Q,IP$C4\
MGZU#8B]N=8%Y/;"*,Q`#!SC_`#FLC8WZ***`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"JUW:Q7MJ]M*#L<8.#@CT-6:
M*`.0F\$++&5:^SQ_SQ_^RI^D>#H[")HY)W:,OOV[CC.,?RKK**;;>XE%+8KP
MV<$`PD2COG'>K'3I112&%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`?__9
`

#End
