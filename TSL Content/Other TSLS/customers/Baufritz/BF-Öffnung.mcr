#Version 8
#BeginDescription
/// Version 2.19   11.05.2010   th@hsbCAD.de
/// bugfixes Trapezfenster














#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 19
#KeyWords 
#BeginContents
/// <summary Lang=de>
///    - definiert Öffnungsdetails für die Öffnungsformen
///         > rund
///         > gleichseitiges Dreieck
///         > rechtwinkliges Dreieck
///         > Trapez
///    - bei eingen Formen sind bestimmte Parameter nicht verfügbar
///    - bei der Form 'rund' wird für die Plattenzonen nur der 'Abstand unten'
///      verwendet und die Lage der seitlichen Stiele kann nur über das TSL
///      gesteuert werden
/// </summary>

/// History
/// Version 2.19   11.05.2010   th@hsbCAD.de
/// bugfixes Trapezfenster
/// Version 2.18   20.04.2010   th@hsbCAD.de
/// Abstand linker und rechter Ständer an Trapezfenster ergänzt
/// Version 2.17   20.04.2010   th@hsbCAD.de
/// bugfixes Trapezfenster
/// Version 2.16   31.03.2010   th@hsbCAD.de
///    - bei ungültigen Öffnung und/oder Elementen wird die Bearbeitung entfernt
///    - Rähmverlängerung Trapezfenster
/// Version 2.15   23.08.2006   th@hsbCAD.de
///    - Länge Sturzholz bei Trapezöffnungen korrigiert
/// Version 2.14   01.03.2006   th@hsbCAD.de
///    - Lage Zargenholz bei wandübergreifenden Öffnungen korrigiert
/// Version 2.13   29.02.2006   th@hsbCAD.de
///    - Korrektur Schwellholz
///    - Zargenholz oben wird bei wandübergreifenden Öffnungen generiert
/// Version 2.12   29.02.2006   th@hsbCAD.de
///    - Parameterübergabe Zargenabstand für BF-Giebelöffnung ergänzt
/// Version 2.11   29.02.2006   th@hsbCAD.de
///    - Detailüberschreibung entfernt
///    - neue Optio 'Zone -3' berechnet umlaufenden Abstand in dieser Zone
/// Version 2.10   29.02.2006   th@hsbCAD.de
///    - bugFix Trapezfenster
///    - Detailüberschreibung sofern vorhanden
/// Version 1.9   13.02.2006   th@hsbCAD.de
///    - bugFix Trapezfenster
///    - bugFix Volumendarstellung Rundfenster
///    - CNC-Bearbeitung Rundfenster ist Bohrung
/// Version 1.8   06.09.2005   th@hsbCAD.de
///    - optionale Auswahl einer Giebelspitze
///    - Datenübergabe für Giebelspitze
/// Version 1.7   06.09.2005   th@hsbCAD.de
///    - CNC Bearbeitungen von geschoßübergreifende Öffnungen werden für gerade
///      Teilsegmente der Hauptwand unterstützt 
/// Version 1.6   05.09.2005   th@hsbCAD.de
///    - Vorzeichen der Abstandsmaße bei Rundfenstern geändert
/// Version 1.5   01.08.2005   th@hsbCAD.de
///    - Unabhängigkeit der Zeichnungsrichtung bei Trapezfenstern erzwungen
/// Version 1.4   21.06.2005   th@hsbCAD.de
///    - neue Option 'CNC Zone -1 unten' erzwingt eine Sägelinie unten
///    - Abstandsmaß Sturzholz bei Trapezform korrigiert
/// Version 1.3   11.04.2005   th@hsbCAD.de
///    - bugFix. seitl. Stiele rechtwinkliges Dreieck, parametrisch erfasst
/// Version 1.2   11.04.2005   th@hsbCAD.de
///    - neue Option 'CNC in Zone xx' steuert die CNC Bearbeitung in der
///      gewählten Zone
///    - neue Option 'Typ' steuert die unterschiedliche CNC Bearbeitung für
///      den gewählten Typ (Tür, Fenster, Öffnung)
///    - bugFix. seitl. Stiele rechtwinkliges Dreieck
/// Version 1.1   06.04.2005   th@hsbCAD.de
///    - neue Parameter je Zone für:
///         > CNC Extratiefe
///         > Freistich
///         > Werkzeugindex
///    - Plattenrückschnitt und Lage Sturz für Typ 'rund' korrigiert
///    - Lage Sturz für Typ 'gleichschenkliges Deieck' korrigiert
///    - Bauteilerzeugung für Typ 'rechtwinkliges Deieck' korrigiert
///    - Bauteilerzeugung für Typ 'Trapez' korrigiert
///    - Lage der Balken auch nachträglich über Parameter einstellbar
///    - Textvisualisierung unterdrückt, das TSL kann nun mehr nur über die
///      Säge/Fräslinien gewählt werden
/// Version 1.0   05.04.2005   th@hsbCAD.de
///    - definiert Öffnungsdetails für die Öffnungsformen
///         > rund
///         > gleichseitiges Dreieck
///         > rechtwinkliges Dreieck
///         > Trapez
///    - bei eingen Formen sind bestimmte Parameter nicht verfügbar
///    - bei der Form 'rund' wird für die Plattenzonen nur der 'Abstand unten'
///      verwendet und die Lage der seitlichen Stiele kann nur über das TSL
///      gesteuert werden

// basics and props
	U(1,"mm");
	double dEps = U(.1);
	int bDebug = 0;
	
	//int nArZn[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	String sArNY[] = {T("No"), T("Yes")};

	PropDouble z0_bot(0,U(5), T("Zone") + " 0: " + T("bottom"));
	PropDouble z0_left(11,U(14), T("Zone") + " 0: " + T("left"));
	PropDouble z0_top(22,U(14), T("Zone") + " 0: " + T("top"));
	PropDouble z0_right(33,U(14), T("Zone") + " 0: " + T("right"));

	PropDouble z1_bot(1,U(5), T("Zone") + " 1: " + T("bottom"));
	PropDouble z1_left(12,U(5), T("Zone") + " 1: " + T("left"));
	PropDouble z1_top(23,U(5), T("Zone") + " 1: " + T("top"));
	PropDouble z1_right(34,U(5), T("Zone") + " 1: " + T("right"));

	PropDouble z2_bot(2,U(10), T("Zone") + " 2: " + T("bottom"));
	PropDouble z2_left(13,U(0), T("Zone") + " 2: " + T("left"));
	PropDouble z2_top(24,U(0), T("Zone") + " 2: " + T("top"));
	PropDouble z2_right(35,U(0), T("Zone") + " 2: " + T("right"));

	PropDouble z3_bot(3,U(23), T("Zone") + " 3: " + T("bottom"));
	PropDouble z3_left(14,U(23), T("Zone") + " 3: " + T("left"));
	PropDouble z3_top(25,U(23), T("Zone") + " 3: " + T("top"));
	PropDouble z3_right(36,U(23), T("Zone") + " 3: " + T("right"));

