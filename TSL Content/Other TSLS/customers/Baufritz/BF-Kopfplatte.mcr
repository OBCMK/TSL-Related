#Version 8
#BeginDescription
erzeugt Kopfplatten an einzelnen oder mehreren T-Verbindungen
Version 1.8   14.07.2008    th@hsbCAD.de
   - bugFix ungültige Benutzereingabe
   - Bohrungen bei Vertiefung in Stütze korrigiert
Version 1.7   04.12.2007    th@hsbCAD.de
   - Eingabeoptionen werden korrekt übernommen
Version 1.6   14.11.2007    th@hsbCAD.de
   - Freistichoptionen ergänzt
Version 1.5   14.11.2007    th@hsbCAD.de
   - bugFix Eigenschaft 'Pfosten fräsen'
Version 1.4   14.11.2007    th@hsbCAD.de
   - neue Option 'Stirnblatt in Stütze' ermöglicht das Einlassen des Stahlteils
    in der Stütze
   - Dornlänge und -durchmesser dürfen auf 0 gesetzt werden um eine
     einfache Platte zu erzeugen
Version 1.3   30.11.2006    th@hsbCAD.de
   - Bemassungspunkte Einzelzeichnung verbessert
Version 1.2   29.11.2006    th@hsbCAD.de
   - Planausgabe über BF-Einzelzeichnung wird unterstützt
Version 1.1   22.11.2006    th@hsbCAD.de



#End
#Type T
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
// // ########################################################################
// Script			:  BF-Kopfplatte Neu
// Description	:  erzeugt eine Kopfplatte
// Author		: th@hsbCAD.de
// Date			: 
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
// 14.11.07	th@hsbCAD.de	optional housing also in post
// 29.11.06	th@hsbCAD.de	export to shopdrawing, housing correction
//
// #########################################################################

// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	PropDouble dHouseDepth(3, U(20),T("|Depth of house|"));	
	PropString sMillPost(3, sArNY, "   " + T("Mill post"));		
	PropDouble dLength(0, U(400), T("|Length of metalpart|"));
	PropDouble dWidth(1, U(120), "   " + T("|Width|"));
	PropDouble dThickness(2, U(20), "   " + T("|Thickness|"));
	PropDouble dXOff(7,U(0), "   " + T("|X-Offset|"));
	dXOff.setDescription("Verschiebt die Kopfplatte in Achsrichtung der Pfette");	
	PropDouble dYOff(8,U(0), "   " + T("|Y-Offset|"));
	dYOff.setDescription("Verschiebt die Kopfplatte senkrecht zur Achsrichtung der Pfette");
	
	PropDouble dDiam(4, U(50),"Durchmesser Dorn");
	PropDouble dDrillDepth(5, U(100),"   " + "Länge Dorn");
	PropDouble dXOffCyl(9,U(0), "   " + T("|X-Offset|") + " ");
	dXOffCyl.setDescription("Verschiebt den Dorn in Achsrichtung der Pfette");	
	PropDouble dYOffCyl(10,U(0), "   " + T("|Y-Offset|") + " ");
	dYOffCyl.setDescription("Verschiebt den Dorn senkrecht zur Achsrichtung der Pfette");	
	PropString sExtraTxt(2, "", T("Extra Text"));		
	PropString sShowPlan(1, sArNY, T("Show plan view information"));	
			
	PropDouble dSnap(6, U(5),T("IntelliSelect"));
	dSnap.setDescription("Beschreibt den Bereich in welchem eine mögliche T-Verbindung liegen muss.");			
	
	String sArRelief[] = {T("|not rounded|"),T("|rounded|"),T("|relief|"),T("|rounded with small diameter|"),T("|relief with small diameter|"),T("|rounded|")};
	int nArRelief[] ={_kNotRound, _kRound, _kRelief, _kRoundSmall,_kReliefSmall,_kRounded };
	PropString sRelief(4, sArRelief, T("|Tooling|"));	
	
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	PropInt nColor (0,3,T("|Color|"));
	
	

	
// on insert
	if (_bOnInsert)
	{
		showDialog();	
		PrEntity ssE(T("Select beams"), Beam());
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
		
		lstPropDouble.append(dLength);
		lstPropDouble.append(dWidth);
		lstPropDouble.append(dThickness);
		lstPropDouble.append(dHouseDepth);				
		lstPropDouble.append(dDiam);
		lstPropDouble.append(dDrillDepth);
		lstPropDouble.append(dSnap);

		lstPropString.append(sDimStyle);
		lstPropString.append(sShowPlan);
		lstPropString.append(sExtraTxt);
		lstPropString.append(sMillPost);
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
	
// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(253);	
	int bShowPlan = sArNY.find(sShowPlan);
	int bMillPost = sArNY.find(sMillPost );
	int nRelief = nArRelief[sArRelief.find(sRelief)];
		
// Vectors
	Vector3d  vx, vy, vz;
	vx = _X1;
	vz = _Z1;
	vy = vz.crossProduct(vx);
	
// reference
	Point3d ptRef = _Pt0 + _X1 * dXOff + vy * dYOff + _Z1 * (dHouseDepth - dThickness);
	ptRef.vis(2);
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);
			
