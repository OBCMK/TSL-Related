#Version 8
#BeginDescription
Version 1.8   08.10.2008   th@hsbCAD.de
Version 1.7   07.10.2008   th@hsbCAD.de
   - neue Option um Langloch und/oder Bohrungsverkürzung in bestimmten Bauteilen ausführen zu lassen
Version 1.6   31.03.2008   th@hsbCAD.de
   - neue Option 'Verteilungsmodus' erlaubt gleichmäßige oder feste Rasterverteilung
Version 1.5   12.10.2005   th@hsbCAD.de
   - Referenzbohrung mittig
Version 1.4   11.10.2005   th@hsbCAD.de
   - Tiefe der Referenzbohrung auf 5mm gesetzt
Version 1.3   11.10.2005   th@hsbCAD.de
   - optionale Eingabe eines Refernzpunktes möglich. Bei Auswahl eines Referenzpunktes wird eine
     Referenzbohrung am Referenzpunkt erzeugt
Version 1.2   21.06.2005   th@hsbCAD.de
   - neuer Auswahlmechanismus läßt auch die Auswahl mehrer übereinander liegender
     Bauteile zu. Jedes Bauteil erhält eigene Bohrungen.
Version 1.1   20.06.2005   th@hsb-systems.de
   - neue Option 'Bohrung verkürzen' erzeugt eine um dieses Maß verkürzte
     Bohrung. Diese Option kann dazu verwendet werden eine eindeutige
     Bohrungsrichtung auf der HH zu erzwingen.
Version 1.0   18.08.2004   th@hsb-systems.de
   - erzeugt eine Verteilung an Bohrungen in einem Stab mit Hilfe des
     tsl's BF-BALKENBOHRUNG. Dieses tsl muss in der Zeichnung
    vorhanden sein









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 8
#KeyWords 
#BeginContents
/// <summary>
/// Creates a drill distribution between one or multiple beams. drills can be regular drills
/// but also elongated or shortened drills are supported

/// <insert>
/// Select the tsl and one or multiple beams. Then pick start and end point of distribution and
/// optional give a reference point for the ref-drill
/// </insert>

/// <remark>
/// This tsl requires the tsl BF-Balkenbohrung
/// </remark>


// basics and props
	U(1,"mm");

	int nDebug = false;
	String sArVertical[] = {T("|None|"),T("|Bottom Beam|"), T("|All Beams|"), T("|Top Beam|")};		
	PropDouble dDiam(0, U(13), T("Diameter"));
	PropDouble dDist0(1, U(250), T("Distance from startpoint"));
	PropDouble dDist1(2, U(250), T("Distance from endpoint"));
	PropDouble dDistEdge(3, U(70), T("Distance from edge"));
	PropDouble dMaxDist(4, U(1250), T("Distance between drills"));
	PropDouble dDrillShorten(5, U(0), T("|Shorten Drill|"));
	PropString sShortenOf(4, sArVertical, T("|Shorten Drill|") + " " + T("|of|"));
		
	String sArNY[] = {T("|No|"), T("|Yes|")};
	//PropString sDrillElongated (0, sArNY, T("|elongated drill|"),1);
	PropString sElongatedIn(0, sArVertical, T("|elongated drill|") + " " + T("|in|"));

	String sArDir[] = {T("Right"), T("Top"), T("Left"), T("Bottom")};
	PropString sDirection (1, sArDir, T("Direction"),1);
	String sArMode[] = {T("|Even Distribution|"), T("|Fixed Distribution|")};
	PropString sMode (3, sArMode, T("|Distribution Mode|"));
	
	//Hier beginnt die Definition der Verbindungsmittel  // start of hardware definition
	// um einen Eintrag zu ergänzen, in ALLEN Listen den gewünschten Eintrag ergänzen
	String sHWType[] = { "", T("Screw"), T("Screw"), T("Bolt"), T("Bolt")};//Typ
	String sHWDesc[] = { "", T("Schlüsselschraube 16 x 220"), T("Schlüsselschraube 16 x 260"), T("Stehbolzen kurz"), T("Stehbolzen lang")};//Beschreibung 
	String sHWModel[] = { "", T("16 x 220"),T("16 x 260"), T("kurz"), T("lang")};//Model
	String sHWMaterial[] = {"", T("Steel"), T("Steel"), T("Steel"), T("Steel")};//Material
	String sHWNotes[] = {"", T("Montage"), T("Montage"), T("Montage"), T("Montage")};//Notizen
	double dHWLength[] = {0, U(220), U(260), U(220), U(220)};//Länge
	double dHWDiam[] = {0,U(16), U(16), U(16), U(16)};//Durchmesser
	//Ende Listen

	PropString sHardware (2, sHWDesc, T("Hardware"));