/*	PropDouble z4_bot(4,U(0), T("Zone") + " 4: " + T("bottom"));
	PropDouble z4_left(15,U(0), T("Zone") + " 4: " + T("left"));
	PropDouble z4_top(26,U(0), T("Zone") + " 4: " + T("top"));
	PropDouble z4_right(37,U(0), T("Zone") + " 4: " + T("right"));

	PropDouble z5_bot(5,U(0), T("Zone") + " 5: " + T("bottom"));
	PropDouble z5_left(16,U(0), T("Zone") + " 5: " + T("left"));
	PropDouble z5_top(27,U(0), T("Zone") + " 5: " + T("top"));
	PropDouble z5_right(38,U(0), T("Zone") + " 5: " + T("right"));
*/
	PropDouble z6_bot(6,U(5), T("Zone") + " -1: " + T("bottom"));
	PropDouble z6_left(17,U(14), T("Zone") + " -1: " + T("left"));
	PropDouble z6_top(28,U(14), T("Zone") + " -1: " + T("top"));
	PropDouble z6_right(39,U(14), T("Zone") + " -1: " + T("right"));

	PropDouble z8(40,U(50), T("Zone") + " -3");
/*	PropDouble z7_bot(7,U(0), T("Zone") + " -2: " + T("bottom"));
	PropDouble z7_left(18,U(0), T("Zone") + " -2: " + T("left"));
	PropDouble z7_top(29,U(0), T("Zone") + " -2: " + T("top"));
	PropDouble z7_right(40,U(0), T("Zone") + " -2: " + T("right"));

	PropDouble z8_bot(8,U(0), T("Zone") + " -3: " + T("bottom"));
	PropDouble z8_left(19,U(0), T("Zone") + " -3: " + T("left"));
	PropDouble z8_top(30,U(0), T("Zone") + " -3: " + T("top"));
	PropDouble z8_right(41,U(0), T("Zone") + " -3: " + T("right"));

	PropDouble z9_bot(9,U(0), T("Zone") + " -4: " + T("bottom"));
	PropDouble z9_left(20,U(0), T("Zone") + " -4: " + T("left"));
	PropDouble z9_top(31,U(0), T("Zone") + " -4: " + T("top"));
	PropDouble z9_right(42,U(0), T("Zone") + " -4: " + T("right"));

	PropDouble z10_bot(10,U(0), T("Zone") + " -5: " + T("bottom"));
	PropDouble z10_left(21,U(0), T("Zone") + " -5: " + T("left"));
	PropDouble z10_top(32,U(0), T("Zone") + " -5: " + T("top"));
	PropDouble z10_right(43,U(0), T("Zone") + " -5: " + T("right"));

	double dAllBot[] = { z0_bot,z1_bot, z2_bot, z3_bot, z4_bot, z5_bot, z6_bot, z7_bot, z8_bot, z9_bot, z10_bot};
	double dAllLeft[] = { z0_left, z1_left, z2_left, z3_left, z4_left, z5_left, z6_left, z7_left, z8_left, z9_left, z10_left};
	double dAllRight[] = { z0_right, z1_right, z2_right, z3_right, z4_right, z5_right, z6_right, z7_right, z8_right, z9_right, z10_right};
	double dAllTop[] = { z0_top, z1_top, z2_top, z3_top, z4_top, z5_top, z6_top, z7_top, z8_top, z9_top, z10_top};
*/

/*	double dAllBot[0] = { z0_bot,z1_bot, z2_bot, z3_bot, z6_bot};
	
	double dAllRight[0] = { z0_right, z1_right, z2_right, z3_right, z6_right};
	double dAllTop[0] = { z0_top, z1_top, z2_top, z3_top, z6_top};
*/
	double dAllLeft[] = { z1_left, z2_left, z3_left,  z6_left};
	double dAllZ1[0], dAllZ2[0], dAllZ3[0], dAllZ_1[0];

	String sArCNCType[] = {T("Window"), T("Opening"), T("Door")};
	PropString sCNCType(5, sArCNCType, T("Type"));

	PropString sCNCZone1(6, sArNY, T("CNC") + " " + T("Zone") + " 1",1);
	PropString sCNCZone2(7, sArNY, T("CNC") + " " + T("Zone") + " 2",1);
	PropString sCNCZone3(8, sArNY, T("CNC") + " " + T("Zone") + " 3",1);
	PropString sCNCZone_1(9, sArNY, T("CNC") + " " + T("Zone") + " -1",1);
	PropString sCNCZone_1bot(10, sArNY, T("CNC") + " " + T("Zone") + " -1" + " " + T("bottom"));
	String sAllCNCZone[] = {sCNCZone1,sCNCZone2,sCNCZone3,sCNCZone_1};

	PropInt nToolingIndex1(2,1, T("Tooling index") + " " + T("Zone") + " 1");
	PropInt nToolingIndex2(3,1, T("Tooling index") + " " + T("Zone") + " 2");
	PropInt nToolingIndex3(4,1, T("Tooling index") + " " + T("Zone") + " 3");
	PropInt nToolingIndex_1(5,1, T("Tooling index") + " " + T("Zone") + " -1");
	int nAllToolingIndex[] = {nToolingIndex1,nToolingIndex2,nToolingIndex3,nToolingIndex_1};

	PropDouble dCNCDepth1(50,U(3),T("Extra CNC Depth") + " " + T("Zone") + " 1");
	PropDouble dCNCDepth2(51,U(3),T("Extra CNC Depth") + " " + T("Zone") + " 2");
	PropDouble dCNCDepth3(52,U(3),T("Extra CNC Depth") + " " + T("Zone") + " 3");
	PropDouble dCNCDepth_1(53,U(-1),T("Extra CNC Depth") + " " + T("Zone") + " -1");
	double dAllCNCDepth[] = {dCNCDepth1,dCNCDepth2,dCNCDepth3,dCNCDepth_1};

	String sArOShoot[] = {T("Without"), T("With")};
	PropString sOShoot1(1, sArOShoot, T("Overshoot") + " " + T("Zone") + " 1");
	PropString sOShoot2(2, sArOShoot, T("Overshoot") + " " + T("Zone") + " 2");
	PropString sOShoot3(3, sArOShoot, T("Overshoot") + " " + T("Zone") + " 3");
	PropString sOShoot_1(4, sArOShoot, T("Overshoot") + " " + T("Zone") + " -1");
	String sAllOShoot[] = {sOShoot1,sOShoot2,sOShoot3,sOShoot_1};

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		if (insertCycleCount()>1) { eraseInstance(); return; }
		_Opening.append(getOpening());
		showDialog();
		if (_Opening.length()<=0)
			return;
		Element el = _Opening[0].element();	
		if (!el.bIsValid()) return;
		_Element.append(el);
		
		PrEntity ssE(T("Select optional Gable Element"), Element());
		 if (ssE.go()) {
	    _Element.append(ssE.elementSet());
	  }
			
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// some ints
	int nOShoot[0];
	for (int i = 0; i < sAllOShoot.length(); i++){
		if (sAllOShoot[i] == sArOShoot[0])
			nOShoot.append(_kNoOverShoot);
		else
			nOShoot.append(_kOverShoot);			
	}

