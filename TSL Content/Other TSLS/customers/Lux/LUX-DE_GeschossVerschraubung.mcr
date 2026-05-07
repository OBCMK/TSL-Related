#Version 8
#BeginDescription
/// Version 1.9   th@hsbCAD.de   06.04.2010
/// Koordinatensystem für gefilterte Bemassung veröffentlicht


Diese TSL fügt eine Geschossverschraubung einschließlich der Deckenbalkenaussparung ei







#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 9
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Diese TSL fügt eine Geschossverschraubung einschließlich der Deckenbalkenaussparung ein
/// Betroffene Bauteile werden automatisch geteilt, bzw. ausgeblattet. Die Lage kann über den
/// Griff beeinflußt werden.
/// </summary>

/// History
/// Version 1.9   th@hsbCAD.de   06.04.2010
/// Koordinatensystem für gefilterte Bemassung veröffentlicht
/// Version 1.8   th@hsbCAD.de   04.02.2010
/// Darstellung korrigiert für nicht quadratische Aussparungen
/// Version 1.7   th@hsbCAD.de   21.01.2010
/// Ausführung nun auch beim Neuberechnen des Elementes
/// Version 1.6   th@hsbCAD.de   16.12.2009
/// Darstellung verändert
/// Das Werkzeug kann nun zwischen Elementen der gelichen Etage verschoben werden. Hinweis: Sollte das
/// Werkzeug Bauteile geteilt haben, so werden diese bei dem Verschieben des Werkzeuges in ein anderes Element
/// nicht verbunden
/// Version 1.5   AL   14.12.2009
/// Darstellung verändert
/// Version 1.4   AL   11.12.2009
/// Darstellung verändert
/// Version 1.3   th@hsbCAD.de   02.12.2009
/// Bemassungspunkte veröffentlicht
/// Version 1.2   th@hsbCAD.de   27.11.2009
/// Darstellung geändert
/// neue Eigenschaft zur Lageverschiebung der Ausblattung zum Referenzpunkt
/// Version 1.1   th@hsbCAD.de   20.11.2009
/// Teilungsverhalten bei Mehrfacheinfügen durch WandverschraubungVertikal verbessert
/// Version 1.0   th@hsbCAD.de   19.11.2009
/// initial

// basics and prop
	U(1,"mm");
	double dEps=U(.1);
	int nDebug=0;
	PropDouble dWidth(0,U(160),T("|Width|"));	
	PropDouble dOffsetY(2,U(20),T("|Offset|") + " " + T("|Width|"));		
	PropDouble dLength(1,U(160),T("|Length|"));
	PropDouble dOffsetX(3,U(0),T("|Offset|") + " " + T("|Length|"));	

	String sArNY[] = {T("No"), T("Yes")};
	PropString sShowHighDetail(0,sArNY,T("|Show Details|"));
// on insert
	if (_bOnInsert)
	{
		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();
		PrEntity ssE(T("|Select floor elements|"), ElementRoof());
		Element el[0];
		if (ssE.go())
			el = ssE.elementSet(); 
		
		if (el.length()>0)
		{
			_Element.append(el[0]);
			_Pt0 = getPoint();
			_Pt0 = _Pt0 - _Element[0].vecZ()*_Element[0].vecZ().dotProduct(_Pt0-_Element[0].ptOrg());
		}
		else
			eraseInstance();	
			
		return;	
	}// end on insert_______________________________________________________________________________________________
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	ElementRoof el = (ElementRoof )_Element[0];


// validate assigned element: the user may move the tool across all elements of the same floor
	PlaneProfile ppElement(el.plEnvelope());
	//if (ppElement.pointInProfile(_Pt0)==_kPointOutsideProfile)
	{
	Group gr = el.elementGroup();
		Group grFloor(gr.namePart(0)+"\\" + gr.namePart(1));
		Entity entFloor[] = grFloor.collectEntities(true,ElementRoof(),_kModelSpace);
		for (int e=0; e<entFloor.length(); e++)
		{
			ElementRoof elRoof = (ElementRoof)entFloor[e];
			if (elRoof.bIsValid() && PlaneProfile(elRoof.plEnvelope()).pointInProfile(_Pt0)!=_kPointOutsideProfile)	
			{
				_Element[0] = elRoof;
				el = elRoof;
				break;	
			}
		}
	}

	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	_Pt0 = _Pt0 -vz*vz.dotProduct(_Pt0-ptOrg);	
	//vx.vis(_Pt0, 1);
	//vy.vis(_Pt0, 3);
	//vz.vis(_Pt0, 150);

	assignToElementGroup(el, TRUE,0, 'E');	

// ints
	int nShowHighDetail =sArNY.find(sShowHighDetail);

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

// the edge
	ElemRoofEdge edge;
	if (nEdge>-1)
		edge = edges[nEdge];
	else
	{
		if (_bOnDebug) reportNotice("\nerasing because of invalid edge");
		eraseInstance();
		return;	
	}
	if (nDebug) reportNotice("\n\n" + _ThisInst.handle() + " Edge detected: " + nEdge);
		
// the normal to the edge
	Vector3d vyN = edge.vecDir().crossProduct(-vz);
	vyN .vis(_Pt0,2);	

// tool direction
	Vector3d  vxTool, vyTool, vzTool;
	vxTool = edge.vecDir();
	vyTool = vyN;
	vzTool = vz;
	vxTool .vis(_Pt0+vzTool*U(250), 1);
	vyTool .vis(_Pt0+vzTool*U(250), 3);
	vzTool .vis(_Pt0+vzTool*U(250), 150);

// the reference point
	Point3d ptRef = _Pt0+vyN*dOffsetY+vxTool*dOffsetX;
	
	
// tool area
	PLine plRec(vz);
	Vector3d vRec = .5*(vxTool*dLength+vyTool*dWidth);
	plRec.createRectangle(LineSeg(ptRef +vRec,ptRef -vRec),vxTool,vyTool);
	plRec.vis(2);
	
// filter and sort beams of zone 0 on creation or move
	if (_bOnDbCreated || _Beam.length()<1 || _kNameLastChangedProp=="_Pt0" || _bOnDebug || _bOnElementConstructed)
	{
		//_Beam.setLength(0);
		//create a dummy body for capsule intersect
		Body bdDummy(plRec, vz*U(1000), 0);
		CoordSys csShrink;
		csShrink.setToAlignCoordSys(_Pt0,vxTool,vyTool,vzTool, _Pt0,vxTool*.98,vyTool,vzTool);
		bdDummy.transformBy(csShrink);
		
		if(_kNameLastChangedProp=="_Pt0") setExecutionLoops(3);
		Beam bmAll[0];
		bmAll = el.beam();
		
		// store all perp beams
		Beam bmPerp[]=vxTool.filterBeamsPerpendicularSort(bmAll);			
		Map mapPerp;
		for(int i=0;i<bmPerp.length();i++)	
			mapPerp.setEntity("bm"+bmPerp[i].handle(),bmPerp[i]);
		_Map.setMap("floorBeams",mapPerp);
		
		Beam bmTmp[0];
		bmTmp= (-vyN).filterBeamsPerpendicularSort(bmAll);	
		for(int i=0;i<bmTmp.length();i++)	
		{
			double dist = abs(vyN.dotProduct(bmTmp[i].ptCen()-_Pt0))-.5*bmTmp[i].dD(vyN);
			Body bdInt = bdDummy;
			bdInt.intersectWith(bmTmp[i].realBody());
			if (bmTmp[i].myZoneIndex()==0 && dist<dWidth && bdDummy.hasIntersection(bmTmp[i].realBody()) && _Beam.find(bmTmp[i])<0)
			{
				if (nDebug && bmTmp[i].handle() == "357DE")
				{
					PlaneProfile ppEnv = bmTmp[i].envelopeBody().shadowProfile(Plane(_Pt0+ vz*(U(1000)+ i*U(50)),vz));
					PLine pl[] = ppEnv.allRings();
					if (pl.length()>0)
					{
						EntPLine epl;
						epl.dbCreate(pl[0]);
						epl.setColor(3);	
						
					}

					PlaneProfile ppReal = bmTmp[i].realBody().shadowProfile(Plane(_Pt0+ vz*(U(2000)+ i*U(50)),vz));
					pl = ppReal .allRings();
					if (pl.length()>0)
					{
						EntPLine epl;
						epl.dbCreate(pl[0]);
						epl.setColor(2);	
						
					}					
					
				}
				
				
				_Beam.append(bmTmp[i]);
				bmTmp[i].realBody().vis(i);
				if (nDebug) reportNotice("\ncollect beam " + bmTmp[i].handle() + " with length " + bmTmp[i].solidLength() + " intersection volume = " +bdInt.volume());
			}
		}
	}
	if (nDebug) reportNotice("\nFilter succeded, qty: " + _Beam.length() + " at Pt0 " + _Pt0);

