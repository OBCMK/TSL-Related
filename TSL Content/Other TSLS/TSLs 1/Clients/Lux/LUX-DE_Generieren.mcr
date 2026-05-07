#Version 8
#BeginDescription
/// Version 1.23   19.03.2010   th@hsbCAD.de  
/// - Randbalkenbohrung wird für alle Stäbe vom Typ Randbalken (Perimeter Lumber) mit dem Katalogeintrag
/// 'Standard' ausgeführt
/// - Vorbelegung des Katalogeintrages für Sparlattung durch Stammdaten

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 23
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL generiert die Konstruktion eines Deckenelementes 
/// basierend auf der TSL-Detailbibliothek
/// </summary>

/// <remark Lang=de>
/// Restiktive Abhängigkeiten zu allen LUX-DE_xxx TSL's
/// </remark>

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// Version 1.23   19.03.2010   th@hsbCAD.de  
/// - Randbalkenbohrung wird für alle Stäbe vom Typ Randbalken (Perimeter Lumber) mit dem Katalogeintrag
/// 'Standard' ausgeführt
/// Version 1.22   18.03.2010   th@hsbCAD.de  
/// - Vorbelegung des Katalogeintrages für Sparlattung durch Stammdaten
/// Version 1.21   21.01.2010   th@hsbCAD.de  
/// - Übersetzung korrigiert
/// Version 1.20   13.11.2009   th@hsbCAD.de
/// Version 1.19   12.11.2009   th@hsbCAD.de
/// Füllholzbohrungen aus XML
/// Version 1.18   22.10.2009   th@hsbCAD.de
/// Version 1.17   01.10.2009   th@hsbCAD.de
/// bugfix
/// Version 1.16   17.02.2009   th@hsbCAD.de
///    - Erkennung von seitlichen Details auch über Definition der Abhängigkeiten aus Detail
/// Version 1.15   30.01.2009   th@hsbCAD.de
///    - Beschreibung ergänzt
///    - neue Eigenschaft 'Katalogname LUX-DE_Sparlattung': wird ein gültiger Katalogname für dieses
///      TSL angegeben, wird die Sparlattung beim Generieren erzeugt
///    - erfordert hsbCAD 2009 oder höher
/// Version 1.14   14.08.2008   AL
///        Vorgaben geä.
/// Version 1.13   13.03.2008   th@hsbCAD.de
/// Version 1.12   15.02.2008   th@hsbCAD.de
///    - seitliche Details integriert
/// Version 1.11   14.02.2008   th@hsbCAD.de
/// Version 1.9   14.02.2008   th@hsbCAD.de
///    - statischer Schnitt ergänzt
/// Version 1.8   01.02.2008   th@hsbCAD.de
/// Version 1.7   31.01.2008   th@hsbCAD.de
/// Version 1.6   26.01.2008   th@hsbCAD.de
/// Version 1.5   25.01.2008   th@hsbCAD.de
/// Version 1.4   08.01.2008   th@hsbCAD.de





// basics and prop
	U(1,"mm");
	int nDebug = false;
	int nReportDebug = 1;
	
	String sDesc = T("|Separate multiple entries by|") + "';'";
	PropString sThick0(0,"",T("|Thickness|") + " " + T("|top|"));
	PropString sLength0(1,"","   " + T("|Length|"));
	PropString sWidth0(2,"","   " + T("|Width|"));
	PropString sMat0(3,"","   " + T("|Material|"));
	PropString sGrade0(4,"","   " + T("|Grade|"));
	PropString sColor0(5,"","   " + T("|Color|"));		
	PropString sThick1(6,"",T("|Thickness|") + " " + T("|bottom|"));
	PropString sLength1(7,"","   " + T("|Length|") + " ");
	PropString sWidth1(8,"","   " + T("|Width|") + " ");
	PropString sMat1(9,"","   " + T("|Material|") + " ");
	PropString sGrade1(10,"","   " + T("|Grade|") + " ");
	PropString sColor1(11,"","   " + T("|Color|") + " ");		

	PropString sCatalogLath(12,"",("Katalogname LUX-DE_Sparlattung"));	
	//PropString sCatalogFloorDrill(13,"",("Katalogname LUX-DE_Deckenbohrung"));		
	
	sMat0.setDescription(sDesc);
	sMat1.setDescription(sDesc);
	sGrade0.setDescription(sDesc);
	sGrade1.setDescription(sDesc);
	sThick0.setDescription(sDesc);
	sThick1.setDescription(sDesc);
	sColor0.setDescription(sDesc);
	sColor1.setDescription(sDesc);
	sLength0.setDescription(sDesc);
	sLength1.setDescription(sDesc);
	sWidth0.setDescription(sDesc);
	sWidth1.setDescription(sDesc);	

