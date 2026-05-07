#Version 7
#BeginDescription
Version 2.4   06.07.2006   th@hsbCAD.de
   - Ausrichtung Maßtexte korrigiert
Version 2.3   01.06.2006   th@hsbCAD.de
   - Fehlertoleranz Zangenbemassung ergänzt
Version 2.2   19.05.2006   th@hsbCAD.de
   - Toleranz zur Bemassung des Firstpunktes ergänzt
Version 2.1   11.05.2006   th@hsbCAD.de
   - Bemassungsausrichtung variabel
   - Kaminbemassung wird aufgelöst
   - Kaminbeschriftung entfernt
Version 2.0   05.05.2006   th@hsbCAD.de
   - Nummerierung Dachlatten erfolgt nur für Bauteile, die im Namen die
     Zeichenkette 'latt' haben, z.B. 'Dachlattung' oder 'Latt'
Version 1.9   06.04.2006   th@hsbCAD.de
   - Vermassungen werden beim Einfügen als Satelliten generiert
   - keine Dynamik mit verbundenem Schnitt, dafür können die
     einzelnen Maßketten editiert werden
   - benötigt TSL 'hsbTslDim' in der Zeichung
Version 1.8   22.02.2006   th@hsbCAD.de
   - Stellbrett Vermaßung ergänzt
   - Pfettenbemassung korrigiert
   - Nullpunkt der horizontalen Zusatzbemassungen ist immer der höchste Firstpunkt
     der gewählten Dachflächen
Version 1.7   17.02.2006   th@hsbCAD.de
   - Kaminvermassung korrigiert
   - Kaminbeschriftung ergänzt
Version 1.6   16.02.2006   th@hsbCAD.de
   - Wechselbemassung nur von senkrechten Wechseln
Version 1.5   16.02.2006   th@hsbCAD.de
   - Kaminbemassung ergänzt
   - es werden Kamine erkannt, welche über hsbKamin erzeugt worden sind
     und im Auswahlsatz des Schnittes sind
Version 1.4   08.02.2006   th@hsbCAD.de
   - Maßlinien für Wechsel, Füllhölzer und Pfetten ergänzt
   - Füllhölzer müssen den Namen 'Füllholz' haben
   - Wechsel müssen den Namen 'Wechsel' oder 'Wechselung' haben
Version 1.3   03.02.2006   th@hsbCAD.de
Version 1.2   03.02.2006   th@hsbCAD.de
   - weitere Maßpunkte ergänzt
   - Lage der Griffe beim Einfügen automatisiert
Version 1.1   02.02.2006   th@hsbCAD.de
   - winkelrechte Maßkette Dachfläche ergänzt
   - Traufpunkt ergänzt
   - Lattennummerierung ergänzt
Version 1.0   13.01.2006   th@hsbCAD.de
   - erzeugt Schnittbemassung am LiveSchnitt











#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
		
	String sArDisplayMode[] = {T("Parallel"),T("Perpendicular"),T("None")};
	PropString sDisplayModeDelta(0,sArDisplayMode,T("Display mode") + " " + T("Delta"));
	PropString sDisplayModeChain(1,sArDisplayMode,T("Display mode") + " " + T("Chain"));	
	PropString sDimStyle(2, _DimStyles, T("Dimstyle"));

	String sArNY[] = {T("No"), T("Yes")};
	PropString sDimChimneyToRidge(3,sArNY,T("Dimension Chimney to Ridge"));	
	int nChimToRidge = sArNY.find(sDimChimneyToRidge);
	
	//PropInt nColor(0, 0, T("Object Color") + " " + T("(only mode '") + T("By Color") + "')");	

		
// on insert
	if (_bOnInsert){
		showDialog();
		_Entity.append(getTslInst(T("Select Section")));
		_Pt0 = getPoint(T("Select reference point"));
		Entity ent = _Entity[0];
		TslInst tsl = (TslInst)ent;
		if(!tsl.bIsValid()){
			eraseInstance();
			return;
		}
	
		// get tsl map
		Map map = tsl.map();
		if (map.hasDouble("SectionLength") && 	(map.hasPoint3d("ptTo")))
		{
			Point3d pt1 = map.getPoint3d("ptTo");
			double dDist=map.getDouble("SectionLength") + U(500);
			_PtG.append( pt1 + _XW * dDist - _YW * U(500));		
		}
		else
			_PtG.append(_Pt0 + _XW * U(10000));


		if (map.hasPoint3d("ptSymbolRoof"))
			_PtG.append(map.getPoint3d("ptSymbolRoof") - (_XW - _YW) * U(500)); 
		else
			_PtG.append(_Pt0 + _YW * U(10000));	
			
		
		// add grip for chimney dim
		_PtG.append(_PtG[_PtG.length()-1] - _YW * U(400));
		
		while (1) {
			PrPoint ssP2("\n" + T("Select additional reference points (optional)"));
			if (ssP2.go()==_kOk)
		      _PtG.append(ssP2.value());
	  		else
	     		break;
		}	
		_Map.setInt("lastPtG", _PtG.length());	
		
		// collect group
		Group gr[] = ent.groups();
		for (int i = 0; i < gr.length(); i++)
			gr[i].addEntity(ent);
		
		return;
	}// end on insert
	