// do remote control of linked tsl if moved
	if (_kNameLastChangedProp == "_Pt0" && !_bOnDbCreated)
	{
		reportNotice("\nremote movement");
		TslInst tslOthers[0];		
		Entity ent = _Map.getEntity("top");
		TslInst tslOther = (TslInst)ent;
		if (tslOther.bIsValid())	tslOthers.append(tslOther);
		ent = _Map.getEntity("bottom");
		tslOther = (TslInst)ent;
		if (tslOther.bIsValid())	tslOthers.append(tslOther);
		for (int t=0;t<tslOthers.length();t++)
		{
			Point3d ptFrom, ptTo;
			ptFrom = tslOthers[t].ptOrg();
			ptTo = _ThisInst.ptOrg();
			ptTo = ptTo-vz*vz.dotProduct(ptTo-ptFrom);
			tslOthers[t].transformBy(ptTo-ptFrom);
		}	
	}



	CoordSys cs;
	cs.setToAlignCoordSys(_Pt0, vxTool,vyTool,vzTool,_Pt0, vxTool,vyTool*5,vzTool);
	for (int i=0;i<_Beam.length();i++)
	{
		PlaneProfile ppTest(plRec);
		ppTest.transformBy(cs);
		
		PlaneProfile ppBm = _Beam[i].realBody().shadowProfile(Plane(_Beam[i].ptCen(),vz));
		// enlarge a bit to test also splitted beams
		CoordSys csPP;
		csPP.setToAlignCoordSys(_Beam[i].ptCenSolid(),_Beam[i].vecX(),_Beam[i].vecY(),_Beam[i].vecZ(),
								  _Beam[i].ptCenSolid(),_Beam[i].vecX()*(_Beam[i].solidLength()+U(1))/_Beam[i].solidLength(),_Beam[i].vecY(),_Beam[i].vecZ());
		//ppBm.transformBy(csPP);
		
		
		ppTest.intersectWith(ppBm);
		//ppTest.vis(2);
		PlaneProfile ppBox(plRec);
		ppBox.shrink(-dEps);
		ppTest.subtractProfile(ppBox);
		ppTest.vis(i+4);

		// flag beams which to be splitted (0 = beamcut, 1 = split, 2 = stretch)
		
		// the test area is greater then 0 => add beamcut
		if (ppTest.area()>pow(dEps,2))
		{
			//if (nDebug)reportNotice("\nBeam " + _Beam[i].posnum()+" only beamcut, join if possible");
			_Map.setInt(_Beam[i].handle(),0);
		}
		// the flag is not set to split => split
		else if (_Map.getInt(_Beam[i].handle())!=2)
		{	
			_Map.setInt(_Beam[i].handle(),1);					
		}
		// the flag is set to split => stretch
		else if (_Map.getInt(_Beam[i].handle())==1)
		{
			_Map.setInt(_Beam[i].handle(),2);					
		}
		// => stretch
		else
			_Map.setInt(_Beam[i].handle(),2);		
				
	}
	//if (nDebug) reportNotice("\nFlags assigned ");

// split flagged beams
	Beam bmSplit[0];

	for (int i=0;i<_Beam.length();i++)
	{
		if (_Map.getInt(_Beam[i].handle())==1)
		{
			if(nDebug) reportNotice("\nSplitting " + _Beam[i].posnum() + " handle:" + _Beam[i].handle());
			Vector3d vxCut = _Beam[i].vecX();
			//if (vxCut.dotProduct(_Pt0-_Beam[i].ptCen())<0) vxCut*=-1;
			vxCut.vis(_Pt0,6);
			
			Cut ctNew(_Beam[i].ptCenSolid()+vxCut*.5*_Beam[i].solidLength(),vxCut);
			Beam bmNew= _Beam[i].dbSplit(_Pt0+_Beam[i].vecX()*.5*dLength,_Pt0-_Beam[i].vecX()*.5*dLength);
			bmNew.addToolStatic(ctNew,1);
			_Map.setInt(_Beam[i].handle(),2);	
			_Map.setInt(bmNew.handle(),2);	
			// set the link to the other beam
			_Map.setEntity("bm"+_Beam[i].handle(),bmNew);
			bmSplit.append(bmNew);	
			
			
			// show the split result at creation time
			if (nDebug)
			{
				PlaneProfile ppEnv = _Beam[i].realBody().shadowProfile(Plane(_Pt0+ vz*(_Pt0.Y()+ i*U(50)),vz));
				PLine pl[] = ppEnv.allRings();
				if (pl.length()>0)
				{
					EntPLine epl;
					epl.dbCreate(pl[0]);
					epl.setColor(1);	
					
				}
				ppEnv =bmNew.realBody().shadowProfile(Plane(_Pt0+ vz*(_Pt0.Y()+ i*U(50)),vz));
				pl = ppEnv.allRings();
				if (pl.length()>0)
				{
					EntPLine epl;
					epl.dbCreate(pl[0]);
					epl.setColor(2);	
					
				}
			}
			
				
		}		
	}
	_Beam.append(bmSplit);




// stretch or join flagged beams
	Cut ct;	
	for (int i=0;i<_Beam.length();i++)
	{
		// split or join?
		Entity ent = _Map.getEntity("bm" +_Beam[i].handle());
		Beam bmOther =(Beam)ent;
		Vector3d vxCut = _Beam[i].vecX();
		if (vxCut.dotProduct(_Pt0-_Beam[i].ptCen())<0) vxCut*=-1;
		Point3d pt = _Pt0-vxCut*.5*dLength;
		ct = Cut (_Pt0-vxCut*.5*dLength,vxCut);
		
		if (_Map.getInt(_Beam[i].handle())==2)
		{
			//if (nDebug)reportNotice("stretch " + _Beam[i].posnum());
			_Beam[i].addTool(ct,1);		
		}
		// join		
		else if (_Map.getInt(_Beam[i].handle())==0 && bmOther.bIsValid())
		{
			//_Beam[i].addToolStatic(ct,1);	
			if (nDebug) reportNotice("join " + _Beam[i].posnum() + " + " + bmOther.posnum());
			_Beam[i].dbJoin(bmOther);
			// remove the int and the ent
			_Map.removeAt("bm"+_Beam[i].handle(),true);
			_Map.removeAt(_Beam[i].handle(),true);			
		}	
	}
	
// erase invalid beams
	for(int i=_Beam.length();i>0;i--)
		if (_Beam[i-1].bIsValid() && _Beam[i-1].solidLength() > U(20000))
			_Beam[i-1].dbErase();	
	
	
// tool
	BeamCut bc(ptRef,vxTool,vyTool, vzTool, dLength,dWidth, U(20000),0,0,0);
	//bc.cuttingBody().vis(7);
	bc.addMeToGenBeamsIntersect(_Beam);
	
	Sheet sh[] = el.sheet();
	for(int i=0;i<sh.length();i++)
	{
		sh[i].addTool(bc);
		sh[i].realBody().vis(i);
	}	

// reset output map
	_Map.removeAt("TSLBOM",true);



// Display
	Display dp(254), dpModel(254);
	dp.addViewDirection(vz);
	dp.addViewDirection(-vz);
	//dpModel.addHideDirection(vzTool);
	//dpModel.addHideDirection(-vzTool);
	dp.draw(plRec);
	Point3d ptTop, ptBot;
	if (_Map.hasEntity("bottom") && _Map.hasEntity("top"))
	{
		Entity ent =_Map.getEntity("bottom") ;
		TslInst tsl = (TslInst)ent;
		double dDepthBotSink = tsl.propDouble(3);
		ptBot = tsl.ptOrg();
		
		ent =_Map.getEntity("top") ;
		tsl = (TslInst)ent;
		ptTop = tsl.ptOrg();		
		
		ptBot.vis(3);
		ptTop.vis(4);

		// 
		double dLTop = U(160), dLBot, dLCloser=U(55), dM=U(12), dDiamWasher=U(58), dHeightWasher=U(6), dCloserGap=U(20);

		// calculate the length of the threaded bolt
		double dTotalLength = Vector3d(ptTop-ptBot).length()+dHeightWasher;	
		dLBot = dTotalLength -dLTop-dCloserGap-dDepthBotSink -U(30);// 30 = tolerance in threaded sleeve
		int nCeil =ceil(dLBot/U(20));// iteration steps = 20mm
		dLBot = nCeil *U(20);
		
		if(nShowHighDetail)
		{
			// screw
			Body bd(ptTop-vz*(dLTop+dLBot+dCloserGap) ,ptTop,dM/2);		
			
			// washer 
			bd.addPart(Body(ptTop+vz*dHeightWasher,ptTop,dDiamWasher/2));
			
			// screwhead	
			PLine plHex(vz);
			Point3d ptHex = ptTop+vx*dM/2*1.67;
			CoordSys csHex;
			csHex.setToRotation(60,vz,ptTop);
			plHex.addVertex(ptHex);
			for (int i=0;i<6;i++)
			{
				ptHex.transformBy(csHex);
				plHex.addVertex(ptHex);
			}
			plHex.close();
			plHex.transformBy(vz*dHeightWasher);
			plHex.vis(1);
			bd.addPart(Body(plHex,vz*U(8),1));		
			
			// closer
			plHex.transformBy(vz*(dCloserGap-dLTop));		
			bd.addPart(Body(plHex,vz*dLCloser,-1));	
			dpModel.draw(bd);	
		}
		else // show a 3d cross for visualition
		{
			dpModel.color(254);
			Point3d pt1,pt2;
			pt1=ptRef-0.5*(vyTool*dWidth+vxTool*dLength);
			//pt2=ptRef+0.5*(vyTool*dWidth+vxTool*dLength) + vzTool*el.dBeamHeight();		
			pt2=ptRef+0.5*(vyTool*dWidth+vxTool*dLength) + vzTool*-el.zone(0).dH();				
			pt2.vis(3);
			PLine pl(pt1,pt2);

			CoordSys cs;
			Vector3d  vxMirr[] = {vxTool, vyTool, vxTool, vyTool};
			for (int i=0;i<4;i++)
			{	
				dpModel.draw(pl);	
				dp.draw(pl);
				cs.setToMirroring(Line((pt1+pt2)/2,vxMirr[i]));
				pl.transformBy(cs);	
			}

				
		}
	// TslBom
		Map mapBOM;
		mapBOM.setString("Name", T("|Threaded Bolt|"));
		mapBOM.setInt("Qty", 1);
		mapBOM.setDouble("Width", dM/U(1,"mm"));
		mapBOM.setDouble("Length", (dLBot)/U(1,"mm"));				
		mapBOM.setString("Mat", "Stahl");				
		_Map.setMap("TSLBOM", mapBOM);

	}
	
	