// query stammdaten
	String sCurPath = dwgFullName();
	String sDwgName = dwgName();
	sCurPath = sCurPath.left(sCurPath.length() - sDwgName.length()-5);
	String sParPath;
	
	// only if parent folder possible
	if (sCurPath.length() > 6)
	{
	// find parent
		int n;
		for (int i = 0; i < sCurPath.length(); i++)
		{
			n = sCurPath.find("\\",i);
			if (n == -1)
				break;
			sParPath = sCurPath.left(n);
		}
	}
	// Map
	Map mapStammdat;		
	mapStammdat.readFromXmlFile(sParPath + "\\Stammdat.xml");
	

// query catalog
	String sDetailPath= _kPathHsbWallDetail+ "\\\\LUX-DetailCatalog.xml";		
	String sProjectPath = dwgFullName().left(dwgFullName().length() - dwgName().length()-5)+ "\LUX-ProjectDetailCatalog.xml";
	
	Map mapProj, mapComp;
	mapProj.readFromXmlFile(sProjectPath);	
	mapComp.readFromXmlFile(sDetailPath);
	
	// append map entries to global map, if entry is already in map ignore
	Map map2Add = mapComp;
	for (int m=0;m<2;m++)
	{
		for (int i=0; i < map2Add.length();i++)
		{
			// if the entry at this index is of type (map,dbl...)  and the global map does not have this
			if (map2Add.hasMap(i) && !_Map.hasMap(map2Add.keyAt(i)))
				_Map.setMap(map2Add.keyAt(i),map2Add.getMap(i));		
			if (map2Add.hasInt(i) && !_Map.hasInt(map2Add.keyAt(i)))
				_Map.setInt(map2Add.keyAt(i),map2Add.getInt(i));	
			if (map2Add.hasDouble(i) && !_Map.hasDouble(map2Add.keyAt(i)))
				_Map.setDouble(map2Add.keyAt(i),map2Add.getDouble(i));	
			if (map2Add.hasString(i) && !_Map.hasString(map2Add.keyAt(i)))
				_Map.setString(map2Add.keyAt(i),map2Add.getString(i));									
			if (map2Add.hasEntity(i) && !_Map.hasEntity(map2Add.keyAt(i)))
				_Map.setEntity(map2Add.keyAt(i),map2Add.getEntity(i));	
		}
		map2Add = mapProj;
	}	


/*
// query project catalog and append to _Map
		
	Map mapProj;
	mapProj.readFromXmlFile(sProjectPath);
	for (int i=0; i < mapProj.length();i++)
	{
		if (mapProj.hasMap(i))
			_Map.setMap(mapProj.keyAt(i),mapProj.getMap(i));	
		if (mapProj.hasInt(i))
			_Map.setInt(mapProj.keyAt(i),mapProj.getInt(i));	
		if (mapProj.hasDouble(i))
			_Map.setDouble(mapProj.keyAt(i),mapProj.getDouble(i));	
		if (mapProj.hasString(i))
			_Map.setString(mapProj.keyAt(i),mapProj.getString(i));							
	}*/
		
// on insert
	if (_bOnInsert)
	{
		//sCatalogFloorDrill.set(mapStammdat.getString("FUELLHOLZBOHR"));
		//if (insertCycleCount()>1) { eraseInstance(); return; }
		
	// preset the properties from last used	
		setPropValuesFromCatalog(T("|_LastInserted|"));
		
	// preset the catalog entries for the lath distribution
		String sArCatalogLath[] = {"Standard", "Federschiene"};	
		if (mapStammdat.getString("FEDERSCHIENE_DECKE").makeUpper() == "JA")
			sCatalogLath.set(sArCatalogLath[1]);
		else
			sCatalogLath.set(sArCatalogLath[0]);			
	
		showDialogOnce("---");//T("|_Default|"));
		PrEntity ssE(T("|Select a roofelement, openings and all beams to assign|"), ElementRoof());
		ssE.addAllowedClass(Beam());	
		ssE.addAllowedClass(OpeningRoof());	
		ElementRoof el;
		while(_Element.length()<1)
		{
			if (ssE.go())
			{
				Entity ents[0];
			   ents = ssE.set();
				for (int i = 0; i < ents.length(); i++)
				{
					if(ents[i].bIsKindOf(ElementRoof()))
					{
						ElementRoof el = (ElementRoof )ents[i];
						_Element.append(el);
					}	
					if(ents[i].bIsKindOf(Beam()))
					{
						Beam bm = (Beam)ents[i];
						_Beam.append(bm);
					}	
					if(ents[i].bIsKindOf(OpeningRoof()))
						_Entity.append(ents[i]);	
				}	
			}
			else	
				break;
		}
		for (int i = 0; i < _Beam.length(); i++)
			_Beam[i].assignToElementGroup(_Element[0], TRUE,0, 'Z');
		//reportNotice("\nappended:" + _Beam.length());	
		return;	
	}// end on insert
