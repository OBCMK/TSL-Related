#Version 8
#BeginDescription
/// Version 1.15   29.03.2010   th@hsbCAD.de
/// bugfix Aktualisierung der XML bei Änderung der Stabart
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 15
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL definiert ein TSL basiertes Deckenelementdetail oder erzeugt
/// die Modelrepräsentation desselben
/// </summary>

/// <remark Lang=de>
/// Restiktive Abhängigkeiten zu allen LUX-DE_xxx TSL's
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.15   29.03.2010   th@hsbCAD.de
/// bugfix Aktualisierung der XML bei Änderung der Stabart
/// Version 1.14   18.03.2010   th@hsbCAD.de
/// bugfix Randbalken über gesamte Länge
/// Version 1.13   12.11.2009   th@hsbCAD.de
/// Material, Schnittklasse und Labels ergänzt
/// Version 1.12   27.08.2008   th@hsbCAD.de
/// - Debug verbessert, Sprachunabhängigkeit
/// Version 1.11   27.08.2008   th@hsbCAD.de
/// - Stabart ergänzt
/// Version 1.10   14.02.2008   th@hsbCAD.de
/// Version 1.9   14.02.2008   th@hsbCAD.de
/// Version 1.8   01.02.2008   th@hsbCAD.de
/// Version 1.7   31.01.2008   th@hsbCAD.de
/// Version 1.4   25.01.2008   th@hsbCAD.de
/// Version 1.3   25.01.2008   th@hsbCAD.de
/// Version 1.2   10.01.2008   th@hsbCAD.de

// basics and props
	U(1,"mm");
	int nDebug = false;
	String sArNY[] = { T("|No|"), T("|Yes|")};
	
	PropDouble dHeight(0,U(200), T("|Height|"));
	PropDouble dWidth(1,U(80), T("|Width|"));	
	PropDouble dAngle(2,0, T("|Angle|"));
	dAngle.setFormat(_kAngle);

	int nArZn[] = {-5,-4,-3,-2,-1,0,1,2,3,4,5};
	PropInt nZn(1,nArZn,T("|Zone|"));
		
	String sArRule[] ={T("|between every beam|"),T("|first and last field|"),T("|Entire edge|")};

	PropString sRule(2,sArRule,T("|Rule|"));
	
	String sArType[] ={T("|Beam|"),T("|Sheet|")};
	PropString sType(3,sArType,T("|Genbeam type|"));
	PropString sBeamType(5,_BeamTypes,T("|Beamtype|"));
	PropString sMaterial(6,"",T("|Material|"));
	PropString sGrade(7,"",T("|Grade|"));	
	PropString sLabel(8,"",T("|Label|"));
	PropString sSublabel(9,"",T("|Sublabel|"));
	PropString sSublabel2(10,"",T("|Sublabel2|"));
	
	Hatch hatchBm[] = {Hatch("AR-RROOF", 2),Hatch("ANSI31", 10)};
	Hatch hatchSh[] = {Hatch("ANSI31", 3),Hatch("ANSI31", 3)};
	double dHatchAngleBm[]={90,0};
	double dHatchAngleSh[]={135,45};
	String sArGrainDirection[] ={T("|Y-parallel|"),T("|Z-parallel|")};
	PropString sGrainDirection(1,sArGrainDirection,T("|Grain direction|"));
	PropInt nColor(0,32,T("|Color|"));	
	int nRuleColor[] = {nColor,nColor+20,nColor};
	String sArMode[] = {T("|Detail|"), T("|Model|")};
	PropString sMode(4,sArMode,T("|Mode|"));
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		
		int nMode = sArMode.find(sMode);
		
		// detail mode
		if (nMode == 0)
		{
			_Pt0 = getPoint();
			
			/* append rotated grip
			Point3d pt = _Pt0 - _YW * dHeight;
			CoordSys csRot;
			csRot.setToRotation(dAngle,_ZW,_Pt0);
			pt.transformBy(csRot);		
			_PtG.append(pt);*/
			
			PrEntity  ssE("\n" + T("|Select a TSL Detail|"),TslInst());
			if (ssE.go())
				_Entity.append(ssE.set());
		}
		// model mode
		else if (nMode == 1)
		{		
			ElementRoof el = getElementRoof();
			_Element.append(el);
			_Pt0 = getPoint();
			
			// determine closest edge
			ElemRoofEdge edges[] = el.elemRoofEdges();
			double dDistMin=U(200000);
			int nEdge = -1;
			for (int t=0; t<edges.length(); t++)
			{
				PLine pl(edges[t].ptNodeOther(),edges[t].ptNode());
				Point3d pt = pl.closestPointTo(_Pt0);
				double dDist = Vector3d(pt-_Pt0).length();
				if (dDist<dDistMin)
				{
					dDistMin=dDist;
					nEdge = t;	
				}
			}
			
			// snap to edge
			if (nEdge>-1)
				_Pt0 = Line(edges[nEdge].ptNode(),edges[nEdge].vecDir()).closestPointTo(_Pt0);
			
			
			
			PrPoint ssP("\n" + T("|Select start point (defines origin and start of distribution)|")); 
			while (_PtG.length()<2)
				if (ssP.go()==_kOk)
				{
					_PtG.append(ssP.value());
				// the origin has been selected, ask for second point 
					if (_PtG.length() == 1)
						ssP = PrPoint("\n" +  T("|Select second point (defines direction)|"), _PtG[0]);
				}
				else
					break;

			if (_PtG.length() < 2)
				eraseInstance();	
	
		}
		return;
	}	