// draw warning if contour intersects with a perpendicular floor beam
	if (_Map.hasMap("floorBeams"))
	{
		Map mapFloorBeams = _Map.getMap("floorBeams");
		for (int i=0;i<mapFloorBeams.length();i++)
		{
			if (mapFloorBeams.hasEntity(i) && mapFloorBeams.keyAt(i).left(2).makeUpper()=="BM")
			{
				Entity ent = 	mapFloorBeams.getEntity(i);
				PlaneProfile ppRec(plRec);
				ppRec.intersectWith(ent.realBody().shadowProfile(Plane(_Pt0,vzTool)));
				if (ppRec.area() > pow(U(1),2))				
				{
					PlaneProfile ppWarning(plRec);
					PlaneProfile ppInner(plRec);
					ppInner.shrink(U(10));
					ppWarning.subtractProfile(ppInner);	
					dp.color(1);				
					dp.draw(ppWarning,_kDrawFilled);	
					
					Hatch hatch("Ansi31",U(1));
					hatch.setAngle(45);
					dp.draw(ppRec,hatch);						
															
				}
			}
		}	
	}	

// publish dimpoints
	Point3d ptDim[0];
	ptDim = plRec.vertexPoints(true);
	for (int i=0;i<ptDim .length();i++)
	{
		_Map.setPoint3d("ptExtraDim"+i,ptDim[i]);	
	}


// publish coordSys
	_Map.setVector3d("vx",vxTool);
	_Map.setVector3d("vy",vyTool);
	_Map.setVector3d("vz",vzTool);
			
	








