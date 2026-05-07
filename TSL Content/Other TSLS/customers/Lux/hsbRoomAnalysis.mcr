#Version 7
#BeginDescription
Version 2.4   28.10.2005   th-hsb-systems.de
   - bugFix Brutto/Nettoflächen bei Elementen mit mehreren Öffnungen
Version 2.3   24.08.2005   th-hsb-systems.de
   - Dach/Deckenflächenberechnung Gauben verbessert
   - Nettoflächen des Grundrisses werden nicht mehr aus dem berechneten Wert
    der ADT-Fläche ermittelt, sondern unter Berücksichtigung der eingefügten
    Subtraktionsflächen (TSL hsbArea) errechnet.
   - die Einführung des Darstellungssatzes 'hsbFlächen' mit der Darstellung 
     'Area' für alle TSL's vom Typ 'O' ist erforderlich
Version 2.2   23.08.2005   th-hsb-systems.de
   - erfordert hsbCAD12
   - Stirnflächenberechnung geändert
Version 2.1   19.08.2005   th-hsb-systems.de
   - maximale Höhe bezieht sich auf RFB
Version 2.0   19.08.2005   th-hsb-systems.de
   - die Referenzhöhe der Flächen wird nicht mehr über TSL gesteuert
Version 1.9   17.08.2005   th-hsb-systems.de
   - bugFix bei komplexen Raumformen
Version 1.8   17.06.2005   th-hsb-systems.de
   - Deckenflächen werden berechnet
Version 1.7   20.05.2005   th-hsb-systems.de
   - Es werden nun auch Elemente ausgewertet, deren Erhebung nicht mit der
     Etagenhöhe identisch ist (Giebelwände)
   - XML Ausgabe von Dachflächen
Version 1.6   19.05.2005   th-hsb-systems.de
   - neue Eigenschaft 'Etagenhöhe' verschiebt die AEC Flächen in die gewünschte Etage
Version 1.5   07.04.2005   th-hsb-systems.de
   - bugfix raumweise Ausgabe der Öffnungen
   - Beschriftungen mit optionaler Darstellung der Raumfläche und des Umfangs
   - Lage der Beschriftung über Griffe verschieblich
Version 1.4   02.03.2005   th-hsb-systems.de
   - Initialversion
Version 1.3   27.01.2005   th-hsb-systems.de
Version 1.2   26.01.2005   th-hsb-systems.de
Version 1.1   24.01.2005   th-hsb-systems.de

Version 1.0   14.01.2005   th-hsb-systems.de









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 2
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = {T("No"), T("Yes")};



	PropDouble dMaxHeight(0, 0, T("max. Height") + " (" + T("0 = none")); 
	dMaxHeight.setDescription(T("defines maximum height of elements. If none is given full height will be evaluated."));
	PropDouble dStartHeight(1, 0, T("Starting Height") + " (" + T("0 = none")); 
	dStartHeight.setDescription(T("Defines starting height of evaluation. This property allows you to split the element for different tiles, wallpapers etc."));
	PropDouble dFloorLevel(2, 0, T("Floor Level"));
	
	PropString sMat(0,"<" + T("Material") + ">", T("Material"));
	PropString sShowRoomName(7,sArNY, T("Show Room Name"),1);
	PropString sShowArea(4,sArNY, T("Show Size of Area"),1);
	PropString sShowPeri(6,sArNY, T("Show Perimeter"),1);
	PropString sShowRoomOutline(5,sArNY, T("Show Outline Room"));
	PropString sShowGraphics(2,sArNY, T("Show Graphics"));
	PropString sFilename(1, "", T("Filename"));
	
	sFilename.setDescription(T("File which contains the data of all AEC areas as well as the used elements."));
	PropInt nReadMap(0,1, T("Read Map"));
	nReadMap.setReadOnly(TRUE);

	PropString sDimStyle(3,_DimStyles,T("Dimstyle"));
	PropInt nColor (1,171,T("Color"));
setExecutionLoops(2);

// bOnInsert
	if(_bOnInsert){
		showDialog();
		_Pt0 = getPoint();
		if (sFilename==""){
			reportNotice(T("This TSL requires hsbVB to be inserted."));
			eraseInstance();
			return;
		}
	
	}	

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// declare standards
	Element el[0];
	ERoofPlane er[0];
	Display dp(-1);
	_Pt0.setZ(dFloorLevel);
	_Pt0.setX(0);
	_Pt0.setY(0);
