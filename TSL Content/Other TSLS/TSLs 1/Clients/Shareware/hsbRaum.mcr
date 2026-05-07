#Version 8
#BeginDescription
/// Version 4.2   th@hsbCAD.de   11.08.2010
/// Raumerkennung erfolgt über die Vereinigung der hsbKontur und ACA Kontur2





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 4
#MinorVersion 2
#KeyWords 
#BeginContents
/// <insert=de>
/// The tsl can be inserted as a tsl split loaction or as an individual split location
/// - tsl split location
///      * make sure you have a valid catalog entry with the properties set
///      * use the catalog name as execute key to execute with the correspondent properties
///      * in order not to exceed potential limited dimensions use a negative gap which corresponds to the width being set
/// - individual split
///      * enter the desired properties
///      * potential limited dimensions might be exceeded and have to be validated by the user
/// in both cases the tsl will be inserted as a wall based split location if no panels can be found. If panels
/// are found it clones itself into a sip dependent tool
/// </insert>


/// History
/// Version 4.2   th@hsbCAD.de   11.08.2010
/// Raumerkennung erfolgt über die Vereinigung der hsbKontur und ACA Kontur2
/// Version 4.1   th@hsbCAD.de   06.08.2010
/// Volumenkörper können als relevante Kontaktkörper hinzugefügt und entfernt werden. Die Berechnung der
/// Flächen erfolgt analog zu Solitärwänden, jedoch ohne eine Element bezogene Auswertung. Die Schraffur
/// in der Planansicht erhält eine andere Farbe.
/// Version 4.0   th@hsbCAD.de   06.08.2010
/// Vertikale Dachflächen können manuell ergänzt werden um Gaubenseitenwände zu simulieren. Diese Flächen werden den Dachflächen
/// zugeordnet
/// Version 3.9   th@hsbCAD.de   05.08.2010
/// bugfix Wandflächen durchlaufender Brüstungswände
/// Version 3.8   th@hsbCAD.de   05.08.2010
/// Die in Version 3.6 eingeführte Berechnung aus dem Schattenprofil des
/// Wandkörpers stellt bei ungenauer Verschneidung der Wände
/// u.U. keine ausreichenden Konturen zur Verfügung. In einem solchen Fall
/// wird nun ersatzweise die hsbGrundrißlinie als Konturbasis verwendet
/// Version 3.7   th@hsbCAD.de   05.08.2010
/// bugfix Solitärwandberechnung
/// Solitärwände werden nun in der Plananssicht schraffiert dargestellt
/// Version 3.6   th@hsbCAD.de   28.07.2010
/// bugfix Solitärwand-Erkennung bei Deckenelementen
/// Raumkontur-Erkennung: die Raumkontur wird nicht mehr von der hsbWandgrundrisslinie abgeleitet, sondern aus dem Schattenprofil des
/// Wandkörpers, so dass auch Wände mit abweichenden hsbWandstärken (Keller) ausgewertet werden
/// Version 3.5   th@hsbCAD.de   23.07.2010
/// Toleranz bei der Erkennung von Kantenprofilen eingeführt
/// Version 3.4   th@hsbCAD.de   23.07.2010
/// Erkennung von Kantenprofile verschneidenden Solitärwände. Die
/// Profilerkennung an der Oberkante von Solitärwänden ist zur Zeit auf
/// horizontale Wandkanten beschränkt
/// Bewegungsprofil bei Wand/Decke erst ab einer Höhe von 1500mm
/// Version 3.3   th@hsbCAD.de   23.07.2010
/// bugfix kollinearer Kantenprofile
/// Version 3.2   th@hsbCAD.de   23.07.2010
/// bugfix kollinearer Raumsegmente
/// bugfix verschneidender Solitärwände
/// bugfix Sockelleisten Solitärwände
/// Version 3.1   th@hsbCAD.de   22.07.2010
/// Raumstempel stellt Wert in Tabellenform dar: Bruttowerte / Nettowerte
/// Nettodeckenfläche ergänzt
/// Solitärwanderkennung bei geschossübergreifenden Räumen verbessert
/// Raumkonturerkennung auf Elemente der Referenzetage begrenzt
/// (geschossübergreifenden Räume)
/// Flächen und Segmenterkennung für Sturzelemente eingeführt 
/// Version 3.0   th@hsbCAD.de   19.07.2010
/// Kompatibilität hsbCAD2009 wiederhergestellt
/// Version 2.9   th@hsbCAD.de   16.07.2010
/// Bugfix Solitärwanderkennung unterhalb Dachflächen
/// Version 2.8   th@hsbCAD.de   15.07.2010
/// Solitärwände werden nur beim Einfügen in die Zeichnung erkannt.
/// Solitärwände mit einem Abstand <= 100mm zu einer Verschneidungsebene
/// werden automatisch nicht als solche erkannt
/// Version 2.7   th@hsbCAD.de   15.07.2010
/// automaische Erkennung von Solitärwänden, wenn diese sich nicht mit der
/// maximalen Raumhöhe oder mit zugeordneten Dachflächen verschneiden
/// Version 2.6   th@hsbCAD.de   15.07.2010
/// bugfix Profilleisten
/// Sockellängen berücksichtigen nun Treppenlöcher und andere Aussparungen
/// Version 2.5   th@hsbCAD.de   08.07.2010
/// Projektdaten, Dachflächen und Wandlängen werden mit exportiert
/// Version 2.4   th@hsbCAD.de   02.07.2010
/// bugfix Export der Fläche der Wandgrundriß-Kontur
///    OS unabhängig
///    unter bestimmten Umständen lauffähig unter hsbCAD 2009 (dll)
/// Version 2.3   th@hsbCAD.de   01.07.2010
/// Export der Fläche der Wandgrundriß-Kontur
/// Version 2.2   th@hsbCAD.de   01.07.2010
/// Excel Ausgabe aktiviert, bitte Dokumentation zur Installation beachten
/// Version 2.1   th@hsbCAD.de   25.06.2010
/// Excel Ausgabe vorbereitet
/// Version 2.0   th@hsbCAD.de   24.06.2010
/// Erkennung Kantenprofil auch an Dachkanten und Kehlen
/// Version 1.9   th@hsbCAD.de   24.06.2010
/// Nettowandfläche und Fußbodenleisten
/// Darstellung Kantenprofile nur in Modelansicht
/// Version 1.8   th@hsbCAD.de   23.06.2010
/// bugfix Kantenprofile
/// Version 1.7   th@hsbCAD.de   17.06.2010
/// Kantenprofile
/// Version 1.6   th@hsbCAD.de   16.06.2010
/// bugfix Fußbodenleisten bei L-Verschneidungen von Wänden
/// Berechnung der Eckverbindung gegen Decken/Dachflächen ergänzt
/// Speicherung der Element bezogenen Teilflächen
/// Version 1.5   th@hsbCAD.de   27.05.2010
/// debug Meldung entfernt
/// Version 1.4   th@hsbCAD.de   27.05.2010
/// neue Option zur Erzeugung von Teilräumen aus Polylinien (beim Einfügen
/// und als Kontextbefehl)
/// Version 1.3   th@hsbCAD.de   27.05.2010
/// bugfix
/// Version 1.2   th@hsbCAD.de   27.05.2010
/// bugfix
/// Version 1.1   th@hsbCAD.de   27.05.2010
/// Initial


// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int nDebug = false;
	int bShowStatistics=false;
	int bDebugSegmentIndex=false;
	int nDebugElement = 3;
	int nTick;
	
	String sArNY[] = {T("|No|"),T("|Yes|")};
	String sArExtWallCodes[] = {"A","B","C","D","E","F","G","H"};	
	String sArEdgeTypes[] = {"Alu 90°", "Alu 135°", "Bewegungsfugenprofil", "Papierfugendeckstreifen"};

	String strAssemblyPath =  "C:\\hsbCAD2009\\Custom\\hsbRoomToExcel.dll";//_kPathHsbInstall +
	String strType = "hsbRoomToExcel.Engine";
	String strFunction = "RunReportFromTsl";

//	String strAssemblyPath = _kPathHsbInstall + "\\Custom\\TslHelpTest.dll";
//	String strType = "hsbTestNS.hsbTestCL";
//	String strFunction = "testMap";
			
// declare arrays for tsl cloning
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();
	
// list of colors
	int nColorWallGross = 20;
	int nColorWallNet = 94;
	int nColorFloorGross = 136;
	int nColorFloorNet = 11;
	int nColorSkirting = 32;
	int nColorCeiling = 6;
	int nColorRoom = 151;//136;
	int nColorEdges[] = {253,153,243,43};	

// property Set name
	String sPropSetName = "hsbRaumTsl";

	PropDouble dStartHeight(0, 0, T("|Start Height|"));
	PropDouble dEndHeight(1, 0, T("|End Height|"));
	PropDouble dFBA(4, U(200), T("|FBA|"));
	PropString sVob(2, sArNY, T("|nach VOB|"));
	PropDouble dIgnoreArea(3, 2, "   " + T("|Ignore Openings < [m²]|"),_kArea);
	PropString sHatch(1, _HatchPatterns, T("|Hatch Pattern|"),_HatchPatterns.find("DOTS"));
	PropDouble dHatchScale(2, U(100), T("|Hatch Scale|"));
	PropInt nColor(0, 171, T("|Color|"));	
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));
		
// on insert
	if (_bOnInsert)
	{
		if (insertCycleCount()>1) { eraseInstance(); return; }

		// selection of element		
		PrEntity ssEl(T("Select Element(s)"), ElementWall());
  		if (ssEl.go())
	    	_Element = ssEl.elementSet();

		if (_Element.length()<1)
		{
			eraseInstance();
			return;	
		}
		// selection of separation plines		
		PrEntity ssPl(T("Select (optional) Polyline(s) to define room separations"), EntPLine());
  		if (ssPl.go())
	    	_Entity.append(ssPl.set());		
		
		
		// identify house and level
		Group grHouse(_Element[0].elementGroup().namePart(0));
		String sArFloorNames[0];
		double dArFloorHeight[0];
		Map mapFloors;
		for (int e=0; e<_Element.length(); e++)
		{
			Group gr = _Element[e].elementGroup();
			String s = gr.namePart(1);		
			if (sArFloorNames.find(s)<0)
			{
				dArFloorHeight.append(gr.dFloorHeight());
				sArFloorNames.append(s);
				
				Map mapFloor;
				mapFloor.setDouble("floorHeight",gr.dFloorHeight());
				mapFloor.setString("Name",s);
				mapFloors.appendMap("Floor",mapFloor);
			}
		}
		_Map.setMap("Floor[]", mapFloors);
		
		// order by floorheight floornames
		for (int i=0; i<sArFloorNames.length();i++)
			for (int j=0; j<sArFloorNames.length()-1;j++)
				if (dArFloorHeight[j]>dArFloorHeight[j+1])
				{
					dArFloorHeight.swap(j,j+1);
					sArFloorNames.swap(j,j+1);
				}
		
		PropString sLevel(3, sArFloorNames, T("|Level|"));								
		showDialog("");
		nTick = getTickCount();
		
		
		if (nDebug)_Pt0 = getPoint();
		
		return;
	}
//end on insert________________________________________________________________________________
	
	
// status message
	if (bShowStatistics && _bOnDbCreated && _Map.getInt("Mode")==0)
		reportNotice(TN("|Starting|")+"...");	
	
// on creation take properties from catalog
	if (_bOnDbCreated) 
	{
		setPropValuesFromCatalog(T("|_LastInserted|"));
	}

// Display
	Display dpPlan(136),dpPlanNet(15), dpSchedule(-1), dpModel(136);
	dpPlan.dimStyle(sDimStyle);
	dpPlanNet.dimStyle(sDimStyle);
	dpSchedule.dimStyle(sDimStyle);
	dpModel.dimStyle(sDimStyle);
	dpModel.addHideDirection(_ZW);
	

// display set
	String sArDispRep[] = _ThisInst.dispRepNames();	
	// customers are using different settings of the dispRepNames: 'Area' or 'Flächen und Massen'
	String sArDispRepNames[] = {"Area","Flächen und Massen"};
	for (int i=0;i<sArDispRepNames.length();i++)
	{
		if (sArDispRep.find(sArDispRepNames[i])>-1)
		{
			dpPlan.showInDispRep(sArDispRepNames[i]);
			dpPlanNet.showInDispRep(sArDispRepNames[i]);
			dpModel.showInDispRep(sArDispRepNames[i]);
			break;
		}
	}

	
// this script has various modes
	// Mode = 0	collector mode
	// Mode = 1  separate instance for each room
	// Mode = 2  schedule table mode
	int nMode=_Map.getInt("Mode");	
	_Pt0.vis(1);

	
