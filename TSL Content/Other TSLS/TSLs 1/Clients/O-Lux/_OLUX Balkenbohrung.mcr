#Version 7
#BeginDescription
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
#MajorVersion 0
#MinorVersion 0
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
	PropString sLayer (3, sArLayer, T("Layer"));
	PropString sLayerDesc (4, sArLayer, T("Layer") + " " + T("Description"));		
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));	
	PropInt nColor (0,144,T("Color"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sShowInBom (5, sArNY, T("Show in hsbBOM"));	

		
//on insert
	if(_bOnInsert){
		_Pt0 = getPoint();
		PrEntity ssE(T("Select a beam or the referencing element"), Beam());
		ssE.addAllowedClass(Element());
		while (_Element.length() < 1){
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
		}//next while
		showDialogOnce();
		return;
	}


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(144);
	
	int nShowInBom = 	sArNY.find(sShowInBom);
		
			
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
	_Map.setPoint3d("pLayoutDimMY",_Pt0);

// Beams
	if (_Beam.length() < 1)
		for (int e = 0; e < _Element.length(); e++)
				_Beam.append(_Element[e].beam());

//Display
	Display dp(nColor), dpBd(nColor);	
	dp.dimStyle(sDimStyle);
	
// layer control
	Element el;
	el = _Element[0];
	Vector3d vxEl,vyEl, vzEl;
	// preset vectors to tsl's cs
	vxEl = vz;
	vyEl = vy;
	vzEl = vx;		
	if (el.bIsValid()){
		// assigning
		assignToElementGroup(el, TRUE, 0, 'E');
		if (sLayerDesc == sArLayer[0])
			dp.elemZone(el, 0, 'I'); 
		else if (sLayerDesc == sArLayer[1])
			dp.elemZone(el, 0, 'J');
		else if (sLayerDesc == sArLayer[2])
			dp.elemZone(el, 0, 'T');
		else if (sLayerDesc == sArLayer[3])
			dp.elemZone(el, 0, 'Z');

		if (sLayer == sArLayer[0])
			dpBd.elemZone(el, 0, 'I'); 
		else if (sLayer == sArLayer[1])
			dpBd.elemZone(el, 0, 'J'); 	
		else if (sLayer == sArLayer[2])
			dpBd.elemZone(el, 0, 'T'); 			
		else if (sLayer == sArLayer[3])
			dpBd.elemZone(el, 0, 'Z'); 

		vxEl =el.coordSys().vecX();
		vyEl =el.coordSys().vecY();
		vzEl =el.coordSys().vecZ();				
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
		if (nShowInBom)
		{
			Map mapSub;
			mapSub.setString("Name", sDesc);
			mapSub.setInt("Qty", 1);
			mapSub.setDouble("Width", dDiamScrew);
			mapSub.setDouble("Length", dLength);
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
	}	


#End
#BeginThumbnail

#End
