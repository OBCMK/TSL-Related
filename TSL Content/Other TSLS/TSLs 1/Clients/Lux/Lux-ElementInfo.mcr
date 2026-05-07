#Version 8
#BeginDescription
/// Version 2.7   14.10.2009   th@hsbCAD.de
/// bugfix Toleranz


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 7
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL fügt zusätzliche Text-Informationen einem Element hinzu und erzeugt optional eine Kopie
/// aller Platten der Zone -1 in die Zone 5

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// <History Lang=de>
/// Version 2.7   14.10.2009   th@hsbCAD.de
/// bugfix Toleranz
/// Version 2.6   17.07.2009   th@hsbCAD.de
/// neue Eigenschaft um für bestimmte Wandtypen eine Querschnitssänderung der Balken zu erzwingen
/// Version 2.5   03.07.2009   th@hsbCAD.de
/// bugfix kurze Nagelreihen
/// Version 2.4   02.07.2009   th@hsbCAD.de
/// es werden beim Einfügen oder Aktualisieren des TSL's Nagelreihen in Zone 1 erzeugt. Ein aktualisieren der Nagelreihen
/// ist auch über das Kontextmenü möglich
/// Version 2.3   02.07.2009   th@hsbCAD.de
/// Balkenquerschnitt wird in Abhängigkeit einer vorhandenen doppelten Beplankung angepaßt
/// Version 2.2   07.05.2009   th@hsbCAD.de
/// Doppelte Beplankung nun in Zone 0, Unterlayer 'J'
/// um unerwünschte Nagelbilder im Layout zu vermeiden muß die Sichtbarkeit des Layer AutoInfo in Zone 0
/// deaktiviert werden.
/// Version 2.1   27.03.2009   AL
/// Doppelte Beplankung in Zone 0 
/// Datenexport Zeitvorgabe
/// Version 2.0   20.03.2009   th@hsbCAD.de
/// Doppelte Beplankung ergänzt
/// Version 1.03   15.04.2004   AL
///    Info-Symbohl ist jetzt im A-Fenster sichtbar - Lage geä.
/// Version 1.02   01.04.2004   th@hsb-systems.de
///    editieren von Wanddaten über neues TSL "Lux-ElementInfo" (Rahmenstärke,  Leitungen etc.) möglich
///    Darstellung im Layout über automatisch eingefügtes TSL "Lux-Stammdaten"
/// Version 1.01   26.03.2004   th@hsb-systems.de
///    Anzeige nur als "i" in Elementansicht
/// Version 1.0   24.03.2004   th@hsb-systems.de
///    fügt zusätzliche Informationen einem Element hinzu  // adds extra info to an element

// basics and props
	U(1,"mm");
	double dEps = U(.01);
	setExecutionLoops(2);
	String sAllDesc[] = {"Dichtband","Sanitär","Schweißbahn","Info 1","Info 2", "Info 3"};
	//String sAllLayers[] = {T("Tools"), T("Info"), T("Element info"), T("General Items"), T("Always visible")};
	String sTxtAllignment[] = {T("Screen"), T("Element")};
	String sArNY[] = {T("|No|"), T("|Yes|")};	
	PropString sCopyZone(9,sArNY,"beidseitig beplankt");
	PropString sWallCodes(8,"F","Wandcodes (mehrere mit ';' trennen)");

	
	PropString s0(2,"",sAllDesc[0]);
	PropString s1(3,"",sAllDesc[1]);
	PropString s2(4,"",sAllDesc[2]);
	PropString s3(5,"",sAllDesc[3]);
	PropString s4(6,"",sAllDesc[4]);
	PropString s5(7,"",sAllDesc[5]);
	
	String sAllStr[] = {s0,s1,s2,s3,s4,s5};
	
	PropInt nColor (0,251,T("Color"));
	
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
	//PropString sLayer(8,sAllLayers,"Layer",2);
	PropString sDisplayDir(1,sTxtAllignment,"Display",0);	
	
// on insert
	if(_bOnInsert) {
		_Element.append(getElement(T("Select Element")));
		
		showDialog();
		_Pt0 = _Element[0].coordSys().ptOrg() + _Element[0].coordSys().vecZ() * U(200);
		
		
	// check if this script is already attached to the element
		TslInst tslList[] = _Element[0].tslInstAttached();
		int bOk = true;
		String sScriptName, sInstName;
		sScriptName = scriptName();
		sScriptName.makeUpper();
		for (int t = 0; t < tslList.length(); t++)
		{
			sInstName = tslList[t].scriptName();
			sInstName.makeUpper();
			if (sInstName == sScriptName)
			bOk = false;
		}// next t
			
		if (!bOk)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("An instance of this tsl is already attached to this element.") + "\n" + 
			T("Tsl will be deleted.") + "\n" +
			"*****************************************************************");
			eraseInstance();
			return;
		}		
	}
	// end on insert
	