// floor collector
	if (nMode==0)	
	{	
	
		PropString sLevel(3, "", T("|Level|"));
		mapTsl.setString("level", sLevel);

	// declare standards
		if (_Element.length() < 1)
		{
			eraseInstance();
			return;
		}	
		Element el[0];
		el = _Element;
		Vector3d vx,vy,vz;
		vx = _XW;
		vy=_YW;
		vz=_ZW;

	// get floor data from map
		Map mapFloors = _Map.getMap("Floor[]");
		String sArFloorNames[0];
		double dArFloorHeight[0];
		for (int m=0; m<mapFloors.length();m++)
			if (mapFloors.hasMap(m))
			{
				Map mapFloor = mapFloors.getMap(m);	
				sArFloorNames.append(mapFloor.getString("Name"));
				dArFloorHeight.append(mapFloor.getDouble("floorHeight"));	
			}		


	// get the optional separation epl's from entity
		EntPLine eplSep[0];
		for (int e=0; e<_Entity.length();e++)
		{
			Entity ent = _Entity[e];
			if (ent.bIsKindOf(EntPLine()))
			{
				EntPLine epl =(EntPLine)ent; 
				eplSep.append(epl);
			}	
		}// next e		

	// get floor group
		Group grFloor(el[0].elementGroup().namePart(0)+"\\"+sLevel);
		
	// floor planeprofile
		PlaneProfile ppFloor(CoordSys(_PtW,vx,vy,vz));	
		for (int e=0; e<el.length(); e++)
		{
			Group gr = el[e].elementGroup();
			String sThisFloorName = gr.namePart(1);
			if (sLevel!=sThisFloorName) {continue;}
			
			PlaneProfile pp=el[e].plOutlineWall();
			pp.transformBy(-vz*U(200));
			pp.vis(3);
			pp.transformBy(vz*U(200));
			if(ppFloor.area()<pow(dEps,2))
				ppFloor=pp;
			else
				ppFloor.unionWith(pp);	
		}	
	// close little gaps
		ppFloor.shrink(-dEps);
		ppFloor.shrink(dEps);
		ppFloor.transformBy(-vz*U(100));
		ppFloor.vis(2);
		ppFloor.transformBy(vz*U(100));
		
	// collect potential slabs and/or roofplanes of this floor group
		Entity entSlab[] = grFloor.collectEntities(true,Slab(),_kModelSpace);
		Entity entERP[] = grFloor.collectEntities(true,ERoofPlane(),_kModelSpace);
		
	// statistics message
	if (bShowStatistics)
	{
		reportNotice("\n   " + entSlab.length() + " " + T("|Slab(s)|")+ " " + T("detected"));
		reportNotice("\n   " + entERP.length() + " " + T("|Roofplane(s)|")+ " " + T("detected"));
	}
	
	// create room for each detected ring		
		PLine plRings[] = ppFloor.allRings();
		if (bShowStatistics)
			reportNotice("\n   " + plRings.length() + " " + T("|Ring(s)|")+ " " + T("detected"));		
		int bIsOp[]=ppFloor.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
		{
			// statistics message
			if (bShowStatistics)
				reportNotice("\n   "  + T("|testing ringIsOpening|")+"...");
			if (bIsOp[r])
			{

			// statistics message
			if (bShowStatistics)
				reportNotice("\n   " + T("|Creating room|")+"...");
					
			// collect elements which are attached to this room
				PlaneProfile pp(plRings[r]);
				pp.shrink(-dEps);
				pp.vis(r);
				
				if (r==3)
				{
					PLine plDebug = plRings[r];
					plDebug.transformBy(vz*U(3000)+vx*U(100)+vy*U(100));
					plDebug.vis(6);
				}
				if (nDebug)pp.extentInDir(_XW).vis(r);
				
				PLine plRingsRoom[] = pp.allRings();
				int bIsOpRoom[]=pp.ringIsOpening();
				PLine plMax(vz);
				for (int p=0;p<plRingsRoom.length();p++)
					if (!bIsOpRoom[p] && plMax.area()<plRingsRoom[p].area())
						plMax = plRingsRoom[p];
				if (plMax.area()<pow(dEps,2)) continue;
				pp = PlaneProfile(plMax);
				
			// reset and set arrays
				entAr.setLength(0);
				ptAr.setLength(0);
				entAr.append(entSlab);
				entAr.append(entERP);

			// collect elements of this room				
				for (int e=0; e<el.length(); e++)
				{
					PlaneProfile ppEl(el[e].plOutlineWall());
					ppEl.unionWith(el[e].realBody().shadowProfile(Plane(_Pt0,vz)));
					ppEl.intersectWith(pp);
					if (ppEl.area()>pow(dEps,2))
					{
						entAr.append(el[e]);	
						if (r==3)
						{
							Body bd = el[e].realBody();
							bd.transformBy(vz*U(3000));
							bd.vis(2);	
							
						}
					}
				}
						
			// set insertion point and mode	
				ptAr.append(pp.extentInDir(vx).ptMid());		
				mapTsl.setInt("Mode",1);
					
			// create tsl if no separation plines have been seleted
				if (entAr.length()>2  && eplSep.length()<1 && !nDebug)
				{
					tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
						nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance			
				}	
			// create tsl if separation plines have been seleted
				else if (entAr.length()>2 && !nDebug)//
				{
					for (int s=0; s<eplSep.length();s++)
					{
						PlaneProfile ppSep(eplSep[s].getPLine());
						if (ppSep.intersectWith(pp))
						{
							mapTsl.setEntity("SeparationEPL", eplSep[s]);
							ptAr[0] = ppSep.extentInDir(vx).ptMid();
							tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
								nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
						}
					}
				}
			// statistics message
				if (bShowStatistics)
					reportNotice(T("|done|"));	
					
			}
		}
	if (!nDebug)
		eraseInstance();				
	}
// END floor mode