// readonlys
	sDimChimneyToRidge.setReadOnly(TRUE);
	
// declare standards
	TslInst tsl;
	Entity ent;
	if (_Entity.length() <=0){
		eraseInstance();
		return;
	}
	ent = _Entity[0];
	tsl = (TslInst)ent;
	if(!tsl.bIsValid()){
		eraseInstance();
		return;
	}
	CoordSys cs;
	Point3d pt0;
	Vector3d vx,vy,vz;

	vx=_XW;
	vy=_YW;
	vz=_ZW;
	vx.vis(pt0, 1);

// set dependcy
	setDependencyOnEntity(_Entity[0]);
	
// some ints
	int nDispDelta = sArDisplayMode.find(sDisplayModeDelta);
	int nDispChain = sArDisplayMode.find(sDisplayModeChain);

// get tsl map
	Map map = tsl.map();
	
// collect entities
	Entity entSection[0];
	Beam bmSec[0];
	TslInst tslSec[0];
	ERoofPlane erpSec[0];
	for (int i = 0; i < map.length(); i++)
		if (map.hasEntity(i))
		{
			Entity ent = map.getEntity(i);
			entSection.append(ent);
			if (ent.bIsKindOf(ERoofPlane()))
				erpSec.append((ERoofPlane)ent);	
			else if (ent.bIsKindOf(Beam()))
				bmSec.append((Beam)ent);					
			else if (ent.bIsKindOf(TslInst()))
				tslSec.append((TslInst)ent);	
		}

// stop execution if no roofplane selected
	if (erpSec.length() < 1)
	{
		reportNotice("\n\n\n***********************************************************************************" +"\n" +   
							"Fehlende Benutzerauswahl!" + "\n\n" +
							
							"Dieser Befehl benötigt mindestens eine Dachfläche im " + "\n"  +
							"Auswahlsatz des Schnittes. Bitte löschen Sie den " + "\n" +
							"Schnitt und fügen einen neuen Schnitt mit der Auswahl" + "\n" +
							"einer Dachfläche ein." + "\n" +
						 	"***********************************************************************************");
		eraseInstance();
		return;
	}

// some values from map
	double dSectionLength = map.getDouble("SectionLength");
	
// set transformation matrix from map	
	Vector3d vxSec,vySec,vzSec;	
	Point3d ptFrom, ptTo;
	if (map.hasVector3d("vx"))
		vxSec = map.getVector3d("vx");
	if (map.hasVector3d("vy"))
		vySec = map.getVector3d("vy");
	if (map.hasVector3d("vz"))
		vzSec = map.getVector3d("vz");				
	if (map.hasPoint3d("ptFrom"))
		ptFrom  = map.getPoint3d("ptFrom");	

	if (map.hasPoint3d("ptTo"))
		ptTo = map.getPoint3d("ptTo");			
	vxSec.normalize();
	vySec.normalize();
	vzSec.normalize();		


	CoordSys csTrans;
	csTrans.setToAlignCoordSys(ptFrom, vxSec, vySec, vzSec, ptTo, vx, vz, vy); 	


// Display
	Display dp(92);
	dp.dimStyle(sDimStyle);
			

// declare dimpoints
	Point3d ptDimX[0], ptDimY[0];	
	ptDimY.append(_Pt0);
	ptDimX.append(_Pt0);		