// at time of insertion
	if(_bOnInsert) 
	{	
		PrEntity ssE(T("Select a set of beams "), Beam());
  		if (ssE.go())
    		_Beam = ssE.beamSet();
		if (_Beam.length() == 0){
			eraseInstance();
			return;
		}
		if (_Beam[0].dW() <= U(70))
			sHardware.set(sHWDesc[1]);
		else
			sHardware.set(sHWDesc[2]);

		showDialog();

		_Pt0 = _Beam[0].ptCen();
		_PtG.append(getPoint("\n" + T("select startpoint")));
		_PtG.append(getPoint("\n" + T("select endpoint")));
		

		PrPoint ssP("\n" + T("Select optional reference point")); 
	   if (ssP.go()==_kOk && _PtG.length() < 3)// do the actual query
			_PtG.append(ssP.value()); // retrieve the selected point

		//_PtG.append(getPoint("\n" + T("select first reference point of dimension")));
		//_PtG.append(getPoint("\n" + T("select second reference point of dimension")));

// remove comment for debugging
		return;
	}

// ints
	int nMode = sArMode.find(sMode,0);
	// get the elongation type
	int nElongateIn = sArVertical.find(sElongatedIn,0);
	int nShortenOf= sArVertical.find(sShortenOf,0);
		
// order beams in vz
	Vector3d vx, vy, vz;
	
	// prefer the element coord sys if top selected
	if (_Beam[0].element().bIsValid() && sDirection == sArDir[1])
	{
		vz = _Beam[0].element().vecY();
		vy = _Beam[0].element().vecZ();		
	}
	else
	{
		vz = _Beam[0].vecZ();
		vy = _Beam[0].vecY();
	}
	_Beam = vz.filterBeamsPerpendicularSort(_Beam);

