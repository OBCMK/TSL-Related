#Version 7
#BeginDescription
Version 1.4   8.10.2007   th@hsb-systems.de
   - Bezugspunkt verändert, alle bemassungsgriffe können ohne Auswirkungen auf andere verschoben werden
Version 1.3   02.08.2005   th@hsb-systems.de
   - neue Option 'Achse' richtet die Maßlinie wahlweise an X-Welt, Y-Welt oder
     an der Richtung zwischen den beiden Refernzpunkten (Frei) aus
Version 1.2   20.06.2005   th@hsb-systems.de
   - die Ausrichtung der Maßkette erfolgt parallel zur X-Richtung des Elementes, kann
     jedoch nachträglich auch rotiert werden. Sind die gewählten Stäbe keinem Element
     zugeordnet ist die Ausrichtung abhängig von den gewählten Referenzpunkten.
  - ist der erste Stab einem Element zugeordnet, so wird die Bemassung auf dem
    Bemassungslayer der Zone 0 gezeichnet
Version 1.1   31.03.2005   th@hsb-systems.de
   - Ausrichtung der Lesbarkeit der Maßlinie an WKS XY-Ebene angepaßt
   - neue Optionen um Maßkette an X/Y-Achse zu spiegeln
Version 1.0   29.03.2005   th@hsb-systems.de
   - erzeugt eine Bemassung von Stäben, welche senkrecht
     zu einer frei wählbaren Linie liegen. Es wird ein variables
     Maß von der Stabachse links und rechts vermaßt
   - optional können beim Einfügen zusätzliche Maßpunkte gewählt
     werden
   - mit dem Befehl 'Werkzeuge einbinden' (HSB_LINKTOOLS) können
     auch nachträglich Stäbe der Bemassung hinzugefügt werden
   - die Variablen des Bemassungsabstands und des Maßlinienabstands
     stehen nur zum Zeitpunkt des Einfügens zur Verfügung, jedoch sind
     die Abstände über die Griffe zu editieren






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents

// basics and props
	U(1,"mm");
	

	PropInt nColor (1,171,T("Color"));
	//PropInt nCOPYINT(2,1,T("COPYINT"));

	//PropDouble dCOPYDOUBLE(0,U(1),T("COPYDOUBLE"));
	PropDouble dDimOffset(0,U(10),T("Dimension Gap"));
	PropDouble dDimLineOffset(1,U(400),T("Distance Dimline"));
	
	String sArNY[] = {T("No"), T("Yes")};
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	//PropString sCOPYSTRING(1,"COPYSTRING",T("COPYSTRING"));

	String sArAxis[] = {T("X-Axis"), T("Y-Axis"), T("Free")};
	PropString sAxis(3,sArAxis,T("Alignment"));
	String sArFlip[] = {T("unchanged"), T("mirrored")};
	PropString sFlipPropX(1,sArFlip,T("Mirror X-Axis"));
	PropString sFlipPropY(2,sArFlip,T("Mirror Y-Axis"));