// myhandle
	String sMyHandle;
	sMyHandle = _ThisInst.handle();

// set rights to change the map reading
	if(_bOnDebug){
		nReadMap.setReadOnly(FALSE);
	}
	
// collect linked subtraction areas
	Group grAll[] = _ThisInst.groups();	
	PLine plSubtractArea[0];
	Body bdSubtractVol[0];
	int bAlsoInSubGroups = TRUE;
	for (int g = 0 ; g < grAll.length(); g++){
		Entity ents[] = grAll[g].collectEntities( bAlsoInSubGroups, TslInst(), _kModelSpace);
		for (int i = 0 ; i < ents.length(); i++){
			TslInst tslGr = (TslInst)ents[i];
			if (tslGr.scriptName() == "hsbArea"){
				if (tslGr.map().hasPLine("plSubtract")){
					plSubtractArea.append(tslGr.map().getPLine("plSubtract"));
					bdSubtractVol.append(Body(plSubtractArea[i], _ZW * tslGr.propDouble(1),1));
					_Entity.append(ents[i]);
					setDependencyOnEntity(ents[i]);
				}
			}			
		}
	}
	
	
//output file
	String sOutputFile;
	int nFileLength;
	nFileLength = sFilename.length();
	sOutputFile = sFilename.left(nFileLength-12) + "Output.xml";
	Map mapOut;
	mapOut.readFromXmlFile(sOutputFile);
	Map mapLinkedTSL;
	mapLinkedTSL = mapOut.getMap("LinkedTSL");
	mapLinkedTSL.setString(sMyHandle,sMyHandle);
	mapOut.setMap("LinkedTSL", mapLinkedTSL);
	