// collect valid beams dimpoints	
	PlaneProfile ppTie[0], ppBlocking[0], ppPlate[0], ppWechsel[0], ppChimney[0], ppStellbrett[0], ppKehlriegel[0];
	Beam bmTieBlocking[0], bmTieGlobal[0], bmPlateGlobal[0], bmWechsel[0], bmStellbrett[0], bmKehlriegel[0];
	TslInst tslChim[0];
	

	String sArValidNames[] = {"Fußpfette","Fusspfette", "Mittelpfette", "Firstpfette", "Kehlbalken", "Kehlriegel", "Firstbohle", "Firstzange", "Zange"};
	for (int i = 0; i < tsl.map().length(); i++){
		String sMyName = tsl.map().getString("Name" + i);
		if (sArValidNames.find(tsl.map().getString("Name" + i)) > -1){
			Point3d ptX[0];
			ptX = tsl.map().getPoint3dArray("ptAr" + i)	;
			for (int p = 0; p < ptX.length(); p++)
				ptX[p].vis(p);		
			
			if (tsl.map().getString("Dir" + i) == "X")
				ptDimX.append(tsl.map().getPoint3d("pt" + i));		
			if (tsl.map().getString("Dir" + i) == "Y")
				ptDimY.append(tsl.map().getPoint3d("pt" + i));		
		}
		
		if (map.hasEntity("ent"+i))
		{
			Entity myEnt = map.getEntity("ent"+i);
			if (myEnt.bIsKindOf(Beam()))
			{		
				Beam myBeam = (Beam)myEnt;	
				if (myBeam.type() == _kTieBeam)
				{
					ppTie.append(PlaneProfile(map.getPLine("plOuter" + i)));
					bmTieGlobal.append(myBeam);	
				}
				else if (myBeam.type() == _kMidPlate || myBeam.type() == _kRidge)//|| myBeam.type() == _kTopPlate 
				{
					ppPlate.append(PlaneProfile(map.getPLine("plOuter" + i)));
					bmPlateGlobal.append(myBeam);	
				}
				else if (myBeam.name() == "Füllholz")
				{
					ppBlocking.append(PlaneProfile(map.getPLine("plOuter" + i)));
					bmTieBlocking.append(myBeam);		
				}
				else if (myBeam.name() == "Wechslung" || myBeam.name() == "Wechsel" && myBeam.vecD(_ZW).isParallelTo(_ZW))
				{
					ppWechsel.append(PlaneProfile(map.getPLine("plOuter" + i)));
					bmWechsel.append(myBeam);		
				}
				else if (myBeam.name() == "Stellbrett")
				{
					ppStellbrett.append(PlaneProfile(map.getPLine("plOuter" + i)));
					bmStellbrett.append(myBeam);		
				}
				else if (myBeam.name() == "Kehlriegel")
				{
					ppKehlriegel.append(PlaneProfile(map.getPLine("plOuter" + i)));
					bmKehlriegel.append(myBeam);		
				}
			}	
			if (myEnt.bIsKindOf(TslInst()))
			{	
				TslInst myTsl = (TslInst)myEnt;
				if (myTsl.scriptName() == "hsbKamin")
				{
					ppChimney.append(PlaneProfile(map.getPLine("plOuter" + i)));	
					tslChim.append(myTsl);
				}
			}			
		}// endif ent
	}// next i

				
// declare tsl props
	TslInst tslDim;
	Vector3d vecUcsX = _XW;
	Vector3d vecUcsY = _YW;
	Entity lstEnts[0];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	
	Map mapTsl;


// declare dim properties
	lstPropString.append(sDimStyle);
	lstPropString.append(sArDisplayMode[nDispDelta]);// delta
	lstPropString.append(sArDisplayMode[nDispChain]);// chain
	lstPropInt.append(92);
	
	
	
// collect group data
	Entity entTsl = _ThisInst;
	Group gr[0];
	gr = entTsl.groups();
	for (int i = 0; i < gr.length(); i++)
		mapTsl.setString("gr"+i, gr[i].name());



