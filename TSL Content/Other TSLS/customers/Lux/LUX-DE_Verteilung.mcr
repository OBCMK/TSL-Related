#Version 8
#BeginDescription
/// Version 1.15   18.03.2010   th@hsbCAD.de  
/// - Standarddetail wird gemäß des Fußpunktes in den Stammdaten vorgewählt
/// - Polyinie zur vereinfachten Konturbestimmung wird nicht mehr erzeugt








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
/// Dieses TSL erzeugt erzeugt Dach-Deckenelemente in verschiedenen Modi:
///      * Punkte wählen = rechteckige Grundkontur, Verteilung mit Start und Endpunkten
///      * Polygon wählen = polygonale Grundkontur, Verteilung mit Start und Endpunkten
///      * Automatische Verteilung = rechteckige Grundkontur, automatische Elementverteilung, Lage Füllelement frei wählbar
/// </summary>
				

/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>
/// <remark Lang=de>
/// Erforderliche Einstellungen
/// Darstellungsverwaltung
///   -> Darstellung nach Objekt
///     	für gewünschten Darstellungssatz
///   		->
///      		hsbCAD roof/floor Element aktivieren
/// 			->
/// 			hsbCAD roof/floor Opening aktivieren
/// </remark>


/// History
/// Version 1.15   18.03.2010   th@hsbCAD.de  
/// - Standarddetail wird gemäß des Fußpunktes in den Stammdaten vorgewählt
/// Version 1.14   18.03.2010   th@hsbCAD.de  
/// - Polyinie zur vereinfachten Konturbestimmung wird nicht mehr erzeugt
/// Version 1.13   02.03.2010   AL
/// Vorgaben für Deckenbalkenhöhe 24 cm geä.
/// Version 1.12   21.01.2010   th@hsbCAD.de  
/// - Übersetzung korrigiert
/// Version 1.11   21.01.2010   th@hsbCAD.de
/// Verteilung nach Kontur verbessert
/// Version 1.10   17.12.2009   AL
///    - Vorgaben "Höhe ab OK-Spl" auf 2929 mm geä. und Vorgabe "Deckenrücksprung" von 75 auf 80 cm!
/// Version 1.9   16.12.2009   th@hsbCAD.de
/// Nach Abschluß der Verteilung wird an allen Elementstößen ein Dichtband eingefügt (LUX-DE_Dichtband)
/// Version 1.8   01.10.2009   th@hsbCAD.de
///    - Eigenschaft umbenannt
/// Version 1.7   30.01.2009   th@hsbCAD.de
///    - doppeltes Füllelement unterdrückt
/// Version 1.6   29.01.2009   th@hsbCAD.de
///    - Automatischer Modus korrigiert
/// Version 1.5   14.08.2008   AL
///    - Vorgaben geä.
/// Version 1.4   04.07.2008   th@hsbCAD.de
///    - Versatzmaß Länge / BRite überarbeitet, neue Option Polygon zu wählen
/// Version 1.3   03.07.2008   th@hsbCAD.de
/// - Referenzhöhe und Balkenhöhe werden aus Stammdaten gesetzt.
/// Version 1.2   08.11.2007   th@hsbCAD.de
/// Version 1.1   29.10.2007   th@hsbCAD.de
///    - XML-Stammdaten integriert
/// Version 1.0   25.10.2007   th@hsbCAD.de
///   - erzeugt Dach-Deckenelemente in verschiedenen Modi:
///       * Punkte wählen = rechteckige Grundkontur, Verteilung mit Start und Endpunkten
///       * Polygon wählen = polygonale Grundkontur, Verteilung mit Start und Endpunkten
///       * Automatische Verteilung = rechteckige Grundkontur, automatische Elementverteilung, Lage Füllelement frei wählbar
/// 


// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	String sArNY[] = { T("|No|"), T("|Yes|")};
	//PropInt nXX(0, 0, T("Int"));
	String sArGroup[] = { "EG Decke", "OG Decke", "DG Decke"};
	PropString sGroup(0, sArGroup, T("|Floor group|"));
	PropDouble dElevationFPY(3, U(2949),"Höhe OK Spanplatte");	
	PropDouble dWidth(0, U(2550), T("|Element width|"));
	PropDouble dGap(1, U(5), T("|Gap|"));
	String sArFP[] = {"1 - Kehlbalkendach", "3 - Pfettendach mit Kniestock", "4 - KBD", "6 - Pfettend. o. Kniest.", "7 - Binderdach", "8 - Pfettendach"};

	double dArSupport[] = {0,U(80),U(80),U(80), U(0),0};
	//PropString sXX(0, "hsbCAD", T("String"));	
	String sArMode[] = {T("|Pick Points|"),T("|Pick Polygon|"), T("|Automatic distribution|")};
	PropString sMode(1, sArMode, T("Mode"));
	PropString sFP1(2, sArFP, "Fußpunkt",1);
	String sArDefaultDetail[0];// = {};

	// search detail catalog
	String sDetailPath= _kPathHsbWallDetail+ "\\\\LUX-DetailCatalog.xml";	
	// query catalog
	_Map.readFromXmlFile(sDetailPath);	
	// append all reports found in map
	for (int i = 0; i < _Map.length();i++)
		if (_Map.hasMap(i))
			sArDefaultDetail.append(_Map.keyAt(i));	
	
	//order entries
	for (int i = 0; i < sArDefaultDetail.length();i++)	
		for (int j = 0; j < sArDefaultDetail.length()-1;j++)	
		{
			String s1 = sArDefaultDetail[j];
			String s2 = sArDefaultDetail[j+1];
			if (s1>s2)
			{
				String sTmp = sArDefaultDetail[j];
				sArDefaultDetail[j] = sArDefaultDetail[j+1];
				sArDefaultDetail[j+1] = sTmp;
			}
		}

	PropString sDefaultDetail(3,sArDefaultDetail , "Standard-Detail");
	PropDouble dSupport1(2, U(80), "Rücksprung Länge");	
	PropDouble dSupport2(4, U(80), "Rücksprung Breite");

		
