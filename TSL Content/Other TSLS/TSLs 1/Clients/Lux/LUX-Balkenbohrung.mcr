#Version 8
#BeginDescription
/// Version 2.1   th@hsbCAD.de   19.11.2009
/// - Abhängigkeiten zwischen ausgerichteten Bohrungen und Schrauben der Geschossverschraubung veröffentlicht
///  (die jeweils anderen zugeordnete TSL's richten sich nach Griffverschiebung mit der gewählten Bohrung aus) 
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL verschraubt Wände vertikal. Es sind die Wände der oberen Etage zu wählen.
/// </summary>

/// <insert Lang=de>
/// Zum Einfügen des TSL's wählen Sie bitte die oberen Elemente der zu verbindenen Elemenete. Das Programm
/// filtert automatsich alle Elemente unterhalb der gewählten und prüft mögliche Einfügepunkte.
/// </insert>

/// <remark Lang=en>
/// Requires LUX-Balkenbohrung and hsbTslDim
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>
/// Version 2.1   th@hsbCAD.de   19.11.2009
/// - Abhängigkeiten zwischen ausgerichteten Bohrungen und Schrauben der Geschossverschraubung veröffentlicht
///  (die jeweils anderen zugeordnete TSL's richten sich nach Griffverschiebung mit der gewählten Bohrung aus) 
/// Version 2.0   th@hsbCAD.de   19.08.2009
/// veröffentlicht TSLBOM zur erweiterten Listenauswertung und Gewichtsberechnung
/// Version 1.9   th@hsbCAD.de   16.07.2009
///    neue Option 'Gewindehülse ja/nein' stellt eine Gewindehülse dar und exportiert bei bestehender Verbindung
///    zu einem Element die Daten für das Zeitmanagement
/// Version 1.8   AL   12.05.2009
/// - Filterrichtung für automatische Vermassung ergänzt
/// Version 1.7   th@hsbCAD.de   07.05.2009
/// - Abhängigkeiten zwischen ausgerichteten Bohrungen veröffentlicht (die jeweils andere zugeordnete Bohrung richtet
///   sich nach Griffverschiebung mit der gewählten Bohrung aus) 
/// Version 1.6   05.05.2008    th@hsbCAD.de
///    - Eigenschaften können über dritte TSL's beim Einfügen über einen Katalognamen gesetzt werden
/// Version 1.5   14.07.2005    th@hsbCAD.de
///    - optional e Sacklochbohrung
/// Version 1.4   30.06.2005    th@hsb-systems.de
///    - die Bohrung kann nun elementübergreifend eingesetzt werden. Mit dem Befhl
///      HSB_LINKTOOLS kann eine Verbindung zu weiteren Elementen festgelegt
///     werden (optional zum späteren Ansenken)
///    - Visualisierung für Bohrungen DM<16mm in Farbe 52
/// Version 1.3   27.09.2004    th@hsb-systems.de
///    - Ausrichtung erfolgt durch Master-TSL LUX-DGT
/// Version 1.2   24.09.3004    th@hsb-systems.de
///    - Einfügen nur über Master TSL möglich
/// Version 1.1   23.09.3004    th@hsb-systems.de
///    - Bohrung wird bei Bedarf einem Element zugeordnet



U(1,"mm");
double dEps = U(.01);
String sArNY[] = {T("|No|"),T("|Yes|")};
PropDouble dDiam(0,U(13), T("Diameter"));
PropDouble dDepth(1,U(13), T("Depth"));
PropDouble dDiamSink(2,U(0), T("Diameter") + " " + T("Sinkhole"));
PropDouble dDepthSink(3,U(0), T("Depth") + " " + T("Sinkhole"));
PropString sWithThreadedSleeve(0,sArNY, T("|Threaded Sleeve|") );

String sMasterTSL = "LUX-DGT";

//on insert
	if(_bOnInsert)
	{
		reportNotice("\n\n*****************************************************************************" +  
						"\n" + T("NOTE") + ":" + 
						"\n" + scriptName() + " " + T("is a satellite tsl") + "\n" +
							T("The insertion can only be done by the tsl") + ": " + sMasterTSL +
						  "\n*****************************************************************************");
		eraseInstance();
		return;
	}
// end on insert	

// copy from here...
// *** extra code for map based catalog control ***
// set properties from map on creation
	if (_bOnDbCreated && _Map.hasString("catalogEntry"))
		setPropValuesFromCatalog(_Map.getString("catalogEntry"));
// ... to here

//vectors
	Vector3d vx, vy , vz;
	if (_Map.hasVector3d("vxT") && _Map.hasVector3d("vyT")){
		vx = 	_Map.getVector3d("vxT");
		vy = 	_Map.getVector3d("vyT");
	}
	else{
		vx = _XU;
		vy = _YU;
	}
	vz = vx.crossProduct(vy);

	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