// dim kehlriegel and it's combinations
	for(int i = 0; i < bmKehlriegel.length(); i++)
	{
		Point3d ptLocWechsel[0];		
		
		LineSeg ls = ppKehlriegel[i].extentInDir(vx);
		Point3d ptKehlriegel[0];
		ptKehlriegel.append(ls.ptStart());
		ptKehlriegel.append(ls.ptEnd());
		if (vy.dotProduct(ptKehlriegel[0] - ptKehlriegel[1]) > 0)
			ptKehlriegel.swap(0,1);
			
		// loop plates
		for(int p = 0; p < bmPlateGlobal.length(); p++)
		{	
			ls = ppPlate[p].extentInDir(vx);
			Point3d ptPlate[0];
			ptPlate.append(ls.ptStart());
			ptPlate.append(ls.ptEnd());
			if (vy.dotProduct(ptPlate[0] - ptPlate[1]) > 0)
				ptPlate.swap(0,1);			

			double dDist1 = vy.dotProduct(ptPlate[1] - ptKehlriegel[0]);
			double dDist2 = vy.dotProduct(ptPlate[0] - ptKehlriegel[1]);
			if ( dDist1 >= 0 && dDist2 <=0)
				ptKehlriegel.append(ptPlate);	
		}
		// loop füllhölzer
		for(int p = 0; p < bmTieBlocking.length(); p++)
		{	
			ls = ppBlocking[p].extentInDir(vx);
			Point3d ptBlocking[0];
			ptBlocking.append(ls.ptStart());
			ptBlocking.append(ls.ptEnd());
			if (vy.dotProduct(ptBlocking[0] - ptBlocking[1]) > 0)
				ptBlocking.swap(0,1);			

			double dDist1 = vy.dotProduct(ptBlocking[1] - ptKehlriegel[0]);
			double dDist2 = vy.dotProduct(ptBlocking[0] - ptKehlriegel[1]);
			if ( dDist1 >= 0 && dDist2 <=0)
				ptKehlriegel.append(ptBlocking);	
		}
		
		
		ptKehlriegel = Line(_Pt0, vy).orderPoints(ptKehlriegel);
		if (ptKehlriegel.length() > 1 && !_Map.hasInt("createDimKehlriegel"+i))
		{
			Point3d ptDimRef = ptKehlriegel[0];
			ptKehlriegel = Line(_Pt0, -vx).orderPoints(ptKehlriegel);
			
			mapTsl.setVector3d("vx",vx );
			for (int p = 0; p < ptKehlriegel.length(); p++)
				mapTsl.setVector3d("v"+p, ptKehlriegel[p] - _PtW);
			lstPoints.setLength(0);
			lstPoints.append(ptDimRef - vy * U(100));
			lstPoints.append(ptKehlriegel);			
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
			_Map.setInt("createDimKehlriegel"+i, FALSE);	
		}
		
		// create wechsel dim
		if (ptLocWechsel.length() > 1 && !_Map.hasInt("createDimWechsel"+i))
		{
			Point3d ptDimRef = ptLocWechsel[0];
			ptLocWechsel= Line(_Pt0, -vx).orderPoints(ptLocWechsel);
			
			mapTsl.setVector3d("vx",vx );
			for (int p = 0; p < ptLocWechsel.length(); p++)
				mapTsl.setVector3d("v"+p, ptLocWechsel[p] - _PtW);
			lstPoints.setLength(0);
			lstPoints.append(ptDimRef - vy * U(200));
			lstPoints.append(ptLocWechsel);			
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
			_Map.setInt("createDimWechsel"+i, FALSE);	
		}			
	}
	




