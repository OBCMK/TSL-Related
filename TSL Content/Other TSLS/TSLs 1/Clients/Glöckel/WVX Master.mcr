#Version 7
#BeginDescription
Version 1.2   10.01.2005   th@hsb-systems.de
   - Korrektur bei identischer Binderbeschreibung
Version 1.1   03.12.2004   th@hsb-systems.de 
   - Betarelease
Version 1.0   26.11.2004   th@hsb-systems.de 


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
// general
	U(1,"mm");
	setExecutionLoops(2);




// Props
	double dDiam = U(30);
	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));
	PropString sFilename(1, "", T("Filename"));
	sFilename.setReadOnly(TRUE);

// on insert
	if (_bOnInsert){
		_Beam.append(getBeam());
		_Beam.append(getBeam());

  		PrEntity ssE(T("Select first") +" " + T("polyline and spantdescription"), Entity());
  		if (ssE.go()) {
    		Entity ents[] = ssE.set();				
			for (int i = 0; i < ents.length(); i++){
				if (ents[i].typeName()  == "AcDbPolyline"){
					_Entity.append(ents[i]);
					//_Map.setEntity("entPLine0" , ents[i]);
				}
				else if (ents[i].typeName()  == "Hsb_SpantDesc"){
					//_Map.setEntity("SpantDesc0", ents[i]);	
					_Entity.append(ents[i]);	
				}
			}// next i
  		}// end if ssE
  		PrEntity ssE1(T("Select second") +" " + T("polyline and spantdescription") + " " + T("(optional)"), Entity());
  		if (ssE1.go()) {
    		Entity ents[] = ssE1.set();				
			for (int i = 0; i < ents.length(); i++){
				if (ents[i].typeName()  == "AcDbPolyline"){
					//_Map.setEntity("entPLine1" , ents[i]);
					_Entity.append(ents[i]);
				}
				else if (ents[i].typeName()  == "Hsb_SpantDesc"){
					//_Map.setEntity("SpantDesc1", ents[i]);
					_Entity.append(ents[i]);	
				}
			}// next i
  		}// end if ssE




	}// end bOnInsert

	int nCntPL, nCntSD;
	for (int i = 0; i < _Entity.length(); i++) {
		if (_Entity[i].typeName()  == "AcDbPolyline"){
			_Map.setEntity("entPLine" + nCntPL , _Entity[i]);
			nCntPL++;
		}
		if (_Entity[i].typeName()  == "Hsb_SpantDesc"){
			_Map.setEntity("SpantDesc" + nCntSD , _Entity[i]);
			nCntSD++;
		}

	}
	if (!(_Map.hasEntity("entPLine0") && _Map.hasEntity("SpantDesc0"))){
		reportNotice("\n" + T("Invalid selection"));
		eraseInstance();
		return;
	}

	Beam bm0, bm1;
	bm0 = _Beam[0];
	bm1 = _Beam[1];
	Vector3d vx0,vy0, vz0, vx1,vy1, vz1;
	vx0 = bm0 .vecX();
	vy0 = bm0 .vecY();
	vz0 = bm0 .vecZ();
	vx1 = bm1 .vecX();
	vy1 = bm1 .vecY();
	vz1 = bm1 .vecZ();

	// flip y-directions if needed
	if (vy0.dotProduct(bm1.ptCen() - bm0.ptCen()) > 0)
		vy0 = -vy0;
	if (vy1.dotProduct(bm0.ptCen() - bm1.ptCen()) > 0)
		vy1 = -vy1;

	Point3d ptCen0, ptCen1;
	ptCen0 = bm0.ptCen();
	ptCen1 = bm1.ptCen();
	ptCen0.vis(2);
	ptCen1.vis(3);

	_Pt0 = bm0.ptRef();
	_Pt0.vis(1);
	vx0.vis(_Pt0,1);
	vy0.vis(_Pt0,1);
	vz0.vis(_Pt0,1);

	vx1.vis(bm1.ptRef(),2);
	vy1.vis(bm1.ptRef(),2);
	vz1.vis(bm1.ptRef(),2);