#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`$L`9`#`2(``A$!`Q$!_\0`
M'P```04!`0$!`0$```````````$"`P0%!@<("0H+_\0`M1```@$#`P($`P4%
M!`0```%]`0(#``01!1(A,4$&$U%A!R)Q%#*!D:$((T*QP152T?`D,V)R@@D*
M%A<8&1HE)B<H*2HT-38W.#DZ0T1%1D=(24I35%565UA96F-D969G:&EJ<W1U
M=G=X>7J#A(6&AXB)BI*3E)66EYB9FJ*CI*6FIZBIJK*SM+6VM[BYNL+#Q,7&
MQ\C)RM+3U-76U]C9VN'BX^3EYN?HZ>KQ\O/T]?;W^/GZ_\0`'P$``P$!`0$!
M`0$!`0````````$"`P0%!@<("0H+_\0`M1$``@$"!`0#!`<%!`0``0)W``$"
M`Q$$!2$Q!A)!40=A<1,B,H$(%$*1H;'!"2,S4O`58G+1"A8D-.$E\1<8&1HF
M)R@I*C4V-S@Y.D-$149'2$E*4U155E=865IC9&5F9VAI:G-T=79W>'EZ@H.$
MA8:'B(F*DI.4E9:7F)F:HJ.DI::GJ*FJLK.TM;:WN+FZPL/$Q<;'R,G*TM/4
MU=;7V-G:XN/DY>;GZ.GJ\O/T]?;W^/GZ_]H`#`,!``(1`Q$`/P#W^BBB@`HH
MHH`****`/CN]_P"0A=?]?,O_`*&:JS=4_P!ZK5[_`,A"[_Z^)?\`T,U5E^\G
M^]7F3^)GLP^!$S?\>Y^M6]-_X]E^IJJW_'L:N:</]&C^M92V9HC<N.$B'^S5
MRQXM$^AJG=<"(?[-7;/BTC_W:Y^A;V*\W^NB_"JU]_R%[+ZR?RJQ+_KXOPJM
M??\`(8L_K)_*E3_S"6R^7YERYZ)3H^E)<?ZM*(^E(MC+S[@J"#JWTJ>[_P!6
M*@@^\?I36Q*-3P3=:A:^+]1_L^\%J[6$89_*#G&]NF>!^7I^/=2IJ%T0;O7M
M6G(Y^2Y^S_I"$KA/!?\`R.-__P!>,?\`Z,:MJ\\7.M]):Z?ISW/DL\4TCR*B
MHXQ@#J3[\<5VQ=1I1CV/*K**FVS<.EV+J!+;1S8Z&<>8?S;)JS'#%"NV*-$7
MT50!7FNI^+_$4<BVDLMO8NV&6>SM7N,EB0$P01D`9SQG'`ZBJUSX^\1+JD=I
M:O9OODC#--82PB/<0`/F?/.#[G)QVQ?U:J]S+VD3U:BN17Q?>VXN'O\`2E5`
MA:`VTQD!8`G:Y*J1D@?-C`SSC&:ZN*6.:,212+)&>C(P(/XBL9TY0^)%II[#
MZ***@84C*&4JP!![&EHH`YO5O"EO<9FL%6";DE1]UOPZ?Y'3G/,ZB'B"P31M
M'*IP5;O]/7_]7K7I55KRPMK^$Q7$2NI'4CD5$H7-J59P?D<$_P!RU%1S]%_X
M%6EJ6A76G.KQLT]JK9''S(../?\`'D]LYQ67*RNBE3D8?^=9-6.R$U-:$7I_
MO+5]O]8_T7^=4.X_WUJ\W^L?Z+_.DS4PM!/_`!)T_P"NDO\`Z,:K^:H:!_R!
MT_ZZ2_\`HQJO@557XWZLBG\$?0E'W16'XC_Y!\7_`%\Q?^A5M_PUB>(O^/"'
M_KYB_P#0J='^(B:WP,Z<=O\`>K?\/WEOIWB"QN[IF6")G+LJEB,QL!P.>I%8
M`_A_WJO5$)N$E)="IQ4HN+ZG<SZWX*>7,MU=%B68AHIB,D."<$<?ZQNE2+KO
MA`2M*MY<[R^\G[,^._`&S`^\>V>_7FO,[K_CX'X59BZ&NW^T)]D<CP,.[.ZN
MO$WA*.SO+:QN9!=W5LUM%']F<;F(.T?=XY)_.J$[VEK\UW?;",',D_E^W0$"
MO/G1)/$&FHZJRF[0%6&0>M>A165K#_JK:&/_`'8P*)UW52;1A.BJ4K(J'5-(
MVCR5-R0./(@:7./<`C\<U)_:5RRXMM)GP.AE=(U_F3^E7JJW>HV-@";R]M[<
M`9)FE5.,X[GUK._8D9OUB1NMC;KZ8>;^J4T65Y)CS]5N#TRL2)&/Y$_K54>)
M]-EP+,W-ZQQ@6EM)*#SC.X#:![DTIU359L_8_#MVPY^>YFCA4D=.-Q;GUVT^
M60KHM)I-HOWQ+,<`?OYGDS^#$BIXK*U@YAMH8S_L1@?RJE]G\33L1YFDV2Y.
M,"2Y.,?]L^^:4>'[R;_C\\07[C.=ENL<*],=0I;U/WOY4<O=A<]EHKSB76_$
MURQWZK;VJGH+.S`(_&0N">V<#Z5#YE^Z_P"D:OJ4S<_-]H,77KQ'M'Z<=L5Z
M#Q5-;&*IR/2Y)$BC:21U1$!9F8X"@=236+<^,?#EHXCDUNR,I_Y912B1^F<[
M5R<>^,5P,ND6%Q()+JU2ZDSNWW.9FSZY?)S5N.-(EV1HJ+Z*,"H>+71#5(Z.
M7X@:;Q]CT_5KS/\`<M##C_O\4_S[U0N?&FN3HZV.C6EL2OR2W=T7*GWC1>>W
M\8_3G.HK)XJ;V*5-'D^L>#-4L8/M?RW&[,DVP8*L3D\>F?2N5F!$B@C!#'BO
MH&N:U_P;8:LAEAC$%T.0R<`_45S<\D[O4[*=96LSRI_^/6KNG#_1XJ-7TF[T
MC=!=1E<'AAT:ETX?N810VG&Z.I&U=\-&/]FKMIQ:1_[M4;S_`%B?[M7[;BUC
M_P!VL?LELJO_`,?,7X56OO\`D,6?UD_E5D_\?<7X56OO^0Q9_63^5%/_`#"7
M^7YEV?\`U*41_=I9O]0E-C^[4EB77^I%5H/O_A5JX_U`JK#]\?2FMB4:O@S_
M`)'*_P#^O"/_`-&-6)*VH^&[[48)]MT9+_*KG:S>9M;*DXW9+XQV//3.-OP;
M_P`CE?\`_7A'_P"C&KNKJSMKZ'RKNWBGCR#LE0,.#GH:[J57V;3\CRJ\>:;]
M3RR:XMKW4UBEMM3M98OWQPG!92`/N[@W7W'%51=PS2W%Y#INH7-UN6-1-&$7
M<G*EAP!@GKR:W?%6AV&F:S:S6-G':B6(Y\A0@+!QZ8YPW\JS?#&E:<^N&&XM
M!+`RLSQE2^X[0>0.M=/UJ-MCG]FRG<:UJ]Z+6.UMOLOGCG!\R0Y!QA0"1R..
MN<UZ7X3LI=/\*:;:S9$B0@D$8*YY`/N`<'W%6+6VL[*...QTPQQH25$<8C"E
MNIP2*M!KMO\`EG#&..2Y8C\,#^=<U:O[32QI&'*6**@\J=OOW)4\?ZI`/YYJ
MM)=Z?#\LVH+N(.`9\$CV`(_E6!9?)"@DD``9)/:H#>VV<+*KMTQ'\QZ9Z"LX
MZEICMF&UFNI,G[ENQ/YL!Q[YQ4@U&^DQY.E,J<<S2JA'X#/2@"]]I)(V03..
M.=NW'_?1%)NNFZ11(/5G)(_`#^M4O^)S(H#RV<&>IC1G(Y]\9X]J<ME<M_K]
M2N7]DVQ]\]A^%`%LPSN")+C`_P"F<8'_`*%FL#5=#TM@Y2]BMKLD_,\BC/'0
MCZ#IV&?J-1]+M)5Q.LDXYR)I6<<]>"<5+'86D.3':PJ<Y)"#)-)V8TVG='G.
MXQRI')U9QL=0=KCU'I]/R)ZUI-_K'_X#_.NVN+6"[B,<\2NGH17':U%9Z&[2
M2:C`L65#++*`Z'K@#J>.?Z5DX/H==/$+:9SF@?\`(&3_`*Z2_P#HQJT0.*QO
M#MT\VE1QVEC?7;;Y"3!;,RC+L1EB`!GZUO0Z1XDNBODZ'Y*-C#W=RB8^JKN/
MZ5=2E-S>G4N%:FH*[Z$?\-8GB+_D'Q?]?,7_`*%761^"O$4X`GU33K0=S!`\
MQ'_?14'\JDE^&*74<:W>O7TI65'8!$12!U&`,@^ASQZ&JITN62DV9U,1&46D
MBNO5/]ZI[B_L[3_CYNX(?^ND@7^==#%X.T6-5#P3SE<<SW,CY([X+8[^E7K/
M0])T_'V/3+.W(Y!B@53]<@=?>H5%=6)XKLCSXWR7LRM907=V#M(,%K(ZX/3Y
M@,#\36C#:ZY,/W&AS*#G#W4T<0ZXZ`LWJ>17H%%6J<%T(>)J,\];P=XBENX+
MDWFG6KQ3!QY:O-MYZ\[<\$\<5TZ:%>-(7NM>OG&>(XDBB0#'LI8_G6W15WLK
M)&,FY.[9E#P[8%%64W4^,9\Z[E<$CN5+8_2I+30-'L"#9Z590,,?-'`JG(Z'
M(&<^]:-%',R;!1112&%%%%`$5%%%(`HHHH`****`"BBB@"K?:?:ZE;F"[B61
M",8-<3J?@Z33=LE@'E@4CY>K*,UWSND:Y=E5?5CBH3>V^,K)YG&?W0+G_P`=
MS4N-]BX5)0V/,[SB91Z+6A!Q;)_NUT>JZ+!J6YXK699N</PH_$$Y_2L.6UEL
MOW$R%7"]#W'J*R=TK,[858SV,X<WD7X54OO^0Q9?67^56T_X_8JJ7W_(8LOK
M+_*G3_S-9?Y?F7Y?^/=:9']VI'_X]A44?W:DL=/_`,>PJI#_`*P?2KDO_'M5
M.+_6+36Q*-3PBI/C"^Q(R8L(SD8_YZ-ZBNQFO=/C;9/J0+_W1-@^O1<5PWAN
MQMKWQA>+<PK*JV*$!N@_>-7>Q6-K",1V\:\YSM&<_6NAO1>AYE3XV<5XOO;2
M<VK60;Y$D8NR,NXDH1RW)JGX:>>/Q`IMHEDDV=&;`QL%;7C,02W%K#*^TB"4
MYZ8Y3'\C6-HE]IFE:PD][>PP?NLY>4+@[!P1W[\4*71(P<[.QW(_MB0_//:0
MH>T<99A^).#_`)ZTXVES(,2ZC<$>D85/U`S^M5AXAM)#BU@OKHYP3!:2%1QG
M[Q`7\,YYI5O=:N#^XT!HE.,&]NTC[>D?F&CED:71(=$LI`1.LEP/2>5G_F:L
MQ6-K",1V\:\YSM&<_6JJ6?B&8@RWFG6J\92*!Y6]\,64>WW:F&CW+QXGUF\)
M.=PB2.,=>WREA^='+YBN7*HWFLZ7IQ*WNHVEN1_#+,JGIGH32/X5TN8$72W5
MUN!!%Q=RNI!_V2VT>G`J]::5IVGX^Q6%K;8SCR853^0HY8A=F2/$5E(Y2UBO
M;IP>?(LY"!WY;:%'YTY;_6)S_HV@21J0"K7ES'$#GV3>1QZC//2N@HI^[V#4
MP4M/$<V/-N]-M!D96*%YCUY`8LH''?::G&CW3QE9M:O-S`@^4D2#GT^0D<>]
M:]%%PL8K^%M,F;==?:[H\\3W<K+TQ]W=M_2KMIH^F:><V>G6EL02088%3DC!
M/`]*NT4<S[A9#(HHX$V11I&F2=J+@9)R3Q[DFGT44AA1110`4444`%%%%`!1
M110`4444`%%%%`!114-Q=6]HH:XGBA4]#(X4?K0(6BJY2?#&2Y55&3E(\$#W
MR35&:_TJ`G[1J89A@D>?T'3D+V_"D,U'D2,;G=4'3+'%0_;;?`*/Y@P#^Z4O
M_P"@YK,35+%6!L].N9CP-\=MCVY+8_6K`U"^D_U>F$#L99@N?PP30!;^T2'[
MEK*1V9B%'ZG/Z4H-TQP5A0<\[BWZ8%4F.L2'&^SA7OM5G;\"<#]*B_LZ\EXN
M=6N&'<0J(OPXY_K[T`:928YW3JJ@YRB8/ZDU0EO],@XN-4#.,''GX/UPF./P
MJ(:!I[?Z])+D^L\C/^//?WJ[%9VT``BMXDP<Y5`#GU^M%T!035=.&UK.PN+@
M]C%;X/'NV/UJ8:CJ<C8CTH*G]^2<`_@N,_GBM"J%SK>E6;[+C4;2.3)`1IEW
M$CJ`N<D^PYHU>P#@=6DX:6SA!'.Q&<CZ$D?RJO/H\M[@7FH32!3N4(BIM^F!
M_/-)_P`)!!*/]$L]1N^#@Q6CJIQQP[A5//'6IX[C59P=FCF#T%W<HN?^_>^A
MQ;5F@OV,&]\/2VLXN(2TL2]0!D@?0=?PKF;\%=9L@1SF3^5>BR6^N2X\N33K
M;UW(\^/U2LJX\$'4+N"YO]7G9H^J6\*0J<CG'4CGW_QJ8TK/<Z(XEVM+4Y]O
M^/;\:H/J5E;(?/NX(R,\-(`>.O%=]%X+T&/'F637)XS]IF>4''^RQ(_`#%:M
MIIEAIXQ9V5M;``C$,2IQG..!ZT*G'JRY8M]$>:+-+<P[+2PO[AMV,Q6K[0<9
M^\0%_7O3[;0?$<S(T>C^2IV\W5RB<'OA=Q&/3&:]2HJE&*Z&3Q%3H</H7A77
M;#69[^>ZTZ+S+=8BJ(\PX9CW*8ZCGWQVS6\VBWLYS/KMVJYY2VBCC4\],E68
M>G!S6U157,7=N[/,O&>A6=O=PAC<W!,#,3<W#R<[AT#'`^@`%6/"5M!;>)8U
M@@BB`C;`1`O;VK9\9V"W(M9`Q60AHSZ8X/\`2J'ANQW^(A(\I#01E@$&`3@+
M_6KYKJUR;:G=T445F4%%%%`!1110`4444`%%%%`!1110`4444`%%%5[F^M+,
M9NKJ"`8+?O9`O'KS0(L45SUUXY\-6F0=4BE(&[%NK39'KE`1C/&>F>*SI?B'
M:#<+;2=1F(^Z65$5OH2V1^(`..,\9IQ:WT&DWMJ=E17"2>/-0=2(-'@C;LTM
MT3^@3G\Q6=/XH\2W/'VVUM5XYMK;+>X^<L/;..G;GC/G@MY+^O0U5"J]HGIE
M0W%W;6@!N;B*$'.#(X7..O6O)IY=2O.;O6=0EYR467RT/KE5P"#Z'CTP.*JK
MI5BN[-NK;OO>9E]_.><YS^-0Z])=6S182H][(](N/''AJVSG5H9,'&;<--Z?
MW`?4?G6=+\1+/'^B:5J$_)`9E6-3@9ZEL]Q@XP?6N26-$R415).3@8S3JAXI
M=(_B:QP7\TC<;QWK,RKY6D6EL<?,);AI,<=L`?0_S-5IO%/B*X`'VNUM1GG[
M/;Y;'U<L,_AWZ&LRHIKNVM_]=<11_P"^X7^=1]8J2?NK\/\`.YJL+2CN23S:
MI>'==:WJ,G!!5)?+0Y/=5`!],=,=JJ#2;$.SM;+([##-*2Y8>Y;.>@Z^@IHU
M>TDXM_.N6]((6?/X@8J9)+^;_5:5<!<XW3,D?Z9S^E*52M]IV_#_`"*C3H_9
M5_Q/1QH.GD@S1-<,#D--(7/UY/7WZU<AL[:WQY-O%'CIL0"JAM_$,ZG][IEE
MD=EDN<?K']<X]L'K3O["NI<&YUR_;!^Y"(XE_1=W_CV/:NSE[L\FYH5GSZ[I
M-J_ES:E:+(>D?G*7/T7J?PIW_"*Z,Q'GVAN\'@7DSW`_\B,WY5I6]G:V:D6U
MM#""`"(D"YQTZ46B%V8JZ]%,0+.QU*ZSG!2T=%/;AG"J<^N<5/'/JTZY321`
M>>+JY53_`.0P];5%/3L&IC26VNRG]W-IUL,]&B>?'_CR?Y_.FC0KR4+]KUZ]
M;'5;=(XE/_CI;\F]/QVZ*+A8QO\`A%='<YN+9[L\9^USR3@XYZ.Q&,\XZ5HV
MUA9V2XM+2"`8"XBC"\#H.!TJQ11=L+!1112&%%%%`!1110`4444`%%%%`&!X
MH^Y9_P#71OY5G^&?^0[/_P!<#_-:O>*25BM#C/[P_P`L51\,_P#(=G_ZX'^:
MT`=?1110`4456NM0LK!=UY>6]NN,YFD5./7DT"+-%<[/XX\.PL5&HK,P8+^X
MC:09/3Y@,#/49/..*JOX^L-A,%AJ$C8RH,:H#]2S<?EGVIM-;Z#2<MM3K**X
M&Y\>:HZ8LM'MXV[-<7)/YJJ_J"?IZ9\_B7Q)<%A_:,%L.=IMK8<^APY;'N.?
MPJ'."WDOZ]#14*CVB>G57NK^SL5W7=W!;KC.99`G'KR:\HG>]NV)N=4OI5(P
M8S.VS'LN?KSU'KTJO%IEG"V4MTR2K'/.6'1CG^+D\]>3ZU#KTEW9JL'4>]D>
MBW'CGPY;Y`U))B!Q]G1I0>WWE!`YXR3CWK.D^(EL5_T;1]1E.,KYBI&&YQW;
M(_$#C\*Y-$2-=J(JKZ*,"G5#Q2^S'^OP-HX)?:D='-X[OW&VWTF&-@>6FN21
M^`"_SQCWK+G\3>);D@?VA;VH`.?LML,GCC[Y;'/7U'IUJ@2`"2>*JRZE90#,
MEU".^-X)_*H6(J/X5^%_\R_JM&/Q?F6)9-0N3FZU>_FSC*&;"?\`?`X]^<XQ
MQBJ\6FV<.XI`/G(9LDG<1T)SU/)Y//-,CU.*?_CVAN;@>L4#$?GC'X]*G']H
MOCRM+F"D=99$3],DU,JE;:4K?.QI&G2^S&_RN2)&D:XC15'7"C%.J#[%KLIX
M6PMU_P!IVD(_(`5*N@7<A/VG6)B.P@B6/'XG-8MP7Q27Y_D;)2>T7^0ZJ\VH
M6=OGSKJ%",\,X!X]JMIX7TWK.+BY/3,]P[<?3.*NV^DZ=9X-O8V\;#HRQC/Y
M]:AU:2[O\"E2JOLC`35[>;_CUCN;K_KA`S#\\8J>-M2FYCTF95]9I$3],DUT
ME%0\1'[,?O?^5BU0EUE]R_X<P?L.KN.!90_5VD_3"_SI1H5])_K]6903RMO"
MJ?AD[C^-;M%3]9GTLOE_F5]7AUO]_P#D8R^&;`C_`$A[JZ_Z[3MC\A@?I5N#
M1M,M@/)T^V0XQGRAG\^M7J*B5>I+1R92HTUM%!11161H>@T445]&?+!1110`
M4444`%%%%`!1110`4444`%%%4[O5=.T_/VV_M;;&,^=,J?S-%KB+E%8,GC/P
M_'*\1U%6="594C=R".HX!Y]NM4)?']@O%OI^H39Z,8PB_CD[A^5-IK?0:3>R
M.MHKSJ\^(U^J'9865@W\)O+C?D9QR%Q@\9P"<^HK+?QEKE_M:+4PJ[?G2RLS
M(K'./O8)`QQP<@\[J3LE=O\`7\BU3FW:WZ'K-5+O4[#3P3>7MM;``']]*J<9
MQGD^M>1W']JZA@RG6+GY2=DMQY2CGIC(P?<=NIZTD.B70E,D5C8VYY&78LW*
MX)X&!GH>>>]9NO2CN_R_SO\`@;1PE5]/S.E\1>*K*YU-+>WN&N(T("K%$S?-
MP3SC&>G?^=4K/Q%+INJ-.EG<?+L213L'RMC&><CL>F1Z=JPH[22SU>))'#_O
MD&Y4VC.%R`/QK2U&SBFO;B.7<R3?9RP#%3]_'!'/:NZ-.FZ/M?*_];'(U)5?
M9OO8V;KXB7A5Q:V%I"RC.9K@R$>N54#IUX)S[5B2>/=5O;G[,-6BMI,<FWMU
M"9SP#OR1D9XSG/(/:KT>C:='MQ9Q,5Y4R+O(^A.<5G:E;POJBP-$IB-KC9CC
M[U>5#&J3LE^7_!/4E@%!7?\`7Y#IVO+PG[7J5[,IS\C3'8!Z`=L<X/WL'&:K
MQ:?:0MN2!=V=V3R=V,9Y[^_4U%(\VFP,0DMS$H^4#EE]CZCWZ]:EW:I(<1:4
MX!_BDE50OU'^'Y]Z4JE1Z\VGK8TC3IQT4=?2Y85%C4*BA5'8#`I:B73=:F^_
M/:6X[;`7/X@X'X`_C4B^'I9.;G5;ICW$&(P?Y_H<^]8-P6\E^+-DIO:(,ZQK
MN=@JCN3@55FU2QM_]9=1+]&SC\JT(_#6EQMN:%I''0O(W'X`X_'%7X+&TM?^
M/>U@A_ZYQA?Y5#K4EW?X?YE*E4?9?C_D<^FHK-C[/;7<P/1HX&V_GT'XU/MU
M-L[-,8#L9)D7\\$XKH:*AXA=(_?_`$BU0?67]?B<]_9^M2'!>R@7U!9V'Z8_
MSVJ5=`N'(-SJT[8[0(L8_K_GTK<HJ7B9]++Y%+#PZW?S,=?#&E@@RQ2S-ZRS
M.V?J,X/Y5?ATZRMFW06D$;9SN2,`Y]<U9HJ)5JDOBDRXTH1V2"BBBLBPHHHH
M`****`"BBB@`HHHH`****`"BBB@#T&BBJEQJFGVA(N+^UA//$DRKTZ]37T9\
MJ6Z*YZY\<>';7S/^)DDS1G!6V1I3G_@(/Y]*SI?B)9Y=;72]1E9>C/&L:,?0
M$G/XXQ[T^5K<:3>QV5%>=3^.M?FC!M=+L+5_EXN)FF'O]T+SVQ^M4)]<\2W?
M^LUCR$)!\NWA4<9Y&XC=Z=,?C4.<%O)?G^1K&A5EM$]4JE=ZOIM@VV[U"UMV
MR%VRS*IR1D#!/6O*;B"6\"B\O[^Y^4JWFW3D-DYS@'`/0?+C@?7+(].LHB2E
MK"I.>B#@9S@>@SVZ5#Q%-=V:K!U'O9'HS^-O#R%E&HB1E)7$,3R<@9(^53S5
M!_B!9%REOIVH.<<.\81,\\$DY[=@1R,XKD0`!@#BBLWBETC_`%^!JL$NLC:F
M\=ZW,H^S:59VIR.;B8R\>N%V\^V<>]4)]?\`$MT!OU5(`<[H[>!0/S/S`=,<
MY]2:IDA1DD`#N:A>^M(SAKF$-_=WC/Y5/UBH_A7X?YW+6%I1W_,=/'/=E3=Z
MCJ$Y`P=]R^#SUP"`#T'R@=/<YI76EJJ;[""UBF#E\-$-IR.0,?=!X'':K)OD
M/$4%U,>,^7`Y`_'&*>/[2E(\G3'"G^*:54_09/Z?_7GVM5.\G][-%2I6M%?<
MB"PM)+PB";5Y(9@N6MXX$C8+[9W9`]16HOAZRSF9KF<@Y_>SMC/T!`_2J4VB
M:C>J$GFM80"&5XE9G1O53D8/O_C5WP[+--HT<D\K2R&24%B`.DC#M]*PK3ER
M\\)?)?YKT-J4%S<LX_?_`,$M6^EZ?:8-O96\;<'<L8SD>_6K=%%<4I.3NW<[
M%%15D@HHHJ1F%J(*ZA9N#UU%8R,=C$&_FHI+FY5==N(69L[[8+GH,DG^A_.D
MU*>!-4LX)I1"WV\3!G&%*K"<\].N!^-95_>6UQXF=(9/,=KJTQL^8%5();(X
M_CQ7UF'UP27DSYFOIC'ZG:5BW_\`R'$_Z]O_`&:MJL6__P"0XG_7M_[-7S5#
MXGZ'T%?X5ZE749&BTN[D7[R0NP^H4UTE<SJO_(&OO^O>3_T$UTU77^"/S_0F
MC\3^7ZA1117*=`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!111
M0`4444`%%%%`'-S6SW;A[V^OKL@$$3W+%3D]U!`QVQC&.U)#IUG`N(K6)>-O
MW03C.<?3/-(+Y7.(+:ZGYP3'`V`<9ZD`5*L>J2D!-.$8/>>91CCT7=7JRJ57
M\4OO=CS8TZ:^&/W(EHI$TO5)"/-N[:$<<11%S[\DC^52)X?R!]HU&\E;&#M9
M8P>?]D`_K6#E36\OS-E&;VB,JO-J%G;Y\VZA0C/!<9XZ\5J)H>F)D&T20'/^
MN)DZ_P"\35N*V@@_U4$<?^X@'\JCVU-=W^'^9?LIOLOQ_P`CGA?I)M\B&XGS
MWBA8@?4XQ4B#4Y@#'IC("1C[1,J?C@;C7144GB%TC]_](:H/K+^OQ,)-,U63
M_6W5K`/^F<;.>OJ2.WM4HT#=M,VHWCL.NQE0'\`/ZUL45#Q$^FGR+5"'74S8
M]`TR-E8VJR,ISF9C)SZ_,35Z*"&!=L,21CT10!^E245G*I.7Q.Y<81C\*L%%
M%%04%9/AK_D!1?\`76;_`-&M6M6;H$8BT:%02<M(WYNQ_K6R?[J2\U^IFU^\
M3\G^AI4445B:!1110!S?BS[MM_UQNO\`TG>N9^'O_(?G_P"O5O\`T)*Z;Q9]
MVV_ZXW7_`*3O7,_#W_D/S_\`7JW_`*$E?04?^1:_G^9X=7_D8+Y?D>E5EZBJ
MB_MW`^8Q."?8%?\`$UJ5F:D1]MMQGGRY/YI7B4?C^_\`(]BK\)F:K_R!K[_K
MWD_]!-=-7,ZK_P`@:^_Z]Y/_`$$UTU:U_@CZO]#.C\;^7ZA1117*=`4444`%
M%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`44
M44`%%%%`!1110`4444`%%%%`!1110`50T7_D$P?\"_\`0C5^J&B_\@F#_@7_
M`*$:T7\-^J_4A_&O1_H7Z***S+"BBB@#F_%GW;;_`*XW7_I.]<S\/?\`D/S_
M`/7JW_H25TGBYU1+8L<#RKD?B8'`K%\%Q+'XARO\>G!C]<H/Z5]!1_Y%K^?Y
MGAU?^1@OE^1Z!6+?_P#(<3_KV_\`9JVJQ;__`)#B?]>W_LU>-0^)^AZU?X5Z
ME/5?^0-??]>\G_H)KIJY?67$>BWI.?\`4LO'N,?UKJ*NO\$?5_H31^.7R_4*
M***Y3H"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"J&B_\@F#_`(%_Z$:O
MU2TJ-HM.CC;&Y&=3CU#&M%\#]5^I#^->C_0NT445F6%%%%`'&?$-BMA9%20?
M,8<>A6L_P*Q;6E+')^P,.?:4"M3Q_&KZ7"2.4)9?KE1_6LKP'_R&5_Z\7_\`
M1HKZ"C_R+7\_S/$J_P#(P7R_(]$K)U&,#4H9<G<T+J1VP"O^)K6K,U+_`(_+
M;_KG)_-*\6B_?^\]>M\)C:__`,@*\_ZYUUE<GK__`"`KS_KG765K7_AQ]7^A
ME1_B2]%^H4445R'2%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%5[/_4-_
MUUD_]#-6*KV1S;L0>/-DP1_OFJ7PL3^)%BBBBI&%%%%`')>/?^02GX_^A+61
MX#_Y#*_]>+_^C16OX]_Y!*?C_P"A+6+X!D#ZXRX^Y9LI_P"_@/\`6OH*/_(M
M?S_,\2K_`,C!?+\CT>LK474ZA!&#\PB=B/8E<?R-:M8M_P#\AQ/^O;_V:O%H
M+WCUJS]TS=?_`.0%>?\`7.NLKD]?_P"0%>?]<ZZRM:_\./J_T,Z/\27HOU"B
MBBN0Z0HHHH`****`"BBB@`HHHH`****`"BBB@`HHIDDL<*[I9%09QEFP,TTK
MA>P^BJL6H6T__'JTET/^G6)YO_0`:N1V>KSC]SH]R/\`:F=(Q^IS^E;1P]66
MT68RQ-*.\D-HJ]!X=UJ7!E^Q6RG_`&VE8#W&%'X9_&K8\)3M@2ZJ5_ZXVX7_
M`-"+5JL%5>^AC+'T5L[F-3))8X5W2R*@SC+-@9KHHO!NG+_Q\3WMUZB2<J&^
MH3:/PZ5>MO#FC6C;H=,M0V,;FC#-CTR<FM8X!_:D82S*/V8G$K?V[N4B9IF'
M:&-I/P^4')]JM1VFJSG$.D7(/<S%8P/S.?R%=\B+&H1%"J.@`P!3JVC@J2WN
MS"68U7LDCSZBBBO(/:"BBB@`HHHH`****`"BBB@`HHHH`****`"J]G_J&_ZZ
MR?\`H9JQ573I!+9B5<@.[L`>O+FK2]U_UW);]Y?UV+5%%%04%%%%`')>/?\`
MD$I^/_H2UA?#W_D/S_\`7JW_`*$E;OCW_D$I^/\`Z$M87P]_Y#\__7JW_H25
M]!1_Y%K^?YGAU?\`D8+Y?D>E5BW_`/R'$_Z]O_9JV6=8U+.P51U).`*P[V6-
M];B*R*P:VXPW7YNU>/AT^9OR/6KM62\RAK__`"`KS_KG765R>O\`_("O/^N=
M=95U_P"''U?Z$4?XDO1?J%%%%<ATA114<UQ#;)OGFCB7U=@H_6FDWH@;MN24
M4U&>4X@M[F89V[HH'=<XSC<!C]:M0Z7JTVW&FR1AMI#32(HP?4`DC'<8K6.'
MJRVBS&6)I1WDBO16FOAO5&7#/9QGU#L^.?3:O;WJ:+PC.P(NM7?H<&U@6/'I
M]\O6T<%5>^G]>1C+'T5L[F-4<L\,"[II4C'J[`"NHC\):6N3*+F<DD_O+AP,
M$8QM4A2/J*O6NB:78OYEKIUK%)Q^\2%0QP,#+8R3[FMHX#^:1SRS-?9B<-#=
MQ7)`M5FN02`&MX7E7GH<J",>_2K45CJ\XS'H]RJD9#2O&@^A&[</RKOJ*VC@
MJ2WNS"6857M9''CPYJ[#!-C&?[PE=\?AM'\ZE3PA=NW^D:SM7/2VM@A`^KE^
M??'X5U=%:QP]*.T?U_,QEBZTMY'/1^#=,',\M]<'U>Z=![\(5!^F,5>MO#NC
M6C;X-+M%?&-YB!?'^\>:TZ*V6FQA*3EN[A1110(****`"BBB@`HHHH`\^HHH
MKYP^I"BBB@`HHHH`****`"BBB@`HHHH`****`"J.D$?8-H&`DTT8&>RR,H_E
M5ZKOA;0;:[T874LL^]KNY;"L`HQ/(,8QR/KG^5=-"BZL7%>7ZG-B*ZHM2?G^
MA19UC7<[!1ZDXJJ=2L\D),)"%+8B!D)`.#C:#GGM7<P^'M)MR-EA$<`#YP6Z
M'(SG.<')SZUH1PQ0KMBC2-<YPJX&:ZXX"/VF<4LRE]F)Y_&E]-_J=*OG&<`^
M6%!^A8@$'UZ5832-?E8!=.AA!/WIKD94>N%!R?;/XUW=%;1P=%=+F$L?6>SL
M>,?$/2M2T_18GOY;1@^0%@#<'<O.3_A6/\+-,BU/Q3=6]P\T:K9.Q\I]I)WH
M,$]>_P"@KMOC'_R`;7_?;^:5A?#B1(_BCK8=U4M'<*N3C)\Y.![UZM.$8X:R
M6AY\ZDI5>:3U/3[?PSH]L59+)2R[?F9B<D=SS@FI[G1--NHV1[.%=RE=R*%8
M9.>"/?FM"BN,T\SRSQ=X4U&QTBY6U5KVW=0JLN!(A/\`>'0CW'KTXR=Y-'U-
MFP;%T'J9(\?HU=HRAE(8`CT(I:QJ4*<TDU_3M_D=-/%U8;,X^/PYJLFWS&LX
M`<9(=I"/7C"_SJ[%X4Z&XU&4D`<01J@/KG=N_G71T41P]*.T12Q=:6\C&B\+
M:6F"Z33-R"9)W(;)SRH(7VZ=*OVVF6%DVZUL;:!N>8HE4\_05:HK9)+1&$I.
M6[N%%%%`@HHHH`****`"BBB@`HHHH`****`"BBF2RQP1F261(XQU9S@#\30`
M^BL>?Q5H4$C1G5+>2106:.!O-8`=<JF2.M2)K7GG%MI>IS=>6MC#_P"C2E5R
MOL*Z-2BLM[O6I#_HVBQJ,_\`+W>+'@8Z_(K]^*8+7Q).?WM[IMFF!Q#;O,V>
M^&9E'H/NGOTHY0N:]-DD2*-GD=41>2S'`'XUE+X=GDP;W7M4N/54=(%ZYX\M
M58>G7/O3X_">@HP:338;AP20]V3<,"3DG,A)SGO19=Q79R5%%%?-'U84444`
M%%%13W,%LNZ>>.(=C(X4?K32;T0-I:LEHJ*&X2XQ]G66X]X(FD'YJ#5@6FI.
M?W.E7D@]2%C_`/0V6M50JO:+,I8BE'>2&45;BT#79OO0V5LOJ\S.W_?(4#_Q
MZK<?A"[<#[3K)4]_LMLJ?^AEZVC@:KWLOZ\CGECZ*VU,FHIKF"V7=/-'$,$Y
M=PHXZ]:Z:/P=I8'^D-=W)[^;<L`?JJD*?IBM&UT32K)P]KIMI%)_?2%0WYXS
M6T<!_-(PEF:^S$X>&ZBN0#;"2X!.`8(FD!_%0:L"VU&3_4:3>2#U*K'_`.AE
M:[^BM5@:2WN8RS&J]DD</%H6OSD9M[.V7C)EG+L/^`JN#_WU71^'=,N-'T@6
M=S/%-()99-T:%0-[E\<D]V/^>:U:*Z:=*%/X%8Y:M>I5^-W"BBBK,@HHHH`\
MF^)VDWFHZV?+N5,:V:;(G&`F9.>??9Z5SVF^'KP>-(+N>=(G:_CD=8AG!,JG
M`)]#CMVKO?&2,VLRD#.+%/\`T8]9,`/_``E$1Q_R^1?^C5K:->27*C/EBW<]
M3HHHK$T"BBB@`HHHH`****`"BBHYIXK>/?-*D:9QN=@H_,T`245DCQ-HKR&.
M'4H+AP0"EL?.().`,)GGVISZV-N;?3-3N#C.%M6C_#]YMJN5]A71J45BF]\0
MSJ1;Z%#`3NP;V]5=OH2(P_Y`_C3_`+%XBN-WFZI8VJYX%O:,[8Q_>=L=<_P^
MG-'+W"YKTR66.",R2R)'&.K.<`?B:RQX:,C!KW6M7N<$$@7'D#IC_EB$X[]:
MDA\)Z!"R,-)M9'0#;).GFNN.F&?)_6G9=Q78P^)M$$K1)J=M-(GWD@?S6'.,
M$+DYSVITFM*J_N-/U*X."=JVC)T[?O-HY[5H-/8:;$(WEMK6,#(4LJ`9/I]:
MC.L6.2%F+D'&(XV?D=N`:-`,X7^O2N!!X?6)22,WE\B8'J1&)*<MIXDG/[[4
M-.M4X^6"V:1NG]YF`Z_[-76U1]Q6+3[N3J`Q4(/;[Q!Q^%,^U:K+@)9P0=\R
MR[_T7O\`C1?R`J+X;DDVF^UW5KD@+D+,MNIQGIY2J><^OIS4D?A/0(V&[2[>
M=QT>Z'GL/H7R>]3"+4Y"&DOTC/'RPPC'_CV36/K%@4N+8?;+MF*/\SRD]"O;
MIW]*4IM*XU&[.B,ECIL6PO;VL8YP2J#ZU7.OZ7_!>))U_P!4I?I_N@UR$<<$
M',UM"K9YEV\-[D]C]:N;1W3]:Q]LNB-52[LVY?$EN@;R+6ZF(Z80(#_WT14"
MZ_=23;%M884/1Y7)Q]0!67M7T:EP!_$PJ'6ET*]FCH%349T20ZA%&"`1Y$0*
ML/7+9ZT?V8CX\^XNIAW5YC@_4#`K&M;V6R)\M@Z'K&W`/T/8UO6E_!>`^4V'
M`R4;AA_GU%:QJ<QE*#B<"+J)ES$6F]H$,I_)034\=OJ,_P#Q[Z1>N/[SJL0_
M*0J?TKT"BN6.!I+>[.Z68U7LDCBX_#^N2XW)8VZ_[4K2-],!0/QS5J/PA<-_
MQ\ZP_P#V[6ZQ_P#H9?\`S^==516T</2CM']?S,)8JM+>1@1>#]*7_7?:K@]_
M-N7P?JH(4_E6C::-IE@VZTTZU@?NT<*JQ^IQDU>HK9::(P;<MV%%%%`@HHHH
M`****`"BBB@`HHHH`****`"BBD)"J22`!R2>U`'$^*#OUZ6)<_-8H"1VPSFL
MF`>9XEB4#YQ<Q.<=,"45'XTURU@\2@VU_!*6MD#*K"3:=QXP,]N?Q^E9%GJ]
MS)KUC+':74GFSQY1(]F[)4D+OVCGZX]^]"I3OS&#3O?^OZV/:**Q1=^(KC`@
MT:VM0<9:[O,E>?[L:MDX_P!H?6G?V=XAN%_?ZS:VO7BSL\D#/'S2,P)Q_LCK
M5<O<VN;%,DECA7=+(B+G&6;`S66?"T,V[[=JFK7@8$%6NVB4YQVBV#M^IJ:#
MPOH5O,9DTBS,V<^:\0=^F/O-D]/>BR[BNQK>(='4X&IVLC9`V12"1OR7)J#_
M`(2..7'V/2M7NLA<%;-H@<GUEV#WSTK::2WM(E#O%#&!A02%``["J4OB#2XB
M5%VLC9P!"ID)^FT'-.R[`4A>>(KA0(-#@MB<_->7H^7GCB-6R<<]1]:<;#Q%
M<*PEU>SM000HM;0LP]#N=B#_`-\U/_;C2';;Z7?2'LS($7\R?U`Q2?:M<F'[
MNSM+7_KM*9/T4#\L_C1?R"Q%_P`(PDK$WNKZO=9S\INO)'3&,0A./\:FA\+:
M%#(L@TJU>10`LDR>8XQZ,V2*;]CU68?O]6\L'JMO`J_J<G_/>D.A6\G_`!\W
M%Y<^TMPV/R!`'X4<S[A8TC-:64:QF2"!%X"E@H'X56?7=,3[MTLO_7!6E_\`
M00:;!I&G6O\`J;&W0^HC&?SJX````.*FXRA_;9=BMOIE_(>S&,(I_%B*3[5K
M,WW+*UMAZS3%SCZ*.OMGGU%:-%%PL9WV759?]=J@C!ZI!`!^K9/]?>C^QHF_
MU]S>3C`R)+AL'\!@#\*T:*+L+%.#2["V_P!3:0K_`,`%6P`H````&`!VI:*0
MPHHHH`*Q=;_X^K7_`*YR?S2MJL76_P#C[M/^N<G\TJ9_"QQW,Q!P0?6J9WVQ
M(A&8P?\`5YZ?3_"KD??ZU`_WS7-8Z!L=SO&5;Z@C!'U%2><?056DB$C`Y96`
MX9>H_P`^]1^9)'Q-C;VD`X_'T_E3`NB?U6E$P5E9=RNIR&4X(JMVSN6@%O4?
M@:+!8[JBBBNHY@HHHH`****`"BBF2RQP1F261(XQU9S@#\30`^BL>7Q7H44A
MB&IV\THSF*V/G.,$`_*F3U([4T^())#BTT/5[@DD`FW$`X'?S2N!5<LNPKHV
MJ*QA/XDN&`CTNQM$XRUQ=EVZ=`J+CKCG=0FE:_,0;K7XX00N4L;)5QZ@&0OG
MZXHY>["YLTUW6-&=V"HH)9B<`#U-92^%K5N;O4-5NS@#]Y?2(.I/W8RJ]_3M
M5I/#NBQX_P")59LPS\\D*NW)R?F.2?SHLNX794G\5:#;N4;5;5Y%SF*%_-<8
M_P!E<G]*:?$1>0+:Z)K-R"VW<+7R1TS_`,M2G'O6RTEI8QX9X;>/K@D(*I-X
MBTL$A+H3,,\0(TG_`*"#3T["U*BW/B2XV^5I%G:#`+-=7FYAZ@*BD'''\0I1
MIGB"?FYUR&WSCY;*S`(&>?FD+Y)'&<?A5@ZQ-(<6VDWDG^U(%B'_`(\<_I33
M/KLOW(+&W'^W(TA'X``?K1?R`B'A>"3=]LU/5KLL"#NO7B!R?[L6P>W2K*>'
M-%3DZ7:NV2=\L0D;GW;)J-+/4W0"YU3/J(H0@S]0<TX:1"5Q-<74X_Z:3'(Y
MSU&#1S/N%CB_&T,5MK\*P1)&HM4("*`/]8>U9<$JV^I:1*P8JKQ,0HR3C8>!
M^%6_%5O%!XBDCB78OEH2.W+`D_SJK:?\AK1!Z20']5K1;$]3T@ZP[D+;Z==N
M<CEU"+C&<YIOVG696!CM+6W7C(FD+GW^[_+]:T:*QN78S/L>IRC]_JI13C*P
M1!>G7YCSS_GW4:+"W^ONKRXXQ^\G;_V7%:5%%V%BG'I6GQDE;.#<?XB@)_,U
M:5$C&$55'H!BG44AA1110`4444`%%%%`!1110`4444`%%%%`!1110`5BZU_Q
M]6G_`%SD_FE;58NM?\?=I_N2?S2IG\+''<S(^_UJ"3[[5.G4_6H)/OFN9'0,
M[TB_=I>XI%^[3&1^3L.^+`]4/0_X4Y)`W&"K#JIZBI!]W\:C=%?(8=NHX(_&
M@1W51S3Q6\>^:5(TSC<[!1^9JE%H$*J!/?:E<,,?.]XZ'CVC*C]*$\+:"DBR
M'2+.21``KS1"1EQTP6R1799'+=E=_%>A+)Y<>I0W$F0/+M,W#9)QC;&"<YIA
M\0S2Y%EH&KW!^;:7@6!>.F3*RD`_2MIYK2PA57D@MXE'RAF"`#VJI_PD&F$E
M8;@W#<X%O&TN<?[H-/3L+4I^;XEG8B+3]/M$!P&GN6D8\?W54#&?]KM2KI.N
MS-FZ\0B(9!*V5DB8XZ9D,G?FK1U:YD'^C:3=-_M2E(A^IS^E)YNM2]$L;8>[
M-,1_Z"*+V`;'H$04">_U*X8!1N:[>,\=\1[1SWH'A;0BX>32K6=UZ//'YK#O
MU;)KG#J>I_=N=1F5<D;HU10>?ID?G^-*[2R?ZVYN)!P<-.V/RSBLW72T-%2;
M.P,MEI\2QF2WMHQT4E4`Y]/K5.3Q'I4>=MV)3S@0HTF<?[H-<Y!:6B<I;PJ>
MY"#-3.G<5#K+L4J7F:DGB8$D6VGW$F,_,[+&/U.?TJ.UU;5+]WB06-M(IX$F
MYF(]0.!^M908J:DRDF.?F4Y!'!!]C4^UD5[)&X++49/]?K$H'I!"B?S#']:D
M&F1%<2SW<OKON'`/X`@?I69:ZS-;$)=9ECS_`*P#Y@/<=ZW(9HYXUDB=70]"
MIS6D:G,92@X[E6/1M,B8,EA;[A_$8P3^9YJZ`%`````P`.U+15$A1110,9-(
M(8))2"0BEB!["N.77]3U5-\4B6<`.T^6`[D]\,<C'OBNPGC\VWDC_O*5X]Q7
M!II-N+=D2\FT^]$SCRI6(BQO.,$`@_*!W/2JC8EF+?QNNJ2(\SR,(LEWZDYR
M?UJ+):?3R&:-PT8#*?F7'&1[\5M_V9K-Q>-;&&SNMB!T8@,K`G&0>.>/:IX_
M#>O,6=(;2WDSPP50<=\=:TYA6+0U?5+"$R+="XB4<K<1@D#U!7!_.NGTJ^.I
M:;#=E!&9`3L#9QR1UX]*XS2["WOK**XU&]FNW<EA90+\Q`8CD#H,CV^M=1X;
MM)++1UBDC,9\QF`)R=I/R_3C'%1(:->BBBH*"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBJ5WJ^FV#A+O4+6W<G`6695)/I@GK32N(NT50351.5%GI^J7>X
MX#0:?,4_[[*A/UJ[#8>)KML0>'C;C'#W]Y'&#_W[\P@?AG/;O5JC-[(3DD.K
M%UK_`(^[3_<D_FE=+%X0\17`!N-4TVR!ZI!;/.P^CLR#CU*'/H*Y#QOH%QH^
MKZ/"^N7]R+FWNG<%8HPI5H0`NQ`0/G/4D\#FG4P\U!MCIS3DDBLG4_6J%[?V
M5G(?M-W!#_UUD"_S-48[&&9Y$F,TJ!N%DF=A^1-9MQ96MI<L+>VAA`Z"-`O\
MJXHJ)W*E(T'\1:<#^[>:8XZ10N1^>,?K58^(G<'[/ILQ]&FD5`?RW']*I'[R
MTV/[K?[Q_G6EHKH4J/=ELZKJTJ97[';C/0(TA_`Y4?I562>_>0B349R,=$5$
M`^F!G]:E7_5?C4+_`.M/^[33\A^SB>LK!>G_`%NHN#_TRB11_P"/!JC?2HI3
M^_N+N7U!N&4'\%(%7Z*TN>=8I0Z3IUN28K*W5CU;RP2?QZU=HHI#"BBB@#C`
M,A@>FYOYFH3;F,?N&P/[AZ?AZ5,._P#O-_,TZN26YU1V1524JYQE6'535V&8
M2#WJ%XDD^\.1T(X(_&H65XAN&7`]!S1<I-=2])&&''6J3!HWY/-68+@.!S3Y
M8PXZ<T#1'&RNN"?PI\4T]A*7@DVANH(RI^H_KUJK\T3\5:5EF3!H!I,WK/5H
M;G"2XBE)P`3PQ]CW^G6M"N+8&-MIY7M[5HVVJW5LH#@W$0'0G#CZ'O\`C^=:
MQJ6W,)TK:HZ.BJ]K>07L>^!\X.&!X*GT([58K9.YB%-9$="C*K(>JD<&G44`
M9@\/Z:MT;A8"LA&/D=E&.PP#C''2I5T;35S_`*#;L2<DN@8D_4U>HHN(KV=C
M;6$/E6L*1+G)VJ!GZ^M6***!A1110`4450NM<TJR<1W&HVL<A;:(S*N]F]`N
M<D^PII-["+]%48M1>Z*BQTS5+O<,AXK*14/;B1@$//'7U]#5V/3?%%SCR=`C
MM_7[??(F/^_0E_SZ5:HS>R$YI"T5=@\'Z_*Q-UK&GP)V2WLV=OKO9P/PV_C6
MA'X'A`Q-K.IR@C#+F%`?H5C!'YUJL+-D^T1A50N]:TNP;9=ZC:0/G&R290Q/
MH!G)/M77I\/_``V/^/BSEO<D$B]NI9U/_`'8J!Z@#![UMV&DZ;I:;-/T^TM%
MQMVV\*QC'IP!5K"=V2ZOD>;)J1GV_8]-U6Z#=&AT^78?7#E0I].M78M-\471
M(BT!+;'0W]]&F?\`OUYO^?2O2**U6%IK<EU&<)!X0\0ROFZU73;:/'*06KRM
M^#LZ@=OX3GV[:,?@B/RP)]9U*0D?/M$2`^N,)D#\<CUKJJ*T5*"Z"YF<NGP_
M\.G)N;:XO">HN[N653_P!FVCTX'-;6GZ+I6DJ%TW3+*S`!4"W@6/@G)'R@=^
M:O45:26Q(4444P"O+_BE_P`C%X>_Z]+W_P!#MJ]0KR_XI_\`(Q>'?^O6]_\`
M0[:L,3_"D;4/XB.&M_\`72_[U9NH?\?35I0?Z^7_`'JS=1_X^C7B1W/9*)^\
M*;'T;_>-//44R/\`C_WC6K&B=/\`5_C4#_ZW_@-3)_JS]:B?_6CZ4(1['111
M6AY84444`%%%%`'&#O\`[S?S-.IH[_[S?S-.KE>YU1V$I#TIU--("(I\VY3M
M;U]:GBN`6$4@V.?NYZ-]#_2H^]2;5>,JRAE/4&EML.X^2$...#4*IY;<$TMO
M(PN9;<DE$`()Y//OWJ20#-"=PNQW$B]*9DH<'I348JW%2/TH$-PR2K-"[13*
M.'0\X]".X]C6M::Z`XBOPD6?NS+]P^Q_NGZG'O62A.:K:E<M:6$LJ*K$=F&1
M5QDUHB)13.XI:\,7XC:YHXE:W%LT2NJ+!*K,BC#=/FR.GKBO</"_AYO$>GRW
ME[K.I(%F,0A@,4:X`4YR$W9Y_O8]J[X4)3.64TA]9UQKNDVL@BFU*U64G"Q"
M4%V/H%')_`5V4/P^\,1$&;3C>G&#]OGDN@?PD9A[XQC/-;MEIUEIL(AL;.WM
M8@``D$2HN!P.`*W6$[LAU?(\S34);C_CRTC5KL$9#1V3HA],.X53^!^N*O1:
M5XHNF7RM#@M5/)-]?*I'..D0D!/?KC'<'BO1Z*T6&IK<GVC.*A\(ZTXW3:II
M\1S]Q+1Y/_'C(O\`*I1X#,DA-SX@U)H_^>4*Q1J?QV%OR8=*["BM%1@N@N9]
MSF(OA_X:5%%Q8/?$8)^WW$EP&/\`NNQ7WP`![5N6&EZ?I41BT^PM;.,@#9;P
MK&..G``]3^=6Z*M)+8D****8!1110`4444`%%%%`!1110`4444`%%%%`!7E_
MQ3_Y&+P[_P!>M[_Z%;UZA7E_Q3_Y&+P[_P!>M[_Z%;UAB?X4C;#_`,6)PT/%
MQ+]:S]2_X^:T(?\`CYE^M9^I?\?(^E>)'<]DH'M3(^LG^\:>>U,CZR?[QK5C
91.GW#]:A?_6CZ5,GW3]:A?\`UB_2A"/_V<]D
`








#End