// check ents
	if (_Element.length()<1 || _Opening.length() < 1)
	{
		eraseInstance();
		return;	
	}

// declare standards
	Opening op0 = _Opening[0];
	OpeningSF op = (OpeningSF)op0;
	Element el = _Element[0];	
	if (!el.bIsValid()) return;

	CoordSys cs;
	Vector3d vx,vy,vz;
	Point3d pt0;

	cs = el.coordSys();
	pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// change opSf detail definition if used
	/*if (op.constrDetail() != "")
	{	
		op.setConstrDetail("");
		reportMessage("\n" + op.descrSF() + " " + op.width() + "x" + op.height() + ", " + T("Element") + " " + el.number() + "\n" +
			T("The detail definition will be removed as this tsl will control the properties."))	;	
	}*/
	

// assigning
	assignToElementGroup(el,true,0,'E');

// collect opening data
	_Pt0 = op.coordSys().ptOrg();
	PLine plOp = op.plShape(_Pt0);
	Point3d ptOp[] = plOp.vertexPoints(TRUE);
	int nNumPtOp = ptOp.length();
	Point3d ptOpMid;
	ptOpMid.setToAverage(ptOp);
	for(int i = 0; i < nNumPtOp; i++)
		ptOp[i].vis(i);
	ptOpMid.vis(2);
	plOp.vis(4);
	setDependencyOnEntity(op);

	CoordSys csOp;
	Vector3d vxOp,vyOp,vzOp;
	csOp = op.coordSys();
	vxOp=csOp.vecX();
	vyOp=csOp.vecY();
	vzOp=csOp.vecZ();


	double dOpH, dOpW;
	dOpH = op.height();
	dOpW = op.width();


// guess type from num of points and it's relative location
	int nType = -1;

	//0 = aecOpeningShapeRectangular
	if (nNumPtOp == 2) // possible types: round
		nType = 1;
	else if (nNumPtOp == 3){//possible types: triangle, right Triangle
		double dW0_2 = abs(vx.dotProduct(ptOp[2] - ptOp[0]));
		double dW1_2 = abs(vx.dotProduct(ptOp[2] - ptOp[1]));
		dAllZ1.append(z1_bot);
		dAllZ1.append(z1_top);
		dAllZ1.append(z1_right);

		dAllZ2.append(z2_bot);
		dAllZ2.append(z2_top);
		dAllZ2.append(z2_right);

		dAllZ3.append(z3_bot);
		dAllZ3.append(z3_top);
		dAllZ3.append(z3_right);

		dAllZ_1.append(z6_bot);
		dAllZ_1.append(z6_top);
		dAllZ_1.append(z6_right);
		if (dW0_2 == dW1_2)
			nType = 8;
		else
			nType = 9;
	}
	else if (nNumPtOp == 4){ // possible types: rectangular, oval, trapezoid or rhomb
		dAllZ1.append(z1_bot);
		dAllZ1.append(z1_left);
		dAllZ1.append(z1_top);
		dAllZ1.append(z1_right);

		dAllZ2.append(z2_bot);
		dAllZ2.append(z2_left);
		dAllZ2.append(z2_top);
		dAllZ2.append(z2_right);

		dAllZ3.append(z3_bot);
		dAllZ3.append(z3_left);
		dAllZ3.append(z3_top);
		dAllZ3.append(z3_right);

		dAllZ_1.append(z6_bot);
		dAllZ_1.append(z6_left);
		dAllZ_1.append(z6_top);
		dAllZ_1.append(z6_right);

		double dH0_3 = abs(vy.dotProduct(ptOp[3] - ptOp[0]));
		double dH1_2 = abs(vy.dotProduct(ptOp[2] - ptOp[1]));
		double dOrg_0 = abs(vy.dotProduct(_Pt0 - ptOp[0]));
		double dOrg_1 = abs(vy.dotProduct(_Pt0 - ptOp[1]));
		double dOrg_2 = abs(vy.dotProduct(_Pt0 - ptOp[2]));
		double dOrg_3 = abs(vy.dotProduct(_Pt0 - ptOp[3]));
		double dOpArea = (dH0_3 + dH1_2)/2 * dOpW;
		if (dOpH == dH0_3 && dOpH == dH1_2)//rectangular
			nType = 0;	
		else if (dOpH != dH0_3 && dOpH != dH1_2)//oval,halfround
			if (dOrg_0 == 0 && dOrg_1 == 0)
				nType = 2;	//halfround
			else if (dOrg_0 != 0 && dOrg_1 != 0)
				nType = 1;	//oval 
			else
				nType = 5;	
		else if (dOpH != dH0_3 || dOpH != dH1_2)//trapezoid, quarterround
			if (abs(dOpArea-plOp.area())<dEps)
			{
				nType = 6;//trapezoid	
				dAllZ1.swap(1,3);
					dAllZ2.swap(1,3);
					dAllZ3.swap(1,3);
					dAllZ_1.swap(1,3);
				if (vx.dotProduct(ptOp[1]- ptOp[0]) < 0){
					ptOp.swap(0,1);
					ptOp.swap(2,3);
					
				}
			}				 		
			else{//quarterround
				nType = 3;
			}
				
		
		else //custom
			nType = 13;
	}
	else if (nNumPtOp == 5){//gothic, pentagon
		double dH0_4 = abs(vy.dotProduct(ptOp[4] - ptOp[0]));
		double dH1_2 = abs(vy.dotProduct(ptOp[2] - ptOp[1]));
		double dH0_3 = abs(vy.dotProduct(ptOp[3] - ptOp[0]));
		double dOpArea = (dH0_4 + dH1_2)/2 * dOpW + (dOpW * (dH0_3 - dH0_4))/2;
		double dOpArea0 =plOp.area();
		if (dOpArea <= plOp.area() + U(1) && dOpArea >= plOp.area() - U(1))	
			nType = 7;
		else
			nType = 10;						
	}
	else if (nNumPtOp == 6)//hexagon
		nType = 12;
	else if (nNumPtOp == 8)//octagon
		nType = 11;
	else if (nNumPtOp >= 8)//ellipsis
			nType = 4;		
//Display
	Display dpModel(nColor);
	//display in debug mode
	if (_bOnDebug){
		dpModel.dimStyle(sDimStyle);
		dpModel.draw(scriptName() + " Type" + nType, _Pt0, vx, vy, 0,0,_kDeviceX);
	}
	// display if no cnc tools are selected
	int bNoCNC = TRUE;
	for (int i = 0; i < sAllCNCZone.length();i++)
		if (sAllCNCZone[i] == sArNY[1])
			bNoCNC = FALSE;
	if (bNoCNC)
		dpModel.draw(plOp);

//zone varias
	double dHZo[0];
	Point3d ptZo[0];
	for (int i = -5; i < 6; i++){
		if (i!=0)
			el.setOpeningOverwrite(op,i);
		dHZo.append(el.zone(i).dH());
		ptZo.append(el.zone(i).ptOrg());
	}