// read data file
	// readfile only once
	if (nReadMap == 1){
		_Map.readFromXmlFile(sFilename);
		nReadMap.set(0);
	}

	Map submap;
	PLine plArea[0];
	String sRoomNames[0];
	Entity entRooms[0];

	Opening opWnd[0];
	String sWndDesc[0];
	String sWndEndCap[0];
	String sWndStyle[0];	
	
	
	for (int i = 0; i < _Map.length();i++){
		// collect elements from map
		if (_Map.hasMap("el" + i)){
			submap= _Map.getMap("el" + i);	
			Entity ent;
			ent= submap.getEntity("handle");
			el.append((Element)ent);

			Opening op[0];
			op = el[i].opening();	
			Map mapOp;
			for (int o = 0; o < op.length(); o++)
				mapOp.setString("opening" + o, op[o].handle());

			submap.setString("sNumber", el[i].number());
			submap.setString("sCode", el[i].code());
			submap.setPoint3d("ptOrg", el[i].coordSys().ptOrg());
			submap.setDouble("Width", el[i].dPosZOutlineFront()-el[i].dPosZOutlineBack());
			submap.setMap("Openings",mapOp);
			mapOut.setMap("el_" + el[i].handle(),submap);
		}
		if (_Map.hasMap("Room" + i)){
			submap= _Map.getMap("Room" + i);	

			// collect boundings and extensions of area to transform
			// points to real location
			double dRot;
			Point3d ptLoc;
			Point3d ptMinExt, ptMaxExt, ptMinBounds, ptMaxBounds;
			
			if (submap.hasString("Name"))
				sRoomNames.append(submap.getString("Name"));
			if (submap.hasEntity("handle"))
				entRooms.append(submap.getEntity("handle"));
			if (submap.hasDouble("Rotation"))
				dRot=submap.getDouble("Rotation");
			if (submap.hasPoint3d("minExt"))
					ptMinExt=submap.getPoint3d("minExt");
			if (submap.hasPoint3d("minBounds"))
					ptMinBounds=submap.getPoint3d("minBounds");
			if (submap.hasPoint3d("maxExt"))
					ptMaxExt=submap.getPoint3d("maxExt");
			if (submap.hasPoint3d("maxBounds"))
					ptMaxBounds=submap.getPoint3d("maxBounds");
			if (submap.hasPoint3d("Location"))
					ptLoc=submap.getPoint3d("Location");
			

			mapOut.setMap("Room_" + entRooms[i].handle(),submap);
			
			//submap.setString("Material",sMat);
			//submap.setString("sMyHandle",sMyHandle);
			//mapOut.setMap("Room" + i + sMyHandle, submap);	

			// collect points of area and add vertices to temp pline
			PLine plTmp(_ZW);
			for (int j = 0; j < submap.length();j++){
				if (submap.hasPoint3d("pt" + j)){
					plTmp.addVertex(submap.getPoint3d("pt"+j));
					if (j== 0)
						ptLoc = submap.getPoint3d("pt"+j);
					}
			}
			
			plTmp.close();

			// create transformation 
			CoordSys csRot;
			csRot.setToRotation(dRot, _ZW, ptLoc);
			ptMinBounds.transformBy(csRot);
			ptMaxBounds.transformBy(csRot);

			// swap coordinates if necess.
			if (ptMinBounds.X() > ptMaxBounds.X()){
				double dTmp;
				dTmp = ptMinBounds.X();
				ptMinBounds.setX(ptMaxBounds.X());
				ptMaxBounds.setX(dTmp);	
			}
			if (ptMinBounds.Y() > ptMaxBounds.Y()){
				double dTmp;
				dTmp = ptMinBounds.Y();			
				ptMinBounds.setY(ptMaxBounds.Y());
				ptMaxBounds.setY(dTmp);		
			}

			
			/*ptMinExt.vis(3);
			ptMinBounds.vis(i);
			ptMaxExt.vis(5);
			ptMaxBounds.vis(i);
			plTmp.vis(3);*/
			// rotate and translate
			plTmp.transformBy(csRot);
			//plTmp.vis(4);
			plTmp.transformBy(ptMinExt-ptMinBounds);
			
			plTmp.transformBy(_ZW * dFloorLevel);	
			
			// find lower left XBound on pline
			PlaneProfile ppTmp(plTmp);
			LineSeg lsTmp = ppTmp.extentInDir(_YW);
			plTmp.transformBy(ptMinExt - lsTmp.ptStart());	
			//plTmp.vis(2);
			
			
			
			// append to plArea
			plArea.append(plTmp);
		}// endif room
		if (_Map.hasMap("opening" + i)){
			submap= _Map.getMap("opening" + i);
					
			if (submap.hasEntity("handle")){
				Entity entOp;
				entOp = submap.getEntity("handle");
				Opening op;
				op = (Opening)entOp;
				mapOut.setMap("op_" + op.handle(),submap);	

			}// end if handle	
		}
		if (_Map.hasMap("Eroof" + i)){
			submap= _Map.getMap("Eroof" + i);
					
			if (submap.hasEntity("handle")){
				Entity entRoof;
				entRoof= submap.getEntity("handle");
				er.append((ERoofPlane)entRoof);
				mapOut.setMap("er_" + er[i].handle(),submap);	

			}// end if handle	
		}
	}// next i END Map