//end on insert________________________________________________________________________________

// for both modes______________________________________________________________________________________________________________________
	
// set mode readonly
	sMode.setReadOnly(TRUE);
	
// ints
	int nMode = sArMode.find(sMode);
	int nGrainDirection = sArGrainDirection.find(sGrainDirection);
	int nRule = sArRule.find(sRule);
	int nType = sArType.find(sType);	
	int nBeamType = _BeamTypes.find(sBeamType);		

	// if invalid rule try to translate the property
	if (nRule == -1)
	{
		sRule.set(T("|"+sRule+"|"));
		nRule = sArRule.find(sRule);
	}
	// if invalid GrainDirection try to translate the property
	if (nGrainDirection == -1)
	{
		sGrainDirection.set(T("|"+sGrainDirection+"|"));
		nGrainDirection = sArGrainDirection.find(sGrainDirection);
	}
	// if invalid Mode try to translate the property
	if (nMode == -1)
	{
		sMode.set(T("|"+sMode+"|"));
		nMode = sArMode.find(sMode);
	}
	// if invalid Type try to translate the property
	if (nType == -1)
	{
		sType.set(T("|"+sType+"|"));
		nType = sArType.find(sType);
	}
	// if invalid BeamType try to translate the property
	if (nBeamType == -1)
	{
		sBeamType.set(T("|"+sBeamType+"|"));
		nBeamType = _BeamTypes.find(sBeamType);
	}