// do on insert and on construction_________________________________________________________
	if (_bOnInsert || _bOnElementConstructed || bDebug){
		//construction directives
		//op.setDGapSide(z0_left);
		op.setDGapTop(z0_top);

		// collect beams
		Beam bm[0], bmV[0], bmH[0],bmTop,bmBot, bmOpTopV[0],bmL, bmR, bmOp0, bmOp1, bmTopSloped, bmT;
		bm = el.beam();

	// find horizontal beams within range of opening
		Body bdMid(ptOpMid, vy, vx, vz, U(10000), U(1), U(1000), 0,0,0);
		// top
		bmH = vy.filterBeamsPerpendicularSort(bm);
		for (int i = 0; i < bmH.length(); i++){
			if (bmH[i].envelopeBody().hasIntersection(bdMid) && bmH[i].ptCen().Z() > ptOpMid.Z() && bmH[i].dL() < op.width() + z0_left + z0_right + U(100)){
				_Map.setEntity("bmOpTopH",bmH[i]);
				bmTop = bmH[i];
				//bmTop.setColor(1);	
				break;
			}
		}//next i	

		for (int i = 0; i < bmH.length(); i++){
			if (bmH[i].vecX().isPerpendicularTo(vy)  &&
				 bmH[i].name("beamcode").token(0) == "A")
			{
				_Map.setEntity("bmGableTrapez",bmH[i]);
				break;
			}
		}//next i	
		
		//bot
		bmH = (-vy).filterBeamsPerpendicularSort(bm);
		for (int i = 0; i < bmH.length()-1; i++){
			if (bmH[i].envelopeBody().hasIntersection(bdMid) && 
				 bmH[i].ptCen().Z() < ptOpMid.Z() &&
				 bmH[i].name("beamcode").token(0) != "U"){
				_Map.setEntity("bmOpBotH",bmH[i]);
				bmBot = bmH[i];
			
				break;
			}
		}//next i

	// find sloped top beams within range of opening
		int dZSloped = _Pt0.Z() + U(20000);
		for (int i = 0; i < bm.length(); i++){
			if (!(bm[i].vecX().isParallelTo(vx) || bm[i].vecX().isParallelTo(vy)) && 
				bm[i].type()!=54 && bm[i].type()!=55){
				if (bm[i].envelopeBody().hasIntersection(bdMid)&& bm[i].ptCen().Z() > ptOpMid.Z()){
					if (bm[i].ptCen().Z() < dZSloped){
						_Map.setEntity("bmOpTopSloped",bm[i]);
						bmTopSloped = bm[i];
						bmTopSloped .setColor(5);
						dZSloped = bmTopSloped.ptCen().Z();
					}
				}
			}
		}//next i	

	// find vertical beams within range of opening
		bmV = vx.filterBeamsPerpendicularSort(bm);
		double dDistOp[0];
		dDistOp.append(abs(vx.dotProduct(ptOp[0]-pt0)));
		dDistOp.append(abs(vx.dotProduct(ptOp[1]-pt0)));

		if (dDistOp[0]> dDistOp[1])
			dDistOp.swap(0,1);

		int n = 0;
		int m = 0;
		for (int i = 0; i < bmV.length(); i++){
			double dDistBm = abs(vx.dotProduct(bmV[i].ptCen() -pt0));
			if (dDistBm > dDistOp[0] && dDistBm < dDistOp[1]){
				if (bmV[i].ptCen().Z() > ptOp[0].Z()){
					_Map.setEntity("bmOpTopV" + n,bmV[i]);
					bmOpTopV.append(bmV[i]);
					n++;
					bmV[i].stretchDynamicTo(bmTop);
				}
				else{
					_Map.setEntity("bmOpBotV" + m,bmV[i]);
					m++;
					bmV[i].stretchDynamicTo(bmBot);
				}	
			}
			else if (dDistBm > dDistOp[0] && dDistBm > dDistOp[1]){
				_Map.setEntity("bmOpR",bmV[i]);	
				bmR = bmV[i];
				//bmR .setColor(3);
				//reportNotice("\nRight f "+ bmR.label() + " " + bmR.posnum());
				break;
			}
		}//next i

		bmV = (-vx).filterBeamsPerpendicularSort(bm);
		for (int i = 0; i < bmV.length(); i++){
			double dDistBm = abs(vx.dotProduct(bmV[i].ptCen() -pt0));
			if (dDistBm < dDistOp[0] && dDistBm < dDistOp[1]){
				_Map.setEntity("bmOpL",bmV[i]);	
				bmL = bmV[i];	
				//bmL .setColor(4);
				//reportNotice("\nLeft f "+ bmL.label() + " " + bmL.posnum());
				break;	
			}
		}//next i

		//stretch beams dynamic
		if(bmTopSloped.bIsValid() && bmTopSloped.type()!=54 && bmTopSloped.type()!=55){
			//bmTopSloped.setColor(55);
			if (bmL.bIsValid())
				bmTopSloped.stretchDynamicTo(bmL);
			if (bmR.bIsValid())
				bmTopSloped.stretchDynamicTo(bmR);
		}
		if(bmTop.bIsValid()){
			
			if (bmL.bIsValid())
				bmTop.stretchDynamicTo(bmL);
			if (bmR.bIsValid())
				bmTop.stretchDynamicTo(bmR);
		}
		if(bmBot.bIsValid()){
			if (bmL.bIsValid())
				bmBot.stretchDynamicTo(bmL);
			if (bmR.bIsValid())
				bmBot.stretchDynamicTo(bmR);
		}


		//additional actions to shape type
		if (!bDebug && (nType == 8 || nType == 9)){//triangles
			double dYOffset = z0_left;
			Vector3d vxBm, vyBm, vzBm;
			vxBm = ptOp[2] - ptOp[1];
			vxBm.normalize();
			if (vx.dotProduct(ptOp[0] - ptOp[1]) < 0){
				vxBm = -vxBm;
				dYOffset = z0_right;
			}
			vyBm = vz.crossProduct(vxBm);
			Point3d ptIns;	
			ptIns = (ptOp[2] + ptOp[1])/2	;
			ptIns = ptIns - vz * vz.dotProduct(ptIns - ptZo[5]) + vyBm * dYOffset;
			bmOp0.dbCreate(ptIns, vxBm, vyBm, vz, U(100), U(50), dHZo[5],0, 1,1);
			_Map.setEntity("bmOp0",bmOp0);	
			bmOp0.assignToElementGroup(el,TRUE,0,'Z');
			bmOp0.setColor(32);



			if(nType == 9){// rectangular triangle
				bmTop.dbErase();
				bmOp0.stretchDynamicTo(bmL);
				bmOp0.stretchDynamicTo(bmR);
			}
			else{//isoside triangle
				dYOffset = z0_right;
				vxBm = ptOp[0] - ptOp[2];
				vxBm.normalize();
				if (vx.dotProduct(ptOp[0] - ptOp[1]) < 0){
					vxBm = -vxBm;
					dYOffset = z0_left;
				}
				vyBm = vz.crossProduct(vxBm);
				ptIns = (ptOp[2] + ptOp[0])/2	;
				ptIns = ptIns - vz * vz.dotProduct(ptIns - ptZo[5]) + vyBm * dYOffset;
				bmOp1.dbCreate(ptIns, vxBm, vyBm, vz, U(100), U(50), dHZo[5],0, 1,1);
				_Map.setEntity("bmOp1",bmOp1);	
				bmOp1.assignToElementGroup(el,TRUE,0,'Z');
				bmOp1.setColor(32);

				bmOp0.stretchDynamicTo(bmTop);
				bmOp1.stretchDynamicTo(bmOp0);	
				if (vx.dotProduct(pt0 - ptOp[0]) < vx.dotProduct(pt0 - ptOp[1])){
					bmOp0.stretchDynamicTo(bmL);	
					bmOp1.stretchDynamicTo(bmR);
				}
				else{
					bmOp0.stretchDynamicTo(bmR);	
					bmOp1.stretchDynamicTo(bmL);
				}			
			}			

			double dDist[0];
			dDist.append(abs(vx.dotProduct(pt0 - (bmOp0.ptCen() - bmOp0.vecX() * 0.5 * bmOp0.dL()))));
			dDist.append(abs(vx.dotProduct(pt0 - (bmOp0.ptCen() + bmOp0.vecX() * 0.5 * bmOp0.dL()))));
			if (dDist[0] > dDist[1])
				dDist.swap(0,1);
			for (int j = 0; j < bmOpTopV.length(); j++)
				if (abs(vx.dotProduct(pt0 - bmOpTopV[j].ptCen())) > dDist[0] &&
					abs(vx.dotProduct(pt0 - bmOpTopV[j].ptCen())) < dDist[1])
					bmOpTopV[j].stretchDynamicTo(bmOp0);

			//isoside triangle
			if(nType == 8) {
				dDist.setLength(0);
				dDist.append(abs(vx.dotProduct(pt0 - (bmOp1.ptCen() - bmOp1.vecX() * 0.5 * bmOp1.dL()))));
				dDist.append(abs(vx.dotProduct(pt0 - (bmOp1.ptCen() + bmOp1.vecX() * 0.5 * bmOp1.dL()))));
				if (dDist[0] > dDist[1])
					dDist.swap(0,1);

				//stretch top cripples to header
				for (int j = 0; j < bmOpTopV.length(); j++)
					if (abs(vx.dotProduct(pt0 - bmOpTopV[j].ptCen())) > dDist[0] &&
						abs(vx.dotProduct(pt0 - bmOpTopV[j].ptCen())) < dDist[1])
						bmOpTopV[j].stretchDynamicTo(bmOp1);

				//split cripples
				for (int j = 0; j < bmOpTopV.length(); j++)	{
					bmT = bmOpTopV[j].dbSplit(bmTop.ptCen(),bmTop.ptCen()); 
					bmT.stretchDynamicTo(bmTop);
					bmOpTopV[j].stretchDynamicTo(bmTop);
				}
			}// end isoside
		}// end triangles
		


	// check on trapecoid interescting elements boundaries
		if (nType == 6)
		{
			PlaneProfile pp1(el.plEnvelope());
			PlaneProfile pp2(op.plShape());
			
			
			// collect an x-elongated profile of all sloped beams to distinguish the cutting planes of the frame for the top rail
			PlaneProfile ppSloped(CoordSys(el.ptOrg(),vx,vy,vz));
			PlaneProfile ppDummy = pp1;
			ppDummy.transformBy(vy * U(10000));
			ppSloped=ppDummy;
			Beam bmSloped[0];
			for (int b=0;b<bm.length();b++)
			{
				PlaneProfile pp = bm[b].realBody().shadowProfile(Plane(_Pt0,vz));	
				
				if (!bm[b].vecX().isParallelTo(vx) && !bm[b].vecX().isParallelTo(vy))
				{
					CoordSys cs;
					cs.setToAlignCoordSys(bm[b].ptCen(),bm[b].vecX(),bm[b].vecY(),bm[b].vecZ(),bm[b].ptCen(),bm[b].vecX()*2,bm[b].vecY(),bm[b].vecZ());
					pp.transformBy(cs);
					ppSloped.unionWith(pp);
					
					
					bmSloped.append(bm[b]);
				}
			}

//return;
			ppSloped.subtractProfile(ppDummy);			
			ppSloped.intersectWith(pp1);

			// join parallel and in line sloped beams
			for (int b=0;b<bmSloped.length();b++)
			{
				//bmSloped[b].setColor(1);
				for (int c=0;c<bmSloped.length()-1;c++)
				{
					if (b==c) continue;	
					Vector3d vySeg = bmSloped[b].vecD(vy);
					if (!bDebug && bmSloped[b].vecX().isParallelTo(bmSloped[c].vecX()) && 
						abs(vySeg.dotProduct(bmSloped[b].ptCen()-bmSloped[c].ptCen()))<dEps &&
						bmSloped[b].bIsValid() && bmSloped[c].bIsValid() )
					{
						bmSloped[b].dbJoin(bmSloped[c]);
						bmSloped[b].realBody().vis(b);
					}
				}
			}
			Beam bmGableTrapez, bmLT, bmRT;
			Entity ent;
			ent = _Map.getEntity("bmGableTrapez");
			bmGableTrapez = (Beam) ent;
			
			ent = _Map.getEntity("bmOpL");
			bmLT = (Beam) ent;
			ent = _Map.getEntity("bmOpR");
			bmRT = (Beam) ent;	
								
			// stretch sloped to horizontal toprail
			if (bmGableTrapez.bIsValid())
				for (int b=0;b<bmSloped.length();b++)
				{
					bmSloped[b].stretchDynamicTo(bmGableTrapez);
				}

			if (pp1.intersectWith(pp2))// && bmGableTrapez.bIsValid())//
			{
				// collect all intersecting points of the GT axis
				Point3d ptInt[0];
				Plane pnGT(bmGableTrapez.ptCen(), bmGableTrapez.vecD(vy));
				
				if (ppSloped.area()>pow(dEps,2))
				{
					//ppSloped.vis(2);
					// get intersections on all rings
					PLine plRingsSloped[]=ppSloped.allRings();
					int bIsOp[]=ppSloped.ringIsOpening();
					for (int r = 0; r<plRingsSloped.length();r++)
						if(!bIsOp[r])
						{
							plRingsSloped[r].vis(r);
							ptInt.append(plRingsSloped[r].intersectPoints(pnGT));
						}
					
				}

				// make up cuttingvectors
				Point3d ptA1[0],ptA2[0];
				Line lnA;
				if (bmGableTrapez.bIsValid())
				{
					lnA = Line(bmGableTrapez.ptCen(), bmGableTrapez.vecX());
					ptA1 = el.plEnvelope().intersectPoints(lnA);	
					lnA.transformBy(-vy * U(1));			
					ptA2 = el.plEnvelope().intersectPoints(lnA);	
				}			
				if (ptA1.length() > 1 && ptA2.length() > 1 && bmGableTrapez.bIsValid())
				{
					// find element intersections
					
					ptInt = lnA.orderPoints(ptInt);
					
					
					
					Vector3d vyC1, vyC2, vxC1, vxC2;

					vyC1 = ptA1[0] - ptA2[0];
					vyC1.normalize();
					vxC1 = vz.crossProduct(vyC1);
	
					vyC2 = ptA1[ptA1.length()-1] - ptA2[ptA2.length()-1];
					vyC2.normalize();
					vxC2 = vyC2.crossProduct(vz);
					
					// use preferreably the frame outline
					if (ptInt.length()>0 && bmGableTrapez.vecX().dotProduct(ptInt[0]-bmGableTrapez.ptCen())<0)
						bmGableTrapez.addToolStatic(Cut(ptInt[0], vxC1),1);					
					else
						bmGableTrapez.addToolStatic(Cut(ptA1[0], vxC1),1);

					if (ptInt.length()>0 && bmGableTrapez.vecX().dotProduct(ptInt[ptInt.length()-1]-bmGableTrapez.ptCen())>0)
						bmGableTrapez.addToolStatic(Cut(ptInt[ptInt.length()-1], vxC2),1);					
					else
						bmGableTrapez.addToolStatic(Cut(ptA1[ptA1.length()-1], vxC2),1);
					bmGableTrapez.realBody().vis(1);	
				}
	
				Point3d ptGableTrapez[0];
				ptGableTrapez = ptOp;
				ptGableTrapez = Line(pt0, -vy).orderPoints(ptGableTrapez);
				Line lnTop(ptGableTrapez[0],ptGableTrapez[0]-ptGableTrapez[1]);
				Point3d ptGableTop[0];
				ptGableTop =el.plEnvelope().intersectPoints( lnTop);
				ptGableTop = Line(pt0, -vy).orderPoints(ptGableTop );
				
				ptGableTop[0] = ptGableTop[0] - vz * vz.dotProduct(ptGableTop[0]-pt0);
				ptGableTrapez[1] = ptGableTrapez[1] - vz * vz.dotProduct(ptGableTrapez[1]-pt0);
				LineSeg lsTrapez(ptGableTop[0], ptGableTrapez[1]);
				lsTrapez.vis(1);
				
				Vector3d vxGT = ptGableTop[0] - ptGableTrapez[1];
				vxGT.normalize();
				vxGT.vis(ptOpMid,3);
				
				Beam bmGT, bmSide;
				if (vx.dotProduct(vxGT)>0)
				{
					bmGT.dbCreate(lsTrapez.ptStart(), vxGT, vxGT.crossProduct(vz), vz, U(100), el.dBeamHeight(), el.dBeamWidth(), 1,-1,-1);
					//bmGT.setColor(2);
					bmGT.setLabel("LT");
					bmGT.transformBy(vxGT.crossProduct(-vz) * z0_top);
					if (bmLT.bIsValid())
						bmGT.stretchDynamicTo(bmLT);
					if (bmRT.bIsValid() && !bmGableTrapez.bIsValid())
						bmGT.stretchDynamicTo(bmRT);
				}
				else
				{
					bmGT.dbCreate(lsTrapez.ptMid(), vxGT, vxGT.crossProduct(vz), vz, U(100), el.dBeamHeight(), el.dBeamWidth(), 0,1,-1);
					//bmGT.setColor(1);
					bmGT.setLabel("RT");
					bmGT.transformBy(vxGT.crossProduct(vz) * z0_top);
					if (bmLT.bIsValid()&& !bmGableTrapez.bIsValid())
						bmGT.stretchDynamicTo(bmLT);
					if (bmRT.bIsValid())
						bmGT.stretchDynamicTo(bmRT);
				}
				if ( bmGableTrapez.bIsValid())
				{
					//bmGT.setColor(3);
					bmGT.stretchDynamicTo(bmGableTrapez);
				}
				bmGT.assignToElementGroup(el,TRUE,0,'Z');
				bmGT.setColor(32);
				_Beam.append(bmGT);
				
			
			}//if (pp1.intersectWith(pp2))	
			
		// stretch left and right to sloped if t-connected
			Beam bmTest = bmL;
			for (int u=0;u<2;u++)
			{
				if (!bmTest.bIsValid())
				{
					continue;
				}
				Beam bmTSloped[0];
				bmTSloped= bmTest.filterBeamsTConnection(bmSloped, U(2500), true);
			// try to find by intersection
				if (bmTSloped.length()<1)
				for (int t=0;t<bmSloped.length();t++)
					if (bmSloped[t].envelopeBody().hasIntersection(bmTest.envelopeBody()))
						bmTSloped.append(bmSloped[t]);
				//reportNotice("\n"+u + "label: " + bmTest.label() + " bmSloped " + bmSloped.length() + " tc: " + bmTSloped.length());
				Point3d ptOpTmp[0];
				ptOpTmp = ptOp;
				ptOpTmp= Line(_Pt0,vxOp).orderPoints(ptOpTmp);
				for (int t=0;t<bmTSloped.length();t++)
				{
					Point3d ptBmExtr[] = bmTSloped[t].realBody().extremeVertices(vxOp);
					double d1 = vxOp.dotProduct(ptBmExtr[1]-ptOpTmp[0]);
					double d2 = vxOp.dotProduct(ptOpTmp[1]-ptBmExtr[0]);
					//reportNotice("\nu: " + u + " try stretchiung " + bmTest.label() +" " +d1 +" / "  + d2);
				// test if sloped is within opening range
					if (d1>0 && d2>0)
					{
						//reportNotice("\nstretchiung " + bmTest.label());
						bmTest.stretchDynamicTo(bmTSloped[t]);	
					}					
				}
				bmTest = bmR;
			}// next u						
		}

	}//end _bOnInsert || _bOnElementConstructed______________________________________________