// display
	Display dp(2);
	dp.dimStyle(sDimStyle);


// some ints
	int bHas2= FALSE;
	if (_Map.hasEntity("entPLine1") && _Map.hasEntity("SpantDesc1"))
		bHas2 = TRUE;


// reposition pt0 and ptg
//	_Pt0 = _Pt0 - vy0 * vy0.dotProduct(_Pt0 - ptCen0);
//	_PtG[0] = _PtG[0] - vy1 * vy1.dotProduct(_PtG[0] - ptCen1);

//	_PtG[0].vis(6);

// collect recorded pline and spantdef


	Entity entSpantdef0, entSpantdef1, entPLine0, entPLine1;
	Point3d ptGripsPLine0[0],ptGripsPLine1[0];
	if (_Map.hasEntity("entPLine0")){
		entPLine0= _Map.getEntity("entPLine0");
		ptGripsPLine0 = entPLine0.gripPoints();
		setDependencyOnEntity(entPLine0);
	}
	if (_Map.hasEntity("SpantDesc0"))
		entSpantdef0 = _Map.getEntity("SpantDesc0");

	if (bHas2){
		entPLine1= _Map.getEntity("entPLine1");
		ptGripsPLine1 = entPLine1.gripPoints();
		entSpantdef1 = _Map.getEntity("SpantDesc1");
	}


// stop execution if different amount of grips
	if (ptGripsPLine0.length() != ptGripsPLine1.length() && ptGripsPLine1.length()>0 ){
		reportNotice("\n" + T("The amount of insertion points is different.") + "\n" + 
			T("Please draw 2 corresponding polylines or add/remove vertices off the polylines") + "\n\n" +
			T("The TSL will now be removed from the drawing")); 
		eraseInstance();
		return;
	}



// define reference points	
	Point3d ptGrips[] = entSpantdef0.gripPoints();
	Point3d ptRefDesc[0];
	ptRefDesc.append(ptGrips[0]);
	ptRefDesc[0].vis(0);

	ptGrips = entSpantdef1.gripPoints();
	if (ptGrips.length() < 0)
		ptRefDesc.append(ptGrips[0]);
	ptRefDesc[0].vis(1);

// transform vectors to gluelam
	CoordSys cs0(bm0.ptRef(), vx0,vz0, vy0);
	CoordSys cs1(bm1.ptRef(), vx1,vz1, vy1);


// collect the vectors from ref to all vertices
	Vector3d vXX0[0], vXX1[0];
	Point3d ptGluelam0[0];
	for (int i = 0 ; i < ptGripsPLine0.length(); i++){
		vXX0.append(Vector3d(ptGripsPLine0[i] - ptRefDesc[0]));
		vXX0[i].transformBy(cs0);
		ptGluelam0.append(bm0.ptRef() + vXX0[i]);
		dp.draw("Pt" + i, ptGripsPLine0[i], _XW, _YW, 0,0);
		ptGluelam0[i].transformBy(vy0 * 0.5 * bm0.dD(vy0));
		ptGluelam0[i].vis(i);
	}

// has two different descriptions
	dp.color(1);
	Point3d ptGluelam1[0];
	if (bHas2){			
		for (int i = 0 ; i < ptGripsPLine1.length(); i++){
			vXX1.append(Vector3d(ptGripsPLine1[i] - ptRefDesc[1]));
			vXX1[i].transformBy(cs1);
			ptGluelam1.append(bm1.ptRef() + vXX1[i]);
			dp.draw("Pt" + i, ptGripsPLine1[i], _XW, _YW, 0,0);
			ptGluelam1[i].transformBy(vy1 * 0.5 * bm1.dD(vy1));
			ptGluelam1[i].vis(i);
		}
	}
	else{
		for (int i = 0 ; i < ptGripsPLine0.length(); i++){
			vXX1.append(Vector3d(ptGripsPLine0[i] - ptRefDesc[0]));
			vXX1[i].transformBy(cs1);
			ptGluelam1.append(bm1.ptRef() + vXX1[i]);
			dp.draw("Pt" + i, ptGripsPLine0[i], _XW, _YW, 0,0);
			ptGluelam1[i].transformBy(vy1 * 0.5 * bm1.dD(vy1));
			ptGluelam1[i].vis(i);
		}
	}