//____________________________________________________________________________________________________________________		
// declare standards
	if (_Element.length() < 1)
	{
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
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	PLine plShape = el.plEnvelope();

	assignToElementGroup(el, TRUE,0, 'E');		
	
	Beam bm[0];
	bm = _Beam;

// collect openings from Entity
	PlaneProfile ppOp;
	for (int i=0; i<_Entity.length(); i++)
		if (_Entity[i].bIsKindOf(OpeningRoof()))
		{
			Entity ent = _Entity[i];
			OpeningRoof op = (OpeningRoof)ent;
			ppOp.joinRing(op.plShape(),_kAdd);
		}
	
	ppOp.vis(6);	

// build mat/thick/color/grade arrays
	double dArThick0[0], dArThick1[0],dArLength0[0], dArLength1[0],dArWidth0[0], dArWidth1[0];
	String sArMat0[0], sArMat1[0], sArGrade0[0], sArGrade1[0];
	int nArColor0[0],nArColor1[0];
	String sList;
	sList = sThick0;
	for (int i = 0; i < 12; i++)
	{
		while (sList.length()>0 || sList.find(";",0)>-1)
		{
			String sToken = sList.token(0);	
			sToken.trimLeft();
			sToken.trimRight();		
			sToken.makeUpper();
			double dToken = sToken.atof();
			int nToken = sToken.atoi();
			if (i==0 && dToken > 0)			dArThick0.append(dToken);
			else if (i==1)					dArThick1.append(dToken);
			else if (i==2)					sArMat0.append(sToken);			
			else if (i==3)					sArMat1.append(sToken);	
			else if (i==4)					sArGrade0.append(sToken);	
			else if (i==5)					sArGrade1.append(sToken);	
			else if (i==6 && nToken > -3)	nArColor0.append(nToken);	
			else if (i==7 && nToken > -3)	nArColor1.append(nToken);
			else if (i==8 && dToken >= 0)	dArLength0.append(dToken);
			else if (i==9 && dToken >= 0)	dArLength1.append(dToken);
			else if (i==10 && dToken >= 0)	dArWidth0.append(dToken);
			else if (i==11 && dToken >= 0)	dArWidth1.append(dToken);

			int x = sList.find(";",0);
			sList.delete(0,x+1);
			sList.trimLeft();	
			if (x==-1)
				sList = "";	
		}
		if (i == 0)	sList = sThick1;
		else if (i == 1)	sList = sMat0;
		else if (i == 2)	sList = sMat1;
		else if (i == 3)	sList = sGrade0;
		else if (i == 4)	sList = sGrade1;
		else if (i == 5)	sList = sColor0;								
		else if (i == 6)	sList = sColor1;							
		else if (i == 7)	sList = sLength0;	
		else if (i == 8)	sList = sLength1;	
		else if (i == 9)	sList = sWidth0;	
		else if (i == 10)sList = sWidth1;							
	}
	

// declare tsl props zone 0 (pfettenkopf)
	TslInst tsl;
	Vector3d vecUcsX = vx;
	Vector3d vecUcsY = vy;
	Beam lstBeams[1];
	Entity lstEnts[0];
	int lstPropInt[0];
	double lstPropDouble[2];
	String lstPropString[2];
	Point3d lstPoints[1];

	lstPropDouble[0] = 0;	//dHeightReduction
	lstPropDouble[1] = 0;	//dLengthReduction
	
	lstPropString[0] = "Nr.1";
	lstPropString[1] = "keine";
	


	
// collect edges
	ElemRoofEdge edges[] = el.elemRoofEdges();	
	
	// loop edges	
	for (int e = 0; e < edges.length(); e++)
	{	
		// get edge detail
		double dX;
		Map mapDetail;
		if (edges[e].constrDetail() != "")
		{
			mapDetail = _Map.getMap(edges[e].constrDetail());
			//if (nDebug ) 	
			reportNotice("\nAnalyzing edge " + e + " " + edges[e].constrDetail() + "...");
		}
		Map mapZone = mapDetail.getMap("Zone0");
		dX = mapZone.getDouble("dX");

		// the coordsys of the edge
		Vector3d vxEdge = vz.crossProduct(edges[e].vecDir());
		Vector3d vyEdge = edges[e].vecDir();
		Vector3d vzEdge = vz;	
		vxEdge.vis((edges[e].ptNode()+edges[e].ptNodeOther())/2,e);
		PLine pl(edges[e].ptNode(),edges[e].ptNodeOther());

		// create a ring pp to collect all relevant beams
		PLine plRec(vz);
		plRec.createRectangle(LineSeg(edges[e].ptNode()-vxEdge * U(1),edges[e].ptNodeOther()+vxEdge * U(1)), vyEdge,vxEdge);
		PlaneProfile ppEdge(plRec);		
		
	   //PlaneProfile ppContourRing(plShape);
		//PlaneProfile ppContourRingSub(plShape);
		//ppContourRingSub.shrink(U(1));
		//ppContourRing.subtractProfile(ppContourRingSub);
		
		// collect all edge relevant beams
		Beam bmElement[] = el.beam();
		Beam bmEdge[0];		
		for (int b = 0; b < bmElement.length(); b++)		
		{
			PlaneProfile ppBm = bmElement[b].realBody().extractContactFaceInPlane(Plane(ptOrg,vz), U(1000));
			ppBm.shrink(-U(1));
			ppBm.intersectWith(ppEdge);//ppContourRing
			if 	(ppBm.area() > U(1)*U(1) && bmEdge.find(bmElement[b])<0)
				bmEdge.append(bmElement[b]);
		}
		
		if (nDebug) reportNotice("\nrelevant beams per edge " + bmEdge.length());
		
		// apply static cut to all intersecting beams
		for (int b = 0; b < bmEdge.length(); b++)	
		{
			Plane pnBm(bmEdge[b].ptCen(),bmEdge[b].vecD(vyEdge));
			Point3d ptCut[] = pl.intersectPoints(pnBm);	
			if (ptCut.length()>0)
			{
				bmEdge[b].addToolStatic(Cut(ptCut[0]+vxEdge*dX,vxEdge),1);
				//bmEdge[b].setColor(b);
				if (nDebug) reportNotice("\nstatic cut added for beam " + b);
			}
		}

		// transformation matrix from detail to edge
		CoordSys csDetail2Edge;
		csDetail2Edge.setToAlignCoordSys(_PtW,_XW,_YW,_ZW,edges[e].ptNode(),vxEdge,vxEdge.crossProduct(vz),vz);
		
		// insert detail tsl's ZONE 0____________________________________________insert detail tsl's ZONE 0
		for (int m = 0; m < mapZone.length(); m++)
		{
			if (mapZone.hasMap(m))
			{
				Map mapDetailTsl= mapZone.getMap(m);
				// write detail name to map of new tsl
				mapDetailTsl.setString("DetailName",edges[e].constrDetail());
				mapDetailTsl.setInt("NumberDetailEdge",e);
				
				int bDo = TRUE;
				Vector3d vxDetail;
				if (mapDetailTsl.hasVector3d("vDir"))
					vxDetail = mapDetailTsl.getVector3d("vDir");
				else if (mapDetailTsl.hasVector3d("vx"))
					vxDetail = mapDetailTsl.getVector3d("vx");							
				else
					bDo=false;
				vxDetail.transformBy(csDetail2Edge);
				
				// the map contains a tsl
				if (mapDetailTsl.hasString("scriptName"))
				{
					double dProps[0];
					String sProps[0];
					int nProps[0];
					Point3d ptAr[0];
					Vector3d vGrip[0];
										
					// the script and it's properties
					String sScriptName = mapDetailTsl.getString("scriptName");	
				
					for (int p = 0; p < mapDetailTsl.length(); p++)
					{
						if 	(mapDetailTsl.hasInt("propInt"+p))				nProps.append(mapDetailTsl.getInt("propInt"+p));
						if 	(mapDetailTsl.hasDouble("propDouble"+p))		dProps.append(mapDetailTsl.getDouble("propDouble"+p));
						if 	(mapDetailTsl.hasString("propString"+p))		sProps.append(mapDetailTsl.getString("propString"+p));
						if 	(mapDetailTsl.hasVector3d("vGrip"+p))		
						{
							Vector3d vTmp = mapDetailTsl.getVector3d("vGrip"+p);
							vTmp.transformBy(csDetail2Edge);
							vGrip.append(vTmp);	
						}
					}	
					
				// debug message				
					if (nDebug ) reportNotice("\n...Zone 0 has " + sScriptName);

					double dXptOrg = mapDetailTsl.getDouble("dXptOrg");
					double dYptOrg = mapDetailTsl.getDouble("dYptOrg");
					
					// append the node points
					ptAr.append((edges[e].ptNode()+edges[e].ptNodeOther())/2 + vxEdge*dXptOrg + vzEdge*dYptOrg);
					ptAr.append(edges[e].ptNode() + vxEdge*dXptOrg + vzEdge*dYptOrg);
					ptAr.append(edges[e].ptNodeOther() + vxEdge*dXptOrg + vzEdge*dYptOrg);

					// append the element
					Entity ents[0];
					ents.append(el);
					
					// the new instance
					TslInst tslNew;
					
					// Beams
					Beam bmAr[0];

					String sParentHandle= mapDetailTsl.getString("parentHandle");
					String dependencyType= mapDetailTsl.getString("dependencyType");
					if (nDebug ) reportNotice("\n...dependency Type "+dependencyType);
					
				// prepare generation from element edge
					if (dependencyType=="edge")
					{
						if (nDebug ) reportNotice("\n   ...create " + sScriptName + " at detail edge " + e);
						ptAr[0].vis(e);
						//if (!nDebug)
							tslNew.dbCreate(sScriptName , vxEdge,vxEdge.crossProduct(-vz),bmAr, ents, ptAr, 
								nProps, dProps, sProps,_kModelSpace,mapDetailTsl); // create new instance		
						
						//EntPLine epl;
						//epl.dbCreate(PLine(ptAr[1],ptAr[0],ptAr[2],ptAr[2]+ vxEdge * U(100)));
					}
				
				// prepare generation from submap of beam
					else if (dependencyType=="beamSubmap")
					{
						//reportNotice("\n ...create " + sScriptName + "  propint: " +nProps+ "  propstring: " +sProps);
						if (nDebug ) 	reportNotice("\n   ...dependent from submap");
						// recollect the beams from the element
						Beam bmEl[] = el.beam();											
						for (int b = 0; b < bmEl.length();b++)
						{
							
							Map mapSub = bmEl[b].subMap("Creator");	
							
							if (nDebug && mapSub.length()>0)
							{
								reportNotice("\n   ...bm " + b + " map: " + mapSub );
								reportNotice("\n      ...bm " +mapSub.getString("DetailName") + " vs " + edges[e].constrDetail());
								reportNotice("\n      ...bm " +mapSub.getInt("NumberDetailEdge") + " vs " + e);
								reportNotice("\n      ...bm " +mapSub.getString("CreatorHandle") + " vs " + mapDetailTsl.getString("parentHandle"));
							}
							// create if the map has some contents and the stored detailName = the detailname of the edge					
							if (mapSub.length()>0 && 
								mapSub.getString("DetailName")==edges[e].constrDetail() &&
								mapSub.getInt("NumberDetailEdge")==e &&
								mapSub.getString("CreatorHandle") == mapDetailTsl.getString("parentHandle")
								)
							{
								
								bmAr.setLength(0);
								bmAr.append(bmEl[b]);	// only one beam as the linked beams are stored in submap of beam

								//if (nDebug )
								 reportNotice("\n      ...created for beam " +b);
								//if (!nDebug)
									tslNew.dbCreate(sScriptName , vxEdge,vxEdge.crossProduct(vz),bmAr, ents, ptAr, 
										nProps, dProps, sProps,_kModelSpace,mapDetailTsl); // create new instance
								//bmEl[b].subMap(Map());// reset the submap
							}	
						}					
					}
				// prepare generation from filtered beams of edge
				// i.e. used for LUX-DE_Schneiden
					else if (vxDetail.isParallelTo(vxEdge) || dependencyType=="Edge")
					{
						//if (nDebug ) 
						reportNotice("\n   ...dependent from filtered beam. "  + sScriptName +" will be appended to " + bmEdge.length() + " beams.");
						for (int b = 0; b < bmEdge.length();b++)	
						{
							Plane pnBm(bmEdge[b].ptCen(),bmEdge[b].vecD(vyEdge));
							Point3d ptTool[] = pl.intersectPoints(pnBm);
							// only first entry of interest
							ptTool.setLength(1);		
							Beam bmTsl[0];// declare beam array
							bmTsl.append(bmEdge[b]);
							// inserting perp to x-axis of beam
							if (vxEdge.isPerpendicularTo(bmEdge[b].vecX()))
							{
								ptTool[0] = (edges[e].ptNode()+edges[e].ptNodeOther())/2;
								Vector3d vxTsl,vyTsl;//,vzTsl;
								//vzTsl = vxEdge;
								vxTsl = vxDetail; vxTsl.normalize();//-vyEdge;//vxEdge.crossProduct(vz);
								vyTsl = vxDetail.crossProduct(vz);vyTsl.normalize();//vz//vxTsl.crossProduct(vz);
								
								if (nDebug)
								{
									EntPLine epl;
									epl.dbCreate(PLine(ptTool[0],ptTool[0]+vxTsl*U(200)));
									epl.setColor(1);	
									epl.dbCreate(PLine(ptTool[0],ptTool[0]+vyTsl*U(200)));
									epl.setColor(3);										
									
								}
								
								
								
								
								
								if (nDebug) reportNotice("\n the CoordSys is vyTsl: " +vyTsl + "  vxTsl: " + vxTsl);
								tslNew.dbCreate(sScriptName , vxTsl,vyTsl,bmTsl, ents, ptTool, 
										nProps, dProps, sProps,_kModelSpace,mapDetailTsl); // create new instance		
							}

							// insert on axis of beam at head
							else if (ptTool.length()>0)
							{
								// append grips if grip vectors stored in map
								for (int v = 0; v < vGrip.length();v++)
									ptTool.append(ptTool[0]+vGrip[v]);
								if (nDebug) reportNotice("\n vxTsl: " +vxDetail+ "  vyTsl: " + vxDetail.crossProduct(-vz));	
								tslNew.dbCreate(sScriptName , vxDetail,vxDetail.crossProduct(-vz),bmTsl, ents, ptTool, 
										nProps, dProps, sProps,_kModelSpace,mapDetailTsl); // create new instance
							}								
						}					
					}// END generation from from filtered beams of edge				
				}// END scriptname
			}// END mapZone.hasMap(m)
			else if(nDebug)
			{
				reportNotice("\nEdge " + e + " " + edges[e].constrDetail() + " does not have any map defined tsl in zone 0");	
				
			}
		}// end if insert detail tsl's zone 0
		
	}// next e

	//SHEETS-------------------------------------------------------------------------------------------------
	int nSide = 1;
	double dThickZn[0], dWidthZn[0], dLengthZn[0];
	int nColorZn[0];
	String sMatZn[0];
	dThickZn = dArThick0;
	dWidthZn = dArWidth0;
	dLengthZn = dArLength0;
	nColorZn= nArColor0;
	sMatZn = sArMat0;
	// loop sides
	for (int s = 0; s < 2;s++)	
	{
		for (int i = 0; i < dThickZn.length();i++)
		{
			// build a contour for each zone
			int nZn = nSide * (i+1);			
			
			// set zone
			CoordSys csZn(ptOrg,vx, vy, nSide*vz);
			ElemZone elzo;
			elzo.setDH(dThickZn[i]);
			if (sMatZn.length()>i)	elzo.setMaterial(sMatZn[i]);
			if (nColorZn.length()>i)	elzo.setColor(nColorZn[i]);		

			el.setZone(nZn,elzo);
			//el.zone(nZn).ptOrg().vis(el.zone(nZn).color());
			// declare lines which compose the new sheet contour
			Line ln[0];
			
			// loop edges	
			for (int e = 0; e < edges.length(); e++)
			{
				// get edge detail
				double dX;
				String sDet = edges[e].constrDetail();
				Map mapDetail;
				if (sDet != "")
					mapDetail =  _Map.getMap(edges[e].constrDetail());
				Map mapZone = mapDetail.getMap("Zone"+nZn);
				dX = mapZone.getDouble("dX");
		
				Vector3d vxEdge = vz.crossProduct(edges[e].vecDir());
				Vector3d vyEdge = edges[e].vecDir();
				Vector3d vzEdge = vz;//vxEdge.crossProduct(vyEdge);				
				ln.append(Line(edges[e].ptNode(),edges[e].vecDir()));
				ln[ln.length()-1].transformBy(vxEdge*dX);
				
				
				// insert detail tsl's sheetzone
				for (int m = 0; m < mapZone.length(); m++)
				{
					if (mapZone.hasMap(m))
					{
						Map mapTsl = mapZone.getMap(m);
						if (mapTsl.hasString("scriptName"))
						{
							reportNotice("\n"+"Generate " + mapTsl.getString("scriptName") + " in zone " + nZn);
							double dProps[0];
							String sProps[0];
							int nProps[0];
							Point3d ptAr[0];
							
							double dXptOrg = mapTsl.getDouble("dXptOrg");
							double dYptOrg = mapTsl.getDouble("dYptOrg");
							// append the node points
							ptAr.append((edges[e].ptNode()+edges[e].ptNodeOther())/2 + vxEdge*dXptOrg + vzEdge*dYptOrg);
							ptAr.append(edges[e].ptNode() + vxEdge*dXptOrg + vzEdge*dYptOrg);
							ptAr.append(edges[e].ptNodeOther() + vxEdge*dXptOrg + vzEdge*dYptOrg);
		
							// append the element
							Entity ents[0];
							ents.append(el);
							// Beams
							Beam bmAr[0];
		
							String sScriptName = mapTsl.getString("scriptName");	
							for (int p = 0; p < mapTsl.length(); p++)
							{
								if 	(mapTsl.hasInt("propInt"+p))	nProps.append(mapTsl.getInt("propInt"+p));
								if 	(mapTsl.hasDouble("propDouble"+p))	dProps.append(mapTsl.getDouble("propDouble"+p));
								if 	(mapTsl.hasString("propString"+p))	sProps.append(mapTsl.getString("propString"+p));
							}
							TslInst tslDetail;
							tslDetail.dbCreate(sScriptName , vxEdge,vxEdge.crossProduct(-vz),bmAr, ents, ptAr, 
										nProps, dProps, sProps, _kModelSpace, mapTsl); // create new instance
						}
					}		
				}// end if insert detail tsl's  sheetzone
	
			}
			
			// collect vertices from lines
			Point3d ptX[0];
			PLine pl(nSide*vz);
			for (int e = 0; e < ln.length(); e++)
			{
				int x = e+1;
				if (e == ln.length()-1)
					x = 0;
				ptX.append(ln[e].intersect(Plane(ln[x].ptOrg(),ln[x].vecX().crossProduct(vz)),0));
			}
			
			// compose pline and define distribution start, to be closest to elements origin
			Point3d ptOrgZn;
			double dDistMin=U(100000);
			for (int e = 0; e < ptX.length(); e++)
			{		
				pl.addVertex(ptX[e]);
				double dDistX = Vector3d(ptX[e]-ptOrg).length();
				if (dDistX < dDistMin)
				{
					dDistMin=dDistX ;
					ptOrgZn = ptX[e];
				}	
			}

			double dOffTest = 	csZn.vecZ().dotProduct(el.zone(nZn).ptOrg()-ptOrg);
			if (nSide ==-1)
				dOffTest = -dOffTest + 2*el.dBeamWidth();	// don't ask me why	
			ptOrgZn = ptOrgZn + vz *(dOffTest );// - el.dBeamWidth());
			csZn.vecZ().vis(ptOrgZn,el.zone(nZn).color());
			ptOrgZn.vis(el.zone(nZn).color());
			pl.close();
			pl.vis(i+1);		
	 
			// declare local variables and assign valid values
			double dL, dW, dH;
			if (dLengthZn.length()>i)		dL = dLengthZn[i];
			if (dL <= 0)						dL = U(20000);
			if (dWidthZn.length()>i)		dW = dWidthZn[i];
			if (dW <= 0)						dW = U(20000);
			dH = dThickZn[i];
					
			
			PlaneProfile ppZn(csZn),ppSh[0],ppZnBounds;// zone contour, sheeting contour array, bounding zone(to calc distribution)
			ppZn.joinRing(pl,_kAdd);
			PLine plZn(vz);
			plZn.createRectangle(ppZn.extentInDir(vx),vx,vy);
			ppZnBounds = PlaneProfile(plZn);		
			ppZn.subtractProfile(ppOp);
			//ppZn.vis(1);
			LineSeg ls = ppZn.extentInDir(vx);
			Point3d ptDistrX[0],ptDistrY[0];
			ptDistrX.append(ls.ptStart());
			ptDistrX.append(ls.ptEnd());
			ptDistrY = ptDistrX;
			ptDistrX = Line(ptOrgZn,vx).projectPoints(ptDistrX);
			ptDistrX = Line(ptOrgZn,vx).orderPoints(ptDistrX);
			ptDistrY = Line(ptOrgZn,vy).projectPoints(ptDistrY);
			ptDistrY = Line(ptOrgZn,vy).orderPoints(ptDistrY);
			
			Point3d ptStart = ptOrgZn;
			int nCntX, nCntY;
			
			//loop Y
			while(ppZnBounds.pointInProfile(ptStart) != _kPointOutsideProfile && 
					vy.dotProduct(ptDistrY[ptDistrY.length()-1]-ptStart) > U(1) && 
					nCntY < 1000)	
			{		
				//loop X
				while(ppZnBounds.pointInProfile(ptStart) != _kPointOutsideProfile && 
						vx.dotProduct(ptDistrX[ptDistrX.length()-1]-ptStart) > U(1) && 
						nCntX < 1000)	
				{	
					ptStart.vis(nCntX+1);
					PLine plSh;
					plSh.createRectangle(LineSeg(ptStart , ptStart+vx*dW + vy*dL), vx, vy);
					PlaneProfile pp(csZn);
					pp.joinRing(plSh,_kAdd);
					pp.transformBy(vz * vz.dotProduct(ptOrgZn-ptOrg));
					pp.intersectWith(ppZn);
					ppSh.append(pp);
					ptStart.transformBy(vx * dW);
					nCntX++;
				}	
				nCntY++;
				ptStart.transformBy(vx * vx.dotProduct(ptOrgZn-ptStart));
				ptStart.transformBy(vy * dL);
			}
			
		// create SHEETS______________________________________________________________
		
			for (int d = 0; d < ppSh.length(); d++)
			{
				if(_bOnDbCreated && !nDebug)
				{
					Sheet sh;
					sh.dbCreate(ppSh[d],el.zone(nZn).dH(),1);
					sh.assignToElementGroup(el,TRUE,nZn,'Z');
					sh.setColor(el.zone(nZn).color());
					sh.setMaterial(el.zone(nZn).material());
					reportNotice("\nCreate sheet in zone "+ nZn + ", color = "+el.zone(nZn).color());
				}
				ppSh[d].vis(el.zone(nZn).color());
				LineSeg(ppSh[d].extentInDir(vx)).vis(el.zone(nZn).color());
			}
	
		}// next i (zone)
	// assign arrays per side
		nSide *= -1;
		dThickZn = dArThick1;
		dWidthZn = dArWidth1;
		dLengthZn = dArLength1;
		nColorZn= nArColor1;
		sMatZn = sArMat1;
	}// next s (side)


// insert sparschalung
	if (sCatalogLath!="")
	{
		
	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = vx;
		Vector3d vUcsY = vy;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		mapTsl.setString("catalogEntry", sCatalogLath);
		entAr.append(el);
		tslNew.dbCreate("LUX-DE_Sparlattung", vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
	}
// insert füllholzbohrungen
	if (mapStammdat.getString("FUELLHOLZBOHR").find("2 x",0)>-1 || mapStammdat.getString("FUELLHOLZBOHR").find("1 x",0)>-1)
	//if (sCatalogFloorDrill!="")
	{
		if (nReportDebug==1)
			;//reportNotice("\nStart FloorDrill with entry " + sCatalogFloorDrill);
	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = vx;
		Vector3d vUcsY = vy;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[0];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		//mapTsl.setString("catalogEntry", sCatalogFloorDrill);
		entAr.append(el);
		tslNew.dbCreate("LUX-DE_Deckenbohrung", vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
	}
	
// insert randbalkenbohrungen
	bm = el.beam();
	Beam bmPeriLumber[0];
	for (int i = 0; i < bm.length(); i++)
		if (bm[i].type()==44)
			bmPeriLumber.append(bm[i]);
	if (bmPeriLumber.length()>0)
	{
		String sScriptName = "LUX-RandbalkenBohrung";
		
		
	// collect any horizontal beam below the element
		// extract EG, OG...
		String sFloor = el.elementGroup().namePart(1).left(2);
		sFloor = el.elementGroup().namePart(0)+"\\" +sFloor;
		Group gr(sFloor);
		Beam bmFloor[0];
		Entity ents[0];
		ents = gr.collectEntities(true,Beam(),_kModelSpace);
		for (int i = 0; i < ents.length(); i++)
			bmFloor.append((Beam)ents[i]);
		bmFloor = vz.filterBeamsPerpendicularSort(bmFloor);
		//reportNotice("\nexecuting " + sScriptName + "\nhas found " + bmFloor.length() + " potential floor beams");
		

	// declare the tslProps
		TslInst tslNew;
		Vector3d vUcsX = vx;
		Vector3d vUcsY = vy;
		Beam bmAr[0];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];
		Map mapTsl;
		
		mapTsl.setString("CatalogEntry","Standard");
		mapTsl.setInt("mode",1);
		mapTsl.setVector3d("vz",-vz);			
		for (int i = 0; i < bmPeriLumber.length(); i++)
		{
			bmAr.setLength(0);
			bmAr.append(bmPeriLumber[i]);
			
			// filter my floor beams
			Beam bmDummy, bmMyFloorBeams[0];
			bmDummy.dbCreate(bmPeriLumber[i].envelopeBody());
			bmDummy.transformBy(-vz*U(10));
			bmMyFloorBeams= bmDummy.filterBeamsCapsuleIntersect(bmFloor);
			bmDummy.dbErase();	
			
			if (bmMyFloorBeams.length()<1)continue;
			
			ptAr[0] = bmPeriLumber[i].ptCenSolid();
			
			bmAr.append(bmFloor);	
			tslNew.dbCreate("LUX-RandbalkenBohrung", vUcsX,vUcsY,bmAr, entAr, ptAr, 
					nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance
		}

	}

// Display
	//Display dp(-1);
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDevice);
	
	//if (!nDebug )
		eraseInstance();	













#End
#BeginThumbnail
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
'14Y$KD)@@@``
`












#End
