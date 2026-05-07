#Version 7
#BeginDescription
Version 2.2    09.07.2007      th@hsbCAD.de
   - bugFix Lattenabstand bei ungleichen Lattendimensionen
Version 2.1    12.08.2006      th@hsbCAD.de
   - Lattenabstandsberechnung geändert (3.-4. Latte von Traufe gezählt)
   - HINWEIS: die Lattenabstrände werden aus allen Latten des Schnittes ermittelt.
     Dabei werden auch kurze zusätzliche Latten an Kaminen, Fenstern etc berücksichtigt, 
     so dass u.U. ein anderer Lattenabstand angezeigt werden kann. Ist dies nicht 
     gewünscht, so muß die Stabart der betroffenen Latte geändert werden (beliebige Art
     außer Zange, Sparren, Pfette, Dachlatte)
Version 2.0    07.07.2006      th@hsbCAD.de
   - Korrektut Abstand O1 auf OK Konterlatte
Version 1.9    06.07.2006      th@hsbCAD.de
   - Spaltenbreite der Tabelle über Griffe verschiebbar
   - Korrektur 'Abstand Unten 2'   
   - Korrektur 'Abstand Oben 1'
Version 1.8    09.06.2006      th@hsbCAD.de
   - bugFix Lattenabstände Abschleppung
Version 1.7    09.06.2006      th@hsbCAD.de
   - bugFix Lattenabstände
   - Spaltenbreite vom Bemassungsstil abhängig
Version 1.6    19.05.2006      th@hsbCAD.de
   - bugFix Lattenerkennung
   - Hinweis: alle Bauteile des Schnittes müssen vor der Listenauswertung
     nummeriert sein
Version 1.5    12.05.2006      th@hsbCAD.de
   - Eigenschaft 'Spaltenbreite' ergänzt
   - Lage der Tabelle verschieblich
Version 1.4    08.03.2006   HemmeterM@LuxHaus.de
   - Darstellungstext geändert
Version 1.3   17.02..2006   th@hsbCAD.de
   - neue Option 'Zoom Modus' gestattet die Anwendung für verschiedene
     Zoomeinstellungen
   - Schriftkopf für Kamindarstellung ergänzt
Version 1.2   07.02..2006   th@hsbCAD.de
   - Fehlerbehandlung, wenn keine gültigen Schnitte erkannt wurden. Hinweis:
     Schnitte müssen mindestens einer Gruppe zugeordnet sein.
Version 1.1   07.02..2006   th@hsbCAD.de
   - erzeugt Bauteiltabelle und Lattmaße
Version 1.0   06.02..2006   th@hsbCAD.de
   - erzeugt Profildarstellung im Layout
   - Schnitte müssen einer Gruppe zugeordnet sein













#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 2
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArSection[0];
	// collect sections from groups
	Group grAll[0];
	grAll = Group().allExistingGroups();
	TslInst tslSec[0];
	Point3d ptTo[0], ptLayoutCen[0];
	for(int g = 0; g < grAll.length(); g++)
	{
		Entity ents[0];
		ents = grAll[g].collectEntities(false, TslInst(), _kModelSpace);
		for(int e = 0; e < ents.length(); e++)
		{
			TslInst tslEnt = (TslInst)ents[e];
			if (tslSec.find(tslEnt) == -1 && tslEnt.scriptName() == "hsbLiveSection R12")
			{
				Map map = tslEnt.map();
				sArSection.append(tslEnt.propString(4));
				tslSec.append(tslEnt);
				ptTo.append(map.getPoint3d("ptTo"));
				if (map.hasMap("hsbChimney"))
					ptLayoutCen.append(map.getMap("hsbChimney").getPoint3d("ptLayoutCen"));
				else
					ptLayoutCen.append(map.getPoint3d("ptTo"));
			}
		}
	}		
	
	PropString sSection(1,sArSection,T("Section"));
	String sArZoomMode[] = {T("Complete Section"),T("Chimney")};
	PropString sZoomMode(3,sArZoomMode,T("Zoom Mode"));	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));
	PropInt nColor2 (1,92,T("Color") + " " + T("Table Header"));
	PropDouble dColW(0,U(300), "Spaltenbreite");
	