// collect local vectors for first gluelam
	Vector3d vxP[0], vyP[0], vzP[0];
	for (int i = 0 ; i < ptGluelam0.length(); i++){
		// except for first and last take tangential
		LineBeamIntersect lbi0(ptGluelam0[i] - vx0 * U(0.1), vz0, bm0,0);
		LineBeamIntersect lbi1(ptGluelam0[i] + vx0 * U(0.1), vz0, bm0,0);
		Point3d ptP0, ptP1;
		ptP1 = lbi1.pt1();
		ptP0 = lbi0.pt1();
		
		if (i == 0) {
			ptP0 = ptGluelam0[i];
			ptP1 = ptGluelam0[i+1];
		}
		else if( i == ptGluelam0.length()-1){
			ptP0 = ptGluelam0[i-1];
			ptP1 = ptGluelam0[i];
		}
		vxP.append(ptP1  - ptP0) ;
		vxP[i].normalize();

		vyP.append(vy0);
		vzP.append(vyP[i].crossProduct(vxP[i]));
		vxP[i].vis(ptGluelam0[i],1);
		vyP[i].vis(ptGluelam0[i],3);
		vzP[i].vis(ptGluelam0[i],150);
	}

// collect local vectors for first gluelam
	Vector3d vxP1[0], vyP1[0], vzP1[0];
	for (int i = 0 ; i < ptGluelam1.length(); i++){
		// except for first and last take tangential
		LineBeamIntersect lbi0(ptGluelam1[i] - vx0 * U(0.1), vz1, bm1,0);
		LineBeamIntersect lbi1(ptGluelam1[i] + vx0 * U(0.1), vz1, bm1,0);
		Point3d ptP0, ptP1;
		ptP1 = lbi1.pt1();
		ptP0 = lbi0.pt1();
		
		if (i == 0) {
			ptP0 = ptGluelam1[i];
			ptP1 = ptGluelam1[i+1];
		}
		else if( i == ptGluelam1.length()-1){
			ptP0 = ptGluelam1[i-1];
			ptP1 = ptGluelam1[i];
		}
		vxP1.append(ptP1  - ptP0) ;
		vxP1[i].normalize();

		vyP1.append(vy1);
		vzP1.append(vyP[i].crossProduct(vxP1[i]));
		vxP1[i].vis(ptGluelam1[i],1);
		vyP1[i].vis(ptGluelam1[i],3);
		vzP1[i].vis(ptGluelam1[i],150);
	}



// read data file
	// readfile only once
	Map map1;
	map1.readFromXmlFile(sFilename);
	if (!_Map.hasInt("bMapRead")){		
		
		_Map.setInt("bMapRead", TRUE);
	}

// loop over insertion points to create packets
	for (int i = 0; i < ptGluelam0.length(); i++){
		Map submap;
		if (map1.hasMap("vertex" + i)){
			//read values of packet
			submap= map1.getMap("vertex" + i);	

			if (!_Map.hasEntity("bm0_"+i)) {
				Beam bm;
				bm.dbCreate(ptGluelam0[i], vxP[i], vyP[i], vzP[i], 
					submap.getDouble("dPackerlL"), 
					submap.getDouble("dPackerlH"), 
					submap.getDouble("dPackerlB"), 0,1,0);
				bm.setName(T("Packet"));
				bm.setColor(210);
				_Map.setEntity("bm0_"+i, bm);

				bm.dbCreate(ptGluelam1[i], vxP1[i], vyP1[i], vzP1[i], 
					submap.getDouble("dPackerlL"), 
					submap.getDouble("dPackerlH"), 
					submap.getDouble("dPackerlB"), 0,1,0);
				bm.setName(T("Packet"));
				bm.setColor(210);
				_Map.setEntity("bm1_"+i, bm);
				
			}// end if map.has bm0
		} // end if
	}// next i


