#Version 7
#BeginDescription
Version 1.3   10.04.2006   th@hsbCAD.de
   - neue Optionen für verwendete TSL's
   - das verwendete lokale TSL kann für schräge und alle übrigen Verbindungen
     getrennt gewählt werden
   - verwendete TSL's: T-Einfräsung, hsbT-Markierung
Version 1.2   01.08.2005   th@hsbCAD.de
   - neue Option 'Modus' ersetzt Verfahren der Ausschlußstäbe
   - verfügbare Modi: alle Stäbe, Ausschlußstäbe und Exklusivstäbe
Version 1.1   21.06.2005   th@hsbCAD.de
   - ersetzt TSL 'Element Einfräsung'
   - Filterroutine verbessert bei Mehrfachkontakten an Elementstößen
   - neue Option 'Ausschlußbauteile' erlaubt die Auswahl von Bauteilen
     die keine Verbindung erhalten sollen
Version 1.0
erzeugt an einem/mehreren Elementen eine Einfräsung aller T-Verbindungen
benötigt Satelliten-TSL 'T-Einfräsung'

Version 1.1   11.04.2005   th@hsbCAD.de
   - neue Option 'Bereich hsbIntelliSelect' steuert die Entfernung zum
     nächsten gültigen Bauteil (Vorgabe = 1mm)
   - neue Option 'inkl. schräge Rahmenhölzer' erzeugt auch eine
    Verbindung an schrägen Rahmenhölzern

Version 1.0   02.06.2004   th@hsb-systems.de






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
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};

	PropDouble dDepth(0,U(10),T("Depth"));
	PropDouble dSideGap(1,U(0),T("Gap"));
	PropDouble dIntelliRange(2,U(1),T("Range hsbIntelliSelect"));
	PropInt nColor (1,11,T("Color"));
	PropString sIncludeFrameBms(3,sArNY, T("include sloped beams of frame"),0);
	String sArMode[] = { T("All Beams"), T("Exclude Beams"), T("Exclusive Selection")};
	PropString sMode (2,sArMode, T("Mode"));
	int nMode;
	PropString sExcludeBms (4,sArNY, T("Exclude Beams"));
	String sArTslName[] = {"T-Einfräsung","hsbT-Markierung", T("None")};
	PropString sScriptName(0,sArTslName, T("TSL") + " " + T("Standard"),0);
	PropString sScriptNameSloped(5,sArTslName, T("TSL") + " " + T("sloped beams"),1);	
	PropString sDeleteTSL (1,sArNY, T("Delete Main TSL after insertion"),1);

// on insert
	if (_bOnInsert){
	//   _Pt0 = getPoint ();
		showDialog();
		nMode = sArMode.find(sMode,0);
		String sMsgTxt;
		if (sDeleteTSL == sArNY[0]) 
			_Pt0 = getPoint(T("Select insertion point"));
		if (nMode == 0 || nMode == 1){
			sMsgTxt = T("Select Elements") + "," + T("<ESC> to cancel");	
			while (_Element.length()<1) {//
   			PrEntity ssE(sMsgTxt,Element());
  	  			if (ssE.go()==_kOk) {
					Entity ents[0]; 
					ents = ssE.set();
					for (int i=0; i<ents.length(); i++) 
						if (!ents[i].bIsKindOf(ERoofPlane()))
							_Element.append((Element)ents[i]);	
  	  			}
  	  			else
  	  				break; // out of infinite while
   		 	}
			if (nMode == 1){
				PrEntity ssE(T("Select a set of beams to exclude"), Beam());
				if (ssE.go())
    				_Beam = ssE.beamSet();
			}	
		}
		else{ // nMode == 2
			PrEntity ssE(T("Select a set of exclusive beams to connect"), Beam());
			if (ssE.go())
    			_Beam = ssE.beamSet();
			for (int i = 0; i < _Beam.length(); i++){
				Element elBm = _Beam[i].element();
				if (elBm.bIsValid() && _Element.find(elBm) == -1)
					_Element.append(elBm);
			}	
		}
		return;
	}