// offseted points
	Point3d ptOp1[0], ptOp2[0], ptOp3[0], ptOp_1[0],ptOp_3[0], ptTopIsoTriangle;

// for all types but the round
	Vector3d vxN[0],vyN[0];
	if(nType > 1){
	// collect vectors of shape
		for (int p = 0; p < nNumPtOp; p++){
			int n = p+1;
			if(p == nNumPtOp-1)
				n = 0;
			vxN.append(ptOp[n] - ptOp[p]);
			vxN[p].normalize();
			vyN.append(vz.crossProduct(vxN[p]));
			vxN[p].vis(ptOp[p],p);
			vyN[p].vis(ptOp[p],p);
		}
	
	// get offseted points
		for (int p = 0; p < nNumPtOp; p++){
			int n;
			if (p == 0)
				n = nNumPtOp-1;
			else
				n = p-1;
			ptOp1.append(Line(ptOp[n] + vyN[n] * dAllZ1[n], vxN[n]).intersect
						  (Plane(ptOp[p], vyN[p]),dAllZ1[p]));
			ptOp1[p].vis(3);
			ptOp2.append(Line(ptOp[n] + vyN[n] * dAllZ2[n], vxN[n]).intersect
						  (Plane(ptOp[p], vyN[p]),dAllZ2[p]));
			ptOp2[p].vis(4);
			ptOp3.append(Line(ptOp[n] + vyN[n] * dAllZ3[n], vxN[n]).intersect
						  (Plane(ptOp[p], vyN[p]),dAllZ3[p]));
			ptOp3[p].vis(5);
			ptOp_1.append(Line(ptOp[n] + vyN[n] * dAllZ_1[n], vxN[n]).intersect
						  (Plane(ptOp[p], vyN[p]),dAllZ_1[p]));
			ptOp_1[p].vis(5);						
						
			ptOp_3.append(Line(ptOp[n] + vyN[n] * z8, vxN[n]).intersect
						  (Plane(ptOp[p], vyN[p]),z8));
			ptOp_3[p].vis(5);
		}


		//find intersection pointon top for isoside triangle
		double dTopIsoOffset;
		if (_Map.hasEntity("bmOp0")){	
			Entity ent=_Map.getEntity("bmOp0");
			Beam bmOp0 = (Beam)ent;
			dTopIsoOffset = bmOp0.dD(vyN[2]);
		}
		double dYOffset[] = {z0_left, z0_right};
		if (vx.dotProduct(ptOp[0] - ptOp[1]) < 0)
			dYOffset.swap(0,1);
		ptTopIsoTriangle = Line(ptOp[1] - vyN[1] * dYOffset[0],vxN[1]).intersect(Plane(ptOp[2],vyN[2]), -dTopIsoOffset - dYOffset[1]);
		ptTopIsoTriangle.vis(3);


	}// end nType > 1