// bOnInsert
	if(_bOnInsert){
		//get sset	
		showDialog();		
  		Viewport vp = getViewport(T("Select the viewport from which the element is taken")); // select viewport
		 _Viewport.append(vp);
		
			int nZoomMode= sArZoomMode.find(sZoomMode);	
		
		if (nZoomMode==0)
		{
			_Pt0 = getPoint(T("Select insertion point of table"));
			_PtG.append(getPoint(T("Select lower left corner of section in viewport")));
		}
		else
		{
			_Pt0 = getPoint(T("Select reference point of chimney text"));
		}
		
	}//end OnInsert


// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);
	if (nColor2 > 255 || nColor2 < -1) nColor2.set(3);	
	
// some ints
	int nSection = sArSection.find(sSection);	
	int nZoomMode= sArZoomMode.find(sZoomMode);	

// error trap, no section found
	if (nSection < 0)	
	{
		reportMessage("\n" + T("None of the existing groups has a link to the LiveSection") + " " + T("Please add Sections to at least one group and recalc this tsl"));
		return;
	}
	
// vecs for textbox
	Vector3d vxT, vyT;
	vxT = _XW;
	vyT = _YW;	
	
// paperspace 
	Viewport vp;
	CoordSys csMs2Ps, csPs2Ms;
	
// _Viewport array has some elements	
	if (_Viewport.length()==0)
		return; 
	vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost
	double dScale = vp.dScale();

	csMs2Ps = vp.coordSys();
	csPs2Ms = csMs2Ps; csPs2Ms.invert(); // take the inverse of ms2ps


	
// adjust viewport
	Point3d ptToPs = ptTo[nSection];
	//ptToPs.vis(3);
	ptToPs.transformBy(csMs2Ps);
	if (nZoomMode == 1)
		csMs2Ps.setToAlignCoordSys(ptLayoutCen[nSection],_XW,_YW,_ZW,vp.ptCen(),_XW*dScale,_YW*dScale,_ZW*dScale);
	else
		csMs2Ps.setToAlignCoordSys(ptTo[nSection],_XW,_YW,_ZW,_PtG[0],_XW*dScale,_YW*dScale,_ZW*dScale);//
	vp.setCoordSys(csMs2Ps); // finally set the transformation to the viewport


	
// Z-Vector in Modelspace
	Vector3d vzMs = _ZW;
	vzMs.transformBy(csMs2Ps);
	vzMs.normalize();	
	

		
// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	double dColWidthFactor = dp.textLengthForStyle("Oben 2", sDimStyle)/ U(16.655);

// set the map from entity
	Map map = tslSec[nSection].map();
		