// dim ties and it's combinations
	for(int i = 0; i < bmTieGlobal.length(); i++)
	{
		Point3d ptLocWechsel[0];
		
		
		LineSeg ls = ppTie[i].extentInDir(vx);
		Point3d ptTie[0];
		ptTie.append(ls.ptStart());
		ptTie.append(ls.ptEnd());
		if (vy.dotProduct(ptTie[0] - ptTie[1]) > 0)
			ptTie.swap(0,1);
			
		// loop plates
		for(int p = 0; p < bmPlateGlobal.length(); p++)
		{	
			ls = ppPlate[p].extentInDir(vx);
			Point3d ptPlate[0];
			ptPlate.append(ls.ptStart());
			ptPlate.append(ls.ptEnd());
			if (vy.dotProduct(ptPlate[0] - ptPlate[1]) > 0)
				ptPlate.swap(0,1);			

			double dDist1 = vy.dotProduct(ptPlate[1] - ptTie[0]);
			double dDist2 = vy.dotProduct(ptPlate[0] - ptTie[1]);
			if ( dDist1 >= 0 && dDist2 <=0)
				ptTie.append(ptPlate);	
		}
		// loop füllhölzer
		for(int p = 0; p < bmTieBlocking.length(); p++)
		{	
			ls = ppBlocking[p].extentInDir(vx);
			Point3d ptBlocking[0];
			ptBlocking.append(ls.ptStart());
			ptBlocking.append(ls.ptEnd());
			if (vy.dotProduct(ptBlocking[0] - ptBlocking[1]) > 0)
				ptBlocking.swap(0,1);			

			double dDist1 = vy.dotProduct(ptBlocking[1] - ptTie[0]);
			double dDist2 = vy.dotProduct(ptBlocking[0] - ptTie[1]);
			if ( dDist1 >= 0 && dDist2 <=0)
				ptTie.append(ptBlocking);	
		}

		// loop wechsel
		for(int p = 0; p < bmWechsel.length(); p++)
		{	
			ls = ppWechsel[p].extentInDir(vx);
			Point3d ptWechsel[0];
			ptWechsel.append(ls.ptStart());
			ptWechsel.append(ls.ptEnd());
			if (vy.dotProduct(ptWechsel[0] - ptWechsel[1]) > 0)
				ptWechsel.swap(0,1);			

			double dDist1 = vy.dotProduct(ptWechsel[1] - ptTie[0]);
			double dDist2 = vy.dotProduct(ptWechsel[0] - ptTie[1]);
			if ( dDist1 >= 0 && dDist2 <=0)
				ptLocWechsel.append(ptWechsel);	
		}
		


		ptTie= Line(_Pt0, vy).orderPoints(ptTie);
		if (ptTie.length() > 1 && !_Map.hasInt("createDimTie"+i))
		{
			Point3d ptDimRef = ptTie[0];
			ptTie= Line(_Pt0, -vx).orderPoints(ptTie);
			
			mapTsl.setVector3d("vx",vx );
			for (int p = 0; p < ptTie.length(); p++)
				mapTsl.setVector3d("v"+p, ptTie[p] - _PtW);
			lstPoints.setLength(0);
			lstPoints.append(ptDimRef - vy * U(100));
			lstPoints.append(ptTie);			
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
			_Map.setInt("createDimTie"+i, FALSE);	
		}
		
		// create wechsel dim
		if (ptLocWechsel.length() > 1 && !_Map.hasInt("createDimWechsel"+i))
		{
			Point3d ptDimRef = ptLocWechsel[0];
			ptLocWechsel= Line(_Pt0, -vx).orderPoints(ptLocWechsel);
			
			mapTsl.setVector3d("vx",vx );
			for (int p = 0; p < ptLocWechsel.length(); p++)
				mapTsl.setVector3d("v"+p, ptLocWechsel[p] - _PtW);
			lstPoints.setLength(0);
			lstPoints.append(ptDimRef - vy * U(200));
			lstPoints.append(ptLocWechsel);			
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
			_Map.setInt("createDimWechsel"+i, FALSE);	
		}		
	}// next i

		