// ints 
	int bWithThreadedSleeve = sArNY.find(sWithThreadedSleeve,0);


Beam bmT[0];

// find last beam of element 0
	 if (_Element.length() > 0) {
		for (int i = 0; i < _Element.length();i++){
			bmT.append(_Element[i].beam());

		}
		//Beam bm0[0], bm0V[0];
		//bm0 = _Element[0].beam();

		// continue only if there are any beams
		//if (bm0.length() <= 0)
		//	return;
		//bm0V = (-vx).filterBeamsPerpendicularSort(bm0);
		//bmT = bm0V[0];
		assignToElementGroup(_Element[0],TRUE,0,'E');
	 }

	 else{
		eraseInstance();
		//Display dpError(1);
		//dpError.draw(scriptName() + ": " + T("No valid elememt found"),_Pt0, vx, vy,0,0,_kDeviceX);	
		return;
	 }//END if element

	 /*if (vx.isParallelTo(bmT.vecX())){
		reportMessage("\n" + scriptName() + ": " + T("Drills along the beamaxis are not supported") + "\n" + T("TSL will be removed"));
		eraseInstance();
		return;
	 }*/

// do remote control of linked tsl if moved
	if (_kNameLastChangedProp == "_Pt0")
	{
		TslInst tslOthers[0];		
		Entity ent = _Map.getEntity("linkedDrill");
		TslInst tslOther = (TslInst)ent;
		if (tslOther.bIsValid())	tslOthers.append(tslOther);
		ent = _Map.getEntity("linkedScrew");
		tslOther = (TslInst)ent;
		if (tslOther.bIsValid())	tslOthers.append(tslOther);
		for (int t=0;t<tslOthers.length();t++)
		{
			Point3d ptFrom, ptTo;
			ptFrom = tslOthers[t].ptOrg();
			ptTo = _ThisInst.ptOrg();
			ptTo = ptTo-vx*vx.dotProduct(ptTo-ptFrom);
			tslOthers[t].transformBy(ptTo-ptFrom);
		}			
	}

// drill
	Drill dr0(_Pt0, _Pt0 + vx * dDepth, dDiam/2);
	dr0.addMeToGenBeamsIntersect(bmT);
	if (dDepthSink > 0 && dDiamSink> dDiam){
		Drill dr1(_Pt0, _Pt0 + vx * dDepthSink, dDiamSink/2);
		dr1.addMeToGenBeamsIntersect(bmT);
	}
	//bmT.addTool(dr0);
	

// visualize
	int nColor = 3;
	if (dDiam < U(16))
		nColor = 52;
	Display dp(nColor);	
	PLine pl0(vz);
	pl0.addVertex(_Pt0);
	pl0.addVertex(_Pt0 + vx * dDepth);
	pl0.addVertex(_Pt0 + vx * dDepth - vx * 2 * dDiam - vy * dDiam/2);
	pl0.addVertex(_Pt0 + vx * dDepth);
	pl0.addVertex(_Pt0 + vx * dDepth - vx * 2 * dDiam + vy * dDiam/2);
	dp.draw(pl0);
	CoordSys cs(_Pt0, vx, vy, vz);
	for (int i = 0; i < 4; i++) {
		cs.setToRotation(45, vx, _Pt0);
		pl0.transformBy(cs);
		dp.draw(pl0);
	}
	
// visualize and export potential threaded sleeve
	if (bWithThreadedSleeve)
	{
		Point3d ptRef = _Pt0+vx*(dDepthSink-U(3));
		Body bd(ptRef ,ptRef +vx*U(3),U(55)/2);
		bd.addPart(Body(ptRef ,ptRef +vx*U(63),U(10)));

		if ( _Element.length()>0)
		{
			Element el = _Element[0];
			Map mapItem;
			mapItem.setInt("Quantity",1);
			ElemItem item(0,"Threaded Sleeve",_Pt0,el.vecX(),mapItem );
			item.setShow(_kNo);
			el.addTool(item);
			exportWithElementDxa(el);
		}
		
		dp.color(252);
		dp.draw(bd);
	}	


// publish main direction for automatic dimensioning
	_Map.setVector3d("normal",vx);

// TslBom
	if (bWithThreadedSleeve)
	{
		Map mapSub;
		mapSub.setString("Name", T("|Threaded Sleeve|"));
		mapSub.setInt("Qty", 1);
		mapSub.setDouble("Width", dDiam/U(1,"mm"));
		mapSub.setDouble("Length", dDepth/U(1,"mm"));				
		mapSub.setString("Mat", "Stahl");				
		_Map.setMap("TSLBOM", mapSub);
	}




#End
#BeginThumbnail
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
AD-N'[H\$]3][K4L7C74(TQ':6*`\D+&P&?\`OJAC1__9
`



#End