// bOnInsert
	if(_bOnInsert){
		showDialog();	
		
	// collect beams
		PrEntity ssE("select a set of beams", Beam());
  		if (ssE.go())
    		_Beam = ssE.beamSet();		
		
	// insertion point
		_PtG.append(getPoint(T("Select first reference point")));	
		_PtG.append(getPoint(T("Select second reference point. (defines direction)")));	
		
	// check if beam belongs to an element
		Vector3d vxEl, vyEl, vzEl;
		Point3d ptElOrg;
		if (_Beam.length() > 0){
			Element el;
			el = _Beam[0].element();
			if (el.bIsValid()){	
				ptElOrg = el.ptOrg();
				vxEl = el.coordSys().vecX();
				vyEl = el.coordSys().vecY();
				vzEl = el.coordSys().vecZ();
				_PtG[1] = _PtG[0] + vxEl * vxEl.dotProduct(_PtG[1] - _PtG[0]);
			}
		}	
		
	// get mid point of all selected beams
		Point3d ptMid, ptCen[0];
		for (int i = 0; i < _Beam.length(); i++)
			ptCen.append(_Beam[i].ptCen());
		ptMid.setToAverage(ptCen);
		
		// declare vecs
		Vector3d vx,vy,vz;
		vx = _PtG[1] - _PtG[0];
		vx.normalize();

		vz =_ZW;	
		vy =vx.crossProduct(vz);
	
		// flip vy if necess.
		int nFlip = 1;
		if (vy.dotProduct(ptMid - _PtG[0]) < 0){
			vy = -vy;	
			nFlip = -1;
		}
	
	// get grip for dimline location
		//if (_PtG.length() < 2)
			_Pt0 = _PtG[0] - vy * dDimLineOffset;		
		
		
	// append extragrips	
		while (1) {
			PrPoint ssP2("\nSelect additional point"); 
			if (ssP2.go()==_kOk)// do the actual query
	      	_PtG.append(ssP2.value()); // append the selected points to the list of grippoints _PtG
		   else  // no proper selection
		      break; // out of infinite while
		}
		
		
		return;

	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

	int nFlipPropX = 1;
	int nFlipPropY = 1;
	if (sFlipPropX == sArFlip[1])
		nFlipPropX = -1;
	if (sFlipPropY == sArFlip[1])
		nFlipPropY = -1;



// set readonly
	dDimOffset.setReadOnly(TRUE);
	dDimLineOffset.setReadOnly(TRUE);
	
// get mid point of all selected beams
	Point3d ptMid, ptCen[0];
	for (int i = 0; i < _Beam.length(); i++)
		ptCen.append(_Beam[i].ptCen());
	ptMid.setToAverage(ptCen);
	ptMid.vis(2);

//Axis
	int nAxis = sArAxis.find(sAxis,0);

// declare standards
	Vector3d vx,vy,vz;

	if (nAxis == 0)	
		vx = _XW;
	else if (nAxis == 1)
		vx = _YW;
	else{	
		vx = _PtG[1] - _PtG[0];
		vx.normalize();
	}
	
	vz =_ZW;	
	vy =vx.crossProduct(vz);
	
// flip vy if necess.
	int nFlip = 1;
	if (vy.dotProduct(ptMid - _PtG[0]) < 0){
		vy = -vy;	
		nFlip = -1;
	}
	
	vx.vis(_Pt0, 1);
	vy.vis(_Pt0, 3);
	vz.vis(_Pt0, 150);	

// get grip for dimline location
	//if (_PtG.length() < 2)
	//	_PtG.append(_Pt0 - vy * dDimLineOffset);

// add dim grips dependent from beams
	for (int i = 0; i < _Beam.length(); i++){
		if (!_Map.hasEntity(_Beam[i].handle())){
			_PtG.append(_Beam[i].ptCen() - vx * 0.5 * dDimOffset);
			_PtG.append(_Beam[i].ptCen() + vx * 0.5 * dDimOffset);
			_Map.setEntity(_Beam[i].handle(),_Beam[i]);
		}
	}	
	

// compare vx with _XW
	int nFlipX = 1, nFlipY = 1;
	double dDotX = vx.dotProduct(_XW);
	double dDotY = vy.dotProduct(_XW);

	if (dDotX == 0 && dDotY == 1){
		if (!vx.isCodirectionalTo(_YW)){
			nFlipX = -1;	
			nFlipY = -1;	
		}
		else
			nFlipY = -1;	
	}
	else if (dDotX == -1 && dDotY == 0){
		nFlipX = -1;
		if (!vx.isCodirectionalTo(_XW) && !vy.isCodirectionalTo(_YW))
			nFlipY = -1;	
		//nFlipY = -1;	
	}
	else if (dDotX == 1 && dDotY == 0){
		if (!vy.isCodirectionalTo(_YW))
			nFlipY = -1;
	}
	else if (dDotX > 0 && dDotY > 0){
		if (dDotX < dDotY) 
			nFlipY = -1;
	}
	else if (dDotX < 0 && dDotY < 0){
		if (vx.dotProduct(_XW) < 0 && vy.dotProduct(_YW) > 0)
			nFlipX = -1;	
		else{
			nFlipX = -1;
			nFlipY = -1;
		}
	}
	else if (dDotX > 0 && dDotY < 0){
		if (!(vx.dotProduct(_XW) > 0 && vy.dotProduct(_YW) > 0))
			nFlipY = -1;
	}
	else if (dDotX < 0 && dDotY > 0){
		//if (dDotX < dDotY) 
		if (vx.dotProduct(_XW) > 0 && vy.dotProduct(_YW) > 0)
			nFlipX = -1;
		else{
			nFlipX = -1;
			nFlipY = -1;
		}

	}

//Dimline
	DimLine dl(_Pt0,nFlipPropX * nFlipX * vx, nFlipPropY * nFlipY * vy);
	Dim dim(dl,_PtG[0], _PtG[1]);
	for (int i = 2; i < _PtG.length(); i++)
		dim.append(_PtG[i]);

		
//Display
	Display dpPlan(nColor);
	dpPlan.dimStyle(sDimStyle);
	//dpPlan.draw(scriptName(), _PtG[1], vx, vy, 0,0,_kDeviceX);
	dpPlan.draw(dim);	


// assigning
	if (_Beam.length() > 0){
		Element el;
		el = _Beam[0].element();
		if (el.bIsValid()){	
			assignToElementGroup(el,TRUE,0,'D');
		}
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
M!0`4`.R0G!ZD_P!*J]D5=I??^@VI)"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@!Q^X/J?Z4^@^G]>0VD(*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`''[@^I_I3Z#Z?UY#:0@H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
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
E4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#_V0!0
`





#End