// stop cond.
	if (_Element.length() <= 0) {
		eraseEntity();
		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(11);

//set mode int
	nMode = sArMode.find(sMode,0);
	
// declare standards
	Element el[0];
	Vector3d vx[0], vy[0], vz[0];
	Point3d p0[0];
	for (int i = 0; i < _Element.length(); i++) {
		el.append(_Element[i]);
		vx.append(el[i].coordSys().vecX());
		vy.append(el[i].coordSys().vecY());
		vz.append(el[i].coordSys().vecZ());
		p0.append(el[i].coordSys().ptOrg());
	}

// loop over elements
for (int e = 0 ; e < el.length(); e++) {
	Beam bm[0], bmAll[0];
	bmAll = el[e].beam();
	for (int i = 0; i < bmAll.length();i++) {
		bm.append(bmAll[i]);	
   	/*int bBmFound = FALSE;
		for (int j = 0; j < _Beam.length();j++)
			if (bmAll[i] == _Beam[j])
				bBmFound = TRUE;
		if (!bBmFound)*/		
	}
	
	
	for (int i = 0; i < bm.length();i++) {
		//initial setting ----------------------  
   	Beam listBeamsFemale[0];		//Female beams

		//T connection
		int bOverWriteExisting = TRUE;	//TRUE=>Overwrite,  FALSE=>Not Overwrite
		double dRange = dIntelliRange;		//ExtendDistanceAllowed
		for (int j = 0; j < bm.length();j++)
			if (bm[i].hasTConnection(bm[j], dRange,bOverWriteExisting))
				listBeamsFemale.append(bm[j]);

		//if(_bOnDebug)
			//for (int j = 0; j < listBeamsFemale .length();j++) listBeamsFemale[j].setColor(4);

		//for each beam that makes contact, insert a scriptName
		for( int b=0; b<listBeamsFemale.length(); b++){
	   	Vector3d vecUcsX = vx[e];
			Vector3d vecUcsY = vy[e];
	   	Beam lstBeams[0];
   		Element lstElements[0];
	   	Point3d lstPoints[0];
   		int lstPropInt[0];
	  		double lstPropDouble[0];
	   	String lstPropString[0];
	   
			//not needed to define any points in the list lstPoints

			if ((!(
				bm[i].name("hsbId") == "3" || 
				bm[i].name("hsbId") == "5" )) || 
				sIncludeFrameBms == sArNY[1]){
					Body bdMale(bm[i].ptCen(), bm[i].vecX(),bm[i].vecY(),bm[i].vecZ(), 
									bm[i].dL() + 2 * dRange, 0.5 * bm[i].dW(), 0.5 * bm[i].dH(),0,0,0);
					Body bdFemale(listBeamsFemale[b].realBody());
					if (bdMale.hasIntersection(bdFemale)){
						
	   				TslInst tsl;	
						String sScript;
	   				lstBeams.append(bm[i]); 		// male beam
	   				lstBeams.append(listBeamsFemale[b]);	// female beam	
						//reportNotice("\n" + bm[i].posnum() + "/" + listBeamsFemale[b].posnum());
						if (listBeamsFemale[b].name("hsbId") == "3" || listBeamsFemale[b].name("hsbId") == "5")
							sScript = sScriptNameSloped;		
						else
							sScript = sScriptName;						
						
						
						if (sScript == sArTslName[1])
						{
							lstPropString.append(T("contact face"));		// side
							lstPropString.append("");							// text
							lstPropString.append(T("center"));				// textposition
							lstPropString.append(T("center"));				// textalignment
																		
							lstPropInt.append(0);								// HH directiom	
						}
						else if(sScript == sArTslName[0])
						{
							lstPropDouble.append(dDepth);
							lstPropDouble.append(dSideGap);
							lstPropInt.append(nColor);
							sScript = sScriptName;							
						}						

						//creat the datebase for TSL instance
						if (nMode == 0 ||
							(nMode == 1 && _Beam.find(bm[i]) == -1 && _Beam.find(listBeamsFemale[b]) == -1) ||
							(nMode == 2 && _Beam.find(bm[i]) > -1) &&
							sScript != sArTslName[2])
		   				tsl.dbCreate (sScript, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, 
								lstPropInt, lstPropDouble, lstPropString);
					}
			}// end if
		}//end b listBeamsFemale
	}//end i bm
// on debug
	if (_bOnDebug){
		//Display dpDebug(-1);
		Display dpDebug(32);
		dpDebug.draw(scriptName(), _Pt0, _XW, _YW,1,1,_kDeviceX);
		for (int i = 0; i < bm.length(); i++){
			if (bm[i].vecX().isParallelTo(vx[e]))
				dpDebug.color(171);
			else
				dpDebug.color(32);
			dpDebug.draw(bm[i].realBody());
		}


	}	
}//end e


	

if (sDeleteTSL == sArNY[1]) eraseInstance();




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
;;?Z]?Q_E5+<EE^J)"@`H`*`"@`H`*`"@`/_9
`



#End