// on insert
	if (_bOnInsert)
	{
		setPropValuesFromCatalog(T("|_LastInserted|"));
				
		// read xml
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
				if (n == -1)
					break;
				sPath = sCurPath.left(n);
			}
			//sPath.set(sParPath);
		}		
		// Map
		Map map;		
		map.readFromXmlFile(sPath + "\\Stammdat.xml");

		// set the property FP fdrom xml
		if (map.hasString("FUSSPUNKT"))
		{
			
			int nFP = sArFP.find(map.getString("FUSSPUNKT"));
			if (nFP < 0) nFP = 0;
			sFP1.set(sArFP[nFP]);
			dSupport1.set(dArSupport[nFP]);
		}	
		_Map.setDouble("DECKENBALKENH",map.getDouble("DECKENBALKENH"));
		
		// depreciated and replaced by routine below
		// preselect default if found
		// for (int i = 0; i < sArDefaultDetail.length();i++)	
		// {
		// 	String s =sFP1.left(3);
		// 	String sDet = sArDefaultDetail[i];
		// 	sDet.makeUpper();
		// 	if (sDet.left(3) == s && sDet.find("STANDARD",0)>-1)
		// 	{
		// 		sDefaultDetail.set(sArDefaultDetail[i]);
		// 		break;
		// 	}	
		// }		
		
		// insert only once
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
	// try to select the correct detail name
		{
			double d1 = map.getDouble("AUSSENW");	
			String s1 = map.getString("FUSSPUNKT").left(1);
			for (int i = 0; i < sArDefaultDetail.length();i++)	
			{
				String s = sArDefaultDetail[i];
				s= s.trimLeft().trimRight();
				String s2 = s.left(1);
				String sd2 = s.right(4);
				int n = sd2.find(",",0);
				sd2 = sd2.delete(n,1);
				if (s1==s2 && (String)d1==sd2)
				{
					sDefaultDetail.set(sArDefaultDetail[i]);	
					break;
				}	
			}		
		}
		
		showDialog(T("|---|"));
		
		
		// Am 01.10.2009 hast Du noch gelacht und die nachfolgende schmutzige Lösung bevorzugt
		double dElevation = dElevationFPY-U(19);
		
		int nMode = sArMode.find(sMode);


		// pick optional pline if polygonal selection mode selected
		PLine plPolygon;
		if (nMode!=0)
		{
			PrEntity ssEpl(T("|Select (optional) outline polygon|"), EntPLine());
			Entity ents[0];
			if (ssEpl.go())
				ents = ssEpl.set();
			if (ents.length()>0)
			{
				EntPLine epl = (EntPLine)ents[0];
				if (epl.bIsValid())
				{
					plPolygon =epl.getPLine();	

				}
			}	
		}

		// define group
		Group gr;
		gr.setName("Haus\\"+sGroup);
		
		// declare standards
		Point3d ptOrg;
		CoordSys cs;
		Vector3d vx,vy,vz;
		double dDistrWidth, dDistrLength ;
		PLine plOp[0];
		
		//  collect definition points
		Point3d ptCoord[0];
		PrPoint ssP("\n" + T("|Select start point (defines origin of distribution)|")); 
		TslInst tsl;

		while (1)
			if (ssP.go()==_kOk)
			{
				// the coordinate system will be made by 3 points
				ptCoord.append(ssP.value());
				
				// define coordinate system
				if (ptCoord.length() == 3)
				{
					ptOrg = ptCoord[0];
					vy=ptCoord[1] - ptCoord[0];
					dDistrLength = vy.length() -  2*dSupport1;
					vy.normalize();
					ptCoord[2] = ptCoord[2] - vy * vy.dotProduct(ptCoord[2]-ptCoord[0]);
					vx=ptCoord[2] - ptCoord[0];
					dDistrWidth = vx.length();
					vx.normalize();
					vz = vx.crossProduct(vy);	
					cs = CoordSys(ptOrg,vx,vy,vz);	
				}				
				
				
				// the origin has been selected, ask for point of vy
				if (ptCoord.length() == 1)
					ssP = PrPoint("\n" +  T("|Select second point (defines direction and maximum length)|"), ptCoord[0]);
				// point of vy has been selected, ask for point of vx	
				else if (ptCoord.length() == 2)
					ssP = PrPoint("\n" +  T("|Select third point (defines end of distribution)|"), ptCoord[0]);	
					
				// points for coordinate system are selected, ask optional for polygonal contour	
				else if (ptCoord.length() > 2 && nMode == 1 && plPolygon.vertexPoints(TRUE).length()<1)
					ssP = PrPoint("\n" +  T("|optional: Select additional point to define floor outline|"), ptCoord[ptCoord.length()-1]);	
				else
					break;
						

			// draw a jig
				if (ptCoord.length() >3)
				{
					// reorder points
					Point3d ptOL[0];
					ptOL = ptCoord;
					ptOL.swap(0,1);
					
					// erase the previous jig
					if (tsl.bIsValid())
						tsl.dbErase();
					
					// declare jig tsl
					Map mapTsl;
					
					Beam lstBeams[0];
					Entity lstEnts[0];
					int lstPropInt[0];
					double lstPropDouble[0];
					String lstPropString[0];
					Point3d lstPoints[0];
					
					lstPoints.append(ptCoord[0]);
					PLine plJig(vz);
					for (int p = 0; p < ptOL.length(); p++)
						plJig.addVertex(ptOL[p]);
					mapTsl.setInt("Mode", 2);	
					mapTsl.setPLine("plJig", plJig);
					tsl.dbCreate(scriptName(), vx,vy,lstBeams, lstEnts, lstPoints, 
						lstPropInt, lstPropDouble, lstPropString,TRUE, mapTsl ); // create new instance	
				}// END jig	
			}// END ssP.go()==_kOk
			else
				break;
		// make sure tsl only continues if coordSys is valid		
		if (ptCoord.length() < 3)
			eraseInstance();

		//collect openings
		PrEntity ssRPOp(T("|Opening definition: Select (optional) roofplane openings, (optional) plines which describe openings|"), ERoofPlaneOpening());
		ssRPOp.addAllowedClass(EntPLine());	
		  		if (ssRPOp.go())
		{
			Entity ents[0];
		    		ents = ssRPOp.set();
			int nCountERoofsOpenings = 0;
			for (int i = 0; i < ents.length(); i++){
				if(ents[i].bIsKindOf(ERoofPlaneOpening()))
				{
					// store as entity in global map
					_Map.setEntity("erOp" + nCountERoofsOpenings , ents[i]);
					nCountERoofsOpenings ++;
					ERoofPlaneOpening erop = (ERoofPlaneOpening)ents[i];
					plOp.append(erop.plEnvelope());					
				}
				else if(ents[i].bIsKindOf(EntPLine()))
				{
					// store as entity in global map
					_Map.setEntity("erOp" + nCountERoofsOpenings , ents[i]);
					nCountERoofsOpenings ++;	
					EntPLine epl = (EntPLine)ents[i];
					plOp.append(epl.getPLine());
				}
			}
		}
		
		
		// add openingRoofs
		for (int i; i<plOp.length(); i++)
		{
			OpeningRoof opRoof;
			plOp[i].transformBy(_ZW*	(_ZW.dotProduct(_PtW - plOp[i].coordSys().ptOrg())+dElevation));
			opRoof.dbCreate(gr,plOp[i]);
		}


	// define outline of all elements
		PLine plOutline(vz);
		PlaneProfile ppOutline(cs);
		
		// squared contour	
		if (ptCoord.length() == 3 && plPolygon.vertexPoints(TRUE).length()<1)
		{
			plOutline.createRectangle(LineSeg(ptOrg, ptOrg + vx*dDistrWidth + vy*(dDistrLength+2*dSupport1)), vx,vy);
			ppOutline.joinRing(plOutline, _kAdd);
			
			// draw jig (deactivated)
			if (0)
			{
				// erase the previous jig
				if (tsl.bIsValid())
					tsl.dbErase();
				
				// declare jig tsl
				Map mapTsl;
				
				Beam lstBeams[0];
				Entity lstEnts[0];
				int lstPropInt[0];
				double lstPropDouble[0];
				String lstPropString[0];
				Point3d lstPoints[0];
				
				lstPoints.append(ptOrg);
				
				mapTsl.setInt("isJig", TRUE);
				mapTsl.setPLine("plJig", plOutline);
				
				tsl.dbCreate(scriptName(), vx,vy,lstBeams, lstEnts, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString,TRUE, mapTsl ); // create new instance	
			}// END jig		
		}
		
		//polygonal contour	
		else if (ptCoord.length() > 3 || plPolygon.vertexPoints(TRUE).length()<1)
		{
			Point3d ptOL[0];
			ptOL = ptCoord;
			ptOL.swap(0,1);
			for (int i=0; i < ptOL.length(); i++)
				plOutline.addVertex(ptOL[i]);
			plOutline.close();			
		}
		else if (plPolygon.vertexPoints(TRUE).length()>0)
			plOutline=plPolygon;

		ppOutline.joinRing(plOutline, _kAdd);	
		
		
		// at this stage the contour should only consist of one ring
		PLine plOutlineRings[] = ppOutline.allRings();
		ppOutline = PlaneProfile();
		
		// do for every ring
		for (int r; r<plOutlineRings.length(); r++)
		{
		// shrink the pline sorted by the alignment of the segment
			PLine plThis = plOutlineRings[r];
			Point3d ptVerteces[] = plThis.vertexPoints(false);
			PlaneProfile ppThis(plThis);

			for (int p=0;p<ptVerteces.length()-1;p++)
			{
				Vector3d vxSeg,vySeg;
				vxSeg=ptVerteces[p+1]-ptVerteces[p];
				double dSegLength = vxSeg.length();
				vxSeg.normalize();
				vySeg = vxSeg.crossProduct(vz);
				// test dir
				Point3d ptMid = (ptVerteces[p+1]+ptVerteces[p])/2;
				Point3d pt = 	ptMid+vySeg*dEps;
				if (PlaneProfile(plThis).pointInProfile(pt)==_kPointOutsideProfile)	
					vySeg*=-1;
				
				// this offset
				double dThisOffset;
				if (vxSeg.isParallelTo(vx))
					dThisOffset=dSupport1;
				else if (vxSeg.isParallelTo(vy))
					dThisOffset=dSupport2;
				else
					dThisOffset=dSupport1;		 
				
				// find closest grips of the source profile
				Point3d ptGrips[]= ppThis.getGripEdgeMidPoints(); 	
		
				Point3d ptTo = ptMid +vySeg*dThisOffset;
				// determine which point is closest to this 
				int nInd = -1;
				double dDistMin = 0;
				for (int p=0; p<ptGrips.length(); p++)
				{
					Point3d pt = ptGrips[p];
					pt.vis();
					double dDist = Vector3d(ptTo-pt).length();
					if (p==0 || dDist<dDistMin) 
					{
						dDistMin = dDist;
						nInd = p;
					}
				}
				// collect the grips
				if (nInd>=0) 
					ppThis.moveGripEdgeMidPointAt(nInd,ptTo-ptGrips[nInd]);
			}
			if (r==0) ppOutline = ppThis;
			else ppOutline.unionWith(ppThis);			
		}

		// subtract openings
		for (int i; i<plOp.length(); i++)
			ppOutline.joinRing(plOp[i],_kSubtract);
		
	// create elements		
		if (nMode == 2)// automatic mode
		{
			// flag if odd element. if the location of the odd is within the range of the (standard width - odd width)
			// it could mean that two odds would be created. therefor an odd is created only once
			int bOddCreated;
			
			Point3d ptOdd = getPoint(T("|Select a point near the odd element|"));
			ptOdd = ptOdd - vy * vy.dotProduct(ptOdd-ptOrg);
			// calc distr
			int nNum = dDistrWidth/(dWidth+dGap)+1;
			double dWidthRest = dDistrWidth - (nNum-1) * (dWidth+dGap);
			PLine pl(vz);
			Point3d ptRef = ptOrg + +vx *dSupport2 +  vy * dSupport1;
			ptRef.setZ(dElevation);
		
			for (int i=0; i<nNum; i++)
			{
				LineSeg ls(ptRef, ptRef + vx*(dWidth) + vy*dDistrLength);
				pl.createRectangle(ls,vx,vy);
				PlaneProfile ppEl(cs);
				ppEl.joinRing(pl,_kAdd);
				PlaneProfile ppElTest = ppEl;
				ppElTest .shrink(-U(.5 * dGap));
				CoordSys csStretch;
				csStretch.setToAlignCoordSys(ls.ptMid(),vx,vy,vz,ls.ptMid(),vx,vy*2,vz);
				ppElTest.transformBy(csStretch);

				// check if odd point is within or on pline 
				if (ppElTest.pointInProfile(ptOdd) != _kPointOutsideProfile && !bOddCreated)
				{						
					// create the odd element near the selected point
					LineSeg ls(ptRef, ptRef + vx*dWidthRest + vy*dDistrLength);
					PLine plOdd(vz);
					plOdd.createRectangle(ls,vx,vy);
					PlaneProfile ppOdd(cs);
					ppOdd.joinRing(plOdd,_kAdd);
					ppOdd.intersectWith(ppOutline);
					ppEl = ppOdd;
					//ppEl.unionWith(ppOdd);
					ptRef.transformBy(vx*(dWidthRest +dGap));	
					bOddCreated=true;				
				}
				else
				{
					ppEl.intersectWith(ppOutline);
					ptRef.transformBy(vx*(dWidth+dGap));
				}
					
				// create elements
				PLine plRings[] = ppEl.allRings();
				int nIsOp[] = ppEl.ringIsOpening();
				for(int i=0; i<plRings.length(); i++)
				{
					if (!nIsOp[i])
					{
						ElementRoof el;
						el.dbCreate(gr,plRings[i]);
						el.setVecY(vy);
						el.setVecZ(vz);
						el.setDReferenceHeight(-_Map.getDouble("DECKENBALKENH"));
						el.setDBeamHeight(_Map.getDouble("DECKENBALKENH"));	

					// create pline underneath: depreciated 18.03.2010
					//	EntPLine epl;
					//	epl.dbCreate(plRings[i]);
					//	epl.assignToElementGroup(el, TRUE,0,'I');
					//	epl.setColor(132);	
											
					}// endif not nIsOp
				}// next i

				// check if one of the openings is fully inside
				for(int o=0; o<plOp.length(); o++)
				{
					Point3d ptOp[] = plOp[o].vertexPoints(true);
					int bInside = true;	
					for(int p=0; p<ptOp.length(); p++)
						if (PlaneProfile(pl).pointInProfile(ptOp[p]) != _kPointInProfile)
							bInside = false;
							
					// create opening
					if (bInside)
					{
						OpeningRoof opRoof;
						opRoof.dbCreate(gr,plOp[o]);
					}
				}// next o			
			}
		
		}
		else
		{
			PrPoint ssPW("\n" + T("|Select start point|")); 
			Point3d ptEl[0];
			while (1) 
			{
				if (ssPW.go()==_kOk)
				{
					ptEl.append(ssPW.value());
					if (ptEl.length() == 1)
						ssPW = PrPoint("\n" + T("|Select end point|"),ptEl[0]); 
					else
						ssPW = PrPoint("\n" + T("|Select start point|"));
						
					if (ptEl.length() == 2)	
					{
						Point3d ptRef = ptEl[0];
						ptRef = ptRef - vy * vy.dotProduct(ptRef-(ptOrg));//+vy*dSupport1
						ptRef.setZ(dElevation);
						
						// create enlarged dummy pline
						PLine pl(vz);
						LineSeg ls(ptRef - vy* U(10000), ptRef + vx*vx.dotProduct(ptEl[1]-ptEl[0]) + vy*(dDistrLength+U(10000)));
						pl.createRectangle(ls,vx,vy);
						PlaneProfile ppEl(cs);
						ppEl.joinRing(pl,_kAdd);
						ppEl.intersectWith(ppOutline);
						ppEl.transformBy(vz * (vz.dotProduct(ppEl.coordSys().ptOrg()-_PtW)+dElevation));
						
						// create elements
						PLine plRings[] = ppEl.allRings();
						int nIsOp[] = ppEl.ringIsOpening();
						for(int i=0; i<plRings.length(); i++)
						{
							if (!nIsOp[i])
							{
								ElementRoof el;
								el.dbCreate(gr,plRings[i]);
								el.setVecY(vy);
								el.setVecZ(vz);
								el.setDReferenceHeight(-_Map.getDouble("DECKENBALKENH"));
								el.setDBeamWidth(_Map.getDouble("DECKENBALKENH"));	
																				
							// create pline underneath
								EntPLine epl;
								epl.dbCreate(plRings[i]);
								epl.assignToElementGroup(el, TRUE,0,'I');
								epl.setColor(132);
								
								el.setSubType(sFP1);
								// set details
								ElemRoofEdge edges[] = el.elemRoofEdges();
								for(int e=0; e<edges.length(); e++)
									if (!edges[e].vecDir().isParallelTo(vy))
									{
										ElemRoofEdge edge = edges[e];
										edges[e].setPtNode(edge.ptNode());
										edges[e].setPtNodeOther(edge.ptNodeOther());
										edges[e].setVecDir(edge.vecDir());
										edges[e].setBIsDefault(!edge.bIsDefault());
										edges[e].setConstrDetail(sDefaultDetail);	
									}
								el.setElemRoofEdges(edges);
							}// endif not nIsOp
						}// next i
						// reset elememt points
						ptEl.setLength(0);	
					}	
				}
				else
					break;
			}// do while	
		}
		
		// erase possible jig
		if (tsl.bIsValid())
			tsl.dbErase();
		
	// send the rubber band tsl
		Entity entCreated[0];
		entCreated = gr.collectEntities(true,ElementRoof(),_kModelSpace);
		for (int e=0; e<entCreated .length(); e++)
		{
			ElementRoof elRoof = (ElementRoof)entCreated [e];
			if (elRoof.bIsValid())	
			{
			// declare the tsl props
				TslInst tslNew;
				String sScriptName = "LUX-DE_Dichtband"; // name of the script
				Vector3d vUcsX = elRoof .vecX();
				Vector3d vUcsY = elRoof .vecY();
				Beam bmAr[0];
				Entity entAr[0];
				Point3d ptAr[0];
				int nArProps[0];
				double dArProps[0];
				String sArProps[0];
				
				nArProps.append(251);
				sArProps.append("hsb25");
				entAr.append(elRoof);
				
				// create the collector mode tsl
				tslNew.dbCreate(sScriptName , vUcsX , vUcsY , bmAr, entAr, ptAr, nArProps, dArProps, sArProps); // create new instance

				break; // once is enough
			}		
		}
		
		eraseInstance();
		return;
	}	
//end on insert________________________________________________________________________________


// this script has various modes
	// Mode = 1	insert mode, creates the elements
	// Mode = 2  jig mode
	// all other modes will erase the instance
	int nMode = _Map.getInt("Mode");	


	if (nMode == 1)
	{
		;
		
		
		
	}

// jig mode - will terminate after jig show
	else if (nMode == 2)
	{
	//Display
		Display dpPlan(57);
		//dpPlan.dimStyle(sDimStyle);
		dpPlan.addViewDirection(_ZW);		
		
		if (_Map.hasPLine("plJig"))
		{
			Hatch hatch("ANSI36", U(1000));
			//hatch.setAngle(45);
			PLine plJig = _Map.getPLine("plJig");
			plJig.close();
			dpPlan.draw(plJig);
			dpPlan.draw(PlaneProfile(_Map.getPLine("plJig")),hatch);		
		}
		else
			eraseInstance();
		return;
	}
	else
		eraseInstance();		











#End
#BeginThumbnail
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
'14Y$KD)@@@``
`










#End