// use the elToUse element reference further on
	Element el = _Element[0];
	CoordSys cs = el.coordSys();
	Point3d p0 = cs.ptOrg();
	Vector3d vx,vy,vz;
	vx = cs.vecX();
	vy = cs.vecY();
	vz = cs.vecZ();
	_Pt0.vis(1);

// modify beams only if element code is in list
	String sToken = sWallCodes;
	int bModifyBeams;
	if (sToken.find(el.code(),0)>-1)
		bModifyBeams=true;

// add triggers		
	String sTrigger[] ={T("|update Nailings|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
		
// check trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
			
	}


// Display	
	Display dpElement(nColor);	
	dpElement.dimStyle(sDimStyle);
	dpElement.elemZone(el,0,'I');
	
// ints and doubles	
	double dFrameWidth = _Element[0].zone(0).dH();
	int bCopyZone = sArNY.find(sCopyZone,0);
	
	Vector3d vxDp = _XW;
	Vector3d vyDp = _YW;
	int nDisplayDir = _kDevice;
	if ( sTxtAllignment[0] == sDisplayDir) {
		nDisplayDir = _kDeviceX;
	}
	else{
		vxDp = vx;
		vyDp = -vz;
		dpElement.addViewDirection(vz);
	}
	
// assigning	
	assignToElementGroup(el,TRUE,0,'E');
	//if (sLayer == sAllLayers[0]) 	assignToElementGroup(el,TRUE,0,'T');
	//else if (sLayer == sAllLayers[1]) 	assignToElementGroup(el,TRUE,0,'I');
	//else if (sLayer == sAllLayers[2]) 	assignToElementGroup(el,TRUE,0,'J');
	//else if (sLayer == sAllLayers[3]) 	assignToElementGroup(el,TRUE,0,'Z');
	//else if (sLayer == sAllLayers[4]) 	assignToElementGroup(el,TRUE,0,'E');
	
	
// draw
	dpElement.draw("i",_Pt0,vx, vy,0,0);
	double dH = dpElement.textHeightForStyle("i",sDimStyle);
	PLine plCircle(vz);
	plCircle.addVertex(_Pt0 - dH*(vx+ vy),1);
	plCircle.addVertex(_Pt0 + dH*(vx+ vy),1);
	plCircle.addVertex(_Pt0 - dH*(vx+ vy),1);
	plCircle.close();
	dpElement.draw(plCircle);

	
// copy sheets of zone -1 on creation or insert if sheets exist	
	if (bCopyZone)
	{
		if (_bOnDbCreated || _bOnElementConstructed || _kNameLastChangedProp == "beidseitig beplankt")
		{
			Sheet sh[] = el.sheet(-1);
			for (int s=0;s<sh.length();s++)
			{
				Sheet sh0 = sh[s].dbCopy();	
				sh0.transformBy(vz*dFrameWidth);
				sh0.assignToElementGroup(el,true,0,'J');
			}			
		}
		
		dFrameWidth -= el.zone(-1).dH();
		double dOrgFrameWidth = el.dBeamWidth();
		
		// modify section of all beams aligned with vz
		if(bModifyBeams)
		{
			Beam bm[] = el.beam();
			for (int b=0;b<bm.length();b++)
				if (abs(bm[b].dD(vz)-dOrgFrameWidth )<dEps)
				{
					bm[b].setD(vz, dFrameWidth);
					bm[b].transformBy(-vz*.5*(dOrgFrameWidth-dFrameWidth));
				}
		}
	}
	else
	{
		Sheet sh[] = el.sheet(0);	
		for (int s=0;s<sh.length();s++)
			sh[s].dbErase();

		if(bModifyBeams)
		{		
			Beam bm[] = el.beam();	
			for (int b=0;b<bm.length();b++)
				if (abs(bm[b].dD(vz)-el.dBeamWidth())>dEps)
				{
					bm[b].transformBy(vz*.5*(el.dBeamWidth()-bm[b].dD(vz)));
					bm[b].setD(vz, el.dBeamWidth());
				}				
		}	
	}
	

if(0)
{
	int nToolIndex = 10;
		Beam bm[] = el.beam();
		Sheet sh1[] = el.sheet(1);	
		// remove all nailing lines of nZone with color nColorIndex
		NailLine nlOld[] = el.nailLine(1);
		for (int n=0; n<nlOld.length(); n++)
		{
			NailLine nl = nlOld[n];
			int nCol = nl.color();
			if (nl.color()==nToolIndex || nCol == 256)
				nl.dbErase();
		}	

		for (int s=0;s<sh1.length();s++)
		{

			for (int b=0;b<bm.length();b++)
			{
				PlaneProfile ppBm = bm[b].realBody().extractContactFaceInPlane(Plane(el.ptOrg(),vz),el.zone(-1).dH()+dEps);	
				ppBm.shrink(U(15));	
				ppBm.vis(7);
				// shrink in length 10mm extra
				LineSeg ls = ppBm.extentInDir(bm[b].vecX());
				double dL = abs(bm[b].vecX().dotProduct(ls.ptStart()-ls.ptEnd()));
				if (dL<=U(10))
					continue;
				CoordSys cs;
				cs.setToAlignCoordSys(bm[b].ptCenSolid(),bm[b].vecX(),bm[b].vecY(),bm[b].vecZ(),bm[b].ptCenSolid(),bm[b].vecX()*(dL-U(10))/dL,bm[b].vecY(),bm[b].vecZ());	
				ppBm.transformBy(cs);
				//ppBm.vis(b);	
				PlaneProfile ppSh = sh1[s].profShape();	
				ppSh.shrink(U(14));
				ppBm.intersectWith(ppSh);
				//ppSh.vis(s);
				
				Vector3d vyBm = vz.crossProduct(bm[b].vecX());
				ls =ppBm.extentInDir(bm[b].vecX());
				Line lnMid(ls.ptMid(),bm[b].vecX());
				Point3d pt1,pt2;
				pt1 = lnMid.closestPointTo(ls.ptStart());
				pt2 = lnMid.closestPointTo(ls.ptEnd());
				//redefine
				ls = LineSeg(pt1,pt2);
				ls.vis(4);
				

			}
		}		
}



// create nailings
	int nToolIndex = 10;
	if(_bOnDebug ||_bOnDbCreated || _bOnElementConstructed || _kNameLastChangedProp == "beidseitig beplankt" ||
		(_bOnRecalc && _kExecuteKey==sTrigger[0]))
	{
		Beam bm[] = el.beam();
		Sheet sh1[] = el.sheet(1);
		
		// remove all nailing lines of nZone with color nColorIndex
		NailLine nlOld[] = el.nailLine(1);
		for (int n=0; n<nlOld.length(); n++)
		{
			NailLine nl = nlOld[n];
			int nCol = nl.color();
			if (nl.color()==nToolIndex || nCol == 256)
				nl.dbErase();
		}	

		for (int s=0;s<sh1.length();s++)
		{
			for (int b=0;b<bm.length();b++)
			{
				PlaneProfile ppBm = bm[b].realBody().extractContactFaceInPlane(Plane(el.ptOrg(),vz),el.zone(-1).dH()+dEps);	
				ppBm.shrink(U(15));	
				// shrink in length 10mm extra
				LineSeg ls = ppBm.extentInDir(bm[b].vecX());
				double dL = abs(bm[b].vecX().dotProduct(ls.ptStart()-ls.ptEnd()));
				if (dL<=U(10))
					continue;
				CoordSys cs;
				cs.setToAlignCoordSys(bm[b].ptCenSolid(),bm[b].vecX(),bm[b].vecY(),bm[b].vecZ(),bm[b].ptCenSolid(),bm[b].vecX()*(dL-U(10))/dL,bm[b].vecY(),bm[b].vecZ());	
				ppBm.transformBy(cs);
				//ppBm.vis(b);	
				PlaneProfile ppSh = sh1[s].profShape();	
				ppSh.shrink(U(14));
				ppBm.intersectWith(ppSh);
				//ppSh.vis(s);
				
				Vector3d vyBm = vz.crossProduct(bm[b].vecX());
				ls =ppBm.extentInDir(bm[b].vecX());
				Line lnMid(ls.ptMid(),bm[b].vecX());
				Point3d pt1,pt2;
				pt1 = lnMid.closestPointTo(ls.ptStart());
				pt2 = lnMid.closestPointTo(ls.ptEnd());
				//redefine
				ls = LineSeg(pt1,pt2);
				ls.vis(4);
				
				// make ElemNail tool to be used in the construction of a nailing line
				ElemNail enl(1, pt1, pt2, U(140), nToolIndex);
		
				// add the nailing line to the database
				NailLine nl; 
				nl.dbCreate(el, enl);
				nl.setColor(nToolIndex); // set color of Nailing line
			}
		}		
	}


// store data in map
	_Map.setDouble("d0", dFrameWidth);
	_Map.setString("s0", s0);
	_Map.setString("s1", s1);
	_Map.setString("s2", s2);
	_Map.setString("s3", s3);
	_Map.setString("s4", s4);
	_Map.setString("s5", s5);



//Datenexport Zeitvorgabe
	if (el.bIsValid()) 
	{
		assignToElementGroup(el,TRUE,0,'E');
		Map mapItem;
		mapItem.setInt("Quantity",1);
		ElemItem item(0,"Beidseitig beplankt",_Pt0,el.vecX(),mapItem);
		item.setShow(_kNo);
		el.addTool(item);
		exportWithElementDxa(el);
}









#End
#BeginThumbnail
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
5W_Q53#QSJ?\`SPM/^^&_^*I,:/_9
`




#End