// additional text etc only for full section
	if (nZoomMode == 0){
		
		double dBaseOffset = U(300) * dScale;
		double dGap = 0.5;
		double dRowHeight = dp.textHeightForStyle("O", sDimStyle)*(1+dGap);	// * dScale
		
		//dp.draw(scriptName(),_Pt0, _XW, _YW, 0,0,_kDeviceX);	
		//dp.textHeight(dp.textHeightForStyle("O", sDimStyle) * dScale);
	
	
		
	
	// collect entities
		Entity entSection[0];
		Beam bmSec[0];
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
			}
	
	// compare section beams data with beams of roofplane
		Beam bmLath[0], bmPlate[0], bmRafter[0], bmTie[0];
		
	// content of table and varias of table
		double dColStdWidth = dColW*dScale;
		//double dColWidth[] = {2 * dColW *dScale, dColStdWidth , dColStdWidth , dColStdWidth , dColStdWidth,dColStdWidth };
		double dColWidth[] = {U(50)* dColWidthFactor , U(25)*dColWidthFactor , U(25)*dColWidthFactor , U(25)*dColWidthFactor , U(25)*dColWidthFactor , U(25)*dColWidthFactor };
	
		String sArCol1[0],sArCol2[0],sArCol3[0],sArCol4[0], sArCol5[0],sArCol6[0];	
		int nColTxt[0];
	
	
		for (int i = 0; i < erpSec.length(); i++)
		{
			CoordSys csErp = erpSec[i].coordSys();
			Vector3d vxErp, vyErp, vzErp;
			vxErp = csErp.vecX();
			vyErp = csErp.vecY();
			vzErp = csErp.vecZ();				
			Point3d ptOrgErp = csErp.ptOrg();
		
			// projected vector
			Vector3d vyN = vyErp.crossProduct(_ZW).crossProduct(_ZW);
			vyN.normalize();
			vyN.vis(_Pt0,3);
	
			// compare section beams data with beams of roofplane
			
			Beam bmErp[0];
			ToolEnt tent = erpSec[i];
			bmErp = tent.beam();
			for (int b = 0; b < bmSec.length(); b++)
			{
				
				
				// collect lath's
					if (bmSec[b].vecD(vzErp).isParallelTo(vzErp) && bmSec[b].type() == _kLath)
						bmLath.append(bmSec[b]);
						
				// collect beams
				if (bmErp.find(bmSec[b]) > -1)
				{
					
					
					// collect plates
					if (bmSec[b].vecD(vzMs).isParallelTo(vzMs))
					{
						//get extremes relative to roofplane
						Point3d ptExtr[] = bmSec[b].envelopeBody().extremeVertices(-vzErp);
						double dGG = vzErp.dotProduct(ptOrgErp - ptExtr[0]);
						if (dGG  > U(20))
							bmPlate.append(bmSec[b]);	
					}
					// collect rafters			
					if (bmSec[b].type() == _kRafter)	
						bmRafter.append(bmSec[b]);					
				}
				if (bmSec[b].type() == _kTieBeam)	
					bmTie.append(bmSec[b]);	
			}	
			
			bmLath = (-vyErp).filterBeamsPerpendicularSort(bmLath);
			
			
			// sort by posnum
			Beam bmAux;
			// rafters
			for (int p = 0; p < bmRafter.length(); p++)	
				for (int r = 0; r < bmRafter.length()-1; r++)	
					if (bmRafter[r].posnum() > bmRafter[r+1].posnum())
					{
						bmAux = bmRafter[r];
						bmRafter[r] = bmRafter[r+1];
						bmRafter[r+1]=bmAux ;
					}
			// plates
			for (int p = 0; p < bmPlate.length(); p++)	
				for (int r = 0; r < bmPlate.length()-1; r++)	
					if (bmPlate[r].posnum() > bmPlate[r+1].posnum())
					{
						bmAux = bmPlate[r];
						bmPlate[r] = bmPlate[r+1];
						bmPlate[r+1]=bmAux ;
					}		
			// ties
			for (int p = 0; p < bmTie.length(); p++)	
				for (int r = 0; r < bmTie.length()-1; r++)	
					if (bmTie[r].posnum() > bmTie[r+1].posnum())
					{
						bmAux = bmTie[r];
						bmTie[r] = bmTie[r+1];
						bmTie[r+1]=bmAux ;
					}
	
		//append lath infoto table
		String sLathDistr, sLathDistrU1,sLathDistrU2,sLathDistrO1,sLathDistrO2;	
		if (bmLath.length() > 4)
		{
			
			Beam bmU1, bmU2, bmU3, bmU4;
			if (bmLath.length() > 1) bmU1 = bmLath[bmLath.length()-1];
			if (bmLath.length() > 2) 
			{
				bmU2 = bmLath[bmLath.length()-2];
				sLathDistrU1.formatUnit(abs(vyErp.dotProduct(bmU1.ptCen() - bmU2.ptCen())) + 0.5*(bmU1.dD(vyErp)+bmU2.dD(vyErp)),2,0);
				sLathDistrO2.formatUnit(abs(vyErp.dotProduct(bmLath[0].ptCen() - bmLath[1].ptCen())),2,0);
			}
			if (bmLath.length() > 3) 
			{
				bmU3 = bmLath[bmLath.length()-3];
				
				sLathDistrU2.formatUnit(abs(vyErp.dotProduct(bmU3.ptCen() - bmU2.ptCen())),2,0);
				
			}
			if (bmLath.length() > 4) 
			{	
				bmU4 = bmLath[bmLath.length()-4];
				Point3d pt1, pt2;
				pt1 = bmU4.ptCen() + vyErp * 0.5 * bmU4.dD(vyErp);
				pt2 = bmU3.ptCen()+ vyErp * 0.5 * bmU3.dD(vyErp);				
				sLathDistr.formatUnit(abs(vyErp.dotProduct(pt1 - pt2)),2,0);				
			}
			else
				sLathDistr.formatUnit(abs(vyErp.dotProduct(bmLath[2].ptCen() - bmLath[3].ptCen())),2,0);
						
			if (_bOnDebug)
			{
				bmU1.realBody().vis(1);
				//bmU2.realBody().vis(1);
				//bmU3.realBody().vis(1);
				bmLath[2].realBody().vis(2);
				bmLath[3].realBody().vis(3);				
			}	
					

			
		}
		
		if (bmRafter.length() > 0 && bmLath.length() > 0)
		{
			// get trauf and ridgepoint
			PLine plErp = erpSec[i].plEnvelope();		
			Point3d ptErp[]= plErp.intersectPoints(Line(bmRafter[0].ptCen() + vyErp * 0.5 * bmRafter[0].dD(vyErp) ,-vyErp));
			if (ptErp.length() > 0)
			{
				Point3d ptLathO1 = bmLath[0].ptCen() + vyErp * 0.5 * bmLath[0].dD(vyErp);
				ptLathO1.vis(3);
				_ZW.vis(ptLathO1,1);
				Plane pnO1(ptLathO1, -vzErp);
				Line lnO1(ptErp[0], _ZW);
				
				Point3d ptLathO11 =lnO1.intersect(pnO1,0.5 * bmLath[0].dD(vzErp));
				ptLathO11.vis(33);
				sLathDistrO1.formatUnit(abs(vyErp.dotProduct(ptLathO11  - ptLathO1)) ,2,0);
				ptErp[0].vis(1);
			}			
		}
		
		// append lath data
		if(bmLath.length() > 0)
			{	
			sArCol1.append(bmLath.length()-1);
			sArCol2.append(sLathDistr);		
			sArCol3.append(sLathDistrU1);
			sArCol4.append(sLathDistrU2);
			sArCol5.append(sLathDistrO1);			
			sArCol6.append(sLathDistrO2);	
			nColTxt.append(nColor);	
	
			// append header for laths
			sArCol1.append(T("Qty"));
			sArCol2.append(T("Distance"));		
			sArCol3.append(T("Bottom") + " 1");
			sArCol4.append(T("Bottom") + " 2");
			sArCol5.append(T("Top") + " 1");			
			sArCol6.append(T("Top") + " 2");	
			nColTxt.append(nColor2);
		
			sArCol1.append(T("Lattung"));
			sArCol2.append(T(""));
			sArCol3.append(T(""));
			sArCol4.append(T(""));			
			sArCol5.append(T(""));	
			sArCol6.append(T(""));		
			nColTxt.append(nColor2);	
		}
	
	
					
		// declare beams for table
			Beam bmTable[0];
			bmTable.append(bmRafter);
			bmTable.append(bmPlate);
			bmTable.append(bmTie);		
		
		// calc birdsmouth depth if apllicable	
			double dPerp, dVert;
						
			// write data to table array
			int nQty = 1;
			for (int t = 0; t < bmTable.length(); t++)	
			{
				int bAdd = FALSE;
				if (bmTable.length() == t+1)
					bAdd = TRUE;
				else if (bmTable[t].posnum() == bmTable[t+1].posnum())
					nQty++;
				else
				{
					bAdd = TRUE;			
					nQty = 1;
				}	
				
				if (bAdd)
				{
					sArCol1.append(bmTable[t].name());
					sArCol2.append(bmTable[t].dW());
					sArCol3.append(bmTable[t].dH());
					// if it is a rafter calc the birdsmouth
					if (bmTable[t].type() == _kRafter && bmPlate.length() > 0)
					{
							
						Line ln(bmPlate[0].ptCen() + vyN * 0.5 * bmPlate[0].dD(vyN)+ 0.5 * vzMs * bmPlate[0].dD(vzMs) , bmPlate[0].vecX());// 					
						Plane pn(bmTable[t].ptCen(), bmPlate[0].vecX());
						Point3d ptAux1 = ln.intersect(pn,0);
						ln = Line(ptAux1, vzErp);
						pn = Plane(bmTable[t].ptCen(), vzErp);
						Point3d ptAux2 = ln.intersect(pn,0.5 * bmTable[t].dD(vzErp));
						ln = Line(ptAux1, vzMs);
						Point3d ptAux3 = ln.intersect(pn,0.5 * bmTable[t].dD(vzErp));				
						
						dPerp = Vector3d(ptAux2-ptAux1).length();
						dVert	= Vector3d(ptAux3-ptAux1).length();
						String sValue;
						sValue.formatUnit(dPerp,2,2);
						sArCol4.append(sValue);
						sValue.formatUnit(dVert,2,2);
						sArCol5.append(sValue);				
					}
					else
					{
						sArCol4.append("");
						sArCol5.append("");	
					}	
					sArCol6.append("");	
					nColTxt.append(nColor);													
				}// end if bAdd
			}// next t		
		}// next i erp
		
	// append header	
		sArCol1.append(T("Description"));
		sArCol2.append(T("Width"));
		sArCol3.append(T("Height"));
		sArCol4.append(T("rw.Obh."));			
		sArCol5.append(T("s.Obh."));	
		sArCol6.append(T(""));		
		nColTxt.append(nColor2);	
				
	// relocate grips all grips but notindex 0
		for (int i = 1 ; i < _PtG.length();i++)
			_PtG[i] = _PtG[i] - _YW * _YW.dotProduct(_PtG[i]-_Pt0);	
	
			
	// draw	
		PLine plV(_Pt0, _Pt0 + _YW * dRowHeight);
		PLine plH(_Pt0, _PtG[_PtG.length()-1]);//ptT, ptT + _XW * dTableWidth);
		Point3d ptTxt;// = ptT + (_XW+_YW) * dGap/2 * dRowHeight;		

	// loop row
		for (int i = 0; i < sArCol1.length(); i++)
		{
			dp.draw(plH);
			plH.transformBy(_YW* dRowHeight);	
			String sAllCol[] = {sArCol1[i],sArCol2[i],sArCol3[i],sArCol4[i],sArCol5[i],sArCol6[i]};
				
		// loop col
			for (int c = 0; c < dColWidth.length(); c++)
			{
				Point3d ptRefTmp = _Pt0;
				if (c>0)
					ptRefTmp = _PtG[c];
				// append grips of columns
				if (_PtG.length() < (c+2))
					_PtG.append(ptRefTmp  + _XW *dColWidth[c]);
							
				ptTxt = ptRefTmp  + (_XW+_YW) * dGap/2 * dRowHeight + i * _YW * dRowHeight;
				dp.color(nColTxt[i]);
				dp.draw( sAllCol[c],ptTxt, _XW, _YW, 1,1);
				dp.color(nColor);
				dp.draw(plV);					

				plV.transformBy(_PtG[c+1] -ptRefTmp );// _XW * dColWidth[c]);
			}
			dp.draw(plV);
			plV.transformBy(_Pt0 - _PtG[_PtG.length()-1]);
			plV.transformBy(_YW * dRowHeight);//-_XW * dTableWidth + _YW * dRowHeight);		
		}
		dp.draw(plH);
	
	}// end if additional text	Complete Section
	
	else if (nZoomMode == 1) 
	{
		Map mapChim = map.getMap("hsbChimney")	;
		// format values
		String sChimDim[6];
		sChimDim[0].formatUnit(mapChim.getDouble("width")/10, 2, 0);
		sChimDim[1].formatUnit(mapChim.getDouble("depth")/10 , 2, 0);
		sChimDim[2].formatUnit(mapChim.getDouble("headHeight") /10 , 2, 0);						
		sChimDim[3].formatUnit(mapChim.getDouble("widthHead")/10, 2, 0);
		sChimDim[4].formatUnit(mapChim.getDouble("depthHead")/10 , 2, 0);
		sChimDim[5].formatUnit(mapChim.getDouble("totalHeight") /10, 2, 0);
		
		dp.draw(sChimDim[0] + "/" + sChimDim[1], _Pt0, _XW, _YW, 1,1);
		dp.draw(sChimDim[3] + "/" + sChimDim[4], _Pt0 - _YW * U(400), _XW, _YW, 1,1);
	}
	
	
	
	
	
	
		
		
		
	
	
	
	
	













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
M"`#T`9`#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`#]N5S_`#I7U%<:1CK3
M&)0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*.M`"4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`"CCDT`.
M.,\G@]/:D(0GL>U`#:8PH`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`4=:`$H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`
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
'G]/\*`#_V5+M
`







#End