// loop over insertion to create local Windverband WVX
	for (int i = 1; i < ptGluelam0.length(); i++){
		Map submap;
		if (map1.hasMap("vertex" + (i-1))){
			//read values for WVX
			submap= map1.getMap("vertex" + (i-1));	

			// create local windverband
			if (!_Map.hasInt("bWVX" + i)){
				String strScriptName = "WVX"; // name of the script
				Vector3d vecUcsX = vxP[i];
				Vector3d vecUcsY = vyP[i];
				Beam lstBeams[0];
				Element lstElements[0];
				Point3d lstPoints[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];

				lstBeams.append(bm0);
				lstBeams.append(bm1);

				double dPacketXOff = 0.5 * submap.getDouble("dPackerlL");
				double dPacketYOff = 0.5 * submap.getDouble("dPackerlB");
				lstPoints.append(ptGluelam0[i-1]);
				lstPoints.append(ptGluelam0[i-1] - vxP[i] * dPacketXOff  + vyP[i] * dPacketYOff);
				lstPoints.append(ptGluelam0[i] + vxP[i] * dPacketXOff  + vyP[i] * dPacketYOff);
				lstPoints.append(ptGluelam1[i-1] - vxP1[i] * dPacketXOff  + vyP1[i] * dPacketYOff);
				lstPoints.append(ptGluelam1[i] + vxP1[i] * dPacketXOff  + vyP1[i] * dPacketYOff);

				lstPropDouble.append(submap.getDouble("dIstorLOffset"));
				lstPropDouble.append(submap.getDouble("dIstorROffset"));			
				lstPropDouble.append(submap.getDouble("dDMIstor"));

				String sDuplex = submap.getString("sDuplex");
				if (sDuplex.length() > 0)
					lstPropInt.append(1);

				TslInst tsl;
				tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString ); // create new instance
				
				Map mapWVX;
				// store packet beams in array
				mapWVX.setEntity("bm0_0",_Map.getEntity("bm0_"+(i-1)));	
				mapWVX.setEntity("bm0_1",_Map.getEntity("bm0_"+(i)));	
				mapWVX.setEntity("bm1_0",_Map.getEntity("bm1_"+(i-1)));	
				mapWVX.setEntity("bm1_1",_Map.getEntity("bm1_"+(i)));


		       tsl.setMap(mapWVX); // transfer the map to the newly created one
				tsl.setPtOrg(ptGluelam0[i]);

				_Map.setInt("bWVX" + i,TRUE);
			}
		}// end if
	}//next i


		//MetalPart mp0(ptGluelam0[i] , ptGluelam1[i+1], dDiam);
		//MetalPart mp1(ptGluelam0[i+1] , ptGluelam1[i], dDiam);



// draw collisions
	for (int i = 0 ; i < ptGluelam0.length() - 1; i++){
		Body bd0(ptGluelam0[i] , ptGluelam1[i+1], dDiam + U(1));
		for (int j = 0 ; j < ptGluelam0.length() - 1; j++){
			Body bd1(ptGluelam0[j+1] , ptGluelam1[j], dDiam + U(1));
			bd1.intersectWith(bd0);
			if (bd1.volume() > U(200)){
				dp.draw(bd1);
				dp.draw(T("Collision") + "!", bd1.ptCen(), _XW, _YW, 0,0,_kDeviceX);
			}
		}
	}



//eraseInstance();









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
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
A`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%``/_9
`



#End