// room mode_______________________________________________________________________________________________________________________
if (nMode==1)	
{

// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}

	// statistics message
		if (bShowStatistics)
			reportNotice("\n      " + T("|Starting room calculation|") + "...");	

			
// query and add auto property sets	
	if (_ThisInst.availablePropSetNames().find(sPropSetName)>-1)
		_ThisInst.attachPropSet(sPropSetName );
	Map mapPropSet = _ThisInst.getAttachedPropSetMap(sPropSetName);

	String sRoomName = mapPropSet.getString("Name");
	String sWallMat = mapPropSet.getString("Wandmaterial");
	String sCeilingMat = mapPropSet.getString("Deckenmaterial");
	String sFloorMat = mapPropSet.getString("Bodenbelag");	

// display
	dpSchedule.color(nColor);
	dpSchedule.dimStyle(sDimStyle);
	

// validations
	// start height may not be higher then endheight
	if (dStartHeight>dEndHeight && dEndHeight>0)
		dStartHeight.set(0);		
	if (dStartHeight>dEndHeight)
		dEndHeight.set(0);
	if (sArNY.find(sVob)==1)
	{
		dIgnoreArea.set(2.5);
		dIgnoreArea.setReadOnly(true);	
	}	
			

//ensure scale for DOTS
	if (dHatchScale<U(10) && sHatch=="DOTS")
		dHatchScale.set(U(10));
		
	Element elAll[0], el[0];
	elAll = _Element;
	Vector3d vx,vy,vz;
	vx = _XW;
	vy=_YW;
	vz=_ZW;

// add the control display toggle
	String sArShowAreas[0], sArShowAreasTmp[0];	
	for (int i = 0; i < elAll.length(); i++)
		sArShowAreasTmp.append(elAll[i].number());
	//order
	for (int i = 0; i < sArShowAreasTmp.length(); i++)		
		for (int j= 0; j< sArShowAreasTmp.length()-1; j++)
			if(sArShowAreasTmp[j]>sArShowAreasTmp[j+1])
				sArShowAreasTmp.swap(j,j+1);
	sArShowAreas.append(T("|Do not show|"));
	sArShowAreas.append(sArShowAreasTmp);
	PropString sShowAreas(3, sArShowAreas, T("|Show Areas of|"));							
	
// identify house
	Group grHouse(_Element[0].elementGroup().namePart(0));

// get floor group from map		
	String sLevel = _Map.getString("level");
	if (sLevel == "") sLevel = _Element[0].elementGroup().namePart(1);	
	Group grFloor(grHouse.namePart(0)+"\\"+sLevel);	


// ref point
	Point3d ptRef = _PtW+vz*grFloor.dFloorHeight();

// min max points
	Point3d ptFloorElements[0];			
	for (int e=0; e<elAll.length(); e++)
	{
		LineSeg ls = elAll[e].segmentMinMax();
		ptFloorElements.append(ls.ptStart());	
		ptFloorElements.append(ls.ptEnd());			
	}	
	ptFloorElements = Line(_PtW,vz).orderPoints(ptFloorElements);

// set heights
	double dThisEndHeight = dEndHeight;
	if (dThisEndHeight == 0 && ptFloorElements.length()>0) 
	{	
		dThisEndHeight =vz.dotProduct(ptFloorElements[ptFloorElements.length()-1]-ptRef);
	}

// assign
	Group grRoom(T("|Rooms|")+"\\"+sLevel);	
	if (!grRoom.bExists()) grRoom.dbCreate();
	grRoom.addEntity(_ThisInst,true);

// the grip mode
	int nGripMode = _Map.getInt("gripMode"); // 0=none, 1=edge edit	

// reset grips
	if (nGripMode==0)
	{
		_PtG.setLength(0);	
	}

// prepare alternating edge triggers
	String sArEnDisableEdge[] = {T("|Enable Edge Edit|"),T("|Disable Edge Edit|")};
	String sArEnDisableVertex[] = {T("|Enable Vertex Edit|"),T("|Disable Vertex Edit|")};
	String sEnDisableEdge,sEnDisableVertex ;
	sEnDisableEdge	= sArEnDisableEdge[0];
	if (nGripMode==1) sEnDisableEdge	= sArEnDisableEdge[1];
	sEnDisableVertex = sArEnDisableVertex[0];
	if (nGripMode==2) sEnDisableVertex 	= sArEnDisableVertex[1];		
	
// add triggers		
	String sTrigger[] = {T("|Add floor area|"),T("|Add ceiling area|"),T("|Subtract floor area|"),T("|Subtract ceiling area|"),T("|Add wall area|"),
								T("|Subtract wall area|"),"---------------",T("|Add/Remove|")+ " " + T("|Roofplane(s)|") + ", " + T("|Slab(s)|"), "---------------",T("|Add/Remove|")+ " " + T("|Room internal wall|"),
								T("|Add/Remove|")+ " " + T("|Solid(s)|"), T("|Create new part room(s)|"), sEnDisableEdge,sEnDisableVertex , "---------------  ", T("|Excel Export|"), T("|Create Schedule Table|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	


// triggers Add/subtract floor/ceiling areas
	String sArMapNames[] = {"AddFloor","AddCeiling","SubtractFloor","SubtractCeiling"};
	int nArJoinMode[]={_kAdd,_kAdd,_kSubtract,_kSubtract};
	int nTrigger =sTrigger.find(_kExecuteKey);
	if (_bOnRecalc && nTrigger>-1 && nTrigger<4)
	{
		String sMapName = sArMapNames[nTrigger];
		EntPLine epl=getEntPLine(T("|Select Polyline|"));
		Map map = _Map.getMap(sMapName );
		map.setEntity(epl.handle(),epl);
		_Map.setMap(sMapName ,map);	
		_Entity.append(epl);
	}	


// roof plane or slab triggers
	if (_bOnRecalc && nTrigger==7)
	{
		PrEntity ssEl(T("|Select Roofplane(s) and/or Slab(s)|"), ERoofPlane());
		ssEl.addAllowedClass(Slab());
		Entity ents[0];
  			if (ssEl.go())
    		ents = ssEl.set();
		
		for (int i=0;i<ents.length();i++)
		{
			int n =_Entity.find(ents[i]); 
			if (n<0)
				_Entity.append(ents[i]);
			else
				_Entity.removeAt(n);
		}
	}	

// set dependencies, ,collect roofplanes, slabs and solids
	ERoofPlane erp[0];
	Slab slab[0];
	Entity solid[0];
	for (int i = 0; i < _Entity.length(); i++)
	{
		setDependencyOnEntity(_Entity[i]);
		Entity ent = _Entity[i];
		if (ent.bIsKindOf(ERoofPlane()))
		{
			ERoofPlane erpThis = (ERoofPlane)ent;
			erp.append(erpThis);	
		}
		else if (ent.bIsKindOf(Slab()))
		{
			Slab slabThis= (Slab)ent;
			slab.append(slabThis);	
			slabThis.realBody().vis(4);
		}
		else if (!ent.bIsKindOf(Element()) && !ent.bIsKindOf(Opening()))
		{
			solid.append(ent);
		}
	}	
	

// internal elements
	Map mapInternalElements = _Map.getMap("internalElements");


// auto detect internal elements on creation
	if (_bOnDbCreated)// || _bOnDebug)
	{
		Plane pnMaxHeight(ptRef+vz *(dThisEndHeight-dStartHeight),vz);
		pnMaxHeight.vis(1);
		
		for (int i = 0; i < elAll.length(); i++)
		{
			int jumpToNext;
			for (int j = i+1; j< elAll.length(); j++)
			{
				PlaneProfile ppTest(elAll[j].plOutlineWall());
				ppTest.intersectWith(PlaneProfile (elAll[i].plOutlineWall()));

				if (ppTest.area()>pow(dEps,2))
				{
					ppTest.vis(1);
					jumpToNext	=true;
					continue;
				}	
			}
			if (jumpToNext){continue;}
			
			PLine plThis = elAll[i].plEnvelope();
			Body bdEl;
			// verify verteces (some rare cases do not deliver the correct pline)
			if (plThis.vertexPoints(true).length()<2)
			{
				bdEl = elAll[i].realBody();	
				
			}
			else
			{
				bdEl = Body(elAll[i].plEnvelope(),elAll[i].vecZ()*(elAll[i].dPosZOutlineFront()-elAll[i].dPosZOutlineBack()),1);
				bdEl.transformBy(elAll[i].vecZ()*elAll[i].dPosZOutlineBack());
			}
			int bIsBoundingWall = false;			
			// try to get a slice first
			PlaneProfile ppContactCeiling = bdEl.getSlice(pnMaxHeight);
			if (ppContactCeiling .area()<pow(dEps,2))
				ppContactCeiling = bdEl.extractContactFaceInPlane(pnMaxHeight,U(100));
			//ppContactCeiling .vis(2);	
			
			// contact to max height found, no internal wall
			if (ppContactCeiling.area()>pow(dEps,2))
			{
				bIsBoundingWall = true;
				continue;
			}

			// test intersection to roofplanes
			for (int e= 0; e< erp.length(); e++)	
			{
				Plane pnErp(erp[e].coordSys().ptOrg(), erp[e].coordSys().vecZ());
			// test if wall intersects with this erp
				// get outline of the wall and project to roofplane
				PLine plWallBoundary = elAll[i].plOutlineWall();
				plWallBoundary.projectPointsToPlane(pnErp,vz);
				ppContactCeiling =PlaneProfile(erp[e].plEnvelope());
				ppContactCeiling.intersectWith(PlaneProfile(plWallBoundary));
				
				// the roofplane is not relevant for this element
				if (ppContactCeiling.area()<pow(dEps,2)){continue;}
				// test if wall gets sliced by plane
				ppContactCeiling = bdEl.getSlice(pnErp);
				if (ppContactCeiling .area()<pow(dEps,2))
					ppContactCeiling = bdEl.extractContactFaceInPlane(pnErp,U(100));
				//ppContactCeiling .vis(2);	
				if (ppContactCeiling.area()>pow(dEps,2))
				{
					bIsBoundingWall=true;
					break;
				}				
			}
			
			// test intersection to slabs
			for (int e= 0; e< slab.length(); e++)	
			{
				slab[e].coordSys().vecY().vis(slab[e].coordSys().ptOrg(),1);
				
				Plane pnSlab(slab[e].coordSys().ptOrg(), slab[e].coordSys().vecY());
			// test if wall intersects with this slab
				// get outline of the wall and project to roofplane
				PLine plWallBoundary = elAll[i].plOutlineWall();
				plWallBoundary.projectPointsToPlane(pnSlab,vz);
				ppContactCeiling =slab[e].realBody().shadowProfile(pnSlab);
			
				ppContactCeiling.intersectWith(PlaneProfile(plWallBoundary));
				//ppContactCeiling.vis(2);
				
				// the roofplane is not relevant for this element
				if (ppContactCeiling.area()<pow(dEps,2)){continue;}
				// test if wall gets sliced by plane
				ppContactCeiling = bdEl.getSlice(pnSlab);
				if (ppContactCeiling .area()<pow(dEps,2))
					ppContactCeiling = bdEl.extractContactFaceInPlane(pnSlab,U(100));
				//ppContactCeiling .vis(2);	
				if (ppContactCeiling.area()>pow(dEps,2))
				{
					bIsBoundingWall=true;
					break;
				}				
			}			
				
			
			// no intersection with max height or any roofplane found => this is an internal element
			if(!bIsBoundingWall)	
			{	
				//bdEl.vis(176);
				mapInternalElements.appendEntity(elAll[i].handle(),elAll[i]);	
			}		
		}// next i
		
//		_Map.setMap("internalElements",mapInternalElements);
	}// end on creation


// trigger 9: Toggle room internal wall
	if (_bOnRecalc && _kExecuteKey==sTrigger[9])
	{
		Element elToggle = getElement();
		// get room internal elements
		Element elInternal[0];
		
		int n=-1;
		for (int e = 0; e< mapInternalElements .length(); e++)
		{
			Entity ent = mapInternalElements.getEntity(e);
			if (ent.bIsValid() && ent.bIsKindOf(ElementWall()) && ent==elToggle)
			{
				n=e;
			}
		}
	// remove
		if (n>-1)
		{
			//reportNotice("\nremove " + n);
			mapInternalElements.removeAt(n,true);
		}
	// add		
		else
		{
			//reportNotice("\nadd " + elToggle.handle());	
			_Element.append(elToggle);		
			mapInternalElements.setEntity(elToggle.handle(),elToggle);
		}
		_Map.setMap("internalElements",mapInternalElements);
	}
	
	
// trigger 10: Toggle solids
	if (_bOnRecalc && _kExecuteKey==sTrigger[10])
	{
		// selection of solids		
		PrEntity ssE(T("Select Solid(s)"), Entity());
  		Entity ents[0];
		if (ssE.go())
	    	ents = ssE.set();	
		
		for (int e = 0; e< ents.length(); e++)		
		{
			Body bd = ents[e].realBody();
			if (bd.volume() < pow(dEps,3))continue;

			int n =_Entity.find(ents[e]); 
			if (n<0)
				_Entity.append(ents[e]);
			else
				_Entity.removeAt(n);
		}
		
		setExecutionLoops(2);
		
	}	
	
	
	
	
// collect internal walls from map
	Element elInternal[0];
	Body bdInternal[0];
	Entity entInternal[0];
	int nInternalType[0]; // 0 = wall, 1=solid as wall, 2 = solid a plate or joist	
	for (int e = 0; e< mapInternalElements .length(); e++)
	{
		Entity ent = mapInternalElements.getEntity(e);
		if (ent.bIsValid() && ent.bIsKindOf(ElementWall()))
		{
			Element elThis = (Element)ent;
			if (elInternal.find(elThis)>-1){continue;}
			elInternal.append(elThis);
			Body bd(elInternal[e].plEnvelope(),elInternal[e].vecZ()*(elInternal[e].dPosZOutlineFront()-elInternal[e].dPosZOutlineBack()),1);
			bd.transformBy(elInternal[e].vecZ()*elInternal[e].dPosZOutlineBack());
			bdInternal.append(bd);//ent.realBody());	
			entInternal.append(ent);	
			nInternalType.append(0);
			bd.vis(3);
		}
	}

// floor planeprofile,  collect outlines
	PlaneProfile ppFloor(CoordSys(_PtW,vx,vy,vz));	
	PLine plOutline[0];
	PlaneProfile ppOutline[0];			
	for (int e=0; e<elAll.length(); e++)
	{
		// store shadow instead of outline: then the hsbOutline is not relevant, but the realbody of the wall
		PlaneProfile ppThis = elAll[e].realBody().shadowProfile(Plane(elAll[e].ptOrg(),vz));
		
		// Version 3.8: fall back to the wall outline if the shadow does not return an area
		if (ppThis.area()<pow(dEps,2))
			ppThis=PlaneProfile(elAll[e].plOutlineWall());
		ppOutline.append(ppThis);
		LineSeg ls = elAll[e].segmentMinMax();

	// test if this element is marked as an room internal element
		if (elInternal.find(elAll[e])>-1){continue;}
		else	el.append(elAll[e]);
		
	// ignore elements which are not part of the selected level for outline detection
		Group gr = elAll[e].elementGroup();
		String sThisFloorName = gr.namePart(1);
		if (sLevel!=sThisFloorName) {continue;}	
		
	// compute the floor profile	
		PlaneProfile pp=ppOutline[e];//elAll[e].plOutlineWall();
		if(ppFloor.area()<pow(dEps,2))
			ppFloor=pp;
		else
			ppFloor.unionWith(pp);	
	}	
	
// close little gaps
	ppFloor.shrink(-dEps);
	ppFloor.shrink(dEps);
	ppFloor.transformBy(-vz*U(100));
	ppFloor.vis(2);
	ppFloor.transformBy(vz*U(100));

// collect solids by type
	Body bdSolid[0];
	for (int i=0; i<solid.length();i++)
	{
		Body bd = solid[i].realBody();
		if (bd.volume()<pow(dEps,3))continue;
		bdSolid.append(bd);
		
	// make a slice test to determine valid type	
		PlaneProfile slice = bd.getSlice(Plane(ptRef+vz*(dFBA),vz));
		if (slice.area()>pow(dEps,2))
		{
			ppOutline.append(slice);
			bdInternal.append(bd);//ent.realBody());	
			entInternal.append(solid[i]);
			nInternalType.append(1);			
		}
		//slice.vis(6);
	}




	
// the room outline
	PLine plRoom(vz);
	int bHasRoomPline;
	if (_Map.hasPLine("plRoom"))
	{
		plRoom=_Map.getPLine("plRoom");
		bHasRoomPline = true;
		plRoom.vis(2);
	}
	
// get a potential separation pline from map and assign it to the _Entity array as well as to be the plRoom
	if (_Map.hasEntity("SeparationEPL"))	
	{
		Entity ent = _Map.getEntity("SeparationEPL");
		if (_Entity.find(ent)<0)
			_Entity.append(ent);
		EntPLine epl = (EntPLine)ent;
		plRoom = epl.getPLine();		
		bHasRoomPline = true;
	}
		
// room direct editing
	if(nGripMode>0 && _kNameLastChangedProp.find("_PtG",0)>-1)
	{
	// get the grip index from string
		String s = _kNameLastChangedProp;
		s.delete(0,4);
		int x =s.atoi();
	
	// get the grip points of the profile
		PlaneProfile profMod(plRoom);
		Point3d pnts[0];
		if (nGripMode==1)
			pnts = profMod.getGripEdgeMidPoints(); // get all the mid edge grip points
		else
			pnts = profMod.getGripVertexPoints(); // get all the vertex grip points
						
	// determine which point is closest to _PtGx
		int nInd = -1;
		double dDistMin = 0;
		for (int p=0; p<pnts.length(); p++) 
		{
			Point3d pt = pnts[p];
			double dDist = Vector3d(_PtG[x]-pt).length();
			if (p==0 || dDist<dDistMin) 
			{
				dDistMin = dDist;
				nInd = p;
			}
		}
	// move a grip point with a vector towards _PtG[0]
		if (nInd>=0)
		{
			if (nGripMode==1)
				profMod.moveGripEdgeMidPointAt(nInd, _PtG[x]-pnts[nInd]);	
			else					
				profMod.moveGripVertexPointAt(nInd, _PtG[x]-pnts[nInd]);
		}
	
	// get biggest ring from pp
		PLine plRings[] = profMod.allRings();
		int bIsOp[] = profMod.ringIsOpening();
		PLine plMax;
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r] && plMax.area()<plRings[r].area())
				plMax= plRings[r];
		
	// assign room pline if movement was succesful
		if (plMax.area() > pow(dEps,2))
		{
			plRoom = plMax;
			_Map.setPLine("plRoom",plRoom);	
			
		// redefine grips
			_PtG.setLength(0);
			Point3d pt[] = plRoom.vertexPoints(false);
			for(int p=0;p<pt.length()-1;p++)
			{
				if (nGripMode==1)// edge
					_PtG.append((pt[p]+pt[p+1])/2);				
				else if (nGripMode==2) //vertices
					_PtG.append(pt[p]);
			}
		}// endif valid new plRoom	
	}
// END room direct editing	


// get the room outline
	PLine plRings[0];
	int bIsOp[0];
	if (!bHasRoomPline)
	{
		//if (_bOnDebug)
		//{
		//	ppFloor.transformBy(vz*U(100));
		//	ppFloor.vis(3);
		//	ppFloor.transformBy(-vz*U(100));
		//}		
			
		plRings = ppFloor.allRings();
		bIsOp=ppFloor.ringIsOpening();
		for (int r=0;r<plRings.length();r++)
			if (bIsOp[r] && plRoom.area()<plRings[r].area())
			{
				plRoom = plRings[r];
			}
	}
	//if (_bOnDebug)plRoom.transformBy((_XW+_YW)*U(100));
	//plRoom.vis(1);


// collect potential plines to manipulate room
	PLine plAddFloor[0],plAddCeiling[0],plSubtractFloor[0],plSubtractCeiling[0];
	PlaneProfile ppRoom(plRoom);
	for(int m=0;m<_Map.length();m++)
	{
		// only for floor areas
		String sKey = _Map.keyAt(m);
		int nKey = sArMapNames.find(sKey);
		if (_Map.hasMap(m) && nKey>=0 || nKey<=3)	
		{		
			Map map = _Map.getMap(m);
			for(int n=0;n<map.length();n++)
			{
				if (map.hasEntity(n))
				{
					Entity ent = map.getEntity(n);	
					if (ent.bIsValid() && ent.bIsKindOf(EntPLine()))
					{
						EntPLine epl = (EntPLine)ent;
						PLine pl =epl.getPLine();
						pl.projectPointsToPlane(Plane(ptRef,vz),vz);
						if (nKey==0)
						{
							plAddFloor.append(pl);
							ppRoom.joinRing(pl,_kAdd);	
						}
						else if (nKey==1) plAddCeiling.append(pl);
						else if (nKey==2) plSubtractFloor.append(pl);
						else if (nKey==3) plSubtractCeiling.append(pl);
						
					// add the pline to the room group
						grRoom.addEntity(epl,false);	
					}
				}	
			}// next n	
		}			
	}// next m		
	


// reassign plRoom
	plRings = ppRoom.allRings();
	bIsOp=ppRoom.ringIsOpening();
	plRoom = PLine(vz);
	for (int r=0;r<plRings.length();r++)
		if (!bIsOp[r] && plRoom.area()<plRings[r].area())
			plRoom = plRings[r];
		
// transform plRoom to startheight
	plRoom.transformBy(vz*(vz.dotProduct(ptRef-plRoom.coordSys().ptOrg())+dStartHeight));	
	plRoom.vis(1);		

// statistics message
	if (bShowStatistics)
		reportNotice("\n      " + T("|Room contour validated|"));	



// trigger 11: create part rooms
	if (_bOnRecalc && _kExecuteKey==sTrigger[11])
	{
		Entity entEpl[0];
		// selection of separation plines		
		PrEntity ssPl(T("Select (optional) Polyline(s) to define room separations"), EntPLine());
  		if (ssPl.go())
	    	entEpl=ssPl.set();			
		
	// reset and set arrays
		entAr.setLength(0);
		ptAr.setLength(0);
		for (int s=0; s<slab.length();s++)	entAr.append(slab[s]);
		for (int s=0; s<erp.length();s++)	entAr.append(erp[s]);		
		for (int s=0; s<el.length();s++)	entAr.append(el[s]);
		mapTsl= Map();
		mapTsl.setInt("mode",1);
		mapTsl.setMap("internalElements",mapInternalElements);
		ptAr.append(_Pt0);
		
		for (int s=0; s<entEpl.length();s++)
		{
			EntPLine epl = (EntPLine)entEpl[s];
			PlaneProfile ppSep(epl.getPLine());
			mapTsl.setEntity("SeparationEPL", entEpl[s]);
			ptAr[0] = ppSep.extentInDir(vx).ptMid();
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		}		
	}

// Enable/Disable Edge Edit trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[12])
	{
		if (bHasRoomPline && _kExecuteKey==sArEnDisableEdge[1])
		{
			_Map.removeAt("plRoom",true);
			bHasRoomPline=false;
			_Map.setInt("gripMode",0);				
		}
		else
		{
			_Map.setPLine("plRoom",plRoom);
			bHasRoomPline=true;
			
		// add grips to edge	
			_Map.setInt("gripMode",1);
			_PtG.setLength(0);
			Point3d pt[] = plRoom.vertexPoints(false);
			for(int p=0;p<pt.length()-1;p++)
				_PtG.append((pt[p]+pt[p+1])/2);	
		}
		setExecutionLoops(2);
	}

// Enable/Disable Vertex Edit trigger
	if (_bOnRecalc && _kExecuteKey==sTrigger[13])
	{
		if (bHasRoomPline && _kExecuteKey==sArEnDisableVertex[1])
		{
			_Map.removeAt("plRoom",true);
			bHasRoomPline=false;
			_Map.setInt("gripMode",0);				
		}
		else
		{
			_Map.setPLine("plRoom",plRoom);
			bHasRoomPline=true;
			
		// add grips to edge	
			_Map.setInt("gripMode",2);
			_PtG.setLength(0);
			Point3d pt[] = plRoom.vertexPoints(true);
			for(int p=0;p<pt.length();p++)
				_PtG.append(pt[p]);	
		}
		setExecutionLoops(2);
	}

// catch if no room could be detected, i.e. elements do not embrace a closed pline
	if (plRoom.area()<pow(dEps,2))
	{
		dpPlan.color(20);
		dpPlan.textHeight(U(20));
		dpPlan.draw(sRoomName + " " + T("|could not be detected from Elements|"),_Pt0,vx,vy,0,4.5);
		dpPlan.draw(" - " + T("|stretch Elements that a room will be embraced|"),_Pt0-vx*U(350),vx,vy,1,1.5);	
		dpPlan.draw(" - " + T("|draw a closed Polyline which represents the room|"),_Pt0-vx*U(350),vx,vy,1,-1.5);	
		dpPlan.draw("   " + T("|and assign it through the context command|"),_Pt0-vx*U(350),vx,vy,1,-4.5);
		return;
	}

// the gross and net pp	
	PlaneProfile ppGross(plRoom),ppNet(plRoom);	
	
// the room body
	Body bdRoom(plRoom,vz*(dThisEndHeight-dStartHeight),1);
	//bdRoom.vis(2);
	
// process room internal elements
	LineSeg lsInternal[0]; // the collection of linesegments which determine potenthial wall areas of this room
	PlaneProfile ppInternals;
	Hatch hatchInternal("ANSI37",U(20));//dHatchScale);
	//hatchInternal.setAngle(45);	
	
	for (int e=0;e<bdInternal.length();e++)
	{
	// modify the gross area and collect multiple internals to one profile
		// Point3d ptZ = ppGross.coordSys().ptOrg();
		// Line lnZ (bdInternal[e].ptCen(),vz);
		// ptZ = lnZ.closestPointTo(ptZ);
		// ptZ.vis(5);
		PlaneProfile ppInternal = bdInternal[e].extractContactFaceInPlane(Plane(ppGross.coordSys().ptOrg(),-vz),abs(dFBA+dStartHeight+dEps));
		
		// draw any internal wall hatched in plan view
		if (nInternalType[e]==0)
			dpPlan.color(nColorWallGross);
		if (nInternalType[e]=1)
			dpPlan.color(nColorWallGross+10);				
		dpPlan.draw(ppInternal ,hatchInternal);

			
		if (ppInternals.area()<pow(dEps,2))
			ppInternals = ppInternal;
		else
			ppInternals.unionWith(ppInternal);
		
		ppGross.subtractProfile(ppInternal);
	// modify room				
		bdRoom.subPart(bdInternal[e]);
		
		//Body bdDebug =bdInternal[e];
		//bdDebug.transformBy(vz*U(5000));
		//bdDebug.vis(6);
	}
	// close little gaps
	ppInternals.shrink(-dEps);
	ppInternals.shrink(dEps);
	
	
// get segments of all internal rings. internal walls could be drawn as multiple wall contour (L-Shape)
	plRings=ppInternals.allRings();
	bIsOp = ppInternals.ringIsOpening();
	for (int r=0;r<plRings.length();r++)
	{
		if (!bIsOp[r])
		{	
		// collect segments of internal element which do not intersect the room contour
			PLine pl = plRings[r];
			pl.projectPointsToPlane(Plane(plRoom.coordSys().ptOrg(),vz),vz);
			Point3d pt[] = pl.vertexPoints(false);
			for (int p=0;p<pt.length()-1;p++)
			{
				int bAIsOn = plRoom.isOn(pt[p]);
				int bBIsOn = plRoom.isOn(pt[p+1]);
				int bMIsOn = plRoom.isOn((pt[p]+pt[p+1])/2);	
				int bMIsOutside = (PlaneProfile(plRoom).pointInProfile((pt[p]+pt[p+1])/2)==_kPointOutsideProfile);
							
				// test both points on plRoom
				if ((bAIsOn  && bBIsOn && bMIsOn) || 
					((bAIsOn || bBIsOn) && bMIsOn) ||
					(!bAIsOn  && !bBIsOn && !bMIsOn && bMIsOutside)) continue;
				lsInternal.append(LineSeg(pt[p],pt[p+1]));	
				//lsInternal[lsInternal.length()-1].ptMid().vis(lsInternal.length());
			}
		}
	}

	
// cut the room body by potential planes
	for (int e=0;e<erp.length();e++)
	{
		if (erp[e].coordSys().vecZ().isPerpendicularTo(vz))continue;
		Body bdSub(erp[e].plEnvelope(),vz*U(10000),1);
		bdRoom.subPart(bdSub);	
	}	

// collect the thickness of the slabs
	double dArThicknessSlab[0];


// cut the room body by potential slabs
	for (int e=0;e<slab.length();e++)
	{
		Vector3d vxSlab, vySlab, vzSlab;
		vxSlab = slab[e].coordSys().vecX();
		vySlab = slab[e].coordSys().vecY();
		vzSlab = slab[e].coordSys().vecZ();
		
		Body bdSlab = slab[e].realBody();
		Point3d ptExtrSlab[] = bdSlab.extremeVertices(vySlab);
		if (ptExtrSlab.length()<1) continue;
		
		int nDir = 1;
		if(vz.dotProduct(ptFloorElements[0]-ptExtrSlab[0])<0)
			nDir*=-1;

		double dThicknessSlab = abs(vySlab.dotProduct(ptExtrSlab[0]-ptExtrSlab[1]));
		dArThicknessSlab.append(dThicknessSlab );
		Plane pnSlab(slab[e].coordSys().ptOrg()-vySlab*dThicknessSlab,nDir*vySlab);
		PlaneProfile ppSlab = bdSlab.extractContactFaceInPlane(pnSlab,dEps);
		ppSlab.vis(1);
		slab[e].coordSys().vis(43);

		PLine plRings[] = ppSlab.allRings();
		int bIsOp[]=ppSlab.ringIsOpening();	
		Body bdSub;
		for (int r=0;r<plRings.length();r++)
			if (!bIsOp[r])bdSub.addPart(Body(plRings[r],vz*U(10000),-nDir));
		for (int r=0;r<plRings.length();r++)
			if (bIsOp[r])bdSub.subPart(Body(plRings[r],vz*U(10000),-nDir));
		bdRoom.subPart(bdSub);	
	}	
	
// subtract interfering elements (add these elements to the list of additional elements to compute areas)
	Element elCoincident[0];
	LineSeg lsRoomCoincident[0];
	for (int e=0; e<elAll.length();e++)
	{
		Body bdInterfere = bdRoom;
		if(bdInterfere.hasIntersection(elAll[e].realBody()))
		{
		// get the coincidenting segment
			PLine pl = elAll[e].plOutlineWall();
			Body bdX(pl,vz*dEps,1);
			//bdInterfere .vis(6);		
			bdX.intersectWith(bdInterfere );
			PlaneProfile ppX = bdX.shadowProfile(Plane(elAll[e].ptOrg(),vz));
			
			if (ppX.area()<pow(dEps,2)){continue};
			LineSeg lsX = ppX.extentInDir(elAll[e].vecX());
			
			// find its alignment
			Point3d ptNext = pl.closestPointTo(lsX.ptMid());
			Vector3d vySeg = ptNext-lsX.ptMid();
			vySeg.normalize();
			Vector3d  vxSeg = vySeg.crossProduct(vz);
			//vxSeg.vis(lsX.ptMid(),10);			
			//vySeg.vis(lsX.ptMid(),57);
			lsX = LineSeg(lsX.ptStart()-vySeg*vySeg.dotProduct(lsX.ptStart()-ptNext),lsX.ptEnd()-vySeg*vySeg.dotProduct(lsX.ptEnd()-ptNext));
			
			if (_bOnDbCreated)
				reportMessage("\n" + scriptName() + ": " + T("|Element|") + " " + elAll[e].number() + " " + T("|Coincident Segment found|"));
			
			elCoincident.append(elAll[e]);
			lsRoomCoincident.append(lsX);			
			bdRoom.subPart(elAll[e].realBody());//
			
			//Body bdDebug = elAll[e].realBody();
			//bdDebug.transformBy(vz*U(10000));
			//bdDebug.vis(2);				
		}
		
	}		
	
	
// draw room volume
	dpPlan.color(nColorRoom);
	dpPlan.draw(bdRoom);	
	bdRoom.vis(1);

	PlaneProfile ppRoomNet = bdRoom.extractContactFaceInPlane(Plane(ptRef,_ZW),dStartHeight+dFBA);

	for (int i=0;i<plSubtractFloor.length();i++)
	{
		ppRoomNet .joinRing(plSubtractFloor[i],_kSubtract);
	}
	
	//ppRoomNet.transformBy(-vz*U(200));
	ppRoomNet.vis(3);


// output____________________________________________________________________output
	Map mapRoom;
	Map mapSegments;
	String sTxt;
			
// declare doubles
	double dWallAreaGross, dWallAreaNet,dCeilingAreaGross, dCeilingAreaNet, dSkirtLength;	
// declare arrays of gross and net area per wall
	PlaneProfile ppFaceGross[elAll.length()],ppFaceNet[elAll.length()];			
	
	
// collector for edge linesegments
	LineSeg lsEdges[0];	
	CoordSys csEdges[0];
	
	
// wall segment analysis
	Point3d ptRoom[]=plRoom.vertexPoints(false);
	LineSeg lsRoom[0];
	for (int p=0;p<ptRoom.length()-1;p++)
		lsRoom.append(LineSeg (ptRoom[p],ptRoom[p+1]));
		
	// flag the last segment which will perform calculation of skirtings
	int nLastRoomSegForSkirting = lsRoom.length()-1;			
	lsRoom.append(lsRoomCoincident);
		
	// flag the last regular segment, all additional segments will be treated as internal segments	
	int nLastRoomSeg = lsRoom.length()-1;	
	lsRoom.append(lsInternal);
	// store areas based on the room segment and based on the adjacent element
	PlaneProfile ppSegGross[lsRoom.length()];
	PlaneProfile ppSegNet[lsRoom.length()];
	PlaneProfile ppSegOpenings[lsRoom.length()];
	
	for (int p=0;p<lsRoom.length();p++)
	{
		Map mapSegment, mapElements;
		double dThisSkirtLength;
		LineSeg ls = lsRoom[p];
		Point3d pt1=ls.ptStart(),pt2=ls.ptEnd();
		Vector3d vxSeg, vySeg;
		vxSeg = pt2-pt1; vxSeg.normalize();
		vySeg = vxSeg.crossProduct(vz);
	// test dir
		if (ppGross.pointInProfile(ls.ptMid()+vySeg*dEps)!=_kPointInProfile)
			vySeg*=-1;

		if(p==7) 
			vySeg.vis(ls.ptMid(),p);
		Plane pn(ls.ptMid(),vySeg);
		
	// the face of this segment
		// typically it is the contact face of the room with the plane of the segment. to avoid colinear segments to be calculated twice
		// the face must be limited to segment length
		PLine plRecSegFace(vySeg);
		plRecSegFace.createRectangle(LineSeg(ls.ptStart(),ls.ptEnd()+vz*U(20000)),vxSeg,vz);
		PlaneProfile ppSegFace(plRecSegFace);
		PlaneProfile ppFace = bdRoom.extractContactFaceInPlane(pn,dEps);
		ppFace.intersectWith(ppSegFace);
		ppFace.extentInDir(vxSeg).vis(p);
		
	// collect edge segments
		plRings = ppFace.allRings();
		bIsOp=ppFace.ringIsOpening();
		for(int r=0;r<plRings.length();r++)
		{
			Point3d pt[] = plRings[r].vertexPoints(false);
			for(int l=0;l<pt.length()-1;l++)
			{
				LineSeg lsEdge(pt[l],pt[l+1]);				
				Vector3d vxEdge, vyEdge;
				vxEdge = pt[l+1]-pt[l];
				vxEdge.normalize();
				vyEdge = vxEdge.crossProduct(vySeg);
				if (PlaneProfile(plRings[r]).pointInProfile(lsEdge.ptMid()+vyEdge*dEps)==_kPointOutsideProfile)
					vyEdge*=-1;
				vxEdge = vyEdge.crossProduct(vySeg);	
				
				// debug
				//if (csEdges.length()==10)//>9 && csEdges.length()<19)
				//	vySeg.vis(lsEdge.ptMid(),3);
				
				// do not collect segments at floor
				if (abs(vz.dotProduct(lsEdge.ptMid()-ls.ptMid()))<dEps && vxEdge.isPerpendicularTo(vz))continue;			
				csEdges.append(CoordSys(lsEdge.ptMid(),vxEdge,vyEdge,vySeg));
				lsEdges.append(lsEdge);
			}	
		}		
	
		
	// find adjacent elements to this
		PlaneProfile ppTest = ppGross;
		ppTest.shrink(-dEps);
		//ppTest.vis(161);
	
	
	// the following loop computes the areas on contacting faces____________________element / solid loop	
	// use a different array for internal and normal elements
		Entity entTest[0], entAll[0];
		
		for (int e=0; e<elAll.length(); e++)
			entAll.append(elAll[e]);
		for (int e=0; e<entInternal.length(); e++)
			entAll.append(entInternal[e]);
		for (int e=0; e<el.length(); e++)
			entTest .append(el[e]);
		if (p>nLastRoomSeg)
		{
			entTest.setLength(0);	
			entTest = entInternal;
			//for (int e=0; e<elInternal.length(); e++)
			//	entTest .append(elInternal[e]);			
		}
		
		for (int e=0; e<entTest .length(); e++)		
		{
		// debug
			if (0)//p==4)// && e==0)
			{
				ls.ptMid().vis(2);
				entTest [e].realBody().ptCen().vis(11);
			}
	
		// the index in the elAll array
			int nInd = entAll.find(entTest[e]);
			if (nInd<0) continue;	
							
		// if the wall outline does not touch the segment continue	
			//PlaneProfile pp(plOutline[nInd]);	
			PlaneProfile pp =ppOutline[nInd];
			if (abs(vySeg.dotProduct(ls.ptMid()-pp.closestPointTo(ls.ptMid())))>dEps)
			{
				//reportNotice("\np:"+p + "	e:" + e );
				//if (p==4) entTest[e].realBody().ptCen().vis(11);
				continue;
			}	
			
			pp.intersectWith(ppTest);				
			
		// Version 3.9: potential special case internal wall covering entire outside wall
			if (pp.area()<pow(U(1),2) && p <= nLastRoomSeg)
			{
				// reasign pp
				pp =ppOutline[nInd];
				PlaneProfile ppTestPlineRoom(plRoom);
				ppTestPlineRoom.shrink(-dEps);
				pp.intersectWith(ppTestPlineRoom);
			}		
		// debug
			if (0)//p==0 && e==0)
			{
				PlaneProfile ppA = ppTest;
				PlaneProfile ppB = pp;
				ppA.transformBy(-vz*U(500));
				ppB.transformBy(-vz*U(300));
				ppA.vis(2);
				ppB.vis(3);
			}

				
		// if the outline intersects the slightly increased room	
			if (pp.area()>pow(U(1),2))	
			{			
			// the area of each element projection and it's element reference will be stored in a submap
				Map mapElement;				
							
			// create projected rectangle on room segment surface
				Body bdThis = entTest[e].realBody();
				Point3d ptExtrZ[] = bdThis.extremeVertices(vz);//(elTest[e].vecZ());
		
				Point3d ptMinMax[0];
				ptMinMax.append(pt1);ptMinMax[0].setZ(ptRef.Z());
				ptMinMax.append(pt2);ptMinMax[1].setZ(ptRef.Z()+U(20000));
				ptMinMax =pn.projectPoints(ptMinMax);
				LineSeg lsMinMax (ptMinMax[0],ptMinMax[1]);
				//lsMinMax.vis(p);
				PLine pl(vySeg);
				pl.createRectangle(lsMinMax,vxSeg,vz);
				pp=PlaneProfile(pl);
				pp.intersectWith(ppFace);
				//pp.vis(2);
				//pp.extentInDir(vxSeg).vis(p);

			// the gross area				
				if (ppSegGross[p].area()<pow(dEps,2))
					ppSegGross[p]=pp;
				else
					ppSegGross[p].unionWith(pp);	
		
			// the net area (elements only)
				ppSegNet[p]=ppSegGross[p];
				PlaneProfile ppNet =pp;	
				if (entTest[e].bIsKindOf(ElementWall()))		
				{		
					Element elThis = (Element)	entTest[e];
					if(elThis.vecZ().isParallelTo(vySeg))
					{	
						Opening op[] = elThis.opening();
						for (int o=0; o<op.length(); o++)
						{
							double dArea = op[o].plShape().area();
							double dAreaSqm = dArea/(U(1,"mm")*U(1,"mm"))/pow(1000,2);
							if (dAreaSqm<dIgnoreArea) continue;
							//op[o].plShape().vis(o);
							ppSegNet[p].joinRing(op[o].plShape(),_kSubtract);
							ppNet.joinRing(op[o].plShape(),_kSubtract);
							
						// collect the openings for this segment area				
							if (ppSegOpenings[p].area()<pow(dEps,2))
								ppSegOpenings[p]=PlaneProfile(op[o].plShape());
							else
								ppSegOpenings[p].unionWith(PlaneProfile(op[o].plShape()));							
							
						}		
					}

		
				// store the element related areas and ref
					if (pp.area()>pow(dEps,2))
					{
					// use the segMinMax as default, but try to get it from the extreme vertices as editing the grips might ruin the lsMinmax
						LineSeg lsMinMax = elThis .segmentMinMax();	
									
					// create projected rectangle on room segment surface
						Point3d ptExtrX[] = bdThis.extremeVertices(elThis .vecX());
						Point3d ptExtrY[] = bdThis.extremeVertices(elThis .vecY());
						Point3d ptExtrZ[] = bdThis.extremeVertices(elThis .vecZ());
					
						double dX, dY, dZ;
						
						if (ptExtrX.length()>1)
							dX = abs(elThis .vecX().dotProduct(ptExtrX[0]-ptExtrX[ptExtrX.length()-1]));				
						else
							dX = abs(elThis .vecX().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));
						if (ptExtrY.length()>1)		
							dY = abs(elThis .vecY().dotProduct(ptExtrY[0]-ptExtrY[ptExtrY.length()-1]));			
						else						
							dY = abs(elThis .vecY().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));				
						if (ptExtrZ.length()>1)		
							dZ = abs(elThis .vecZ().dotProduct(ptExtrZ[0]-ptExtrZ[ptExtrZ.length()-1]));
						else	
							dZ = abs(elThis .vecZ().dotProduct(lsMinMax.ptStart()-lsMinMax.ptEnd()));						
						
		
						mapElement.setEntity("Element",elThis);
						mapElement.setDouble("dX", dX/(U(1,"mm")*U(1,"mm"))*pow(10,-3));		
						mapElement.setDouble("dY", dY/(U(1,"mm")*U(1,"mm"))*pow(10,-3));	
						mapElement.setDouble("dZ", dZ/(U(1,"mm")*U(1,"mm"))*pow(10,-3));						
						mapElement.setString("Code",elThis.code());		
						mapElement.setString("Number",elThis.number());	
						mapElement.setDouble("AreaGross", pp.area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6));	
						mapElement.setDouble("AreaNet", ppNet.area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6));
						mapElement.setDouble("WallOutlineArea", elThis.plOutlineWall().area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6));				
						mapElements.appendMap("Element",mapElement);
					}						

				// show areas of the selected element
					if (elThis.number()==sShowAreas && pp.area()>pow(dEps,2))
					{				
						dpPlan.color(nColorWallGross);
						Hatch hatch("ANSI31",dHatchScale);
						hatch.setAngle(45);
						dpPlan.draw(ppSegGross[p],hatch);
						dpPlan.draw(ppSegGross[p]);
	
						dpPlan.color(nColorWallNet);
						hatch.setAngle(-45);
						dpPlan.draw(ppSegNet[p],hatch);
		
						PLine plRec(vz);
						plRec.createRectangle(LineSeg(pt1,pt2+vySeg*U(5)),vxSeg,vySeg);
						dpPlan.draw(PlaneProfile(plRec),_kDrawFilled);
					}
				}
				// END net area is element																						
			}// END if valid pp area__________________________________________________________
		}// next e element

	// calculate the net area
		ppSegNet[p]=ppSegGross[p];
		ppSegNet[p].subtractProfile(ppSegOpenings[p]);	

	// draw the segment gross area
		if (ppSegGross[p].area()>pow(dEps,2))
		{
			sTxt.formatUnit(ppSegGross[p].area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6),2,1);		
			dpPlan.color(nColorWallGross);
			dpPlan.draw(sTxt + "m²",ls.ptMid(),-vySeg.crossProduct(vz),-vySeg,0,-2);
			dWallAreaGross+=ppSegGross[p].area();
		}	
		if (ppSegNet[p].area()>pow(dEps,2))
		{
			sTxt.formatUnit(ppSegNet[p].area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6),2,1);
			dpPlan.color(nColorWallNet);
			dpPlan.draw(sTxt + "m²",ls.ptMid(),-vySeg.crossProduct(vz),-vySeg,0,-5);		
			dWallAreaNet+=ppSegNet[p].area();
		}
		
	// draw segment net area	
		dpPlan.draw(ppSegNet[p]);


	// calculate skirting. skirting will be taken from net area intersecting at floor construction height
		if (p<=nLastRoomSegForSkirting || p>nLastRoomSeg )
		{
			PLine plSkirt(vySeg);
				
		// compute the intersection of the segment with the net room outline (subtraction areas might reduce skirtings)	
			plSkirt.createRectangle(LineSeg(pt1,pt2+vySeg*U(1)),vxSeg ,vySeg);
			PlaneProfile ppRoomSkirt=ppRoomNet;
			ppRoomSkirt.intersectWith(PlaneProfile(plSkirt));
			//ppRoomSkirt.vis(p);	
				
			LineSeg lsRoomSkirt = ppRoomSkirt.extentInDir(vxSeg);
			Point3d ptSkirtStart = ls.closestPointTo(lsRoomSkirt.ptStart());
			Point3d ptSkirtEnd = ls.closestPointTo(lsRoomSkirt.ptEnd());
			//ptSkirtStart.vis(p);
			//ptSkirtEnd.vis(5);
					
			plSkirt.createRectangle(LineSeg(ptSkirtStart ,ptSkirtEnd +vz*U(20)),vxSeg ,vz);
			plSkirt.transformBy(vz*dFBA);
			//plSkirt.vis(p);
			//ppSegNet[p].extentInDir(vxSeg).vis(p);
			//ppSegNet[p].coordSys().vecZ().vis(ppSegNet[p].coordSys().ptOrg(),p);
			PlaneProfile ppSkirt(plSkirt);
			ppSkirt.intersectWith(ppSegNet[p]);
			//ppSkirt.vis(2);
			
			if (ppSkirt.area()<pow(dEps,2))continue;
			
			dpPlan.color(nColorSkirting);
			dpPlan.draw(ppSkirt,_kDrawFilled);
			plRings = ppSkirt.allRings();
	
			bIsOp=ppSkirt.ringIsOpening();
			
			for(int r=0;r<plRings.length();r++)
				if (!bIsOp[r])
				{
					LineSeg lsSkirt = PlaneProfile(plRings[r]).extentInDir(vxSeg);
					double d = abs(vxSeg.dotProduct(lsSkirt.ptStart()-lsSkirt.ptEnd()));
					dSkirtLength+=d;	
					dThisSkirtLength +=d;
				}
	
		}
	// collect segment data
		mapSegment.setInt("index", p);		
		mapSegment.setDouble("skirtLength", dThisSkirtLength);	
		mapSegment.setDouble("WallAreaGross", ppSegGross[p].area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6));	
		mapSegment.setDouble("WallAreaNet", ppSegNet[p].area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6));	

	// collect element related data
		mapSegment.setMap("Element[]",mapElements);			
		mapSegments.appendMap("segment",mapSegment);		
		
					
	}// next p segment	