// cut
	if (bMillPost)
		_Beam[0].addTool(Cut(_Pt0, _Z1),1);		
	else
		_Beam[0].addTool(Cut(_Pt0+ _Z1 * (dHouseDepth - dThickness), _Z1),1);

// Drill
	if (dDiam>0 && dDrillDepth>0)
	{
		Drill dr0(ptRef+_X0*dHouseDepth , ptRef- _X0 * dDrillDepth, dDiam/2);
		Drill dr1(ptRef+_X0*dHouseDepth , ptRef- _X0 * U(10), (dDiam+U(10))/2);
		dr0.transformBy(_X1 * dXOffCyl + vy * dYOffCyl);	
		dr1.transformBy(_X1 * dXOffCyl + vy * dYOffCyl);	
		_Beam[0].addTool(dr0);
		_Beam[0].addTool(dr1);
	}
	
// House
	if (dHouseDepth >0)
	{
		House hs(_Pt0, _X1, vy, _Z1, dLength,dWidth, dHouseDepth , 0,0,1);
		hs.transformBy(_X1 * dXOff + vy * dYOff);
		hs.setEndType(_kFemaleSide);
		hs.setRoundType(nRelief);
		_Beam[1].addTool(hs);
	}
	// also house post
	if (bMillPost && (dLength>0 && dWidth>0 && dThickness-dHouseDepth > 0 ))
	{
		House hs(_Pt0, _X1, vy, -_Z1, dLength,dWidth, dThickness-dHouseDepth , 0,0,1);
		hs.cuttingBody().vis(6);
		hs.transformBy(_X1 * dXOff + vy * dYOff);
		hs.setEndType(_kFemaleEnd);
		hs.setRoundType(nRelief);
		_Beam[0].addTool(hs);		
		
	}

// format string
	String sDesc, sTmp;
	sDesc.formatUnit(dLength, 2,0);
	sTmp.formatUnit(dWidth, 2,0);
	sDesc = sDesc + "/" + sTmp;
	sTmp.formatUnit(dThickness, 2,0);	
	sDesc = sDesc + "/" + sTmp;
	
// Hardware
	Hardware( "Stahlplatte", "Stahlplatte UZ-Stütze" + " " + sDesc, "Stahlplatte UZ-Stütze", dLength, dWidth, 1, "Stahl", "Werk");

// declare maps for shopdrawing
	Map mapShop;
	
// declare plines and view directions to be shown in shopdraw
	PLine plShop[0];
	//top view
	plShop.append(PLine());
	plShop[0].createRectangle(LineSeg(ptRef - _X1 * 0.5 * dLength - vy * 0.5 * dWidth, ptRef + _X1 * 0.5 * dLength + vy * 0.5 * dWidth), _X1, vy);
	
	plShop.append(PLine());
	plShop[1].createCircle(ptRef +_X1 * dXOffCyl + vy * dYOffCyl, _Z1, dDiam/2);	

// the resulting bodies
	Body bd(plShop[0],_Z1 * dThickness, 1);
	if (dDiam>0 && dDrillDepth>0)
		bd.addPart(Body (plShop[1],-_Z1 * dDrillDepth, 1));
	