// collect offseted plines
	PLine plOff[] = {PLine(vz),PLine(vz), PLine(vz), PLine(-vz),PLine(-vz)};
	if(nType > 1){// not round
		for (int p = 0; p < 4; p++){
			int n = p + 1;
			if (p == 3)	
				n = 0;
			if (ptOp1.length() > n)
				plOff[0].addVertex(ptOp1[n]);
			if (ptOp2.length() > n)
				plOff[1].addVertex(ptOp2[n]);
			if (ptOp3.length() > n)
				plOff[2].addVertex(ptOp3[n]);
			if (ptOp_1.length() > n)
				plOff[3].addVertex(ptOp_1[n]);
			if (ptOp_3.length() > n)
				plOff[4].addVertex(ptOp_3[n]);
		}
		if (sCNCType != sArCNCType[2] ) {	
			plOff[0].close();
			plOff[1].close();
			plOff[2].close();
			plOff[3].close();
			plOff[4].close();
		}
		if (sCNCZone_1bot == sArNY[1])
			plOff[3].close();
	}
	else{
		PLine plCirc[0];
		plCirc.append(plOp);
		PlaneProfile ppCirc(plCirc[0]);
		ppCirc.shrink(z1_bot);
		plCirc = ppCirc.allRings();
		plOff[0] = plCirc[0];
		ppCirc = PlaneProfile(plOp);
		ppCirc.shrink(z2_bot);//+z1_bot
		plCirc = ppCirc.allRings();
		plOff[1] = plCirc[0];
		ppCirc = PlaneProfile(plOp);		
		ppCirc.shrink(z3_bot);//+z2_bot
		plCirc = ppCirc.allRings();
		plOff[2] = plCirc[0];
		ppCirc = PlaneProfile(plOp);		
		ppCirc.shrink(z6_bot);//z2_bot+
		plCirc = ppCirc.allRings();
		plOff[3] = plCirc[0];
	}	