// display rooms
	Display dpRoom(-1);
	Display dpRoomArea(-1);
	double dCalculatedArea[0];
	for(int i = 0; i < plArea.length();i++){		
		//loop over all subtraction areas
		PlaneProfile ppMyArea(plArea[i]);
		for (int s = 0; s < plSubtractArea.length(); s++){
			PlaneProfile ppSubtract(plSubtractArea[s]);
			ppMyArea.subtractProfile(ppSubtract);
		}
		dCalculatedArea.append(ppMyArea.area() / 10e5);
		
		int nDisplayOffset = 3;
		dpRoom.color(nColor);
		dpRoom.dimStyle(sDimStyle);
		//dpRoom.showInDispRep("Model");		
		dpRoomArea.color(nColor);
		dpRoomArea.dimStyle(sDimStyle);
		dpRoomArea.showInDispRep("Area");
		// preset location of description to geometrical mid of room
		Point3d ptMid;
		ptMid.setToAverage(plArea[i].vertexPoints(TRUE));
		if (_PtG.length() < i+1)
			_PtG.append(ptMid);
	
		// relocate grip's Z
		_PtG[i] = _PtG[i] - _ZW * _ZW.dotProduct(_PtG[i] - _Pt0);
		// draw roomname
		
		if (sShowRoomName == sArNY[1]){
			dpRoom.draw(sRoomNames[i], _PtG[i], _XW, _YW, 0,0);
			dpRoomArea.draw(sRoomNames[i], _PtG[i], _XW, _YW, 0,0);			
		}
		// draw outline of room
		if (sShowRoomOutline == sArNY[1]){
			dpRoomArea.draw(plArea[i]);	
		}
		// draw value of area
		if (sShowArea == sArNY[1]){
			String sAreaValue;
			sAreaValue.formatUnit(dCalculatedArea[i] ,sDimStyle);
			dpRoom.draw(sAreaValue + " m²" ,_PtG[i], _XW, _YW, 0,-nDisplayOffset );
			dpRoomArea.draw(sAreaValue + " m²" ,_PtG[i], _XW, _YW, 0,-nDisplayOffset );
			nDisplayOffset = nDisplayOffset + 3;
		}
		// draw value of perimeter
		if (sShowPeri == sArNY[1]){
			Point3d ptPeri[] = plArea[i].vertexPoints(TRUE);
			double dPeriValue;
			for (int p = 0; p < ptPeri.length(); p++){
				int n = p+1;
				if (p == ptPeri.length()-1)
					n = 0;
				dPeriValue = Vector3d (ptPeri[p]-ptPeri[n]).length() + dPeriValue;
			}
			String sPeriValue;
			sPeriValue.formatUnit(dPeriValue / U(1000),sDimStyle);				
			dpRoomArea.draw(sPeriValue + " m" ,_PtG[i], _XW, _YW, 0,-nDisplayOffset );

		}
		// if no relevant displays are selected display scriptname 
		if (sShowRoomName == sArNY[0] && sShowArea == sArNY[0] && sShowPeri == sArNY[0]){
			dpRoom.draw(scriptName(), _Pt0, _XW, _YW, 0,0);
			_PtG.setLength(0);
		}

	}//end Display rooms


// stop execution if not at least one element in SSet
	if (el.length() < 1){
		Display dpErr(1);
		dpErr.draw(scriptName(),_Pt0, _XW, _YW,0,0,_kDeviceX);
		dpErr.draw(T("no elements found"),_Pt0, _XW, _YW,0,-2,_kDeviceX);
		return;
	}
		
// declare standards
	CoordSys cs[0];
	Point3d pt0[0];
	Vector3d vx[0],vy[0],vz[0];
	Point3d ptMidEl[0];
	//Body bdEl[0];
	PLine plEl[0];
	double dElD[0];
	for(int i = 0; i < el.length(); i++){
		cs.append(el[i].coordSys());
		pt0.append(cs[i].ptOrg());
		vx.append(cs[i].vecX());
		vy.append(cs[i].vecY());
		vz.append(cs[i].vecZ());
		pt0[i].vis(i);

		dElD.append(el[i].dPosZOutlineFront() - el[i].dPosZOutlineBack());
		// get outline of wall
		plEl.append(el[i].plOutlineWall());
		plEl[i].transformBy(_ZW * _ZW.dotProduct(_Pt0 - pt0[i]));
		plEl[i].vis(3);
		
		Point3d ptTmp;
		ptTmp.setToAverage(plEl[i].vertexPoints(TRUE));
		ptMidEl.append(ptTmp);

	}









// some values to output
	String sAreaName[plArea.length()];