// END wall segment analysis



	mapRoom.setMap("Segments[]",mapSegments);


// CEILING analysis
	PlaneProfile ppCeiling[0],ppThisCeiling;
	ppThisCeiling = bdRoom.extractContactFaceInPlane(Plane(ptRef+vz*dThisEndHeight,vz),dEps);		
	if (ppThisCeiling.area() > pow(dEps,2))
	{
		dCeilingAreaGross	+=ppThisCeiling.area();	
		ppCeiling.append(ppThisCeiling);
		//ppThisCeiling.vis(6);			
	}
	for (int e=0;e<erp.length();e++)
	{
		Vector3d vzPlane = erp[e].coordSys().vecZ();
		// validate direction for vertical planes as they might be drawn with an invalid coordSys
		if (vzPlane.isPerpendicularTo(vz))
		{
			Body bdTest(erp[e].plEnvelope(),vzPlane*U(100),1);
			bdTest.transformBy(vzPlane*dEps);
			if (bdTest.hasIntersection(bdRoom))
				vzPlane*=-1;
			//bdTest.vis(161);
		}
		//vzPlane .vis(erp[e].coordSys().ptOrg(),161);
		ppThisCeiling  = bdRoom.extractContactFaceInPlane(Plane(erp[e].coordSys().ptOrg(),vzPlane),dEps);	
		if (ppThisCeiling.area()>pow(dEps,2))
		{
			dCeilingAreaGross	+=ppThisCeiling.area();
			ppCeiling.append(ppThisCeiling );
			//ppThisCeiling.vis(6);
		}
	}
	for (int e=0;e<slab.length();e++)
	{
		Vector3d vySlab = slab[e].coordSys().vecY();	
		ppThisCeiling  = bdRoom.extractContactFaceInPlane(Plane(slab[e].coordSys().ptOrg()-vySlab*dArThicknessSlab[e],vySlab),dEps);	
		if (ppThisCeiling.area()>pow(dEps,2))
		{
			dCeilingAreaGross	+=ppThisCeiling.area();
			ppCeiling.append(ppThisCeiling );
			
		}
	}
