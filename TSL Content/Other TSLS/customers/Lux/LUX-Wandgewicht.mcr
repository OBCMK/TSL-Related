#Version 7
#BeginDescription
Version 1.1   04.08.2005   hs@hsbcad.de
   -Berechnung der Fenster bzw. Türrahmen und des Glases auch bei Öffnungen ohne TSL
   -Verbesserung der Fehlermeldung, wenn ein Material für die Platten nicht gefunden worden ist
Version 1.0   28.07.2005   hs@hsbcad.de
   -berechnet das gesamte Gewicht der Wand

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	Unit(1,"mm"); // script uses mm
	
	PropString sPath (0, "c:\\ordner\\aa\\lux.xml", T("Path")); //M:\\Company_April-04\\macro\\Gewicht.xml
	
	//PropDouble dOpWid (0, U(60), T("Opening") + "-" + T("Width"));
	
	PropString sIso (1, T("Glaswolle"), T("Material") + " " + T("Insulation"));
	sIso.makeUpper();
	PropString sFrame (2, T("S10_NH"), T("Material") + " " + T("Windowframe"));
	sFrame.makeUpper();
	PropDouble dWid (0, U(60), T("Width") + " " + T("Windowframe"));
	PropDouble dThi (1, U(40), T("Thickness") + " " + T("Windowframe"));
	PropString sWin (3, T("Glas"), T("Material") + " " + T("Glas"));
	sWin.makeUpper();
	PropDouble dThiWin (2, U(20), T("Thickness") + " " + T("Glas"));
	PropString sProfile (5, T("Steel"), T("Material") + " " + T("Profile"));
		
	PropString sDimStyle (4, _DimStyles, T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert		
	if (_bOnInsert) {
		_Pt0 = getPoint(T("insertion point")); // select point
		Viewport vp = getViewport(T("Select a viewport")); // select viewport
  		_Viewport.append(vp);
		
		showDialog();
  		return;
	}	

// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	
	Element el = vp.element();	
	setDependencyOnEntity(el);
	
	Opening op[0];
	op.append(el.opening());
		 
	TslInst tsl[0];
	tsl.append(el.tslInst());
	
	int nA, nB, nC, nD, nE;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// get xml-file
	Map map;
	map.readFromXmlFile(sPath);
	String sArMat[0]; 
	double dArDens[0];
	for(int i = 0; i <= map.length(); i++){
		if(map.hasDouble(i)){
			dArDens.append(map.getDouble(i));
			sArMat.append(map.keyAt(i));
		}
	}
		
// get beams
	Beam bm[] = el.beam();
	double dVolume[11];
	double dWeight[11];
	for(int i = 0; i < bm.length(); i++){
		dVolume[5] = bm[i].volume() * 1e-009 + dVolume[5];
		String sBmMaterial;
		sBmMaterial = bm[i].material();
		String sdd = bm[i].extrProfile();
		if (bm[i].name("profile") != "rechteckig")
		//if (bm[i].name("profile") != "")
			sBmMaterial = sProfile;
		sBmMaterial.makeUpper();
		int j	= sArMat.find(sBmMaterial);
		if(j > -1){
			nA = 1;
			dWeight[5] = bm[i].volume() * 1e-009 * dArDens[j] + dWeight[5];
		}
	}	

// get insulation and window
	double dWeightIso;
	double dWeightWin;
	double dWeightFrame;
	PLine plElement;
	plElement = el.plEnvelope();
	double dAreaOpening;
	double dAreaGlas;
	double dAreaFrame;
	String sPropTsl;
	for(int i = 0; i < op.length(); i++){
		PLine plOpening;
		plOpening = op[i].plShape(); 
		dAreaOpening = plOpening.area() + dAreaOpening;
		
		TslInst tslOp[0];
		tslOp = op[i].tslInstAttached();
		for(int g = 0; g < tslOp.length(); g++){
			if (tslOp[g].scriptName() == "LOP"){
				sPropTsl = tslOp[g].propString(0);
				if (sPropTsl == T("Fenster") || sPropTsl == T("Terrassentür") || sPropTsl == T("Hauseingang")){
					PLine plTslOp;
					plTslOp = op[i].plShape();
					PlaneProfile pp (plTslOp);
					pp.shrink(dWid);
					PLine plTslWin[] = pp.allRings();
					dAreaGlas = plTslWin[0].area() + dAreaGlas;
					dAreaFrame = plTslOp.area() - plTslWin[0].area();
				}
			}
		}
		
		// frame and glas calculation for normal opening
		if (tslOp.length() < 1){
			PLine plOp;
			plOp = op[i].plShape();
			PlaneProfile pp (plOp);
			pp.shrink(dWid);
			PLine plWin[] = pp.allRings();
			dAreaGlas = plWin[0].area() + dAreaGlas;
			dAreaFrame = plOp.area() - plWin[0].area();
		}
	}
	
	double dAreaElement = plElement.area() - dAreaOpening;
	double dVolumeElement = dAreaElement * el.zone(0).dH();
	double dVolumeIsolation = dVolumeElement - dVolume[5];
	int x	= sArMat.find(sIso);
	if(x > -1){
		nB = 1;
		dWeightIso = dVolumeIsolation * 1e-009 * dArDens[x];
	}
	dWeight[5] = dWeightIso + dWeight[5];
	
	double dVolumeWin = dThiWin * dAreaGlas;
	int y	= sArMat.find(sWin);
	if(y > -1){
		nC = 1;
		dWeightWin = dVolumeWin * 1e-009 * dArDens[y];
	}
	dWeight[5] = dWeightWin + dWeight[5];
	
	double dVolumeFrame = dThi * dAreaFrame;
	int z	= sArMat.find(sFrame);
	if(z > -1){
		nD = 1;
		dWeightFrame = dVolumeFrame * 1e-009 * dArDens[z];
	}
	dWeight[5] = dWeightFrame + dWeight[5];
	

// get sheets
	nE = 1;
	for (int i = -5; i < 5; i++){
		if (el.zone(i).dH() > 0 && i != 0){
			Sheet sh[] = el.sheet(i);
			for(int k = 0; k < sh.length(); k++){
				dVolume[i + 5] = sh[k].volume() * 1e-009 + dVolume[i + 5];
				String sShMaterial;
				sShMaterial = sh[k].material();
				sShMaterial.makeUpper();
				int j	= sArMat.find(sShMaterial);
				if(j == -1)
					nE = -1;
				else if(j > -1)
					dWeight[i + 5] = sh[k].volume() * 1e-009 * dArDens[j] + dWeight[i	+ 5];
			}
		}//end if
	}//end for

// wall weight
	double dWeightWall = dWeight[0] + dWeight[1] + dWeight[2] + dWeight[3] + dWeight[4] + dWeight[5]
							 + dWeight[6] + dWeight[7] + dWeight[8] + dWeight[9] + dWeight[10];
	
// display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.draw(String(dWeightWall) + " " + "kg",  _Pt0, vx, vy, 1, 1, _kDeviceX);
	if( nA != 1 || nB != 1 || nC != 1 || nD != 1 || nE != 1)
		dp.draw(T("Values for some materials are missed"), _Pt0, vx, vy, 1, -3, _kDeviceX); 

/*// get TSL
	TslInst tslGie[0];
	for (int i = 0; i < tsl.length(); i++){
		if (tsl[i].scriptName() == "LUX-Giebeldefinition"){
			String sPropTslGie;
			sPropTslGie = tsl[i].propString(1);
			if (sPropTsl == T("Holz waagerecht") || sPropTsl == T("Holz senkrecht") || sPropTsl == T("Holz diagonal") ||
			sPropTsl == T("Boden / Deckel") || sPropTsl == T("Keilspund")){
				
			}
		}
	}*/
			
		
		
	
	
		
	

	
	
	


#End
#BeginThumbnail


#End