// collect lath data of each roof
	Point3d ptAllRidge[0];
	for (int i = 0; i < erpSec.length(); i++)
	{
		CoordSys csErp = erpSec[i].coordSys();
		Vector3d vxErp, vyErp, vzErp;
		vxErp = csErp.vecX();
		vyErp = csErp.vecY();
		vzErp = csErp.vecZ();				
		Point3d ptOrgErp = csErp.ptOrg();
		Plane pnErp(ptOrgErp, vzErp);
	
		// projected vector
		Vector3d vyN = vyErp.crossProduct(_ZW).crossProduct(_ZW);
		vyN.normalize();
		vyN.vis(_Pt0,3);
	
		// get traufpunkt
		Point3d ptErp[] = erpSec[i].plEnvelope().vertexPoints(TRUE);
		ptErp= Line(ptOrgErp ,vyErp).orderPoints(ptErp);
		Point3d ptRefErp, ptRidgeErp, ptDim[0],ptChim[0];
		if (ptErp.length() > 0)
		{
			ptRefErp = ptErp[0];		
			ptRidgeErp = ptErp[ptErp.length()-1];	
			ptAllRidge.append(ptRidgeErp);
		}
		ptRefErp.transformBy(csTrans);
		ptRidgeErp.transformBy(csTrans);
		
		// add traufpunkt to XY dimpoints if within section range
		double dPtRange[2];
		dPtRange[0] = vx.dotProduct(ptRefErp - ptTo);
		if (dPtRange[0] >= 0 && dPtRange[0] < dSectionLength)
		{
			ptDimX.append(ptRefErp);
			ptDimY.append(ptRefErp);	
			ptDim.append(ptRefErp);	// declare dimpoints of roof
		}

		// add firstpunkt to XY dimpoints if within section range
		dPtRange[1] = vx.dotProduct(ptRidgeErp - ptTo);
		if (dPtRange[1] >= 0 && dPtRange[1] <= dSectionLength + U(1))
		{
			ptDimX.append(ptRidgeErp );
			ptDimY.append(ptRidgeErp );	
		}		
		

		

	
		// compare section beams data with beams of roofplane
		Beam bmLath[0], bmPlate[0], bmRafter[0], bmTie[0];
		Beam bmErp[0];
		ToolEnt tent = erpSec[i];
		bmErp = tent.beam();
		
		
		// append also laths which are oriented with roofplane
		for (int b = 0; b < bmSec.length(); b++)
		{
			if (bmSec[b].type() == _kLath && 
				bmSec[b].vecD(vyErp).isParallelTo(vyErp) && 
				bmSec[b].vecD(vzErp).isParallelTo(vzErp) &&
				bmErp.find(bmSec[b]) < 0)
			bmErp.append(bmSec[b]);//bmSec[b].ptCen().vis(2);//
		}
		
		
		for (int b = 0; b < bmSec.length(); b++)
		{
			// collect beams
			if (bmErp.find(bmSec[b]) > -1)
			{
				// collect lath's
				if (bmSec[b].vecD(vzErp).isParallelTo(vzErp) && bmSec[b].name().find("latt",0)>-1)
					bmLath.append(bmSec[b]);
				// collect plates
				else if (bmSec[b].vecD(_ZW).isParallelTo(_ZW))	
					bmPlate.append(bmSec[b]);	
				// collect rafters			
				if (bmSec[b].type() == _kRafter)	
					bmRafter.append(bmSec[b]);					
			}
			if (bmSec[b].type() == _kTieBeam)	
				bmTie.append(bmSec[b]);	

		}	
		bmLath = (-vyErp).filterBeamsPerpendicularSort(bmLath);

		// calc distance outside lath to erp
		double dDistOutsideLath;
		if (bmLath.length() > 0)
			dDistOutsideLath	= vzErp.dotProduct(bmLath[0].ptCen() - ptOrgErp) + 0.5 * bmLath[0].dD(vzErp);
		
		

//CHIMNEY
		// collect tsl entities to be dimensioned	
		pnErp.transformBy(csTrans);
		for (int c = 0; c < tslChim.length(); c++)
		{
			// get extremepoints of projection and calc if in range
			LineSeg lsC = ppChimney[c].extentInDir(_XW);
			lsC.ptStart().vis(3);
			lsC.ptEnd().vis(4);			
			dPtRange[0] = vx.dotProduct(lsC.ptStart() - ptTo);
			dPtRange[1] = vx.dotProduct(lsC.ptEnd() - ptTo);	
				
			// check if chimney is in section			
			if (((dPtRange[0] >= 0 && dPtRange[0] < dSectionLength) ||
				 (dPtRange[1] >= 0 && dPtRange[1] < dSectionLength)) && 
				 ptDim.length() > 0)
			{
				// get chimney properties from map
				int bChimHasHead;
				Vector3d vxChim, vyChim;
				Map mapChim = tslChim[c].map();							
				bChimHasHead = mapChim.getInt("hasHead");	
				vxChim = mapChim.getVector3d("vx");	
				vyChim = mapChim.getVector3d("vy");	
				vxChim.transformBy(csTrans);
				vyChim.transformBy(csTrans);
				
				// format values
				String sChimDim[6];
				sChimDim[0].formatUnit(mapChim.getDouble("width")/10, 2, 0);
				sChimDim[1].formatUnit(mapChim.getDouble("depth")/10 , 2, 0);
				sChimDim[2].formatUnit(mapChim.getDouble("headHeight") /10 , 2, 0);						
				sChimDim[3].formatUnit(mapChim.getDouble("widthHead")/10, 2, 0);
				sChimDim[4].formatUnit(mapChim.getDouble("depthHead")/10 , 2, 0);
				sChimDim[5].formatUnit(mapChim.getDouble("totalHeight") /10, 2, 0);
		
				// swap values if direction is swapped
				if (vyChim.isParallelTo(_XW))
				{
					sChimDim.swap(0,1);
					sChimDim.swap(3,4);				
				}
				
				// draw chimney dimension with total height
				Point3d ptChimTxt = lsC.ptStart() + _XW * 0.5 * _XW.dotProduct(lsC.ptEnd() - lsC.ptStart()) + _YW * U(200);
				//dp.draw(sChimDim[0] + "x" + sChimDim[1],ptChimTxt , _YW, -_XW, 0,1.5);						
				//dp.draw(sChimDim[2],ptChimTxt , _YW, -_XW, 0,-1.5);					
				
				// draw headinfo if chimney has a head
				if (bChimHasHead)
				{
					ptChimTxt = lsC.ptEnd() - _XW * 0.5 * _XW.dotProduct(lsC.ptEnd() - lsC.ptStart()) - _YW * U(200);	
				//	dp.draw(sChimDim[3] + "x" + sChimDim[4],ptChimTxt , _YW, -_XW, 0,1.5);						
				//	dp.draw(sChimDim[5],ptChimTxt , _YW, -_XW, 0,-1.5);				
				}
				
				// append chimney/surface dimpoints
				ptChim.append(Line(lsC.ptStart(), _YW).intersect(pnErp,dDistOutsideLath));				
				ptChim.append(Line(lsC.ptEnd(), _YW).intersect(pnErp,dDistOutsideLath));	
				
				// upper dimpoint at ridge
				if (nChimToRidge)
					ptChim.append(ptRidgeErp);	

			}	// end if in section		
		}// next c CHIMNEY
//______________________________Chimney end___________________________________________________________________		
	
				
//PLATES
		// collect dimpoints on plates
		for (int b = 0; b < bmPlate.length(); b++)
		{
			//Line ln(bmPlate[b].ptCen() + vyN * 0.5 * bmPlate[b].dD(vyN) + _ZW * 0.5 * bmPlate[b].dD(_ZW), bmPlate[b].vecX());
			Line ln(bmPlate[b].ptCen()+ vyN * 0.5 * bmPlate[b].dD(vyN)+ _ZW * 0.5 * bmPlate[b].dD(_ZW), bmPlate[b].vecX());
			Point3d ptAuxW = ln.intersect(Plane(ptFrom, vySec),0);
			Point3d ptAuxL = Line(ptAuxW, _ZW).intersect(Plane(ptOrgErp, vzErp),0);
			ptAuxW.transformBy(csTrans);
			ptAuxL.transformBy(csTrans);
			ptDim.append(ptAuxW);	
			ptDim.append(ptAuxL);
		}

// RAFTERS
		// collect dimpoints on rafters
		for (int b = 0; b < bmRafter.length(); b++)
		{
			Point3d ptAux[] = bmRafter[b].realBody().extremeVertices(vyErp);
			for (int a = 0; a < ptAux.length(); a++)
			{
				ptAux[a].transformBy(csTrans);
				ptDim.append(ptAux[a]);
			}
			// collect marking dimpoints of ties on rafters
			for (int t = 0; t < bmTie.length(); t++)
			{
				//reportNotice("\nok:" + t + "/" + b + "  " + bmTie[t].posnum() + " rafter " + bmRafter[b].posnum());
				Line ln(bmTie[t].ptCen() - bmTie[t].vecD(_ZW) * 0.5 * bmTie[t].dD(_ZW), bmTie[t].vecX());
				Plane pn(bmRafter[b].ptCen(), vzErp);
				if (!bmTie[t].vecX().isPerpendicularTo(bmRafter[b].vecX()))
				{
					Point3d ptAux1 = ln.intersect(pn,-0.5 * bmRafter[b].dD(vzErp));
					ptAux1.vis(5);
					ptAux1.transformBy(csTrans);
					ptAux1.vis(5);
					ptDim.append(ptAux1);
				}
			}// next t
		}	// next b
		
	
				
		// transform coordsys
		vxErp.transformBy(csTrans);
		vyErp.transformBy(csTrans);
		vzErp.transformBy(csTrans);
		
		
// STELLBRETT
		Point3d ptDimStell[0];
		ptDimStell.append(ptRefErp);
		for (int p = 0; p < ppStellbrett.length(); p++)
		{
			LineSeg lsStell = ppStellbrett[p].extentInDir(vyErp);
			ptDimStell.append(lsStell.ptStart());
			ptDimStell.append(lsStell.ptEnd());
		}
		//draw dim
		if (ptDimStell.length() > 1)
		{			
			// create dimStell
			if (!_Map.hasInt("createDimStell"))
			{
				mapTsl.setVector3d("vx",vy );
				for (int p = 0; p < ptDimStell.length(); p++)
					mapTsl.setVector3d("v"+p, ptDimStell[p] - _PtW);
				lstPoints.setLength(0);
				lstPoints.append(_PtG[2]);
				lstPoints.append(ptDimStell);			
				tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
					lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
				_Map.setInt("createDimStell", FALSE);	
			}				
		}
			
			
							
			
		// declare dim 
		//DimLine dlErp(_PtG[1], vyErp, vzErp);	
		//Dim dimErp(dlErp,  ptDim, "<>",  "<>",nDispDelta, nDispChain);		
		
		//number lath's
		int bAddBotLathToChim = TRUE;
		int bAddTopLathToChim = TRUE;
		for (int b = 0; b < bmLath.length(); b++){
			Point3d ptLath = bmLath[b].ptCen();
			ptLath.transformBy(csTrans);
			
			// add chimney dim of first lath after chimney
			if (ptChim.length() > 1)
			{
				// bot
				Point3d ptChimLath = ptLath - vyErp * 0.5 * bmLath[b].dD(vyErp);
				if (vyErp.dotProduct(ptChim[0] - ptChimLath) > 0 && bAddBotLathToChim )
				{
					ptChim.append(ptChimLath );
					bAddBotLathToChim = FALSE;
				}
				// top
				ptChimLath = ptLath + vyErp * 0.5 * bmLath[b].dD(vyErp);
				if (vyErp.dotProduct(ptChimLath - ptChim[1]) < 0 && bAddTopLathToChim && !nChimToRidge && b > 0)
				{
					ptChimLath = bmLath[b-1].ptCen();
					ptChimLath.transformBy(csTrans);
					ptChimLath.transformBy(vyErp * 0.5 * bmLath[b-1].dD(vyErp));					
					ptChim.append(ptChimLath );
					bAddTopLathToChim = FALSE;
				}	
				
				// order dim points
				ptChim= Line(ptChim[0], vyErp).orderPoints(ptChim);			
			}
			// draw lath number
			ptLath = ptLath - _ZW * _ZW.dotProduct(ptLath - _Pt0) + vzErp * (U(40) + dp.textHeightForStyle("O", sDimStyle));
			dp.draw(b+1, ptLath, _XW, _YW, 0,0);		
		}
		
		// create dimStell
		if (_bOnDbCreated)//!_Map.hasInt("createDimErp"))
		{
			mapTsl.setVector3d("vx",vyErp );
			for (int p = 0; p < ptDim.length(); p++)
				mapTsl.setVector3d("v"+p, ptDim[p] - _PtW);
			lstPoints.setLength(0);
			lstPoints.append(_PtG[2]);
			lstPoints.append(ptDim);			
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
			//_Map.setInt("createDimErp", FALSE);	
		}	 
		//dimErp.setReadDirection(_YW);		
		//dimErp.setDeltaOnTop(false);	
		//dp.draw(dimErp);
		
		//Chimney Dim
		if (ptChim.length() > 1 && _bOnDbCreated){
			mapTsl.setVector3d("vx",vyErp );
			for (int p = 0; p < ptChim.length(); p++)
				mapTsl.setVector3d("v"+p, ptChim[p] - _PtW);
			lstPoints.setLength(0);
			lstPoints.append(_PtG[2]);
			lstPoints.append(ptChim);			
			tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
				lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);

			
			/*			
			DimLine dlChim(_PtG[2], vyErp, vzErp);	
			Dim dimChim(dlChim,  ptChim, "<>",  "<>",nDispDelta, nDispChain);	
			dimChim.setReadDirection(_YW);		
			dimChim.setDeltaOnTop(TRUE);				
			dp.draw(dimChim);*/
		}
		
	}// next i erpSec_______________________________________________________________________end roofs