// find intersecting sheets
	PlaneProfile ppOp(op.plShape(_Pt0));
	int nShZones[] = {1,2,3,-1,-3};
	for (int z = 0; z < nShZones.length(); z++){
		Sheet sh[] = el.sheet(nShZones[z]);
		for (int i = 0; i < sh.length(); i++){
			sh[i].joinRing(plOff[z], _kSubtract);
		}//next sheet
	}//next zone




// get beams from map
	Beam bmOpBotH, bmOpTopH, bmOp, bmOpTopSloped,bmOpL, bmOpR, bmSide[0], bmOp0, bmOp1;
	Entity ent;
	if (_Map.hasEntity("bmOpL")){
		ent=_Map.getEntity("bmOpL");
		bmOpL = (Beam)ent;
	}
	if (_Map.hasEntity("bmOpR")){
		ent=_Map.getEntity("bmOpR");
		bmOpR = (Beam)ent;
	}
	if (_Map.hasEntity("bmOp0")){
		ent=_Map.getEntity("bmOp0");
		bmOp0 = (Beam)ent;
	}
	if (_Map.hasEntity("bmOp1")){
		ent=_Map.getEntity("bmOp1");
		bmOp1 = (Beam)ent;
	}
	if (_Map.hasEntity("bmOpBotH")){
		ent=_Map.getEntity("bmOpBotH");
		bmOpBotH = (Beam)ent;
	}
	if (_Map.hasEntity("bmOpTopH")){
		ent=_Map.getEntity("bmOpTopH");
		bmOpTopH = (Beam)ent;
	}
	if (_Map.hasEntity("bmOpTopSloped") && (nType == 3 || nType == 6)){
		ent=_Map.getEntity("bmOpTopSloped");
		bmOpTopSloped = (Beam)ent;
		//unfortunally needed since the alignment of executables don't seem correct
		// double dRot = bmOpTopSloped.vecX().angleTo(Vector3d(ptOp[3]-ptOp[2]));
		// if (dRot != 0){
		// 	CoordSys csRot;
		// 	csRot.setToRotation(-dRot,vz,bmOpTopSloped.ptCen());
		// 	bmOpTopSloped.transformBy(csRot);
		// }
		bmOpTopSloped.transformBy(-vyN[2] * (vyN[2].dotProduct(bmOpTopSloped.ptCen() - ptOp[2]) + z0_top + 0.5 * bmOpTopSloped.dD(vyN[2])));//
	}

// get midpoint of x dist
	Point3d ptXMid = (ptOp[0] + ptOp[1])/2;
// relocate hor bot and top
	bmOpBotH.transformBy(vy * (vy.dotProduct(ptOp[0]-bmOpBotH.ptCen())- 0.5 * bmOpBotH.dD(vy) - z0_bot));
	if (nType == 1){
		bmOpTopH.transformBy(vy * (vy.dotProduct(ptOp[0]-bmOpTopH.ptCen())+ 0.5 * op.height() + 0.5 * bmOpTopH.dD(vy) + z0_top));// 
		bmOpBotH.transformBy(-vy * op.height() * 0.5);
	}
	if (nType == 6){
		bmOpTopSloped.transformBy(vyN[2] * (vyN[2].dotProduct(ptOp[2] - bmOpTopSloped.ptCen()) -  0.5 * bmOpTopSloped.dD(vyN[2])- z0_top ));// 
	}
	if (nType == 8){
		bmOpTopH.transformBy(vy * (vy.dotProduct(ptTopIsoTriangle - bmOpTopH.ptCen())+ 0.5 * bmOpTopH.dD(vy) + z0_top ));// 
		bmOp0.transformBy(-vyN[1] * (vyN[1].dotProduct(bmOp0.ptCen() - ptOp[2]) + z0_right + 0.5 * bmOp0.dD(vyN[1])));//
		bmOp1.transformBy(-vyN[2] * (vyN[2].dotProduct(bmOp1.ptCen() - ptOp[2]) + z0_left + 0.5 * bmOp1.dD(vyN[2])));//
	}
	if (nType == 9){ 
		bmOp0.transformBy(-vyN[1] * (vyN[1].dotProduct(bmOp0.ptCen() - ptOp[2]) + z0_top + 0.5 * bmOp0.dD(vyN[1])));//
	}

