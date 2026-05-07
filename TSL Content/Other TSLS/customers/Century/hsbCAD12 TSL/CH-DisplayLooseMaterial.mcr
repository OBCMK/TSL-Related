#Version 7
#BeginDescription
Version 1.5   06.Apr 2006   mk@hsb-cad.com
   - changed search from material to name
Version 1.4   16.Mar 2006   th@hsbCAD.de
   - minor bugfix
Version 1.3   11.Jan 2006   th@hsbCAD.de
   - multiple selection supported
Version 1.2   20.Dec 2005   th@hsbCAD.de
   - color definition loaded from xml
   - updating from xml on request onlyr
Version 1.1   19.Dec 2005   th@hsbCAD.de
   - definition of material recognized through name2label abreviation list
Version 1.0   14.Dec 2005   th@hsbCAD.de
   - creates symbol and assigns selected sheeting to floor level




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
//basics and props
	U(1,"mm");
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));

	String sNameList[0];	
	String sLabelNameList[0];
	int nArColor[0], nColor = -2;
		
	String sArNY[] = {T("No"), T("Yes")};
	PropString sUpdate(1,sArNY, T("Update from xml"),1);
	
	String sPath = _kPathHsbCompany + "\\hsbName2Label.xml";
	
	Map mapTmp = _Map.getMap("sub");
	if (sUpdate == sArNY[1])
		_Map.readFromXmlFile(sPath);
	_Map.setMap("sub",mapTmp);


	for (int i=0; i<_Map.length(); i++) {
		if (_Map.hasString(i)) { //&& (_Map.keyAt(i)=="Key")
			sNameList.append(_Map.keyAt(i));
			sLabelNameList.append(_Map.getString(i));
			nArColor.append(_Map.getInt(i));
		}
	}
	
	

	
			
//on insert
	if(_bOnInsert){
		//showDialog();
		Entity ents[0]; 
		PrEntity ssE("\n" + T("Select a set of beams and/or sheets"),GenBeam());
		if (ssE.go())
			ents = ssE.set();
			
			
		// declare tsl props
		TslInst tsl;
		String sScriptName = scriptName();
	
		Vector3d vecUcsX = _XW;
		Vector3d vecUcsY = _YW;
		Entity lstEnts[1];
		Beam lstBeams[0];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];			
			
		lstPropString.append(sDimStyle);
		lstPropString.append(sUpdate);
					
		for (int i=0; i<ents.length(); i++){
			lstEnts[0] = ents[i];
			tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString ); 
		}
			//_Entity.append(ents[i]);
			
		return;	
	}// end onInsert
	
	

// declare standards
	Entity ents[0];
	ents = _Entity;
	if (_Entity.length() < 1){
		eraseInstance();
		return;	
	}
	
	GenBeam gb;		
	gb = (GenBeam)ents[0];
	if (!gb.bIsValid())
		return;


	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = gb.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
	vx.vis(ptOrg,1);
	vy.vis(ptOrg,3);
	vz.vis(ptOrg,150);		
	
	_Pt0 = gb.ptCen();


	


// check if loose from name
	int nIsLoose;
	String sGbName = gb.name();
	sGbName.makeUpper();
	if (sGbName.find("LOOSE",0) > -1)
		nIsLoose = TRUE;	

// not loose
	if (nIsLoose == FALSE){
		eraseInstance();
		return;	
	}	
	
// find material abreviation
	int nMatFound;
	String sMat = gb.name();
	sMat.makeUpper();
	nMatFound = sNameList.find(sMat);
	String sErr;
	if (nMatFound < 0)
		sErr = sMat + ": " + T("not found in indexing list!");
	else if (_Map.hasInt(sMat + "_Color"))	
			nColor = _Map.getInt(sMat + "_Color");
		

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);	
			
// display loose
	if (gb.bIsKindOf(Sheet())){
		Sheet sh;
		sh = (Sheet)gb;
		PlaneProfile pp = sh.profShape();
		LineSeg ls = pp.extentInDir(vx);
		PLine plHatchOL = sh.plEnvelope();

		Vector3d vHatch = ls.ptStart() - ls.ptEnd();
		vHatch.normalize();
		Line ln (_Pt0, vHatch);		
		
		CoordSys csMirr;
		csMirr.setToMirroring(Line(_Pt0, vz));	
		// hatch
		for (int k = 0; k < 2 ; k++){			
			Point3d ptHatch[0];
			ptHatch = plHatchOL.intersectPoints(ln);
			for (int h = 0; h < ptHatch.length()-1; h++){
				PLine plHatch(ptHatch[h], ptHatch[h+1]);
				dp.draw(plHatch);		
				h++;
			}//next h
			ln.transformBy(csMirr);
			
		}// next k
		
		if (_PtG.length() < 1)
			_PtG.append(_Pt0 + vz * 0.5 * abs(vz.dotProduct(ls.ptStart() - _Pt0)));
			
		if (sErr != ""){
			dp.color(1);
			dp.draw(sErr,_PtG[0],_XW,_YW,0,0,_kDeviceX);		
		}
		else
			dp.draw(sLabelNameList[nMatFound],_PtG[0],_XW,_YW,0,0,_kDeviceX);	
		dp.draw(sh.plEnvelope());			
	}
	
// assigning
	Element el = gb.element();
	if (el.bIsValid()){
		assignToElementGroup(el, TRUE, 0, 'E');

		// save assignment in map
		Group grAll[0];
		grAll = gb.groups();
		
		if (grAll.length() > 0){
			String sGroupName = grAll[0].namePart(0) + "\\" + grAll[0].namePart(1);
			Group gr(sGroupName );
			gr.addEntity(gb,TRUE);
			Map mapSub;
			mapSub.setString("sGroupName", sGroupName);
			_Map.setMap("sub", mapSub);
			reportNotice("\n" + sGroupName + " set");
		}
		
		
		int nMyZone = gb.myZoneIndex();
		gb.assignToElementFloorGroup(el, TRUE, -5, 'I');		
	}
	
// assign to group
		if (_Map.hasMap("sub")){
		Map mapSub = _Map.getMap("sub");
		String sGroupName = mapSub.getString("sGroupName");
		//reportNotice("\n" + sGroupName + " read");
		Group gr(sGroupName);
		gr.addEntity(gb,TRUE);	
	}

// Turn updating off
	sUpdate.set(sArNY[0]);



	
	
	
	





#End
#BeginThumbnail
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
9"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@#_V0``
`



#End