// subtract areas
	PlaneProfile ppCeilingGross[0];
	Map mapSubtractCeiling = _Map.getMap(sArMapNames[3]);
	for (int e=0;e<ppCeiling.length();e++)	
	{
		ppCeilingGross.append(ppCeiling[e]);
		CoordSys cs = ppCeiling[e].coordSys();
		//cs.vecZ().vis(cs.ptOrg(),3);		
		for (int m=0;m<mapSubtractCeiling.length();m++)	
		{
			Entity ent = mapSubtractCeiling.getEntity(m);
			EntPLine epl = (EntPLine)ent;
			PLine plSub = epl.getPLine();
			plSub.projectPointsToPlane(Plane(cs.ptOrg(),cs.vecZ()),vz);			
			//plSub.vis(3);
			if (plSub.area()<pow(dEps,2)) continue;			
			ppCeiling[e].joinRing(plSub,nArJoinMode[3]);	
		}	
		//ppCeiling[e].vis(6);
		dCeilingAreaNet+=ppCeiling[e].area();
	}
	
// collector for edge linesegments
	LineSeg lsEdgesCeiling[0];	
	CoordSys csEdgesCeiling[0];
	
// collect edge segments	
	for (int e=0;e<ppCeiling.length();e++)	
	{
		plRings = ppCeiling[e].allRings();
		bIsOp=ppCeiling[e].ringIsOpening();	
		
		for(int r=0;r<plRings.length();r++)
		{
			Point3d pt[] = plRings[r].vertexPoints(false);
			for(int l=0;l<pt.length()-1;l++)
			{
				LineSeg lsEdge(pt[l],pt[l+1]);
				
				Vector3d vxEdge, vyEdge, vzEdge = plRings[r].coordSys().vecZ();
				vxEdge = pt[l+1]-pt[l];
				vxEdge.normalize();				
				if (_ZW.dotProduct(vzEdge)>0 && !vxEdge.isParallelTo(_ZW))
					vzEdge*=-1;
				else if (vzEdge.isPerpendicularTo(_ZW))	
					vzEdge=-plRings[r].coordSys().vecZ();					
				vyEdge = vxEdge.crossProduct(vzEdge);

				if (PlaneProfile(plRings[r]).pointInProfile(lsEdge.ptMid()+vyEdge*dEps)==_kPointOutsideProfile)
					vyEdge*=-1;
				vxEdge = vyEdge.crossProduct(vzEdge);	
				//vxEdge.vis(lsEdge.ptMid(),lsEdgesCeiling.length());
				//vyEdge.vis(lsEdge.ptMid(),3);					
				//if (e==5)			ppCeiling[e].coordSys().vecZ().vis(	lsEdge.ptMid(),3);
				
				lsEdgesCeiling.append(lsEdge);					
				csEdgesCeiling.append(CoordSys(lsEdge.ptMid(),vxEdge,vyEdge,vzEdge));
			}	
		}			
	}// next e ppCeiling
	