// relocate hor left and right
	if (nType == 1 || nType == 3 || nType == 9 || nType == 6){//|| 
		bmOpL.transformBy(vx * (vx.dotProduct(ptXMid -bmOpL.ptCen()) - 0.5 * op.width()- z0_left - 0.5 * bmOpL.dD(vx)));
		bmOpR.transformBy(vx * (vx.dotProduct(ptXMid -bmOpR.ptCen()) + 0.5 * op.width() + z0_right + 0.5 * bmOpR.dD(vx)));
	}


// CNC Tools
	
	for (int z = 0; z < nShZones.length()-1; z++){
		if (sAllCNCZone[z] == sArNY[1]){ // CNC this zone
			//transform plOff to zone
			plOff[z].transformBy(vz * vz.dotProduct(el.zone(nShZones[z]).ptOrg()-_Pt0 ));
			PlaneProfile pp(el.plEnvelope(el.zone(nShZones[z]).ptOrg()));
			PlaneProfile ppOff(plOff[z]);
			
			pp.intersectWith(ppOff);
			//pp.vis(1);
			//  create lineSegs from poly
			LineSeg lsOp[0];
			PLine plPP[] = pp.allRings();
			Point3d ptPP[] = plPP[0].vertexPoints(FALSE);
			for (int p = 0; p < ptPP.length()-1; p++){
				LineSeg ls(ptPP[p], ptPP[p+1]);
				if (plOff[z].isOn(ls.ptMid()))
					lsOp.append(ls);
			}			
			for (int p = 0; p < lsOp.length(); p++){
				lsOp[p].vis(z);
			}			
		
	
			int nZn = nShZones[z];
			int nSide = 1;
			if (nZn < 0)
				nSide = -1;
			if (nType ==1){// round
				double dDrillDiam = dOpW;
				if (nZn == 1)
					dDrillDiam = dDrillDiam - 2*z1_bot;
				else if (nZn == 2)
					dDrillDiam = dDrillDiam - 2*z2_bot;					
				else if (nZn == 3)
					dDrillDiam = dDrillDiam - 2*z3_bot;
				else if (nZn == -1)
					dDrillDiam = dDrillDiam - 2*z6_bot;
		
				Point3d ptDrillOp = ptOpMid - vz * (vz.dotProduct(ptOpMid - el.zone(nZn).ptOrg()) - nSide * el.zone(nZn).dH());
				ElemDrill elDr(nZn, ptDrillOp, nSide * -vz, el.zone(nZn).dH() + dAllCNCDepth[z],dDrillDiam , nAllToolingIndex[z]);
				el.addTool(elDr);			
				//ElemMill elMill(nZn, plOff[z], el.zone(nZn).dH() + dAllCNCDepth[z],nAllToolingIndex[z],_kLeft,_kTurnAgainstCourse, nOShoot[z]);
				//el.addTool(elMill);
			}
			else{
				int nSawSide = _kLeft * nSide;
				double dDistOp[0];
				dDistOp.append(abs(vx.dotProduct(ptOp[0]-pt0)));
				dDistOp.append(abs(vx.dotProduct(ptOp[1]-pt0)));
				if (dDistOp[0]> dDistOp[1])
					nSawSide = _kRight * nSide;
				if (nType == 6)
					nSawSide = -nSawSide ;
				//ElemSaw elSaw(nZn, plOff[z], el.zone(nZn).dH() + dAllCNCDepth[z],nAllToolingIndex[z],nSawSide ,_kTurnAgainstCourse, nOShoot[z]);					
				for (int l = 0; l < lsOp.length(); l++){
					ElemSaw elSaw(nZn, lsOp[l].ptStart(),lsOp[l].ptEnd(),vz * nSide, el.zone(nZn).dH() + dAllCNCDepth[z],nAllToolingIndex[z],nSawSide ,_kTurnAgainstCourse, nOShoot[z]);					
					el.addTool(elSaw);	
				}
				//plOff[z].vis(z);	
			}
		} // end CNC this zone
	}
	
	
// send gableopening if second element exists
	if (_Element.length() > 1){
		Element el2 = _Element[1];
		// declare tsl props
		String sArDimDir[] = {T("horizontal"), T("vertical"), T("aligned")};
		int nArDimMode[] = {_kDimDelta,_kDimCumm,_kDimBoth};
	
		TslInst tsl;
		String sScriptName = "BF-Giebelöffnung";
		Vector3d vecUcsX = vx;
		Vector3d vecUcsY = vy;
		Vector3d vecUcsZ = vz;
		GenBeam lstGenBeams[0];
		Entity lstEnts[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
	
		lstEnts.append(el2);
		lstEnts.append(op);
			
		lstPropString.append(sDimStyle);//					0	dimstyle	

		Map mapSlave;
		for (int z = 0; z < nShZones.length(); z++){
			mapSlave.setPLine("pl" + nShZones[z], plOff[z]);
		}
		mapSlave.setPLine("pl0" , op.plShape());
		mapSlave.setDouble("z0Left", z0_left);
		mapSlave.setDouble("z0Right", z0_right);
		mapSlave.setDouble("z0Top", z0_top);	
		
		if (_Map.hasEntity("GableOpening")){
			Entity ent;
			ent = _Map.getEntity("GableOpening");
			tsl = (TslInst)ent;
			tsl.setMap(mapSlave);
			tsl.setPtOrg(el2.coordSys().ptOrg());
		}
		else{
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstGenBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapSlave );
			_Map.setEntity("GableOpening",tsl);
					
		}
	
	}




	vxOp.vis(ptOpMid,55);

	
//reportNotice("\nType " + nType + " called");
	/*if (_bOnDebug){
		Display dpDebug(-1);
		Beam bmDebug[0];
		bmDebug = el.beam();
		Sheet shDebug[0];
		shDebug = el.sheet(-1);

		dpDebug.color(40);
		for (int i = 0; i < shDebug .length(); i++){
			Body bdDebug = shDebug [i].realBody();
			dpDebug.draw(bdDebug);
		}

		dpDebug.color(32);	
		for (int i = 0; i < bmDebug.length(); i++) {
			Body bdDebug = bmDebug[i].realBody();
			dpDebug.draw(bdDebug);
		}
	}
















#End
#BeginThumbnail



#End
