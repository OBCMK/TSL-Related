#Version 8
#BeginDescription
Version 1.4   25.03.2010   th@hsbcad.de
   - bugfix Einzelgewicht


Version 1.3   25.03.2010   th@hsbcad.de
   - schreibt das Gewicht jedes erkannten Stabes und jeder erkannten Platte in das Sublabel
   - das Sublabel kann über die Excel-Ausgabe interpretiert werden
Version 1.2   30.06.2009   th@hsbcad.de
   - abgeleitet von LUX-Wandgewicht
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
#FileState 0
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
// basics and props
	Unit(1,"mm"); // script uses mm
	
	PropString sPath (0, "c:\\materialdefinition\\material.xml", T("Path")); //M:\\Company_April-04\\macro\\Gewicht.xml
	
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
			String sThisMat = map.keyAt(i);
			sThisMat.makeUpper();
			sArMat.append(sThisMat);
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
		if (bm[i].name("profile").makeUpper() != T("|Rectangular|").makeUpper())
		//if (bm[i].name("profile") != "")
			sBmMaterial = sProfile;
		sBmMaterial.makeUpper();
		int j	= sArMat.find(sBmMaterial);
		if(j > -1){
			nA = 1;
			dWeight[5] = bm[i].volume() * 1e-009 * dArDens[j] + dWeight[5];
			bm[i].setSubLabel(bm[i].volume() * 1e-009 * dArDens[j]);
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
				{
					dWeight[i + 5] = sh[k].volume() * 1e-009 * dArDens[j] + dWeight[i	+ 5];
					sh[k].setSubLabel(sh[k].volume() * 1e-009 * dArDens[j]);
				}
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
		dp.draw(T(""), _Pt0, vx, vy, 1, -3, _kDeviceX); 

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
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
;R-_\5[U))XUU*2-HS!:88$'"-_\`%4F4?__9
`


#End
