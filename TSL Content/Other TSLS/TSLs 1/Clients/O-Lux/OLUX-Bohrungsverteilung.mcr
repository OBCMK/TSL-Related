#Version 7
#BeginDescription
Version 1.0   06.05.2008   th@hsbCAD.de
   - erzeugt eine Verteilung an Bohrungen in einem Stab mit Hilfe des
     tsl's OLUX-BALKENBOHRUNG. Dieses tsl muss in der Zeichnung
     oder im Verzeichnis <hsbCompany>\tsl vorhanden sein 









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
	int nDebug = false;
	PropDouble dDist0(6, U(250), T("Distance from startpoint"));
	PropDouble dDist1(7, U(250), T("Distance from endpoint"));
	PropDouble dDistEdge(8, U(70), T("Distance from edge"));
	PropDouble dMaxDist(9, U(1250), T("Distance between drills"));
	double dDrillShorten;//(5, U(0), T("Shorten Drill"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sDrillElongated (0, sArNY, T("elongated drill"),1);
	String sArDir[] = {T("Right"), T("Top"), T("Left"), T("Bottom")};
	PropString sDirection (1, sArDir, T("Direction"),1);
	String sArMode[] = {T("|Even Distribution|"), T("|Fixed Distribution|")};
	PropString sMode (3, sArMode, T("|Distribution Mode|"));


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

	PropString sShowInBom (5, sArNY, T("Show in hsbBOM"));	
;

// at time of insertion
	if(_bOnInsert) {
		
		PrEntity ssE(T("Select a set of beams "), Beam());
  		if (ssE.go())
    		_Beam = ssE.beamSet();
		if (_Beam.length() == 0){
			eraseInstance();
			return;
		}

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
//}

// ints
	int nMode = sArMode.find(sMode,0);


// loop over all beams
	for(int b = 0; b < _Beam.length(); b++){
		_Pt0 = _Beam[b].ptCen();
// some vectors
	Vector3d vx, vy, vz, vxT, vyT, vzT;
	vy = _Beam[b].vecY();
	vz = _Beam[b].vecZ();
	// 
	_PtG[1] =  _PtG[1] - vy.dotProduct(_PtG[1] - _PtG[0]) * vy - vz.dotProduct(_PtG[1] - _PtG[0]) * vz;
	_PtG[1].vis(1);
	vx = _PtG[1] - _PtG[0]; vx.normalize();
	vx.vis(_PtG[0],1);
	
	//redim y and z
	vz = _Beam[b].vecD(_ZW);
	vy = vz.crossProduct(vx);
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
	String strScriptName = "OLUX Balkenbohrung"; // name of the script
	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = vy;
	Beam lstBeams[0];
	Element lstElements[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTsl;
	mapTsl.setVector3d("vxT", -vz);
	mapTsl.setVector3d("vyT", vy);
		
	lstBeams.append(_Beam[b]); // will become _Beam0


	lstPropDouble.append(dDiam);
	lstPropDouble.append(dDepth);
	lstPropDouble.append(dDiamSink);
	lstPropDouble.append(dDepthSink);
	lstPropDouble.append(dDiamScrew);
	lstPropDouble.append(dLength);				
	
	lstPropString.append(sDimStyle);
	lstPropString.append(sMat );
	lstPropString.append(sDesc );
	lstPropString.append(sLayer );
	lstPropString.append(sLayerDesc );
	lstPropString.append(sShowInBom );

	
	lstPropInt.append(nColor);


// set distribution
	Point3d pSet;
	pSet = _PtG[0] + vx * dDist0 + vz * .5 * _Beam[b].dD(vz);
	lstPoints.append(pSet); 
	//lstPoints.append(pSet);
	//lstPoints.append(pSet - vxT * (_Beam[b].dD(vxT) - dDrillShorten)); 

	TslInst tsl;
	if (!nDebug)
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
			lstPropInt, lstPropDouble, lstPropString,_kModelSpace, mapTsl); // create new instance
	for (int i = 0; i < nNumDrills; i++){
		pSet.transformBy(vx * dDrDist);
		pSet.vis(i);
		lstPoints.setLength(0);
		lstPoints.append(pSet); 
		//lstPoints.append(pSet - vxT * (_Beam[b].dD(vxT) - dDrillShorten)); 
		if (!nDebug)		
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString,_kModelSpace, mapTsl ); // create new instance
	}


	if (_PtG.length() > 2){
		// reference drill
		lstPoints.setLength(0);
		pSet = _PtG[2] + (0.5 * _Beam[b].dD(vz) - vz.dotProduct(_PtG[2] - _Pt0)) * vz;
		lstPoints.append(pSet); 
		//lstPoints.append(pSet - vxT * U(5)); 	
		if (!nDebug)
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString ,_kModelSpace, mapTsl); // create new instance
	}
	
	}//next b

// add comment /* for debugging	
}

eraseInstance();







#End
#BeginThumbnail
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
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
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0!__9
`

#End