// collect edge segments at ceiling openings	
	CoordSys csEdgesCeilingHoles[0];
	LineSeg lsEdgesCeilingHoles[0];
	for (int e=0;e<ppCeiling.length();e++)	
	{
		//ppCeiling[e].vis(e);
		PlaneProfile ppCeilingHole = ppCeilingGross[e];
		ppCeilingHole.subtractProfile(ppCeiling[e]);
		plRings = ppCeilingHole.allRings();
		bIsOp = ppCeilingHole.ringIsOpening();
		
		for (int r=0;r<plRings .length();r++)	
			if(!bIsOp[e])
			{
				Point3d pt[] = plRings[r].vertexPoints(false);
				for(int l=0;l<pt.length()-1;l++)
				{
					LineSeg lsEdge(pt[l],pt[l+1]);
					Vector3d vxEdge, vyEdge, vzEdge = plRings[r].coordSys().vecZ();
					if (_ZW.dotProduct(vzEdge)>0)
						vzEdge*=-1;
					vxEdge = pt[l+1]-pt[l];
					vxEdge.normalize();				
					vyEdge = vxEdge.crossProduct(vzEdge);
	
					if (PlaneProfile(plRings[r]).pointInProfile(lsEdge.ptMid()+vyEdge*dEps)==_kPointOutsideProfile)
						vyEdge*=-1;
					vxEdge = vyEdge.crossProduct(vzEdge);	
					
				// these segments represent the face of a stairhole etc	
					CoordSys csRot;
					csRot.setToRotation(-90,vxEdge,lsEdge.ptMid());
					vyEdge.transformBy(csRot);
					vzEdge.transformBy(csRot);
					
					if (Vector3d(lsEdge.ptMid()-ppCeiling[e].closestPointTo(lsEdge.ptMid())).length()<dEps)	
					{
						//vxEdge.vis(lsEdge.ptMid(),6);
						//vyEdge.vis(lsEdge.ptMid(),3);					
						//vzEdge.vis(lsEdge.ptMid(),170);
						
						lsEdgesCeilingHoles.append(lsEdge);					
						csEdgesCeilingHoles.append(CoordSys(lsEdge.ptMid(),vxEdge,vyEdge,vzEdge));
					}
				}						
			}
		ppCeilingHole.vis(4);
	}
		
	// output	
	mapRoom.setDouble("CeilingAreaGross", dCeilingAreaGross/(U(1,"mm")*U(1,"mm"))/pow(1000,2) );
	mapRoom.setDouble("CeilingAreaNet", dCeilingAreaNet/(U(1,"mm")*U(1,"mm"))/pow(1000,2) );
	
// END CEILING analysis	

// collect the upper faces of internal walls to collect edges of those
	PlaneProfile ppInternalUpper[0];
	double dInternalUpperElevation[0];
	for (int i=0;i<bdInternal.length();i++)
	{
		Point3d ptInt[0];
		ptInt = bdInternal[i].extremeVertices(vz);
		ptInt = Line(_Pt0,-vz).orderPoints(ptInt);
		if (ptInt.length()>1)
		{
			PlaneProfile pp = bdInternal[i].extractContactFaceInPlane(Plane(ptInt[0],vz),dEps);	
			//pp.vis(1);
			
			// append to collection, but assure it's of same height
			double dThisHeight = vz.dotProduct(pp.coordSys().ptOrg()-ptRef);
			int nFound=-1;;
			for (int j=0;j<dInternalUpperElevation.length();j++)
				if (abs(dThisHeight-dInternalUpperElevation[j])<dEps)
				{
					nFound = j;
					break;
				}
				
			if (nFound>-1)
			{
				ppInternalUpper[nFound].unionWith(pp);	
			}
			else
			{
				ppInternalUpper.append(pp);
				dInternalUpperElevation.append(dThisHeight);						
			}	
		}
	}

	for (int i=0;i<ppInternalUpper.length();i++)			
	{	
		ppInternalUpper[i].shrink(-dEps);
		ppInternalUpper[i].shrink(dEps);
		ppInternalUpper[i].vis(161);
		plRings = ppInternalUpper[i].allRings();
		bIsOp=ppInternalUpper[i].ringIsOpening();	
		for(int r=0;r<plRings.length();r++)
		{
			Point3d pt[] = plRings[r].vertexPoints(false);
			for(int l=0;l<pt.length()-1;l++)
			{
				LineSeg lsEdge(pt[l],pt[l+1]);
				
				Vector3d vxEdge, vyEdge, vzEdge = plRings[r].coordSys().vecZ();
				if (_ZW.dotProduct(vzEdge)<0)
					vzEdge*=-1;
				vxEdge = pt[l+1]-pt[l];
				vxEdge.normalize();				
				vyEdge = vxEdge.crossProduct(vzEdge);

				if (PlaneProfile(plRings[r]).pointInProfile(lsEdge.ptMid()+vyEdge*dEps)==_kPointOutsideProfile)
					vyEdge*=-1;
				vxEdge = vyEdge.crossProduct(vzEdge);	
				//vxEdge.vis(lsEdge.ptMid(),2);
				//vyEdge.vis(lsEdge.ptMid(),3);					
				//vzEdge.vis(lsEdge.ptMid(),170);	
				lsEdges.append(lsEdge);					
				csEdges.append(CoordSys(lsEdge.ptMid(),vxEdge,vyEdge,vzEdge));
			}	
		}// next j
	}// next i
	

// START edge analysis
	Map mapEdges;
	CoordSys csEdgesThis[0],csEdgesOther[0];
	LineSeg lsEdgesThis[0], lsEdgesOther[0];
	csEdgesThis = csEdges;
	lsEdgesThis = lsEdges;
	csEdgesThis.append(csEdgesCeiling);
	lsEdgesThis.append(lsEdgesCeiling);
	csEdgesThis.append(csEdgesCeilingHoles);
	lsEdgesThis.append(lsEdgesCeilingHoles);
	
	csEdgesOther = csEdges;
	lsEdgesOther = lsEdges;	
	csEdgesOther.append(csEdgesCeiling);
	lsEdgesOther.append(lsEdgesCeiling);	
	csEdgesOther.append(csEdgesCeilingHoles);
	lsEdgesOther.append(lsEdgesCeilingHoles);
	
	
	for (int i=0;i<csEdgesThis.length();i++)
	{
		Vector3d vxI, vyI, vzI;
		vxI = csEdgesThis[i].vecX();
		vxI.normalize();
		vyI = csEdgesThis[i].vecY();
		vzI = csEdgesThis[i].vecZ();
		for (int j=0;j<csEdgesOther.length();j++)
		{
			if (i>=j)continue;
			
			Vector3d vxJ, vyJ, vzJ;
			vxJ = csEdgesOther[j].vecX();
			vyJ = csEdgesOther[j].vecY();
			vzJ = csEdgesOther[j].vecZ();
			// test if segments interfere
			double d1 = abs(vzI.dotProduct(csEdgesThis[i].ptOrg()-csEdgesOther[j].ptOrg()));
			double d2 = abs(vzJ.dotProduct(csEdgesThis[i].ptOrg()-csEdgesOther[j].ptOrg()));

			Body bdThis(lsEdgesThis[i].ptStart(),lsEdgesThis[i].ptEnd(),U(1));
			Body bdOther(lsEdgesOther[j].ptStart(),lsEdgesOther[j].ptEnd(),U(1));
			bdThis.intersectWith(bdOther);


			if (bDebugSegmentIndex && i==16)//i==28 && j == 49)
			{
				//bdOther.vis(2);
				bdThis.vis(2);				
			}
		
			Vector3d vecMitre = 	vzI+vzJ;
			vecMitre.normalize();
							
			if (d1<dEps && d2<dEps && vxI.isParallelTo(vxJ) && !vzI.isParallelTo(vzJ) && bdThis.volume()>pow(U(1),3))		
			{
				double dAngle = vyI.angleTo(vecMitre,vyI)*2;
				double dAngleJ = vyJ.angleTo(vecMitre,vyJ)*2;
				if (dAngle>360 && dAngleJ<360) dAngle=dAngleJ;
				else if (dAngle>360 && dAngleJ>360) dAngle=720-dAngle;
	
			// get common length
				Point3d ptCommon[] = bdThis.extremeVertices(vxI);
				if (ptCommon.length()<2){continue;}
				double dCommonLength = abs(vxI.dotProduct(ptCommon[0]-ptCommon[1]));	
				
			// project to segment and get mid point	
				ptCommon[0] = lsEdgesThis[i].closestPointTo(ptCommon[0]);
				ptCommon[1] = lsEdgesThis[i].closestPointTo(ptCommon[1]);
				Point3d ptCommonMid = (ptCommon[0]+ptCommon[0])/2;

				PLine plRec(vzI);
				plRec.createRectangle(LineSeg(ptCommon[0]-vyI*U(1),ptCommon[1]+vyI*U(1)),vxI,vyI);
				PlaneProfile ppI(plRec);
				plRec.createRectangle(LineSeg(ptCommon[0]-vyI*U(1),ptCommon[1]+vyI*U(1)),vxI,vyI);
				PlaneProfile ppJ(plRec);
				ppI.intersectWith(ppJ);
				LineSeg lsCommon = ppI.extentInDir(vxI);

				
			// distinguish edge types
				int bIsInside, bIsVertical;
				if (vxI.isParallelTo(_ZW)) bIsVertical =true;
				if (dAngle<=180) bIsInside=true;
				
				
				int nColorEdge=1;
				int nEdgeType=-1;
				//Alu 90°						
				if ((!bIsInside && abs(dAngle-270)<=dEps) ||
					(!bIsInside && !bIsVertical && abs(dAngle-90)<=dEps))
					nEdgeType=0;
				//Alu 135°
				else if ((!bIsInside && abs(dAngle-225)<=dEps) || 
					(!bIsInside && !bIsVertical && dAngle>=135))
					nEdgeType=1;				
				//Bewegungsfugenprofil
				else if (bIsInside && vxI.isPerpendicularTo(_ZW) && abs(dAngle-90)>dEps)
					nEdgeType=2;							
				//Papierfugendeckstreifen
				else if (bIsInside && dAngle<=180)
					nEdgeType=3;

				// postprocess edge type 2 
				if (nEdgeType==2 && vz.dotProduct(lsCommon.ptMid()-ptRef)<U(1500))
					nEdgeType=3;

			// debug to display segment index
				if (bDebugSegmentIndex)
					dpPlan.draw(i+"/"+j,lsEdgesThis[i].ptMid(),vx,vy,0,0,_kDeviceX);
			
			// debug report
				if (0)//(i==34 && j == 45) || (i==36 && j==42))// && j==32)
				{
					vzI.vis(csEdgesThis[i].ptOrg(),1);
					vzJ.vis(csEdgesThis[i].ptOrg(),7);
					vecMitre.vis(csEdgesThis[i].ptOrg(),i);//nColorEdge
					reportNotice("\nI/J:			" + i + "/" + j +
					"\nbIsInside			" + bIsInside + 
					"\nbIsVertical		" + bIsVertical + 
					"\ndAngle			" + dAngle+ 
					"\nvxI.isPerpendicularTo(_ZW)	" + vxI.isPerpendicularTo(_ZW)+
					"\nnEdgeType		" + nEdgeType+
					"\ndCommonLength		"+dCommonLength  );		
				}

					
				if (nEdgeType>-1 && nEdgeType<nColorEdges.length())
					nColorEdge = nColorEdges[nEdgeType];
				else
				{
					reportNotice("\n" + T("|undefined edge type detected|") + "\n   inside corner" + bIsInside + "\n   is vertical" + bIsVertical + "\n   angle" + dAngle);	
					reportNotice("\n" + dAngle + " " + dAngleJ);
				}			
			// draw edges
				if (!_bOnDebug)
				{
					PLine plRec;
					dpModel.color(nColorEdge);
					plRec.createRectangle(LineSeg(ptCommon[0] + vyI*U(15),
															ptCommon[1]),vxI,vyI);						
					dpModel.draw(PlaneProfile(plRec),_kDrawFilled);
					plRec.createRectangle(LineSeg(ptCommon[0] + vyJ*U(15),
															ptCommon[1]),vxI,vyJ);	
//					plRec.createRectangle(LineSeg(lsCommon.ptMid()-vxI*.5*dCommonLength + vyJ*U(15),
//															lsCommon.ptMid()+vxI*.5*dCommonLength),vxI,vyJ);
					dpModel.draw(PlaneProfile(plRec),_kDrawFilled);		
				}
				
			// vis the mitre
				//if (j==32 && i==23)
				//{
				//	reportNotice("\nj:" + i);	
				//	vecMitre.vis(csEdgesThis[i].ptOrg(),nColorEdge);
				//	bdThis.vis(i);	
				//}

			// output
				if (nEdgeType>-1 && nEdgeType<nColorEdges.length())
				{
					Map mapEdge;
					mapEdge.setDouble("length", dCommonLength,_kLength);
					mapEdge.setString("type", sArEdgeTypes[nEdgeType]);
					mapEdge.setInt("typeIndex", nEdgeType);
					mapEdges.appendMap("Edge",mapEdge);	
				// don't test any other lineseg on this edge		
					break;
				}														
			}// END common edge
		}// next j
		
	}// next i
	
	
	mapRoom.setMap("Edges[]",mapEdges);