for (int p = 0; p < ptDimY.length(); p++)
	ptDimY[p].vis(p);

// create dimlines
	// create dimX
	if (_bOnDbCreated)//!_Map.hasInt("createDimX")
	{
		mapTsl.setVector3d("vx",vx );	
		lstPoints.setLength(0);
		lstPoints.append(_PtG[0]);
		lstPoints.append(ptDimX);			
		tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
	}

	
	// create dimY
	if (_bOnDbCreated)//!_Map.hasInt("createDimY"))
	{	
		mapTsl.setVector3d("vx",vy );
		for (int p = 0; p < ptDimY.length(); p++)
			mapTsl.setVector3d("v"+p, ptDimY[p] - _PtW);
		lstPoints.setLength(0);
		lstPoints.append(_PtG[0]);
		lstPoints.append(ptDimY);			
		tsl.dbCreate("hsbTslDim", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstPropDouble,lstPropString, _kModelSpace, mapTsl);
		//_Map.setInt("createDimY", FALSE);	
	}	


	_PtG.setLength(0);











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
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"A>,DX%``1@X/:@!*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`=C;UZ^G^?\_RH`0G)R:`%^\/<?RH`;0`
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
M#IFJ10#KZ4`.(4'&XGZ#_P"O2NQ:C*8PH`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`<0@_B/Y?_7I:BU&TQA0`XA`?O'\O_KTM1:C:8PH`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
MH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`
M"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
M*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`
GH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`/_9
`











#End