// add triggers
	String sTrigger[] = {T("Update")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

	
//____________________________________________________________________________________________________________________________________//	
//START MODEL MODE_____________________________________________________________________________________________________START MODEL MODE
	if(nMode==1)
	{
		
	if (nDebug)
	{
		reportNotice("\n\n..." + scriptName());	
		reportNotice("\n   W/H:   " + dWidth+"/"+dHeight);	
		reportNotice("\n   <:     " + dAngle);	
		reportNotice("\n   Zone:  " + nZn);	
		reportNotice("\n   Rule:  " + sRule);	
		reportNotice("\n   Type:  " + sBeamType);	
		reportNotice("\n   Grain: " + sGrainDirection);	
		reportNotice("\nMaterial: " + sMaterial);	
	}	
			
	//if (_bOnDbCreated) reportNotice("\n"+scriptName() + " created");// + _Map);
	//setExecutionLoops(2);	
// declare standards
	if (_Element.length() < 1 || _PtG.length()<2)
	{
		if (nDebug) reportNotice("\nerasing because of invalid element or grips");	
		eraseInstance();
		return;
	}
	
	Element elTmp = _Element[0];
	// cast to roofelement
	ElementRoof el = (ElementRoof)elTmp;
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();


// make sure the grips and origin is in element ptOrg xy-plane
	//_Pt0 = _Pt0 - vz*(vz.dotProduct(_Pt0-ptOrg)-U(220));
	//_PtG[0] = _PtG[0] - vz*(vz.dotProduct(_PtG[0]-ptOrg)-U(220));
	//_PtG[1] = _PtG[1] - vz*(vz.dotProduct(_PtG[1]-ptOrg)-U(220));			
	//vx.vis(ptOrg, 1);
	//vy.vis(ptOrg, 3);
	//vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'E');	

// determine closest edge
	ElemRoofEdge edges[] = el.elemRoofEdges();
	double dDistMin=U(200000);
	int nEdge = -1;
	for (int t=0; t<edges.length(); t++)
	{
		PLine pl(edges[t].ptNodeOther(),edges[t].ptNode());
		Point3d pt = pl.closestPointTo(_Pt0);
		double dDist = Vector3d(pt-_Pt0).length();
		if (dDist<dDistMin)
		{
			dDistMin=dDist;
			nEdge = t;	
		}
	}

	if (nDebug) reportNotice("\n" + scriptName() + " detected edge " + nEdge);
	
// the edge
	ElemRoofEdge edge;
	if (nEdge>-1)
		edge = edges[nEdge];
	else
	{
		if (nDebug) reportNotice("\nerasing because of invalid edge");
		eraseInstance();
		return;	
	}
	
// the normal to the edge
	Vector3d vyN = edge.vecDir().crossProduct(-vz);
	vyN .vis(_Pt0,2);		
	
// collect beams
	Beam bm[] = el.beam();
	
	if (nDebug) reportNotice("\n" + scriptName() + " collected beams" + bm.length());
	
	
// filter beams which are relevant
	Beam bmX[0];	
	Vector3d vxC,vyC, vzC;
	vxC = _PtG[1]-_PtG[0];
	double dL = vxC.length();
	vxC.normalize();
	
// stop execution if dimensions invalid
	if (dL<=0 || dWidth<=0 || dHeight <=0)
	{
		if (nDebug) reportNotice("\nerasing because of invalid dimensions");	
		eraseInstance();
		return;
	}	
	
// rotate
	CoordSys csRot;
	csRot.setToRotation(-dAngle,vxC,_Pt0);	
	
	vyC = vxC.crossProduct(-vz);
	vyC.transformBy(csRot);	
	vzC = vxC.crossProduct(vyC);
	vxC.vis(_Pt0,1);
	vyC.vis(_Pt0,3);	
	vzC.vis(_Pt0,150);	
	Body bd;
	bd = Body (_Pt0, vxC, vyC, vzC, dL, dWidth, dHeight,0,1,-1);		
	bd.vis(5);	
	
	for(int i = 0; i < bm.length(); i++)
		if (bm[i].realBody().hasIntersection(bd))
			bmX.append(bm[i]);

			
	if (nDebug) reportNotice("\n" + scriptName() + " volume:" + bd.volume() + " filtered beams" + bmX.length() + " W/H:" + dWidth+"/"+dHeight);			

// collect distribution points and beams
	Point3d ptFrom[0], ptTo[0];
	Beam bmFrom[0], bmTo[0];

// rule: between every beam OR first and last field
	if (nRule == 0 || nRule == 1)
	{
		bmX = vx.filterBeamsPerpendicularSort(bmX);	
		//for(int i = 0; i < bmX.length(); i++)	
			//bmX[i].realBody().vis(i);

		if (nDebug) reportNotice("\n" + scriptName() + " refiltered beams" + bmX.length());				

		for(int i = 0; i < bmX.length()-1; i++)
		{
			Body bd0 = bmX[i].realBody();
			Body bd1 = bmX[i+1].realBody();
			//reportNotice("\n" + scriptName() + "1 bd volumes:" + bd0.volume() + "/" + bd1.volume()+ "/" + bd.volume());
			bd0.intersectWith(bd);
			bd1.intersectWith(bd);
			//reportNotice("\n" + scriptName() + "2 bd volumes:" + bd0.volume() + "/" + bd1.volume()+ "/" + bd.volume());
			Point3d ptX0[] = bd0.extremeVertices(vx);
			Point3d ptX1[] = bd1.extremeVertices(vx);
			if (ptX0.length()>0 && ptX1.length()>0)
			{			
				double dMin = U(10);
				if (vx.dotProduct(ptX1[0]-ptX0[1])>dMin)
				{
					ptX0 = Plane(_Pt0,vz).projectPoints(ptX0);
					ptX1 = Plane(_Pt0,vz).projectPoints(ptX1);
					ptX0[1]= Line(ptX0[1],bmX[i].vecX()).intersect(Plane(_Pt0,vyC),0);
					ptX1[0]= Line(ptX1[0],bmX[i+1].vecX()).intersect(Plane(_Pt0,vyC),0);
					ptFrom.append(ptX0[1]);
					ptTo.append(ptX1[0]);
					bmFrom.append(bmX[i]);
					bmTo.append(bmX[i+1]);
				}
			}
		}// next i

	}// endif nRule == 0 || 1
	else if (nRule == 2)
	{
		if (nDebug) reportNotice("\n" + scriptName() + " grips appended");
		ptFrom.append(_PtG[0]);
		ptTo.append(_PtG[1]);		
	} // endif nRule
	
	
// distribute
	for(int i = 0; i < ptFrom.length(); i++)	
	{
		if (nRule == 0 || i==0 || i == ptFrom.length()-1)
		{
			double dL = Vector3d(ptFrom[i]-ptTo[i]).length();
			Vector3d  vxBd = ptTo[i]-ptFrom[i]; vxBd.normalize();
			Body bd(ptFrom[i], vxBd, vyC, vzC, dL,dWidth,dHeight,1,1,-1);
			bd.vis(i);
			ptFrom[i].vis(i);
			ptTo[i].vis(i);
			//Beam
			
			if (nType == 0)
			{
				Beam bmNew;
				Map mapSub;
				if (nGrainDirection == 0)//grain direction ||
				{
					bmNew.dbCreate(ptFrom[i],vzC, vxC, vyC,dHeight, dL,dWidth,-1,1,1);	
					// add static cuts if not alligned perp to the element
					if (!vxC.isParallelTo(vx))
					{
						bmNew.addToolStatic(Cut(ptFrom[i], -vxBd),0);
						bmNew.addToolStatic(Cut(ptTo[i], vxBd),0);
					}
					
				}
				else
				{
					bmNew.dbCreate((ptFrom[i]+ptTo[i])/2, vxC, vyC, vzC, dL,dWidth,dHeight,0,1,-1);
					if (bmFrom.length()>i)
					{
						bmNew.stretchDynamicTo(bmFrom[i]);
						bmNew.stretchDynamicTo(bmTo[i]);
						mapSub.setEntity("bmFrom",bmFrom[i]);
						mapSub.setEntity("bmTo",bmTo[i]);
					}					
				}
				bmNew.assignToElementGroup(el,TRUE,nZn,'Z');
				bmNew.setLabel(sLabel);
				bmNew.setSubLabel(sSublabel);
				bmNew.setSubLabel2(sSublabel2);
				bmNew.setColor(nColor);
				bmNew.setMaterial(sMaterial);
				bmNew.setGrade(sGrade);
				bmNew.setType(nBeamType);
				// setting the submap of the new beam
				if (_Map.hasEntity("ent"))
				{
					//mapSub.setEntity("ent",_Map.getEntity("ent"));
					//mapSub.setString("parentHandle",_Map.getEntity("ent").handle());
					mapSub.setInt("NumberDetailEdge",_Map.getInt("NumberDetailEdge"));
					mapSub.setString("DetailName",_Map.getString("DetailName"));
					mapSub.setString("CreatorHandle",_Map.getString("myHandle"));
					bmNew.setSubMap("Creator",mapSub);	
				}		
			}
			//Sheet
			if (nType == 1)
			{	
				Sheet shNew;
				shNew.dbCreate(ptFrom[i], -vxC, vyC, -vzC, dL,dWidth,dHeight,-1,1,1);	
				shNew.assignToElementGroup(el,TRUE,nZn,'Z');
				shNew.setLabel(sLabel);
				shNew.setSubLabel(sSublabel);
				shNew.setSubLabel2(sSublabel2);
				shNew.setColor(nColor);
				shNew.setMaterial(sMaterial);
				shNew.setGrade(sGrade);
				// add static cuts if not alligned perp to the element
				if (!vxC.isParallelTo(vx))
				{
					shNew.addToolStatic(Cut(ptFrom[i], -vxBd),0);
					shNew.addToolStatic(Cut(ptTo[i], vxBd),0);			
				}				
			}		

		}				
	}
	
	if (!nDebug) 
		eraseInstance();
	//return;
	}// end mode 1
//____________________________________________________________________________________________________________________________________//


	
//START DETAIL MODE____________________________________________________________________________________________________START DETAIL MODE	
	if(nMode==0){	
// declare standards
	Entity ents[0];
	ents = _Entity;
	TslInst tslDetail;
	for (int i=0; i < ents.length();i++)
	{
		if (ents[i].bIsKindOf(TslInst()))
		{
			TslInst tsl = (TslInst)ents[i];
			String sName = tsl.scriptName();
			sName.makeUpper();
			if (sName == "LUX-DE_DETAIL")	
			{
				tslDetail = tsl;
				break;
			}
		}
	}

	if (!tslDetail.bIsValid())
	{
		eraseInstance();
		return;
	}

	// store the main tsl to refer to it from sub-tsls
	_Map.setEntity("tslDetail", tslDetail);

	Vector3d vx,vy,vz;
	Point3d ptOrg;
	vx = _XW;
	vy = _YW;
	vz = _ZW;	
	// relocate	
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0-tslDetail.ptOrg());
	ptOrg = _Pt0;	

	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

// reset angle
	//if (_bOnDbCreated || _kNameLastChangedProp == T("|Angle|"))
	//	if (dAngle == 90 || dAngle == 270)
	//		dAngle.set(0);

	
// hatch
	Hatch myHatch;
	if (nType == 0)//beam
	{
		myHatch = hatchBm[nGrainDirection];	
		myHatch.setAngle(dHatchAngleBm[nGrainDirection]);
	}
	else if (nType == 1)//beam
	{
		myHatch = hatchSh[nGrainDirection];	
		myHatch.setAngle(dHatchAngleSh[nGrainDirection]);
	}
//PLine
	PLine pl(vz);
	pl.addVertex(ptOrg);
	pl.addVertex(ptOrg - vx*dWidth);
	pl.addVertex(ptOrg - vx*dWidth - vy*dHeight);
	pl.addVertex(ptOrg - vy*dHeight);
	pl.close();			
	PlaneProfile pp(CoordSys(ptOrg,vx,vy,vz));
	pp.joinRing(pl,_kAdd);
		
// rotate
	CoordSys csRot;
	csRot.setToRotation(dAngle,vz,ptOrg);
	pp.transformBy(csRot);
	
// display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.draw(pp);	
	dp.color(nRuleColor[nRule]);
	dp.draw(pp,myHatch);		

// build tsl data map
	Map mapTsl;
	mapTsl.setEntity("ent", _ThisInst);
	mapTsl.setString("myHandle",_ThisInst.handle());	
	mapTsl.setEntity("entParent", tslDetail);	
	mapTsl.setString("parentHandle",tslDetail.handle());		
	mapTsl.setString("dependencyType","edge");	
		
	mapTsl.setString("scriptName", scriptName());
	mapTsl.setPoint3d("ptOrg", ptOrg);
	mapTsl.setDouble("dXptOrg", vx.dotProduct(_Pt0 - tslDetail.ptOrg()));
	mapTsl.setDouble("dYptOrg", vy.dotProduct(_Pt0 - tslDetail.ptOrg()));	
	mapTsl.setString("propString0", sDimStyle);
	mapTsl.setString("propString1", sGrainDirection);
	mapTsl.setString("propString2", sRule);
	mapTsl.setString("propString3", sType);
	mapTsl.setString("propString4", sArMode[1]);
	mapTsl.setString("propString5", sBeamType);	
	mapTsl.setString("propString6", sMaterial);	
	mapTsl.setString("propString7", sGrade);	
	mapTsl.setString("propString8", sLabel);	
	mapTsl.setString("propString9", sSublabel);	
	mapTsl.setString("propString10", sSublabel2);	

	mapTsl.setDouble("propDouble0", dHeight);
	mapTsl.setDouble("propDouble1", dWidth);
	mapTsl.setDouble("propDouble2", dAngle,_kAngle);
	mapTsl.setInt("propInt0", nColor);
	mapTsl.setInt("propInt1", nZn);
		
// collect submaps of main detail
	Map mapMain = tslDetail.map();
	Map mapDetail = mapMain.getMap(tslDetail.propString(1));
	Map mapZone = mapDetail.getMap("Zone"+nZn);
	

	
// get path
	String sPath = mapMain.getString("UsedPath");	
	String sArNameLastChangedProp[0];
	sArNameLastChangedProp.append("_Pt0");
	sArNameLastChangedProp.append(T("|Height|"));
	sArNameLastChangedProp.append(T("|Width|"));
	sArNameLastChangedProp.append(T("|Angle|"));
	sArNameLastChangedProp.append(T("|Zone|"));
	sArNameLastChangedProp.append(T("|Rule|"));
	sArNameLastChangedProp.append(T("|Genbeam type|"));
	
	sArNameLastChangedProp.append(T("|Material|"));
	sArNameLastChangedProp.append(T("|Grade|"));
	sArNameLastChangedProp.append(T("|Label|"));
	sArNameLastChangedProp.append(T("|Sublablel|"));
	sArNameLastChangedProp.append(T("|Sublabel2|"));
				
	sArNameLastChangedProp.append(T("|Beamtype|"));
	sArNameLastChangedProp.append(T("|Color|"));
	sArNameLastChangedProp.append(T("|Grain direction|"));
	sArNameLastChangedProp.append(T("|Dimstyle|"));
	sArNameLastChangedProp.append(T("|Mode|"));

	if (_bOnRecalc && _kExecuteKey==sTrigger[0]
		|| (_bOnDbCreated || sArNameLastChangedProp.find(_kNameLastChangedProp)>-1))
	{
		
	// set tsl map
		mapZone.setMap(_ThisInst.handle(),mapTsl);
		mapDetail.setMap("Zone"+nZn, mapZone);
		mapMain.setMap(tslDetail.propString(1), mapDetail);
		
		tslDetail.setMap(mapMain);		
		tslDetail.setPropString(0,tslDetail.propString(0));
		mapMain.writeToXmlFile(sPath); 	
		reportMessage("\n" + scriptName() + " " + T("|has updated|") + " " + sPath);
	}
	
	// place these lines at the end of the script
// trigger0: update completed
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
	 	reportMessage("\n" + T("|Updating Completed.|"));
	}
	
	}//endif mode