// END edge analysis


// draw plan info
	// gross	
	Hatch hatch(sHatch,dHatchScale);
	dpPlan.draw(ppGross);
	// net
	for (int i=0;i<plSubtractFloor.length();i++)
	{
		ppNet.joinRing(plSubtractFloor[i],_kSubtract);
		dpPlanNet.draw(plSubtractFloor[i]);	
	}

	dpPlan.color(nColorFloorGross);
	if (!_bOnDebug)dpPlan.draw(ppNet,hatch);
	dpPlan.draw(bdRoom);

	String sPos = mapPropSet.getInt("Pos");
	if (sPos.length()<2) sPos = "0"+sPos;
	dpPlan.draw(sPos + " " + sRoomName,_Pt0,vx,vy,0,4.5);
	dpSchedule.draw(sPos + " " + sRoomName,_Pt0,vx,vy,0,4.5);	

	//flags
	double dXFlag = 1;
	double dYFlag = 1.5;
	double dLengthForStyle = dpPlan.textLengthForStyle("_23.5m²", sDimStyle);
	
	
	sTxt.formatUnit(ppGross.area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6),2,1);		
	dpPlan.draw(sTxt + "m²",_Pt0,vx,vy,-dXFlag,dYFlag);
	sTxt.formatUnit(ppNet.area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6),2,1);		
	dpPlan.draw(sTxt + "m²",_Pt0+vx*dLengthForStyle,vx,vy,-dXFlag,dYFlag);			

	dYFlag-= 3;
	dpPlan.color(nColorWallGross );	
	sTxt.formatUnit(dWallAreaGross /(U(1,"mm")*U(1,"mm"))*pow(10,-6),2,1);		
	dpPlan.draw(sTxt + "m²",_Pt0,vx,vy,-dXFlag,dYFlag);	
	dpPlan.color(nColorWallNet );
	sTxt.formatUnit(dWallAreaNet/(U(1,"mm")*U(1,"mm"))*pow(10,-6),2,1);		
	dpPlan.draw(sTxt + "m²",_Pt0+vx*dLengthForStyle,vx,vy,-dXFlag,dYFlag);

	dYFlag-= 3;	
	dpPlan.color(nColorCeiling );
	sTxt.formatUnit(mapRoom.getDouble("CeilingAreaGross"),2,1);		
	dpPlan.draw(sTxt + "m²",_Pt0,vx,vy,-dXFlag,dYFlag);
	sTxt.formatUnit(mapRoom.getDouble("CeilingAreaNet"),2,1);		
	dpPlan.draw(sTxt + "m²",_Pt0+vx*dLengthForStyle,vx,vy,-dXFlag,dYFlag);

	dYFlag-= 3;
	dpPlan.color(nColorSkirting);
	sTxt.formatUnit(dSkirtLength/(U(1,"mm"))*pow(10,-3),2,1);		
	dpPlan.draw(sTxt + "lfm",_Pt0,vx,vy,0,dYFlag);
		
	dpPlan.color(nColorCeiling );			
	for (int i=0;i<ppCeiling.length();i++)
		dpPlan.draw(ppCeiling[i]);	

	dpPlan.color(nColorFloorGross);


// room output
	mapRoom.setDouble("Volume", bdRoom.volume()/(U(1,"mm")*U(1,"mm")*U(1,"mm"))/pow(1000,3),_kVolume);
	mapRoom.setDouble("AreaGross",ppGross.area()/(U(1,"mm")*U(1,"mm"))/pow(1000,2),_kArea );
	mapRoom.setDouble("AreaNet", ppNet.area()/(U(1,"mm")*U(1,"mm"))/pow(1000,2),_kArea);	
	mapRoom.setDouble("WallAreaGross",dWallAreaGross /(U(1,"mm")*U(1,"mm"))/pow(1000,2) ,_kArea);
	mapRoom.setDouble("WallAreaNet", dWallAreaNet/(U(1,"mm")*U(1,"mm"))/pow(1000,2),_kArea);	
	mapRoom.setDouble("SkirtLength",  dSkirtLength /(U(1,"mm"))/1000,_kLength);
	mapRoom.setDouble("Perimeter",  plRoom.length()/(U(1,"mm"))/1000,_kLength);



	
// setting extended propSets	
	mapRoom.setMap(sPropSetName,mapPropSet);
	_Map.setMap("RoomData",mapRoom);






// Export data
	if (_bOnRecalc && _kExecuteKey==sTrigger[15])
	{
	// the output map
		Map mapIn, mapFloors, mapRoofs;
		
	// collect project data
		Map mapProject, mapProjectIn;
		// the pproject data maybe in various external files. if none of those is found collect the data from the projectXX functions
		
		// try reading the data as for baufritz 
		mapProjectIn.readFromXmlFile(_kPathDwg + "\\ProjektDaten.xml");
		if(mapProjectIn.length()>0)	
		{
			mapProject.setString("projectName",mapProjectIn.getString("Bauherr"));
			mapProject.setString("projectNumber",mapProjectIn.getString("Kaufver"));
			mapProject.setString("projectUser",mapProjectIn.getString("Name5"));		
		}
		else
		{
		// try reading the data as for lux
			String sCurPath = dwgFullName();
			String sDwgName = dwgName();
			sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
			String sPath;
			// only if parent folder possible
			if (sCurPath.length() > 6)
			{
			// find parent
				int n;
				for (int i = 0; i < sCurPath.length(); i++)
				{
					n = sCurPath.find("\\",i);
					if (n == -1)	break;
					sPath = sCurPath.left(n);
				}
			}		
			mapProjectIn.readFromXmlFile(sPath + "\\Stammdat.xml");	
			if (mapProjectIn.length()<1)
			{
				mapProject.setString("projectName",projectName());
				mapProject.setString("projectNumber",projectNumber());
				mapProject.setString("projectStreet",projectStreet());
				mapProject.setString("projectCity",projectCity());
				mapProject.setString("projectComment",projectComment());
				mapProject.setString("projectUser",projectUser());
				mapProject.setString("projectName",projectName());
			}	
		// all tries have failed, go for the standard data		
			else
			{
				mapProject.setString("projectName",mapProjectIn.getString("Bauherr"));
				mapProject.setString("projectNumber",mapProjectIn.getString("Kaufver"));
				mapProject.setString("projectUser",mapProjectIn.getString("Name5"));											
			}
		}
		
		// collect all grouped roofplanes
		Group grAll[] = Group().subGroups(false);
		ERoofPlane erpAll[0];
		for (int g=0;g<grAll.length();g++)
		{
			Entity entErp[] = grAll[g].collectEntities(true,ERoofPlane(),_kModelSpace);
			for (int e=0;e<entErp.length();e++)
			{
				Map mapRoof;
			   ERoofPlane erp =(ERoofPlane)entErp[e]; 
				// store area in m²
			   double dArea = erp.plEnvelope().area()/(U(1,"mm")*U(1,"mm"))*pow(10,-6);
			   String sCode = erp.code();
				mapRoof.setEntity("ERoofPlane", erp);
				mapRoof.setString("Code", sCode);
				mapRoof.setDouble("AreaGross", dArea);
				mapRoofs.appendMap("ROOFPLANE", mapRoof);	
			}
		}		
		
		// collect data of all rooms
		Group grRooms(grRoom.namePart(0));
		Entity ents[0];
		ents =	grRooms.collectEntities(true, TslInst(), _kModelSpace);
		for (int i=0;i<ents.length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
			if (tsl.bIsValid() && tsl.scriptName() == scriptName() && tsl.opmName().find("Report",0)<0)
			{
				String sThisLevel = tsl.map().getString("level");
				//reportNotice("\nlevel: " + sThisLevel);
				Map mapFloor = mapFloors.getMap(sThisLevel);
				Map mapRooms= mapFloor.getMap("Room[]");
				Map mapRoom = tsl.map().getMap("RoomData");
				mapRooms.appendMap("Room",mapRoom);
				mapFloor.setMap("Room[]",mapRooms);
				mapFloor.setString("Name",sThisLevel);
				mapFloors.setMap(sThisLevel ,mapFloor);
			}	
		}
		mapIn.setString("Template","hsbRaum");
		mapIn.setMap("Floor[]",mapFloors);
		mapIn.setMap("Roofplane[]",mapRoofs);
		mapIn.setMap("Project",mapProject);

		String sFileName =_kPathDwg +"\\"+ scriptName() + ".dxx";

		Map mapOut = callDotNetFunction2(strAssemblyPath, strType, strFunction, mapIn );
		//reportNotice("\n"+mapOut + "\nAssembly:" + strAssemblyPath + "\nType:"+strType+"\nFunction:" + strFunction + "\nmapIn:"+mapIn);
		//mapIn.writeToDxxFile(sFileName);		
	}	
// create schedule table
	if (_bOnRecalc && _kExecuteKey==sTrigger[16])
	{	
	// reset arrays
		ptAr.setLength(0);
		entAr.setLength(0);
		mapTsl = Map();
		
	// selection of room tsl's	
		PrEntity ssE(T("|Select Room(s)|"), TslInst());
  		Entity ents[0];
		if (ssE.go())
	   	ents= ssE.set();
		ents.append(_ThisInst);


	// validate sset
		for (int i=0;i<ents.length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
		// exclude non room tsl's
			if (!tsl.bIsValid() || tsl.scriptName()!=scriptName() || tsl.map().getInt("Mode")!=1){continue;}	
			entAr.append(ents[i]);	
		}
		
	// insertion point and width	
		ptAr.append(getPoint(T("|Insertion Point|")));
		PrPoint ssP(TN("|Select next point to determine width|") ,ptAr[0]); 
		Point3d pt = ptAr[0];
		if (ssP.go()==_kOk)
			pt = ssP.value();
		// make sure it has a width in X
		if (vx.dotProduct(pt-ptAr[0])<=0)
			pt = ptAr[0]+vx*U(1000);
		ptAr.append(pt); 

	// create schedule tsl
		mapTsl.setInt("Mode",2);
		mapTsl.setString("level",grRoom.name());
		if (entAr.length()>0)
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance				
		
	}
	// statistics message
	if (bShowStatistics)
		reportNotice("\n      " + T("|done|"));
	
	
}// end room mode	








