#Version 7
#BeginDescription
Version 1.6   06.05.2008   th@hsbCAD.de
   - freies Einfügen an Stäben möglich
Version 1.5   08.04.2008   th@hsbCAD.de
Version 1.4   06.09.2007   th@hsbCAD.de
   - neue Namenskonvention
Version 1.3   03.08.2006   th@hsbCAD.de
   - bugfix hsbBOM Sichtbarkeit
   - hsbCAD Layoutvermassung wird unterstützt
Version 1.2   15.02.2006   th@hsbCAD.de
   - neue Eigenschaft 'in hsbBOM zeigen'
Version 1.1   12.08.2005   th@hsbCAD.de
   - Schrauben ergänzt
Version 1.0   10.08.2005   th@hsbCAD.de
   - erzeugt eine Bohrung in einem Balken






#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 6
#KeyWords 
#BeginContents
U(1,"mm");

	PropString sDesc (2, "", T("Description"));	
	PropString sMat (1, "", T("Material"));
	PropDouble dDiamScrew(4,U(12), T("Diameter") +" " +  T("Screw"));
	PropDouble dLength(5,U(180), T("Length"));	
	
	PropDouble dDiam(0,U(13), T("Diameter") + " " + T("Drill"));
	PropDouble dDepth(1,U(13), T("Depth")+ " " + T("Drill"));
	PropDouble dDiamSink(2,U(0), T("Diameter") + " " + T("Sinkhole"));
	PropDouble dDepthSink(3,U(0), T("Depth") + " " + T("Sinkhole"));

	String sArLayer [] = { T("I-Layer"), T("J-Layer"), T("T-Layer"), T("Z-Layer")};
	String sArLayerChars[]={ 'I', 'J', 'T', 'Z'};
	PropString sLayer (3, sArLayer, T("Layer"));
	sLayer.setDescription(T("|Defines Layer where the entity will be drawn on|"));
	PropString sLayerDesc (4, sArLayer, T("|Layer of Description|"));		
	sLayerDesc.setDescription(T("|Defines Layer where description will be drawn on|"));
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));	
	PropInt nColor (0,144,T("Color"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sShowInBom (5, sArNY, T("Show in hsbBOM"));	

		
//on insert
	if(_bOnInsert){
		_Pt0 = getPoint();
		PrEntity ssE(T("Select a beam or the referencing element"), Beam());
		ssE.addAllowedClass(Element());
		//while (_Element.length() < 1){
  			if (ssE.go()) {
				Entity ents[0];
				ents = ssE.set();
				for (int i = 0; i < ents.length(); i++){
					if (ents[i].bIsKindOf(Element())){
						_Element.append((Element)ents[i]);
						break;
					}
					else if(ents[i].bIsKindOf(Beam())){
						_Beam.append((Beam)ents[i]);
						Element el;
						el = _Beam[0].element();
						if (el.bIsValid()){
							_Element.append(el);
							break;
						}
					}// endif beam
				}// next i
	
			}// endif ssE.go
		//}//next while
		showDialogOnce();
		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(144);
	
	int nShowInBom = 	sArNY.find(sShowInBom);

// ints
	int nLayer = sArLayer.find(sLayer,0);		
			
//vectors
	Vector3d vx, vy , vz;
	if (_Map.hasVector3d("vxT") && _Map.hasVector3d("vyT")){
		vx = 	_Map.getVector3d("vxT");
		vy = 	_Map.getVector3d("vyT");
	}
	else{
		vx = -_ZU;
		vy = _XU;
		if (_Beam.length() > 0)
			_Pt0 = _Pt0 - vx * (vx.dotProduct(_Pt0 - _Beam[0].ptCen()) + 0.5 * _Beam[0].dD(vx));
	}
	vz = vx.crossProduct(vy);

	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);

// publish dim
	_Map.setPoint3d("pLayoutDimY",_Pt0);

// Beams
	if (_Beam.length() < 1)
		for (int e = 0; e < _Element.length(); e++)
				_Beam.append(_Element[e].beam());

//Display
	Display dp(nColor), dpBd(nColor);	
	dp.dimStyle(sDimStyle);
	
// layer control
	Element el;
	Vector3d vxEl,vyEl, vzEl;
	// preset vectors to tsl's cs
	vxEl = vz;
	vyEl = vy;
	vzEl = vx;
	
	// dependent from element
	if (_Element.length() > 0)
	{
		el = _Element[0];
				
		if (el.bIsValid()){
			// assigning
			assignToElementGroup(el, TRUE, 0, 'E');
		
			if (sLayerDesc == sArLayer[0])				dp.elemZone(el, 0, 'I');	 
			else if (sLayerDesc == sArLayer[1])		dp.elemZone(el, 0, 'J');
			else if (sLayerDesc == sArLayer[2])		dp.elemZone(el, 0, 'T');
			else if (sLayerDesc == sArLayer[3])		dp.elemZone(el, 0, 'Z');
	
			if (sLayer == sArLayer[0])					dpBd.elemZone(el, 0, 'I'); 
			else if (sLayer == sArLayer[1])			dpBd.elemZone(el, 0, 'J'); 	
			else if (sLayer == sArLayer[2])			dpBd.elemZone(el, 0, 'T'); 			
			else if (sLayer == sArLayer[3])			dpBd.elemZone(el, 0, 'Z');
	
			vxEl =el.coordSys().vecX();
			vyEl =el.coordSys().vecY();
			vzEl =el.coordSys().vecZ();				
		}	
	}
	// dependent from beam
	else
	{
		// assign to layer
		String sBmLayer = _Beam[0].layerName();
		sBmLayer.makeUpper();
		int nFound = sBmLayer.find("~HSB",0);	
		int nCount = sBmLayer.find("+Z",0);
		String sTslLayer = sBmLayer;
		if (nFound > -1)
		{
			String sLeft = sBmLayer.left(nCount);
			String sRight = sBmLayer.right(sBmLayer.length()-nCount-2);		
			
			if (nLayer == 1)			sTslLayer = sLeft + "+I" + sRight;
			else if (nLayer == 2)	sTslLayer = sLeft + "+J" + sRight;
			else						sTslLayer = sLeft + "+T" + sRight;			
			
		}
		assignToLayer(sTslLayer);	
	}
		
// drill			
	Drill dr0(_Pt0, _Pt0 + vx * dDepth, dDiam/2);
	dr0.addMeToGenBeamsIntersect(_Beam);
	if (dDepthSink > 0 && dDiamSink> dDiam){
		Drill dr1(_Pt0, _Pt0 + vx * dDepthSink, dDiamSink/2);
		dr1.addMeToGenBeamsIntersect(_Beam);
	}
	

// visualize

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



//draw screw
	PLine plHex(vx);
	for (int i = 0; i < 6; i++){				
		CoordSys cs;
		cs.setToRotation(i * 60, vx, _Pt0);
		Point3d ptTmp = _Pt0 - vy * dDiam;
		ptTmp.transformBy(cs);	
		plHex.addVertex(ptTmp);	
	}
	plHex.close();
	Body bdScrew(plHex, -vx * dDiam, 1);
	bdScrew.addPart(Body(_Pt0, _Pt0 + vx * dLength, dDiamScrew/2));
	//add Washer
	double dDiamWasher = dDiamSink - U(2);
	if (dDiamWasher <= 0)
		dDiamWasher = dDiamScrew * 4;
	bdScrew.addPart(Body(_Pt0, _Pt0 - vx * U(3), dDiamWasher /2));	
	bdScrew.transformBy(vx * dDepthSink);
	
	dpBd.draw(bdScrew);	

// draw desc
	if (_PtG.length() < 1)
		_PtG.append(_Pt0 + (vxEl + vzEl + vyEl) * U(75));
	int nFlag = 1;
	if (vxEl.dotProduct(_PtG[0] - _Pt0) < 0)
		nFlag = -1;
		
	dp.draw(PLine(_PtG[0], _Pt0 - vx * 1.1 * dDiam));
	dp.draw(sDesc, _PtG[0], vxEl, vyEl, nFlag, 4, _kDeviceX);
	String sTxt;
	sTxt = dDiamScrew + "x" + dLength;
	
	
	if (sMat != "")
		sTxt = sTxt + "-" + sMat;
	dp.draw(sTxt, _PtG[0], vxEl, vxEl, nFlag, 1.5, _kDeviceX);	


// comparekey
	setCompareKey (scriptName() + sDesc + String(dLength) + String (dDiamScrew) + sMat);
	model(sDesc + " " + dDiamScrew + "x" + dLength);
	material(sMat);
	
// deleting
	if (_Beam.length() == 0)
		eraseInstance();

				
//export to dxa if linked to element
	if (el.bIsValid()){
		exportWithElementDxa(el);

	}	

// TslBom
	if (nShowInBom)
	{
		Map mapSub;
		mapSub.setString("Name", sDesc);
		mapSub.setInt("Qty", 1);
		mapSub.setDouble("Width", dDiamScrew/U(1,"mm"));
		mapSub.setDouble("Length", dLength/U(1,"mm"));
		mapSub.setDouble("Height", 0);				
		mapSub.setString("Mat", sMat);
		mapSub.setString("Grade", "");
		mapSub.setString("Info", "");
		mapSub.setString("Volume", "");						
		mapSub.setString("Profile", "");	
		mapSub.setString("Label", "");					
		mapSub.setString("Sublabel", "");	
		mapSub.setString("Type", sDesc);						
		_Map.setMap("TSLBOM", mapSub);
	}
	else
	{
		if (_Map.hasMap("TSLBOM"))
		{
			_Map = Map();
			_Map.removeAt(_Map.indexAt("TSLBOM"), TRUE);
		}
	}




#End
#BeginThumbnail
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
)*`"@`H`*`/_9
`



#End