//END DETAIL MODE____________________________________________________________________________________________________END DETAIL MODE		













#End
#BeginThumbnail
MB5!.1PT*&@H````-24A$4@```1<```$+"`(```!\I55C````"7!(67,``!!U
M```0=0&8.CC;```%7$E$051XG.W=T7';.!B%46HGSVXF/;B5U)0BM@'UD&;<
M`/?!6<>KM459%P"I'^<\>1*/@EC\!B!!6J=U71<@\-?>`X"'IR)(J0A2*H*4
MBB"E(DBI"%(J@I2*(*4B2*D(4BJ"U+>V+W=N^W*PM^<;ON?4ZIYN_5#59DA6
M=)!2$:2:G1?=LGPLYFP56]A7#FAS$:14!"D504I%D%(1I%0$J<9W`,UEPJO[
M?,1<!"D504I%D%(1I%0$*15!2D60LE^4\&A$85_8#30704I%D%(1I%0$*15!
M2D604A&D[!?=S^-%A7UI*]!<!"D504I%D%(1I%0$*15!2D60.MY^D<\SF<1S
MG?TV<Q&D5`0I%4%*19!2$:1NND;WZ\>I]SB8SM][#V!9OO]<F[S.1D7Z@4U6
M=)!2$:0V5G2M%H[]O%]S-AGM_Q>Q][WLAP-K/MJN;ASM@/]4PW^BQTF*N>@_
M>B1$>2KZ0T+<1T6_]4OH^"LW0BI:%@F149&$2,U>D83(35V1A&ABWHHD1"N3
M5B0A&IJQ(@G1UG0528CFYJI(0O0P4442HI-9*I(0_4Q1D83HJGY%$J*WXA4=
M*B%/3%15N2(),4;9BB3$,#4KDA`C%:Q(0@Q6K2(),5ZIB@Z>D"OC596JZ(*$
M&.-XGTC9B(0.Z.TG4^P'4G,N:O4F2:B38F>,!2NZ^ZB]>&LEQ(U*K>B20U9"
MW*W@7'2'?($AH9FIJ$$`$IK<[!5)B-S4%4F()N:M2$*T,FE%$J*A&2N2$&U-
M5Y&$:&ZNBB1$#Q-5)"$ZF:4B"='/%!5)B*[J5R0A>BM>D808H')%$F*,4L\7
MO1<&\.&S$@V?7Z*2FG.1A!BI8$428K!J*[KF"84G0A*:0:FY2$+LHE1%%XZ6
MD.M[596M2$(,4[,B"3%2P8HDQ&#5*I(0XY6J2$+LHE1%MY,0#<U8D81H:[J*
M)$1S<U4D(7J8J*(!1[R$YC1+13T2RC_RB!JFJ$A"=%6_H@$),;GB%8U)R$0T
MN<H528@QRE8D(8:I69&$&*E@11)BL&H528CQ2E4D(791JJ(+$F*,LA5)B&%J
M5B0A1BI8D808K%I%/0YW"7%=J8HDQ"Y*_;;['K=:NWV;3:7F(MB%BB"E(D@]
M_'F1LW]V9RZ"E(H@I2)(J0A2*H*4BB#U\%>ZX=7;O5KC-S_,150S_M9'%4%*
M19!2$:14!"D504I%D%(1I%0$*15!2D604A&D5`0I%4%*19!2$2F_S,Q3>C0P
M>4CF(A[`P2LU%_$8CAR2N0A2*H*4BB"E(DBI"%(J@I2*(*4B2*D(4BJ"E(H@
MI2)(J0A2*H*4BB"E(DBI"%(J@I2*(*4B2*D(4BJ"E(H@I2)(J0A2*H*4BB"E
M(DBI"%(J@I2*(*4B2*D(4BJ"E(H@I2)(J0A2*H*4BB"E(DBI"%(J@I2*(*4B
M2*D(4BJ"E(H@I2)(J0A2*H+4:5W7Z]_QZ\=IS%!@L.\_/SWXS^^^?MYZG8VY
M2$*PR8H.4M_V'@#LYWS^]*^>-]=Q?VQ4=&7AR+7W@)E8T4%*19!2$:14!"D5
M04I%D+)?%/C"C@*5F8L@I2)(J0A2*H*4BB"E(DBI"%(J@I1=U_MYNHA7YB)(
MJ0A2*H*4BB"E(DBI"%(J@I3]HH3']%@6<Q'D5`0I%4%*19!2$:14!"D50<I^
M4<`#1H5]92_07`0I%4%*19!2$:1:7EV8[F3;S:@LR])P+IHN(?B7%1VD5`2I
M9N=%SA'&>'EY>?WBZ>EIWY&4=_M)RFE=UXX#H:FWA%X)Z2"LZ![&14(?_@F[
M4-%C^"P8(1V!BA[`]52$M#L5'=TMD0AI7RHZM-OS$-*._@$K@4O>C/TQG```
*``!)14Y$KD)@@@``
`













#End