// collect Points to dim
	Point3d  ptDimTop[0], ptDimSide[0], ptDimFront[0];
	ptDimSide.append(ptRef - vy * 0.5 * dWidth);
	ptDimSide.append(ptRef + vy * (dYOffCyl - 0.5 * dDiam) - _Z1 *dDrillDepth);
	ptDimSide.append(ptRef + vy * (dYOffCyl + 0.5 * dDiam) - _Z1 *dDrillDepth);
	ptDimSide.append(ptRef + vy * 0.5 * dWidth);	
	for (int i = 0; i < ptDimSide.length(); i++)
		ptDimSide[i].vis(3);	
	
	ptDimTop.append(ptRef - _X1 * 0.5 * dLength + vy * 0.5 * dWidth);
	ptDimTop.append(ptRef + _X1 * (dXOffCyl - 0.5 * dDiam) + vy * 0.5 * dDiam);
	ptDimTop.append(ptRef + _X1 * (dXOffCyl + 0.5 * dDiam) - vy * 0.5 * dDiam);
	ptDimTop.append(ptRef + _X1 * 0.5 * dLength - vy * 0.5 * dWidth);		
	for (int i = 0; i < ptDimTop.length(); i++)
		ptDimTop[i].vis(40);

	ptDimFront.append(ptRef - _X1 * 0.5 * dLength + _Z1 * dThickness);
	ptDimFront.append(ptRef - _X1 * 0.5 * dDiam - _Z1 * dDrillDepth);
	ptDimFront.append(ptRef + _X1 * 0.5 * dDiam );
	ptDimFront.append(ptRef + _X1 * 0.5 * dLength + _Z1 * dThickness);	
	for (int i = 0; i < ptDimFront.length(); i++)
		ptDimFront[i].vis(6);
					
// write to map
	mapShop.setVector3d("vx", vx);
	mapShop.setVector3d("vy", vy);
	mapShop.setVector3d("vz", vz);	
	mapShop.setPoint3d("ptOrg", ptRef + vz * dThickness);	
	Point3d ptGG = mapShop.getPoint3d("ptOrg");
	ptGG.vis(2);
	mapShop.setString("desc0", sDesc);			
	mapShop.setString("desc1", sExtraTxt);
	mapShop.setPoint3dArray("ptSide", ptDimSide);
	mapShop.setPoint3dArray("ptFront", ptDimFront);
	mapShop.setPoint3dArray("ptTop", ptDimTop);	
	_Map.setMap("TslShop", mapShop);

// compareKey
	String sCompare = sDesc + sExtraTxt + String(dXOffCyl) + String(dYOffCyl) + String(dDrillDepth);
	setCompareKey(sCompare);	
	
// Display
	Display dp(253);
	dp.draw(bd);	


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
			_PtG.append(_Pt0 + (_Y0 + _Z0) * U(300));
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
M_]C_X``02D9)1@`!`0```0`!``#__@`N26YT96PH4BD@2E!%1R!,:6)R87)Y
M+"!V97)S:6]N(%LQ+C4Q+C$R+C0T70#_VP!#`%`W/$8\,E!&049:55!?>,B"
M>&YN>/6ON9'(________________________________________________
M____VP!#`55:6GAI>.N"@NO_____________________________________
M____________________________________Q`&B```!!0$!`0$!`0``````
M`````0(#!`4&!P@)"@L0``(!`P,"!`,%!00$```!?0$"`P`$$042(3%!!A-1
M80<B<10R@9&A""-"L<$54M'P)#-B<H()"A87&!D:)28G*"DJ-#4V-S@Y.D-$
M149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@X2%AH>(B8J2DY25EI>8
MF9JBHZ2EIJ>HJ:JRL[2UMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KAXN/DY>;G
MZ.GJ\?+S]/7V]_CY^@$``P$!`0$!`0$!`0````````$"`P0%!@<("0H+$0`"
M`0($!`,$!P4$!``!`G<``0(#$00%(3$&$D%1!V%Q$R(R@0@40I&AL<$)(S-2
M\!5B<M$*%B0TX27Q%Q@9&B8G*"DJ-38W.#DZ0T1%1D=(24I35%565UA96F-D
M969G:&EJ<W1U=G=X>7J"@X2%AH>(B8J2DY25EI>8F9JBHZ2EIJ>HJ:JRL[2U
MMK>XN;K"P\3%QL?(R<K2T]35UM?8V=KBX^3EYN?HZ>KR\_3U]O?X^?K_P``1
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"[0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
<`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`#_V0!0
`




#End
