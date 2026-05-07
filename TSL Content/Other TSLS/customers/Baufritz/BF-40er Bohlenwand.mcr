#Version 7
#BeginDescription
Version 1.0   27.10.2004   th@hsb-systems.de
   - filtert alle vertikalen Rasterständer (optional mit Eckstielen) und verändert de Querschnitt dieser
     Bauteile
   - fügt optional an den gefilterten Bauteilen die TSL's 'T-Einfräsung' und 'BF-Schwalbenschwanzfräsung' ein

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
U(1,"mm");

//props
	String sArNY[] = {T("No"), T("Yes")};
	PropString sIncludeCornerBeams(0,sArNY,T("Include corner beams"));
	PropDouble dStretch(0,U(10), T("stretch offset"));

	PropDouble dDepth(1,U(10),T("Depth"));
	PropDouble dSideGap(2,U(0),T("Gap"));
	PropInt nColor (1,11,T("Color"));

	String sArScript[] = {"T-Einfräsung", "BF-Schwalbenschwanzfräsung", T("both"), T("none")};
	PropString sScript(1,sArScript, T("Satellite TSL"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		showDialog();
		//return;
	}	


// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d p0;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	p0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	_Pt0 = p0;

// assigning
	assignToElementGroup(el,TRUE, 0, 'E');


// check attached tsl's
	String sTSLtoCheck[] = {scriptName()};
	int nFound[1];
	TslInst tslList[] = el.tslInstAttached();
	for (int i = 0; i < tslList.length(); i++) {
		String sTSLName = tslList[i].scriptName();
		sTSLName.makeUpper();
		// flag list of tsl's to check if aleady attached to element
		int nCnt;
		for (int j = 0; j < sTSLtoCheck.length(); j++){
			String sTSLNameToCheck = sTSLtoCheck[j];
			sTSLNameToCheck.makeUpper();
			if (sTSLName == sTSLNameToCheck){
				nFound[nCnt]++;
				nCnt++;
			}
		}// next j
	}// next i

	if (nFound[0] > 1){
		reportMessage("\n" + el.number() + T("already linked to ") + scriptName());
		eraseInstance();
		return;
	}



// collect beams and sheets
	Beam bm[0];
	bm = el.beam();

	Beam bmHor[0];
	bmHor = vy.filterBeamsPerpendicularSort(bm);

	Beam bmVer[0];
	bmVer = vx.filterBeamsPerpendicularSort(bm);

	Beam bmDove[0];
	for (int i = 0; i < bmVer.length(); i++){
		if (bmVer[i].name("hsbId") == "114")
			bmDove.append(bmVer[i]);
		else if (sIncludeCornerBeams == sArNY[1])
			if(bmVer[i].name("hsbId") == "24" || bmVer[i].name("hsbId") == "18")
				bmDove.append(bmVer[i]);
	}

	for (int i = 0; i < bmDove.length(); i++)
		bmDove[i].setColor(99);


// loop over all dove beams
	double dHZn0 = el.zone(0).dH();
	for (int i = 0; i < bmDove.length(); i++){

		// enlarge valid dove beams
		if (bmDove[i].dD(vz) == dHZn0){
			bmDove[i].setD(vz, dHZn0 + dStretch);
			bmDove[i].transformBy(-vz * 0.5 * dStretch);
		}

		if (_bOnInsert || _bOnElementConstructed) {
			// insert slaves
			Vector3d vecUcsX ;//= vx;
			Vector3d vecUcsY ;//= vy;
	   		Beam lstBeams[0];
   			Element lstElements[0];
	   		Point3d lstPoints[0];
   			int lstPropInt[0];
	  		double lstPropDouble[0];
	   		String lstPropString[0];
			TslInst tsl;

				// insert studextension mill
				Beam bmFemale[0];
				bmFemale = bmDove[i].filterBeamsTConnection(bm, U(500), TRUE);	

				//for each beam that makes contact, insert a scriptName
				for( int b=0; b<bmFemale .length(); b++){
	   				
	   
					lstBeams.append(bmDove[i]); 		// male beam
	   				lstBeams.append(bmFemale[b]);	// female beam
					lstPropDouble.append(dDepth);
					lstPropDouble.append(dSideGap);
					lstPropInt.append(nColor);
			
					//creat the datebase for TSL instance
	   				if (sScript == sArScript[0] || sScript == sArScript[2])
	   				tsl.dbCreate (sArScript[0], vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString);
				}//end b listBeamsFemale

				// insert BF-Schwalbenschwanzfräsung		
					lstPropDouble.setLength(0);
					lstPropInt.setLength(0);
					lstBeams.setLength(0);

					lstBeams.append(bmDove[i]);
					lstElements.append(el);					

	   				if (sScript == sArScript[1] || sScript == sArScript[2])
	   				tsl.dbCreate (sArScript[1], vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString);

		}// end if
	}// next i

eraseInstance();


// on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = el.beam();
		Display dpDebug(32);
		//dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bmDebug.length(); i++)
			dpDebug.draw(bmDebug [i].realBody());

		Sheet shDebug[0];
		shDebug = el.sheet(-1);
		dpDebug.color(40);
		for (int i = 0; i < shDebug.length(); i++)
			dpDebug.draw(shDebug[i].realBody());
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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`$D,33/M7\3Z4FP+Z(J+Y<8X_B-2RB8#`P*:5B2O<SA`47DFC?0I::CK>$
M(-QY)[_Y_P`]_H"9-3$([JBEF.`*`*$TK2OC\`*DK80XC!48+GJ?3V_QHW$5
MZL04`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`.C1I'"J,DTF[`:,4:PKL7EC]YO\_I4ME$JJ%&!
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
&4`%``/_9
`

#End