// START schedule table mode________________________________________________________________________________SCHEDULE_____________
else if (nMode==2)
{
	setOPMKey("Report");
	if (_DimStyles.find(sDimStyle)<0 && _DimStyles.length()>0)sDimStyle.set(_DimStyles[0]);


// the schedule should not have the hsbRaumTsl propSet
	if (_ThisInst.attachedPropSetNames().find(sPropSetName)>-1)
		_ThisInst.removePropSet(sPropSetName );

// vecs
	Vector3d vx,vy,vz;
	vx = _XW;
	vy=_YW;
	vz=_ZW;	
	
// Display
	dpPlan.color(nColor);
	dpPlan.dimStyle(sDimStyle);
	dpSchedule.color(nColor);
	dpSchedule.dimStyle(sDimStyle);
	dpSchedule.addViewDirection(vz);
	
	
// make sure we have at least one grip with an x offset to _Pt0
	if (_PtG.length()<1)
		_PtG.append(_Pt0+vx*U(1000));	
	if(vx.dotProduct(_PtG[0]-_Pt0)<dEps)
		_PtG[0] = _Pt0+vx*U(1000);	
	
// relocate 
	_PtG[0] = _PtG[0]-vy*vy.dotProduct(_PtG[0]-_Pt0);	
	


// get floor group from map and assign instance	
	String sLevel = _Map.getString("level");
	Group gr(sLevel);
	if (!gr.bExists())
		gr.dbCreate();
	gr.addEntity(_ThisInst,true);

	
// add triggers		
	String sTrigger[] = {T("|Add/Remove Room|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	

// internal elements
	Map mapInternalElements = _Map.getMap("internalElements");

// trigger 0: Add/Remove room 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0])
	{
	// selection of room tsl's	
		PrEntity ssE(T("|Select Room(s)|"), TslInst());
  		Entity ents[0];
		if (ssE.go())
	   	ents= ssE.set();		
		
	// validate and add/remove	
		for (int i=0;i<ents.length();i++)
		{
			TslInst tsl = (TslInst)ents[i];
			if (!tsl.bIsValid() || tsl.scriptName()!=scriptName() || tsl.map().getInt("Mode")!=1){continue;}	
			int n = _Entity.find(ents[i]);
			if (n<0)
				_Entity.append(ents[i]);
			else
				_Entity.removeAt(n);
		}		
	}	
	
		
// declare array of rooms
	TslInst tslRoom[0];
	
// validate sset
	int nVob=-1;
	int bAlert;
	for (int i=0;i<_Entity.length();i++)
	{
		Entity ent = _Entity[i];
		TslInst tsl = (TslInst)ent;
	// exclude non room tsl's
		if (!tsl.bIsValid() || (!_bOnDebug && tsl.scriptName()!=scriptName()) || tsl.map().getInt("Mode")!=1){continue;}	
		
		int nThisVob = sArNY.find(tsl.propString(2));
		if (nVob<0) 
			nVob = nThisVob;
		else if (nVob>-1 && nVob!=nThisVob)
		{
			tsl.setPropString(2,sArNY[nVob]);
			bAlert=true;
		}
		tslRoom.append(tsl);		
	}	
	
// validate the posnum and room name
	int nArPos[0];
	String sArRoomNames[0];
	
	for (int i=0;i<tslRoom.length();i++)
	{	
	// get the individual room map
		Map mapTsl = tslRoom[i].map();
		Map mapRoom = mapTsl.getMap("RoomData");	
		
	// the propSet map		
		Map mapThis = tslRoom[i].getAttachedPropSetMap(sPropSetName);
		int nThisPos = mapThis.getInt("Pos");
		int bSetProperty;
		if (nThisPos<1)
		{
			nThisPos=1;
			bSetProperty=true;
		}

		int n=0;
		
		while (n<tslRoom.length() || nArPos.find(nThisPos)<0)
		{
			if (nArPos.find(nThisPos)<0)
			{
				nArPos.append(nThisPos);
				break;	
			}
			else
			{
				nThisPos++;
				bSetProperty=true;	
			}
			n++;	
		}
		
		if (bSetProperty)	
		{		
			mapThis.setInt("Pos",nThisPos);
			if (tslRoom[i].bIsValid())
			{											
				int nSet = tslRoom[i].setAttachedPropSetFromMap(sPropSetName,mapThis);
			}
		}
		
	// set the individual room map	
		sArRoomNames.append(mapThis.getString("Name"));
		mapRoom.setMap(sPropSetName, mapThis);	
		mapTsl.setMap("RoomData",mapRoom);
		tslRoom[i].setMap(mapTsl);				
	}		
	
// alert user if VOB settings vary between rooms
	if (bAlert && nVob>-1)
		reportNotice("\n"+ T("|Note|") + ": " + scriptName()+"\n" + T("|VOB settings vary.|") + " " + T("|All selected rooms set to VOB|") + " " + sArNY[nVob]);	
	
// column definitions NOTE: all arrays must be of same length
	double dColWidth[] = {U(50),U(100),U(80),U(80),U(80),
								 U(80),U(120),U(100),U(80),U(80),
								 U(100),U(80),U(80),U(80)};
	String sColHeader[] = {T("|Pos|"),T("|Name|"),T("|brutto|")+" [m²]",T("|netto|")+ " [m²]",T("|Umfang [m]|"),
								  T("|Sockel [m]|"), T("|Belag|"),T("|Material|"),T("|brutto|")+ " [m²]",T("|netto|")+ " [m²]",
								  T("|Material|"), T("|brutto|")+ " [m²]",T("|netto|")+ " [m²]", T("|[m³]|")};	
	String sColParentHeader[] = {T("|Allgemein|"),T("|Allgemein|"),T("|Flooring|"),T("|Flooring|"),T("|Flooring|"),
								  T("|Flooring|"),T("|Flooring|"),T("|Wall|"),T("|Wall|"),T("|Wall|"),
								  T("|Ceiling|"),T("|Ceiling|"),T("|Ceiling|"), T("|Kubatur|")};	
	int nColDataIndex[] = {0,1,2,3,4,5,6,7,8,9,10,11,12,13};	
	
// flag a  column which is not desired by -1
	int nColIndex[] = {0,1,2,3,4,5,6,7,8,9,10,11,12,13};							

// override header if wall area to be displayed after VOB
	if (nVob==1) sColHeader[9] = "net. m²(VOB)";

// order column definitions by index (by now the index is hardcoded, but maybe not in the future
	for (int i=0;i<nColIndex.length();i++)
	{
		for (int j=0;j<nColIndex.length()-1;j++)	
		{
			if (nColIndex[j]>nColIndex[j+1])
			{
				dColWidth.swap(j,j+1);
				sColHeader.swap(j,j+1);
				sColParentHeader.swap(j,j+1);
				nColIndex.swap(j,j+1);		
				nColDataIndex.swap(j,j+1);
			}
		}
	}

// get max width
	double dMaxWidth;
	for (int i=0;i<nColIndex.length();i++)
		if (nColIndex[i]>-1)
		{
			dMaxWidth+=dColWidth[i];		
		}

// brut width
	double dWidthGross = vx.dotProduct(_PtG[0]-_Pt0);
	double dFactor = dWidthGross/dMaxWidth;
	

	double dLf = U(25)*dFactor;
	double dTxtH = dLf*.3;
	dpPlan.textHeight(dTxtH);
	dpSchedule.textHeight(dTxtH);
	//dpPlan.draw(PLine(_Pt0,_Pt0+vx*(U(100)*dFactor)));
	//dpPlan.draw("Umfang [m²]", _Pt0,vx,vy,1,0);
	
	PLine plRec(vz);

// order collected rooms by posnum //alphabeticaly
	for (int i=0;i<tslRoom.length();i++)
		for (int j=0;j<tslRoom.length()-1;j++)	
			//if (sArRoomNames[j]>sArRoomNames[j+1])
			if (nArPos[j]>nArPos[j+1])
			{
				tslRoom.swap(j,j+1);
				nArPos.swap(j,j+1);
			}

// draw header
	double dX,dY=dLf;
	Point3d ptRef = _Pt0;
	Point3d ptRef2 = _Pt0;
	for (int i=0;i<nColIndex.length()-1;i++)
	{
		if (nColIndex[i]<0){continue;}

		int bDraw;
		if (dX==0)
		{	
			dX=dColWidth[i];
			if (sColParentHeader[i]!=sColParentHeader[i+1])
				bDraw=true;
		}
		else if (sColParentHeader[i]==sColParentHeader[i+1])
		{
			dX+=dColWidth[i];
		}
		else
		{
			dX+=dColWidth[i];
			bDraw=true;
		}
	
	// draw parent header		
		if(bDraw)
		{ 
			dX*=dFactor;
			LineSeg ls(ptRef,ptRef+vx*dX-vy*dY);
			ls.ptMid().vis(i);
			ptRef.transformBy(vx*dX);
			
			plRec.createRectangle(ls,vx,vy);
			dpPlan.draw(plRec);
			dpPlan.draw(sColParentHeader[i],ls.ptMid(),vx,vy,0,0);	
			dpSchedule.draw(plRec);
			dpSchedule.draw(sColParentHeader[i],ls.ptMid(),vx,vy,0,0);	
			dX=0;
		}
		{
			LineSeg ls(ptRef2,ptRef2+vx*dColWidth[i]*dFactor-vy*dY);
			ls.transformBy(-vy*dLf);
			plRec.createRectangle(ls,vx,vy);
			dpPlan.draw(plRec);
			dpPlan.draw(sColHeader[i],ls.ptMid(),vx,vy,0,0);	
			dpSchedule.draw(plRec);
			dpSchedule.draw(sColHeader[i],ls.ptMid(),vx,vy,0,0);
			ptRef2.transformBy(vx*dColWidth[i]*dFactor)	;		
		}
		
	// draw last parent header		
		if (i==nColIndex.length()-2)
		{
			dX+=dColWidth[i+1]*dFactor;
			LineSeg ls(ptRef,ptRef+vx*dX-vy*dY);
			ls.ptMid().vis(i+1);
			ptRef.transformBy(vx*dX*dFactor);
			
			plRec.createRectangle(ls,vx,vy);
			
			dpPlan.draw(plRec);
			dpPlan.draw(sColParentHeader[i+1],ls.ptMid(),vx,vy,0,0);	
			dpSchedule.draw(plRec);
			dpSchedule.draw(sColParentHeader[i+1],ls.ptMid(),vx,vy,0,0);	
			
			dX=0;
			
			{
			LineSeg ls(ptRef2,ptRef2+vx*dColWidth[i+1]*dFactor-vy*dY);
			ls.transformBy(-vy*dLf);
			plRec.createRectangle(ls,vx,vy);
			
			dpPlan.draw(plRec);
			dpPlan.draw(sColHeader[i+1],ls.ptMid(),vx,vy,0,0);	
			dpSchedule.draw(plRec);
			dpSchedule.draw(sColHeader[i+1],ls.ptMid(),vx,vy,0,0);				
			
			ptRef2.transformBy(vx*dColWidth[i+1])	;		
			}
			
		}		
	}

// draw data
	ptRef = _Pt0-vy*2*dLf;
	ptRef.vis(3);
	double ddX = dTxtH;
	double dTotals[nColIndex.length()];
	for (int i=0;i<tslRoom.length();i++)
	{
		for (int j=0;j<nColIndex.length();j++)
		{
			if (nColIndex[j]<0){continue;}		
			double dX = dColWidth[j]*dFactor;
			LineSeg ls(ptRef,ptRef+vx*dX-vy*dY);
			double dFlagX = 1;
			String s;
			double d;
			Point3d pt;
			Map mapRoom = tslRoom[i].map().getMap("RoomData");
			Map mapPropSet = mapRoom.getMap(sPropSetName);
			
		// pos	
			if (nColDataIndex[j]==0)
			{
				s = mapPropSet .getInt("Pos");
				if (s.length()<2) s="0"+s;
				if (s.length()<3) s="0"+s;
				dFlagX = 0;
				pt = ls.ptMid();	
			}
		// name	
			else if (nColDataIndex[j]==1)
			{
				s = mapPropSet .getString("Name");
				pt = ptRef-vy*.5*dY + vx*ddX;	
			}
		// floor area gross	
			else if (nColDataIndex[j]==2)
			{
				d=mapRoom.getDouble("AreaGross");
				dTotals[j]+=d;
				s.formatUnit(d,2,2);
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;	
			}
		// floor area net	
			else if (nColDataIndex[j]==3)
			{
				d=mapRoom.getDouble("AreaNet");
				dTotals[j]+=d;
				s.formatUnit(d,2,2);
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;	
			}
		// perimater	
			else if (nColDataIndex[j]==4)
			{
				d=mapRoom.getDouble("Perimeter");
				s.formatUnit(d,2,1);
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;	
			}
		// skirting	
			else if (nColDataIndex[j]==5)
			{
				d=mapRoom.getDouble("SkirtLength");
				dTotals[j]+=d;
				s.formatUnit(d,2,1);
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;	
			}
		// floor material	
			else if (nColDataIndex[j]==6)
			{
				s=mapPropSet .getString("Bodenbelag");
				pt = ptRef-vy*.5*dY + vx*(ddX);
				dFlagX = 1;	
			}
		// wall material	
			else if (nColDataIndex[j]==7)
			{
				s=mapPropSet .getString("Wandmaterial");
				pt = ptRef-vy*.5*dY + vx*(ddX);
				dFlagX = 1;	
			}
		// wall area gross	
			else if (nColDataIndex[j]==8)
			{				
				d=mapRoom.getDouble("WallAreaGross");
				dTotals[j]+=d;
				s.formatUnit(d,2,2);
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;
			}			
		// wall area net	
			else if (nColDataIndex[j]==9)
			{
				d=mapRoom.getDouble("WallAreaNet");
				dTotals[j]+=d;
				s.formatUnit(d,2,2);				
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;
			}
		// ceiling material	
			else if (nColDataIndex[j]==10)
			{
				s=mapPropSet .getString("Deckenmaterial");
				pt = ptRef-vy*.5*dY + vx*(ddX);
				dFlagX = 1;	
			}
		// ceiling area gross	
			else if (nColDataIndex[j]==11)
			{
				d=mapRoom.getDouble("CeilingAreaGross");
				dTotals[j]+=d;
				s.formatUnit(d,2,2);						
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;
			}			
		// ceiling area net	
			else if (nColDataIndex[j]==12)
			{
				d=mapRoom.getDouble("CeilingAreaNet");
				dTotals[j]+=d;
				s.formatUnit(d,2,2);					
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;
			}
		// volume	
			else if (nColDataIndex[j]==13)
			{
				d=mapRoom.getDouble("Volume");
				dTotals[j]+=d;
				s.formatUnit(d,2,3);	
				pt = ptRef-vy*.5*dY + vx*(dX-ddX);
				dFlagX = -1;
			}
			
			Point3d(ptRef+vx*(dX)-vy*.5*dLf).vis(2);
			plRec.createRectangle(ls,vx,vy);
			
			dpPlan.draw(s,pt,vx,vy,dFlagX,0);
			dpPlan.draw(plRec);			
			dpSchedule.draw(s,pt,vx,vy,dFlagX,0);
			dpSchedule.draw(plRec);
						
		// col feed
			ptRef.transformBy(vx*dX);	
		}
		ptRef.transformBy(-vy*dLf);
		ptRef.transformBy(vx*vx.dotProduct(_Pt0-ptRef));
		//	
	}	
// write totals

	for (int i=0;i<dTotals.length();i++)
	{
			
		if (nColIndex[i]<0){continue;}		
		double dX = dColWidth[i]*dFactor;
		LineSeg ls(ptRef,ptRef+vx*dX-vy*dY);
		double dFlagX = -1;
		String s;
		Point3d pt;
		plRec.createRectangle(ls,vx,vy);
		dpPlan.draw(plRec);
		dpSchedule.draw(plRec);
								
		if (dTotals[i]>0)
		{
			s.formatUnit(dTotals[i],2,2);
			pt = ptRef-vy*.5*dY + vx*(dX-ddX);
			pt.vis(4);
			dpPlan.draw(s,pt,vx,vy,dFlagX,0);	
			dpSchedule.draw(s,pt,vx,vy,dFlagX,0);	
		}
	// col feed
		ptRef.transformBy(vx*dX);		
		
	}// next i total
	ptRef.transformBy(-vy*dLf);
	ptRef.transformBy(vx*vx.dotProduct(_Pt0-ptRef));

}// end schedule table mode	


















#End
#BeginThumbnail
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
EBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`/_V8HH
`












#End