// loop over all rooms
	for (int i = 0; i < plArea.length(); i++){

	//if(_bOnDebug)	reportNotice("\n   Room " + i);	
		// store name of the room
		//if (_Map.hasString("Name" + i))
		//	sAreaName[i] = _Map.getString("Name" + i);

		// collect points of areapoly
		Point3d ptGrips[0];
		ptGrips = plArea[i].vertexPoints(TRUE);
		

			
		if (ptGrips.length() <=0) continue;
		// create linesegments of it
		LineSeg lseg[0];
		for (int p = 0; p < ptGrips.length()-1; p++)
			lseg.append(LineSeg(ptGrips[p],ptGrips[p+1]));
		lseg.append(LineSeg(ptGrips[ptGrips.length()-1], ptGrips[0]));

		// declare doubles for max room height
		double dMinRoomZ, dMaxRoomZ;

		// loop over all walls
		for (int e = 0; e < el.length(); e++){
			Body bdElement = el[e].realBody();
			//bdElement.vis(4);
			double dMinElemZ = U(200000), dMaxElemZ;
			//if(_bOnDebug) reportNotice("\n      Element " + e + " has " + lseg.length() + " segments" );	

			// collect openings of element
			Opening op[0];
			op = el[e].opening();
			PlaneProfile ppOp[0], ppBd;
			PLine plOp[0];
			for (int o = 0; o < op.length(); o++){
				plOp.append(op[o].plShape());
				ppOp.append(PlaneProfile(plOp[o]));
			}


			double dSubtractArea;
			double dBrutArea;
			double dTotalSegLength;
			// check if at least a tiny peace of the segment is on wall outline

			for (int l = 0; l < lseg.length(); l++){
				//if(_bOnDebug) reportNotice("\n         Starting segments... " );	
				//Vectors of linesegment

				double dSegLengthToRoom = 0;
				Vector3d vxSeg, vzSeg;
				vxSeg = lseg[l].ptEnd() - lseg[l].ptStart();
				double dSegLength = vxSeg.length();
				vxSeg.normalize();
				Point3d ptSeg[] = {lseg[l].ptStart(), lseg[l].ptEnd()};


				if (vxSeg.isCodirectionalTo(vx[e])){
					vxSeg = - vxSeg;
					ptSeg.swap(0,1);
				}
				vzSeg = vxSeg.crossProduct(vy[e]);//vz[e];
				if (vz[e].dotProduct(ptMidEl[e] - lseg[l].ptMid()) < 0)
					vzSeg = - vzSeg;

				// check if at least one point of segment is on outline
				if ( (plEl[e].isOn(ptSeg[0]) && plEl[e].isOn(ptSeg[0] + vxSeg * U(1)) ) ||
					 (plEl[e].isOn(ptSeg[1]) && plEl[e].isOn(ptSeg[1] - vxSeg * U(1)) ) ||
					 (plEl[e].isOn(lseg[l].ptMid()) ) ){
				//if(_bOnDebug) reportNotice("\n         Segment " + l + " is on" );	
					// create body from segment
					double dBdLength = U(40000);
					if (dMaxHeight > 0) dBdLength = dMaxHeight-dStartHeight;					
					Body bd;
					//get local plane
					Plane pnLoc(lseg[l].ptMid(), vzSeg);
					//collect pp of segment body
					PlaneProfile ppEl;//ppBd, 


					// element is parallel to segment
					if (vzSeg.isParallelTo(vz[e])){
					  bd = Body(lseg[l].ptMid() + vy[e] * dStartHeight, vy[e], vx[e], vzSeg, dBdLength , dSegLength, U(10), 1, 0 , 1);
					  //bd.vis(4);
					  //ppBd = bd.extractContactFaceInPlane(pnLoc, U(10));
					  //ppBd.vis(2);

					  lseg[l].vis(l);
					  vxSeg.vis(lseg[l].ptMid(),l);
					  vzSeg.vis(lseg[l].ptMid(),l);
					  //bd.vis(l);
					  //collect PP of element
					  ppEl = PlaneProfile (el[e].plEnvelope(lseg[l].ptMid()));
					  //ppEl.vis(i+1);
					  // collect total segment length of element
					  dSegLengthToRoom = abs(vx[e].dotProduct(ptSeg[0]-ptSeg[1]));
					}// end if parallel
					else{// element is not parallel to segment
						//face at front end
						ppEl = bdElement.extractContactFaceInPlane(pnLoc, U(10));
						
						//loop over all elements to find connecting element
						PlaneProfile ppEl2,ppUnion2;
						for (int f = 0; f < el.length();f++){
							ppEl2 = el[f].realBody().extractContactFaceInPlane(Plane(lseg[l].ptMid(),vzSeg), U(10));
							ppEl.intersectWith(ppEl2);//resulting face front end
						}											
						//bdElement.vis(3);
						ppEl.vis(i+1);
					}

				  	// unite pp's and subtract openings
					//ppBd.vis(2);
				  	ppBd = bd.extractContactFaceInPlane(pnLoc, U(10));
			     	int nPPUnite = ppBd.intersectWith(ppEl);
					//ppBd.vis(3);
				  	if(vzSeg.isParallelTo(vz[e]))
				  		for (int o = 0; o < op.length(); o++)
				  			nPPUnite = ppBd.subtractProfile(ppOp[o]);
							// known inaccuracy for windows and openings which reside on the corner of two elements
				 
					// collect polylines from pp 
				  	PLine plPP[0];
				 	plPP = ppBd.allRings();
				  	int nRingIsOp[0];
				 	nRingIsOp = ppBd.ringIsOpening();
				 	for (int p = 0; p < ppBd.numRings(); p++){
				  		if (nRingIsOp[p] == FALSE){
							dBrutArea = plPP[p].area(); 

							// collect lowest and highest point off projection
							Point3d ptZ[] = plPP[p].vertexPoints(TRUE);
							ptZ=Line(_Pt0,_ZW).orderPoints(ptZ);
							dMinElemZ = ptZ[0].Z();
							dMaxElemZ = ptZ[ptZ.length()-1].Z();
							if (dMinElemZ  < dMinRoomZ) dMinRoomZ = dMinElemZ ;
							if (dMaxElemZ  > dMaxRoomZ) dMaxRoomZ = dMaxElemZ ;
						}			
						else if(nRingIsOp[p] == TRUE){
							dSubtractArea = dSubtractArea  + plPP[p].area(); //(TH 28.10.2005): dSubtractArea  +
						}
					}
				  	//reportNotice("\nRoom:" + i + "  Element: " + el[e].number() + "  Segment: " + l + "  Rings: " + ppBd.numRings() + "  Area:" + dBrutArea + "  SubArea:" + dSubtractArea );
				  	//ppBd.vis(l);
				  	if (sShowGraphics == sArNY[1]){
						dpRoomArea.color(i);
						dpRoomArea.draw(ppBd);//,_kDrawFilled);
				  	}

					//write segments to tsl handle
					Map mapLinked;
					Map mapRoom;
					Map mapEl;
					Map mapSeg;
					Map mapOp;

					mapLinked= mapOut.getMap("LinkedTSL");
					 submap = mapLinked.getMap("TSL_" + sMyHandle);
					  mapRoom = submap.getMap("Room_" + entRooms[i].handle());
					   mapEl = mapRoom.getMap("Element_" + el[e].handle());
					   	  //if (_bOnDebug) reportNotice("\n" + "Element " + el[e].number() + " has " + op.length() + " openings");
						  for(int o = 0; o < op.length();o++){
							Point3d ptOpExtr[0];
							ptOpExtr = plOp[o].vertexPoints(TRUE);
							ptOpExtr = Line(ptSeg[0],vxSeg).orderPoints(ptOpExtr);
							ptOpExtr[0].vis(1);
							ptOpExtr[ptOpExtr.length()-1] .vis(2);

							double dDist0 = vxSeg.dotProduct(ptOpExtr[0] - ptSeg[0]);
							double dDist1 = vxSeg.dotProduct(ptOpExtr[ptOpExtr.length()-1] - ptSeg[1]);
							//if (_bOnDebug) reportNotice("\n Distances: " + dDist0 +"/" +dDist1);
							if (dDist0 >= 0 && dDist1 <=0){
								//if (_bOnDebug) reportNotice("\n    opening " + o +" is on segement " + l);
								mapSeg.getMap("Openings");
								mapOp.setEntity("Opening" + o,op[o]);
								mapSeg.setMap("Openings", mapOp);
							}

						  }
					    mapSeg.setDouble("dBrutArea", dBrutArea,_kArea);
					    mapSeg.setDouble("dSubtractArea", dSubtractArea,_kArea);
					    mapSeg.setDouble("dMinElemZ", dMinElemZ,_kLength);
					    mapSeg.setDouble("dMaxElemZ", dMaxElemZ,_kLength);
					    mapSeg.setDouble("dTotalSegLength", dSegLengthToRoom,_kLength);
  
					  mapEl.setString("Name", el[e].number());
					  mapEl.setMap("Seg" + l, mapSeg);
			
					 mapRoom.setString("Name",sRoomNames[i]);
					 mapRoom.setMap("Element_" + el[e].handle(), mapEl);					
					
					submap.setString("Material" , sMat); 
					submap.setMap("Room_" + entRooms[i].handle(), mapRoom);

					mapLinked.setMap("TSL_" + sMyHandle, submap);
					mapOut.setMap("LinkedTSL", mapLinked);
				}//end if is on
			}//next l


		} // next e	
		
		
		// ANALYZE ROOFPLANES________________________________________________________________
		Display dpRoof(220);
		dpRoof.showInDispRep("Area");

		double dClngBrut, dClngNet;
		
		// get copy of pline and create body on top of room ceiling
		PLine plAreaCopy = plArea[i];
		Body bd2(plAreaCopy, _ZW * U(10), 1);
		bd2.transformBy(_ZW * dMaxHeight);
		PlaneProfile ppCopy(plAreaCopy);
		ppCopy.shrink(-U(1000));
		PLine plAllCopy[] = ppCopy.allRings();
		plAllCopy[0].transformBy(_ZW * dMaxHeight);
		Body bdMaxRoom(plAllCopy[0], _ZW * U(10000), 1);
	
		// do ceiling calculation for rooms without roofplanes
		if (dMaxHeight != 0 && er.length() == 0){
			PlaneProfile ppCeiling;
			//bd2.vis(4);
			ppCeiling = bd2.extractContactFaceInPlane(Plane(_Pt0 + _ZW * dMaxHeight, _ZW), U(1));
			PLine plClng[] = ppCeiling.allRings();
			if (plClng.length() > 0)
				dClngBrut = dClngBrut + plClng[0].area()/U(1000000);
			if (sShowGraphics == sArNY[1])
				dpRoof.draw(ppCeiling);
		}
		
		//bdMaxCeiling.vis(4);
		//bdMaxRoom.vis(2); 
	
		// ceiling calculation for rooms intersecting roofplanes
		// collect bodies on top of roofplanes
		Body bdEr[0];
		for (int e = 0; e < er.length(); e++){
			Vector3d vzEr = er[e].coordSys().vecZ();
			Point3d ptEr = er[e].coordSys().ptOrg();
			bdEr.append(Body(er[e].plEnvelope(), vzEr * U(20000), 1));
		}
		// loop over roofplanes
		for (int e = 0; e < er.length(); e++){
			Vector3d vzEr = er[e].coordSys().vecZ();
			Point3d ptEr = er[e].coordSys().ptOrg();
			PlaneProfile ppRoof(er[e].plEnvelope());		
			ppRoof.vis(1);	
			plAreaCopy.projectPointsToPlane(Plane(ptEr, vzEr), _ZW);		

			//check if at least one point is in roofpoly
				int bIsIn = FALSE;
				Point3d ptAreaCopy[] = plAreaCopy.vertexPoints(TRUE);
				for (int k = 0; k < ptAreaCopy.length(); k++)
					if (ppRoof.pointInProfile(ptAreaCopy[k]) == _kPointInProfile)
						bIsIn = TRUE;
			
			if (bIsIn){						
				Body bd1(plAreaCopy, vzEr * U(10), 1);
				
				bd1.intersectWith(bdEr[e]);
				bd1.vis(2);
				// calculation if maxHeight is defined
				if (dMaxHeight != 0){
					PlaneProfile ppCeiling;
					bd1.subPart(bdMaxRoom);
					for (int v = 0; v < bdSubtractVol.length(); v++)
						if (bd1.hasIntersection(bdSubtractVol[v]))
							bd1.subPart(bdSubtractVol[v]);
					//bd1.vis(3);
					ppCeiling = bd1.extractContactFaceInPlane(Plane(ptEr, vzEr), U(1));
					PLine plClng[] = ppCeiling.allRings();
					if (plClng.length() > 0)
						dClngBrut = dClngBrut + plClng[0].area()/U(1000000);
					if (sShowGraphics == sArNY[1])
						dpRoof.draw(ppCeiling);

					//bd2.vis(5);
					for (int b = 0; b < bdEr.length(); b++){
						if (bd2.hasIntersection(bdEr[b]))
							bd2.subPart(bdEr[b]);		
					}		
					ppCeiling = bd2.extractContactFaceInPlane(Plane(_Pt0 + _ZW * dMaxHeight,_ZW), U(1));

					//subtract profile from horizontal planes
					for (int v = 0; v < bdSubtractVol.length(); v++)
						if (bd2.hasIntersection(bdSubtractVol[v]))
							ppCeiling.subtractProfile(PlaneProfile(plSubtractArea[v]));
							
					ppCeiling.vis(3);
					plClng = ppCeiling.allRings();
					if (plClng.length() > 0)
						dClngBrut = dClngBrut + plClng[0].area()/U(1000000);
					if (sShowGraphics == sArNY[1])
						dpRoof.draw(ppCeiling);							
				}//end if dMaxHeight != 0
				// maxHeight is not defined
				else{		
					PlaneProfile ppCeiling(plAreaCopy);
					ppCeiling.intersectWith(ppRoof);
					if (sShowGraphics == sArNY[1])	
						dpRoof.draw(ppCeiling);	
					PLine plClng[] = ppCeiling.allRings();
					dClngBrut = dClngBrut + plClng[0].area()/U(1000000);
				}
				
			} // is within roofarea
		} // next e roof
		// end roofplane analysis__________________________________________

		//write room data to tsl handle
		Map mapRoom;

		if (mapOut.hasMap("Room_" + entRooms[i].handle())){
			mapRoom = mapOut.getMap("Room_" + entRooms[i].handle());
			mapRoom.setDouble("dMinRoomZ", dMinRoomZ);	
			mapRoom.setDouble("dMaxRoomZ", dMaxRoomZ);
			mapRoom.setDouble("dClngBrut", dClngBrut);
	   mapRoom.setDouble("CalculatedArea", dCalculatedArea[i]);		
			mapOut.setMap("Room_" + entRooms[i].handle(), mapRoom);
		}
	}// next i