// loop over all beams
	for(int b = 0; b < _Beam.length(); b++)
	{
		_Pt0 = _Beam[b].ptCen();
		
	// some vectors
		Vector3d  vxT, vyT, vzT;
		// 
		_PtG[1] =  _PtG[1] - vy.dotProduct(_PtG[1] - _PtG[0]) * vy - vz.dotProduct(_PtG[1] - _PtG[0]) * vz;
		_PtG[1].vis(1);
		vx = _PtG[1] - _PtG[0]; vx.normalize();
		vx.vis(_PtG[0],1);
		
		//redim y and z
		/*vz = _Beam[b].vecD(_ZW);
		vy = vz.crossProduct(vx);*/
		vy.vis(_PtG[0],3);
		vz.vis(_PtG[0],150);


		// reposition grips
		Point3d pG0 = _PtG[0];
		Vector3d vyOff, vzOff;
		if (sDirection == sArDir[0]){ // right
			vyOff = -vy * 0.5 * _Beam[b].dD(vy);
			vzOff = (0.5 * _Beam[b].dD(vz) - dDistEdge) * vz;
			vxT = -vy;
		}
		else if (sDirection == sArDir[1]){ // top
			vyOff = vz * 0.5 * _Beam[b].dD(vz);
			vzOff = (0.5 * _Beam[b].dD(vy) - dDistEdge) * vy;
			vxT = vz;
		}
		else if (sDirection == sArDir[2]){ // left
			vyOff = vy * 0.5 * _Beam[b].dD(vy);
			vzOff = (0.5 * _Beam[b].dD(vz) - dDistEdge) * vz;
			vxT = vy;
		}
		else if (sDirection == sArDir[3]){ // bottom
			vyOff = -vz * 0.5 * _Beam[b].dD(vz);
			vzOff = (-0.5 * _Beam[b].dD(vy) + dDistEdge) * vy;
			vxT = -vz;
		}

		_PtG[0] = _PtG[0] - vy.dotProduct(_PtG[0] - _Pt0) * vy - vz.dotProduct(_PtG[0] - _Pt0) * vz + vyOff + vzOff;
		_PtG[0].vis(3);
	
		if (_PtG.length() > 2)
			_PtG[2] = _PtG[2] - vy * vy.dotProduct(_PtG[2] - _Pt0);
	

	
	// get distribution
		double dTotalDist = abs(vx.dotProduct(_PtG[0] - _PtG[1])) - dDist0 - dDist1;
		double dNumDrills = dTotalDist  / dMaxDist;
		int nNumDrills = dNumDrills;
		if (nNumDrills == 0){
			return;
			eraseInstance();
		}
		if (nMode == 0 && dNumDrills > nNumDrills) nNumDrills++;
		double dDrDist;
		if (nMode == 0)
			dDrDist = dTotalDist / nNumDrills;
		else if (nMode == 1)
			dDrDist = dMaxDist;
	// declare varias for tsl
		String strScriptName = "BF-Balkenbohrung"; // name of the script
		Vector3d vecUcsX = vx;
		Vector3d vecUcsY = vy;
		Beam lstBeams[0];
		Element lstElements[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];

		lstBeams.append(_Beam[b]); // will become _Beam0
	
	
		lstPropDouble.append(dDiam);
	// elongation
		if((nElongateIn==1 && b==0) || (nElongateIn==2) || (nElongateIn==3 && b==_Beam.length()-1))
			lstPropString.append(sArNY[1]);		
		else
			lstPropString.append(sArNY[0]);			
		lstPropString.append(sArNY[0]);
		lstPropString.append(sHardware);
	// shorten drill
		double dShortenOf;
		if((nShortenOf==1 && b==0) || (nShortenOf==2) || (nShortenOf==3 && b==_Beam.length()-1))
			dShortenOf = 	dDrillShorten;		

	// set distribution
		Point3d pSet;
		pSet = _PtG[0] + vx * dDist0;
		lstPoints.append(pSet); 
		lstPoints.append(pSet - vxT * (_Beam[b].dD(vxT) - dShortenOf )); 
	
		TslInst tsl;
		if (!nDebug)
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString ); // create new instance
		for (int i = 0; i < nNumDrills; i++){
			pSet.transformBy(vx * dDrDist);
			pSet.vis(i);
			lstPoints.setLength(0);
			lstPoints.append(pSet); 
			lstPoints.append(pSet - vxT * (_Beam[b].dD(vxT) - dShortenOf )); 
			if (!nDebug)		
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString ); // create new instance
		}


		if (_PtG.length() > 2){
			// reference drill
			lstPoints.setLength(0);
			pSet = _PtG[2] + (0.5 * _Beam[b].dD(vz) - vz.dotProduct(_PtG[2] - _Pt0)) * vz;
			lstPoints.append(pSet); 
			lstPoints.append(pSet - vxT * U(5)); 
			lstPropString[0] = sArNY[0];		
			if (!nDebug)
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString ); // create new instance
		}
		
	}//next b
	
	// add comment /* for debugging	
	//}
	if (!nDebug)
		eraseInstance();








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
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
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
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0!+5$!0`A8#W-%P2N,+$U-RDK"4#"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@"4D#K5$;C"Q/3BE<I(;2&%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
.`%`!0`4`%`!0`4``_]D%
`








#End