// output map

	mapOut.writeToXmlFile(sOutputFile);


/*
	Display dpDebug(-1);
	dpDebug.draw(scriptName(),_Pt0,_XW,_YW,0,0,_kDeviceX);
	for (int i = 0; i < plArea.length(); i++){
		dpDebug.color(i+1);
		//dpDebug.draw(plArea[i]);
	}



/*
				// write all linked elements to corresponding room
				if (mapOut.hasMap("Room"+i+sMyHandle)){
					Map mapTmp;
					mapTmp = mapOut.getMap("Room"+i+sMyHandle);
					
					// add area if element has already data in the map
					if (mapTmp.hasMap("Element" + e)){
						Map mapElement = mapTmp.getMap("Element" + e);
						// check if brutarea exists
						if (mapElement.hasDouble("dBrutArea")){
							double	dTmp = mapElement.getDouble("dBrutArea");
							dBrutArea = dBrutArea + dTmp;
						}
						// check if subtractarea exists
						if (mapElement.hasDouble("dSubtractArea")){
							double	dTmp = mapElement.getDouble("dSubtractArea");
							dSubtractArea = dSubtractArea + dTmp;
						}
						// check if totalsegmentlength exists
						if (mapElement.hasDouble("dSegLengthToRoom")){
							double	dTmp = mapElement.getDouble("dSegLengthToRoom");
reportNotice("\n" + "room " + i + " element:" + e + "  segment " + l + " length:" + dSegLengthToRoom +" read from map " + dTmp);
							dSegLengthToRoom = dSegLengthToRoom + dTmp;
						}
					}
dTotalSegLength = dTotalSegLength + dSegLengthToRoom;
					Map mapElemData;
					mapElemData.setString("sNumber", el[e].number());
					mapElemData.setString("sCode", el[e].code());
					mapElemData.setDouble("dBrutArea", dBrutArea,_kArea);
					mapElemData.setDouble("dSubtractArea", dSubtractArea,_kArea);
					mapElemData.setDouble("dMinElemZ", dMinElemZ,_kLength);
					mapElemData.setDouble("dMaxElemZ", dMaxElemZ,_kLength);
					mapElemData.setDouble("dTotalSegLength", dTotalSegLength);
					//Map mapTSL;
					//mapTSL.setMap(sMyHandle, mapElemData);
					//mapTmp.setMap("Element" + e, mapTSL);
					mapTmp.setMap("Element" + e , mapElemData);
					mapOut.setMap("Room"+i+sMyHandle, mapTmp);

				}
*/










#End
#BeginThumbnail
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
0`"@`H`*`"@`H`*`"@#__V0``
`





#End
