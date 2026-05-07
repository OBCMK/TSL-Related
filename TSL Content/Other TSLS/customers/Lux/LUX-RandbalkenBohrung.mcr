#Version 8
#BeginDescription

/// Version 1.0   th@hsbCAD.de   19.03.2010
/// initial version

/// Dieses TSL erzeugt eine Verteilung an Bohrungen in einem Balken. Die Verteilung berücksichtigt
/// mögliche Kontaktflächen mit optional gewählten Balken einschließlich deren Bearbeitungen
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Verteilung an Bohrungen in einem Balken. Die Verteilung berücksichtigt
/// mögliche Kontaktflächen mit optional gewählten Balken einschließlich deren Bearbeitungen
/// </summary>

/// <command=de>
/// Wurde das TSL manuell eingfügt, so wartet die Instanz auf die Bestätigung zur Erzeugung der Bohrung.
/// Bis zu diesem Zeitpunkt wird eine Vorschau angezeigt.
/// </command>

/// History
/// Version 1.0   th@hsbCAD.de   19.03.2010
/// initial version

// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	String sArNY[] = { T("|No|"), T("|Yes|")};

	String propS[0],propD[0],propN[0];	
	propD.append(T("|Diameter|"));
	PropDouble dDiameter(0,U(10),propD[propD.length()-1]);	
	propD.append("   " + T("|Offset|") + " " + T("|Axis|"));
	PropDouble dOffsetAxis(1,U(0),propD[propD.length()-1]);	
	propN.append(T("|Color|"));
	PropInt nColor(0,7,propN[propN.length()-1]);	

// declare arrays for tsl cloning
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	Beam bmAr[0];
	Entity entAr[0];
	Point3d ptAr[0];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();
			
// on insert
	if (_bOnInsert)
	{	
		setOPMKey("Verteilung");
		propS.append(T("|Distribution Rule|"));
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(0, sArDistribution, propS[propS.length()-1],1);	
			
		propD.append("   " + T("|Offset|") + " " + T("|Start|"));
		PropDouble dOffsetStart(2,U(0),propD[propD.length()-1]);	
	
		propD.append("   " + T("|Offset|") + " " + T("|End|"));
		PropDouble dOffsetEnd(3,U(0),propD[propD.length()-1]);	

		propD.append("   " + T("|Offset|") + " " + T("|Axis|"));
		PropDouble dOffsetAxis(1,U(0),propD[propD.length()-1]);
			
		propD.append("   " + T("|Offset|") + " " + T("|Distribution|"));
		PropDouble dOffsetDistribution(4,U(650),propD[propD.length()-1]);	
	
		propD.append(T("|Edge|")+" " +T("|Offset|"));
		PropDouble dOffsetEdge(5,U(10),propD[propD.length()-1]);		
		propD.append(T("|Edge|")+" " +T("|Offset|")+ " " + T("|Length|"));
		PropDouble dOffsetEdgeLength(6,U(20),propD[propD.length()-1]);	
		propD.append(T("|Edge|")+" " +T("|Offset|") + " " + T("|Holes|"));
		PropDouble dOffsetEdgeHole(7,U(10),propD[propD.length()-1]);			
		

		
		if (insertCycleCount()>1) { eraseInstance(); return; }
		// show the dialog if no catalog in use
		if (_kExecuteKey == "")
			showDialog();			
		else
			// set properties from catalog
			setPropValuesFromCatalog(_kExecuteKey);			
		_Beam.append(getBeam());
		PrEntity ssE(TN("|Select contacting beams|"), Beam());
		Beam bm[0];
		if (ssE.go())
			bm = ssE.beamSet(); 	
		_Beam.append(bm);	

		// allow optional selection
		while (1)
		{
			PrPoint ssP(TN("|Start point|")); 
			if (ssP.go()==_kOk)  // do the actual query
			{
				_PtG.append(ssP.value());
				break;	
			}
			else
				break; // out of infinite while
		}
		if (_PtG.length()>0)
		{
			while (1)
			{
				PrPoint ssP(TN("|End point|"),_PtG[0]); 
				if (ssP.go()==_kOk)
				{
					_PtG.append(ssP.value());
					break;	
				}					
				else
					break; // out of infinite while	
			}
		}
		if (_PtG.length()<2)
		{
			_PtG.append(_Beam[0].ptCenSolid()-.5*_Beam[0].vecX()*_Beam[0].solidLength());
			_PtG.append(_Beam[0].ptCenSolid()+.5*_Beam[0].vecX()*_Beam[0].solidLength());	
		}
		_Pt0 = _Beam[0].ptCenSolid();	
		

		ptAr.append(_Pt0);
		ptAr.append(_PtG);
		bmAr = _Beam;
		mapTsl.setInt("mode",2);
		vUcsX = _X0;
		vUcsY = _Y0;
		
	// create tsl
		tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
			nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance			
		
		
		eraseInstance();
		return;	
	}
// end on insert_______________________________________________________________________________________________

// mode
	int nMode = _Map.getInt("mode");
	// 0 = drill
	// 1 = distribute
	// 2 = distribute paused
	
	Display dp(nColor);
	
// assigning
	if (_Beam[0].element().bIsValid())
		assignToElementGroup(_Beam[0].element(),TRUE,0,'E');	
			
// drill mode
	if (nMode==0)
	{
	// coordSys
		Vector3d vx,vy,vz;
		vx = _X0;
		vy = _Y0;
		vz = _Z0;		
	
	// Drill
		Point3d ptDr1 = _Pt0-vz*(.5*_Beam[0].dD(vz))-vy*dOffsetAxis;
		Point3d ptDr2 = _Pt0+vz*(.5*_Beam[0].dD(vz))-vy*dOffsetAxis;
				
		Drill dr(ptDr1,ptDr2,dDiameter/2);
		_Beam[0].addTool(dr);
		
	// draw
		PLine pl(ptDr1,ptDr2,ptDr2-dDiameter*(2*vz-.5*vx));
		CoordSys cs;
		cs.setToRotation(45,vz,ptDr1);
		for (int i=0;i<8;i++)
		{
			if (i==0) dp.color(1);
			else if(i==6) dp.color(3);
			else dp.color(nColor);
		
			dp.draw(pl);
			pl.transformBy(cs);
		}	
		
		return;
	}
	
// distribution mode
	else if(nMode>0)
	{	
		setOPMKey("Verteilung");
		
		propS.append(T("|Distribution Rule|"));
		String sArDistribution[] = { T("|Fixed Distribution|"), T("|Even Distribution|")};
		PropString sDistribution(0, sArDistribution, propS[propS.length()-1],1);	
			
		propD.append("   " + T("|Offset|") + " " + T("|Start|"));
		PropDouble dOffsetStart(2,U(0),propD[propD.length()-1]);	
	
		propD.append("   " + T("|Offset|") + " " + T("|End|"));
		PropDouble dOffsetEnd(3,U(0),propD[propD.length()-1]);	

		propD.append("   " + T("|Offset|") + " " + T("|Axis|"));
		PropDouble dOffsetAxis(1,U(0),propD[propD.length()-1]);
			
		propD.append("   " + T("|Offset|") + " " + T("|Distribution|"));
		PropDouble dOffsetDistribution(4,U(650),propD[propD.length()-1]);	
	
		propD.append(T("|Edge|")+" " +T("|Offset|"));
		PropDouble dOffsetEdge(5,U(10),propD[propD.length()-1]);		
		propD.append(T("|Edge|")+" " +T("|Offset|")+ " " + T("|Length|"));
		PropDouble dOffsetEdgeLength(6,U(20),propD[propD.length()-1]);	
		propD.append(T("|Edge|")+" " +T("|Offset|") + " " + T("|Holes|"));
		PropDouble dOffsetEdgeHole(7,U(10),propD[propD.length()-1]);				
		
		
	// on creation take properties from catalog or map catalog name
		if (_bOnDbCreated) 
		{
			if (_Map.hasString("CatalogEntry"))
				setPropValuesFromCatalog(_Map.getString("CatalogEntry"));				
			else
				setPropValuesFromCatalog(T("|_LastInserted|"));
		}
			
	// tool dimensions
		double dXTool = dDiameter, dYTool=dDiameter;
	
	// coordSys
		Vector3d vx,vy,vz;
		vx = _X0;
		vy = _Y0;
		vz = _Z0;
		
	// the beams
		Beam bm[0];
		bm = _Beam;
		Point3d ptCen = bm[0].ptCenSolid();
	
	// make sure we 2 grips
		if (_PtG.length()<2)
		{
			_PtG.setLength(0);
			_PtG.append(_Beam[0].ptCenSolid()-.5*_Beam[0].vecX()*_Beam[0].solidLength());
			_PtG.append(_Beam[0].ptCenSolid()+.5*_Beam[0].vecX()*_Beam[0].solidLength());				
		}
	
	// ints
		int nDistribution=sArDistribution.find(sDistribution,0);
		
	// make sure the grips have an offset
		if (Vector3d(_PtG[0]-_PtG[1]).length()<dEps)
			_PtG[1] = _PtG[0]+vx*dEps;
			
	// total length and max iteration steps		
		double dL = Vector3d(_PtG[0]-_PtG[1]).length();
		double dStep = U(1);
		int nMax = dL/dStep;
		
	// add triggers
		String sTrigger[] = {T("|Insert Drills|")};
		for (int i = 0; i < sTrigger.length(); i++)
			addRecalcTrigger(_kContext, sTrigger[i]);	
	
	// trigger 0 insert drills
		if ((_bOnRecalc && _kExecuteKey==sTrigger[0]))
		{
			_Map.setInt("mode",1);
			nMode = 1;
		}	
		
	// allign vx in respect of the grips
		if (vx.dotProduct(_PtG[1]-_PtG[0])<0)
			vx*=-1;
		
	// allign the vectors 
		// based on predefined 
		if (_Map.hasVector3d("vz"))
			vz = _Map.getVector3d("vz");
		//towards the face of a potential second beam
		else if (bm.length()>1)
		{
			Point3d pt = Line(bm[1].ptCenSolid(),bm[1].vecX()).closestPointTo(ptCen);
			vz = bm[0].vecD(pt-ptCen);
			vy = vx.crossProduct(-vz);	
		}		
		
		vx.vis(_Pt0, 1);
		vy.vis(_Pt0, 3);
		vz.vis(_Pt0, 150);
		Point3d ptRef = ptCen+vy*dOffsetAxis;
	
	// repos grips
		for (int i=0;i<_PtG.length();i++)
			_PtG[i] = 	_PtG[i]-vy*vy.dotProduct(_PtG[i]-_Pt0)-vz*vz.dotProduct(_PtG[i]-_Pt0);
		
	
	// declare beam arrays
		Beam bmArThis[] = {bm[0]};
		Beam bmArOther[0];
		for (int i=1;i<bm.length();i++)
			bmArOther.append(bm[i]);
			
	// compute the common profile
		PlaneProfile ppThis(CoordSys(ptCen,vx,vy,vz)),ppOther(CoordSys(ptCen,vx,vy,vz));
		Beam bmTest[0];
		bmTest = bmArThis;
		for (int k=0;k<2;k++)
		{
		// get brutto
			PlaneProfile pp;
			for (int i=0;i<bmTest.length();i++)
			{
				PlaneProfile ppTest = bmTest[i	].realBody().shadowProfile(Plane(ptCen,vz));	
				if (pp.area()<pow(dEps,2))
					pp=ppTest;
				else
					pp.unionWith(ppTest);
			}
	
		// scale to netto
			PLine plRings[]=pp.allRings();
			int bIsOp[] = pp.ringIsOpening();
			for(int r=0;r<plRings.length();r++)
				if (!bIsOp[r])
				{
				// scale the contour due to edge offsets
					PlaneProfile ppTmp(plRings[r]);
					ppTmp.shrink(dOffsetEdge);
					LineSeg ls = ppTmp.extentInDir(vx);
					double dL = abs(vx.dotProduct(ls.ptStart()-ls.ptEnd()));
					CoordSys cs;
					cs.setToAlignCoordSys(ls.ptMid(),vx,vy,vz,ls.ptMid(),vx*(dL+2*(dOffsetEdge-dOffsetEdgeLength))/dL,vy,vz);
					ppTmp.transformBy(cs);	
					if(k==0)
						ppThis.unionWith(ppTmp);	
					else
						ppOther.unionWith(ppTmp);										
				}
			
		// subtract all scaled holes
			for (int r=0;r<bIsOp.length();r++)
			{
				if (bIsOp[r])
				{
					PlaneProfile ppOp(plRings[r]);
					ppOp.shrink(-	dOffsetEdgeHole);
					if(k==0)
						ppThis.subtractProfile(ppOp);
					else
						ppOther.subtractProfile(ppOp);					
				}
			}	
			bmTest = bmArOther;
		}// next k
		
	// the netto profile
		PlaneProfile ppNetto = ppThis;
		if (bm.length()>1)
			ppNetto.intersectWith(ppOther);
		
	// draw netto
		dp.color(85);
		dp.draw(ppNetto,_kDrawFilled);	
		
	// the tooling area
		PLine plRec(vz);
		plRec.createRectangle(LineSeg(ptRef-vx*U(20000)+vy*(.5*dYTool+dEps),ptRef+vx*U(20000)-vy*(.5*dYTool+dEps)),vx,vy);
		ppNetto.intersectWith(PlaneProfile(plRec));			
	
		
	// place start and end tool
		Point3d ptTool[0];
		Point3d ptStart = _PtG[0]+vy*dOffsetAxis+vx*dOffsetStart, ptEnd = _PtG[1]+vy*dOffsetAxis-vx*dOffsetEnd;
		Vector3d vxDistr = vx;
		Point3d pt = ptStart;
		for (int k=0;k<2;k++)
		{
			int n;
			plRec.createRectangle(LineSeg(ptRef-.5*(vx*dXTool+vy*dYTool),ptRef+.5*(vx*dXTool+vy*dYTool)),vx,vy);
			plRec.transformBy(pt-ptRef);
			PlaneProfile ppTest = ppNetto;
			ppTest.joinRing(plRec,_kSubtract);
			double dArea = ppNetto.area()-plRec.area();
			double dAreaTest = ppTest.area();	
			while (n<nMax && abs(dAreaTest-dArea)>dEps)
			{
				plRec.transformBy(vxDistr*dStep);
				n++;
				ppTest = ppNetto;
				ppTest.joinRing(plRec,_kSubtract);
				dAreaTest = ppTest.area();
			}
			
			dp.color(1);
			dp.draw(PlaneProfile(plRec),_kDrawFilled);
			
		// subtract increased from netto
			PlaneProfile ppRec(plRec);
			ppRec.shrink(-dOffsetEdgeHole);
			ppNetto.subtractProfile(ppRec);
		// collect tool point
			ptTool.append(PlaneProfile(plRec).extentInDir(vx).ptMid());	
			pt=ptEnd;
			vxDistr *=-1;
		}
		vxDistr = vx;
		
	// requested distribution
		Point3d ptToolRequested[0];
		if (ptTool.length()>1)
		{
			ptStart = ptTool[0];
			ptEnd = ptTool[1];
			
			double d = abs(Vector3d(ptEnd-ptStart).length());
	
			int nQty = d/dOffsetDistribution+1;					
			double dMyOffset = dOffsetDistribution;
			if(nDistribution==1)
			{
				if(nQty<=0)nQty=1;
				dMyOffset =d/nQty;
				if(nQty>1) nQty++;
			}
			
			Point3d pt = ptStart;
			for (int p= 0;p<nQty;p++)
			{	
				ptToolRequested.append(pt);
				pt.transformBy(vxDistr*dMyOffset);
			}	
			//for (int i=0;i<ptToolRequested.length();i++)
			//	ptToolRequested[i].vis(94);		
			
			
		// store all holes. the direction flag will be reset if the requested location is not in same hole	
			PLine plRings[]=ppNetto.allRings();
			int bIsOp[] = ppNetto.ringIsOpening();	
			PLine plHoleReminder;
			
		// find closest possibility	
			int nDir; // direction flag
			for (int i=1;i<ptToolRequested.length()-1;i++)		
			{
				PLine plThisHole;
				for (int r=0;r<bIsOp.length();r++)
					if (bIsOp[r] && PlaneProfile(plRings[r]).pointInProfile(ptToolRequested[i])==_kPointInProfile)
						plThisHole = plRings[r];
				
				if (abs(plThisHole.area()-plHoleReminder.area())>dEps)
					nDir=0;	
				plHoleReminder = plThisHole;
				
				int n;
				plRec.createRectangle(LineSeg(ptRef-.5*(vx*dXTool+vy*dYTool),ptRef+.5*(vx*dXTool+vy*dYTool)),vx,vy);
				plRec.transformBy(ptToolRequested[i]-ptRef);
				
				PLine plRec1 = plRec;
				PLine plRec2 = plRec;
				
				PlaneProfile ppTest1 = ppNetto;
				PlaneProfile ppTest2 = ppNetto;
				ppTest1.joinRing(plRec,_kSubtract);
				ppTest2.joinRing(plRec2,_kSubtract);
				
				double dArea = ppNetto.area()-plRec.area();
				double dAreaTest1 = ppTest1.area();	
				double dAreaTest2 = ppTest2.area();
				
			// find closest possibility, preferrable against distribution direction to avoid less distribution points than requested	
				while (n<nMax && (abs(dAreaTest1-dArea)>dEps && abs(dAreaTest1-dArea)>dEps) )
				{
					// allow against distribution only if the last one was'nt against
					if(nDir>-1)
						plRec1.transformBy(-vxDistr*dStep);
					plRec2.transformBy(vxDistr*dStep);
					
					n++;
					ppTest1 = ppNetto;
					ppTest2 = ppNetto;
					ppTest1.joinRing(plRec1,_kSubtract);
					ppTest2.joinRing(plRec2,_kSubtract);
					dAreaTest1 = ppTest1.area();
					dAreaTest2 = ppTest2.area();
					
					if(abs(dAreaTest1-dArea)<dEps)
					{
						plRec = plRec1;
						nDir =-1;
						break;
					}
					else if(abs(dAreaTest2-dArea)<dEps)
					{
						plRec = plRec2;
						nDir=1;
						break;
					}				
				}
	
				if (_bOnDebug && nDir!=0)
				{
					String s = "against";
					if (nDir==1) s="in";
					reportNotice("\nLocation " + i +" shifted " + s + " distribution direction");
				}		
				
			// 	if the location was shifted against distribution direction the module needs to change as the distance
			// between two locations might be bigger tahn requested -> reposition all following requested grips 
				if (nDir==-1)
				{
					PlaneProfile ppRec(plRec);
					Point3d ptFrom, ptTo;
					ptFrom = ppRec.extentInDir(vx).ptMid();
					ptTo = ptToolRequested[ptToolRequested.length()-1];
					double d = abs(Vector3d(ptTo -ptFrom ).length());
	
					int nQtyRemain = nQty-i-1;
					if (nQtyRemain>0)
					{
						dMyOffset = d/(nQtyRemain);					
						if (_bOnDebug) reportNotice("\n   offset requested: " + dOffsetDistribution + " now changed to " + dMyOffset);
						
						Point3d pt = ptFrom;
						for (int p= 0;p<nQtyRemain;p++)
						{	
							//pt.vis(i);
							ptToolRequested[p+i] = pt;//.vis(5);//.append(pt);
							pt.transformBy(vxDistr*dMyOffset);
						}	
					}
				}// END negative direction
			
			
				PlaneProfile ppRec(plRec);
				ppRec.shrink(-dOffsetEdgeHole);
				ppNetto.subtractProfile(ppRec);
				ptTool.append(ppRec.extentInDir(vx).ptMid());
				
				dp.color(1);
				dp.draw(PlaneProfile(plRec),_kDrawFilled);
				//plRec.vis(8);		
			}	// next i tool requested		
		}
	// END requested distribution
	
	
	//		PlaneProfile ppRec(plRec);
	//		ppRec.shrink(-dOffsetEdgeHole);
	//		ppNetto.subtractProfile(ppRec);
	
		dp.color(145);
		dp.draw(ppNetto,_kDrawFilled);
		

	// pause execution
		if (nMode==2)
			return;
		
	// tooling points
		bmAr.append(bm[0]);
		mapTsl.setInt("mode",0);
		vUcsX = vx;
		vUcsY = vy;
		for (int i=0;i<ptTool.length();i++)
		{
			ptAr.setLength(0);
			ptAr.append(ptTool[i]);
		// create tsl
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		}
	
		
		eraseInstance();
		return;	
	}			

#End
#BeginThumbnail
M_]C_X``02D9)1@`!`0$`:P!K``#_VP!#``@&!@<&!0@'!P<)"0@*#!0-#`L+
M#!D2$P\4'1H?'AT:'!P@)"XG("(L(QP<*#<I+#`Q-#0T'R<Y/3@R/"XS-#+_
MVP!#`0D)"0P+#!@-#1@R(1PA,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C(R
M,C(R,C(R,C(R,C(R,C(R,C(R,C(R,C+_P``1"`*M`WL#`2(``A$!`Q$!_\0`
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
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`*
M***`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HH
MHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB
M@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`
M"BBB@`HHHH`****`"BBJ>I:MINC6ZW&J:A:6,#.$62ZF6)2V"<`L0,X!./8T
M`7**XZY^)GAR)9!:/>ZA*IPB6MI)MEYZI*X6(C'(._!'0G(SC77Q,U.5I!I^
M@0PQL,1RWMY^\0XZM$BLIP><"3D8Y4GC*5:G'XF8SQ%*'Q21Z517C-YXF\4:
MCD7&M_9HV38T.G6ZPJR]SN??(K<XRKKC`Q@\GJOAOYW_`!,_-O+ZY_U6/M=Y
M+/M^_P!-[''OCK@>E9PQ5.<U")E3QM*I45..MSO****Z3K"BBB@`HHHH`***
M*`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`
MHHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"B
MBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***
M*`"BHYYX;6WEN+B5(8(D+R22,%5%`R22>``.<US5Q\1O"=O($75A=@C.^P@E
MNT'L7B5E!]B<X(..12;2W$VEJSJ:*\ZN?BA.^W^SO#<W&=_]H7:0?3;Y?FY[
MYSMQQC.3C&O/&?BJ^R!?VNG1[MZBRM@TBCLA>7<K#GJ$4D@'@9%82Q5*/4YI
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
MQ?Q(****[#D"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`//OBS_P`@K0O^PK_[;7%>>UZ%\6?^05H7_85_]MKBO/:\S&_Q%Z'H83X'
MZA1117(=04444`%5;_\`X]T_Z[P_^C%JU56__P"/=/\`KO#_`.C%H0%ZLJS_
M`.0AJW_7TO\`Z)BK5K*L_P#D(:M_U]+_`.B8J<.HI]"[1113`****`"BBB@#
MT7X2?\@G7?\`L*G_`-)H*]"KSWX2?\@G7?\`L*G_`-)H*]"KV*7P1]$>34^-
M^H4445H0%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!7S[-_R%=8_["M]_P"E,E?05?/L
MW_(5UC_L*WW_`*4R5R8W^&O4ZL)\;]!****\P]`****`*\/_`"%;C_KA%_Z%
M)5RJ</\`R%;C_KA%_P"A25<I/<<0K-U3_C[TK_K[;_T3+6E6;JG_`!]Z5_U]
MM_Z)EIPW%/8M44450@HHHH`H:Y_R`-2_Z]9?_0#7TM7S3KG_`"`-2_Z]9?\`
MT`U]+5Z&#^%G#B_B04445V'(%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`>??%G_D%:%_V%?\`VVN*\]KT+XL_\@K0O^PK_P"VUQ7G
MM>9C?XB]#T,)\#]0HHHKD.H****`"JM__P`>Z?\`7>'_`-&+5JJM_P#\>Z?]
M=X?_`$8M"`O5E6?_`"$-6_Z^E_\`1,5:M95G_P`A#5O^OI?_`$3%3AU%/H7:
M***8!1110`4444`>B_"3_D$Z[_V%3_Z305Z%7GOPD_Y!.N_]A4_^DT%>A5[%
M+X(^B/)J?&_4****T("BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH
M`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`KY]F_P"0KK'_`&%;
M[_TIDKZ"KY]F_P"0KK'_`&%;[_TIDKDQO\->IU83XWZ"4445YAZ`4444`5X?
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
M",CCC@D?C6G11R1[!S2[F=_8&C?]`FP_\!D_PH_L#1O^@38?^`R?X5HT4<L>
MP<S[F=_8&C?]`FP_\!D_PH_L#1O^@38?^`R?X5HT4<L>P<S[F8_AS0Y8VCDT
M;3G1@596M4((/4$8K3HHII);";;W"BBBF(****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHH
MH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@
M`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"
MBBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`**
M**`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`***RM9U^TT/R/M
M,<S^=NV^4`<8QG.2/6DVDKL3:2NS5HKE?^$_TK_GWO/^^%_^*H_X3_2O^?>\
M_P"^%_\`BJCVT.Y/M(=SJJ*Y7_A/]*_Y][S_`+X7_P"*H_X3_2O^?>\_[X7_
M`.*H]M#N'M(=SJJ*Y7_A/]*_Y][S_OA?_BJ/^$_TK_GWO/\`OA?_`(JCVT.X
M>TAW.JHKE?\`A/\`2O\`GWO/^^%_^*H_X3_2O^?>\_[X7_XJCVT.X>TAW.JH
MKE?^$_TK_GWO/^^%_P#BJ/\`A/\`2O\`GWO/^^%_^*H]M#N'M(=SJJ*Y7_A/
M]*_Y][S_`+X7_P"*H_X3_2O^?>\_[X7_`.*H]M#N'M(=SJJ*Y7_A/]*_Y][S
M_OA?_BJ/^$_TK_GWO/\`OA?_`(JCVT.X>TAW.JHKE?\`A/\`2O\`GWO/^^%_
M^*H_X3_2O^?>\_[X7_XJCVT.X>TAW.JHKE?^$_TK_GWO/^^%_P#BJ/\`A/\`
M2O\`GWO/^^%_^*H]M#N'M(=SJJ*Y7_A/]*_Y][S_`+X7_P"*H_X3_2O^?>\_
M[X7_`.*H]M#N'M(=SJJ*Y7_A/]*_Y][S_OA?_BJ/^$_TK_GWO/\`OA?_`(JC
MVT.X>TAW.JHKE?\`A/\`2O\`GWO/^^%_^*H_X3_2O^?>\_[X7_XJCVT.X>TA
MW.JHKE?^$_TK_GWO/^^%_P#BJ/\`A/\`2O\`GWO/^^%_^*H]M#N'M(=SJJ*Y
M7_A/]*_Y][S_`+X7_P"*H_X3_2O^?>\_[X7_`.*H]M#N'M(=SJJ*Y7_A/]*_
MY][S_OA?_BJ/^$_TK_GWO/\`OA?_`(JCVT.X>TAW.JHKE?\`A/\`2O\`GWO/
M^^%_^*H_X3_2O^?>\_[X7_XJCVT.X>TAW.JHKE?^$_TK_GWO/^^%_P#BJ/\`
MA/\`2O\`GWO/^^%_^*H]M#N'M(=SJJ*Y7_A/]*_Y][S_`+X7_P"*H_X3_2O^
M?>\_[X7_`.*H]M#N'M(=SJJ*Y7_A/]*_Y][S_OA?_BJ/^$_TK_GWO/\`OA?_
M`(JCVT.X>TAW.JHKE?\`A/\`2O\`GWO/^^%_^*H_X3_2O^?>\_[X7_XJCVT.
MX>TAW.JHKE?^$_TK_GWO/^^%_P#BJ/\`A/\`2O\`GWO/^^%_^*H]M#N'M(=S
MJJ*Y7_A/]*_Y][S_`+X7_P"*H_X3_2O^?>\_[X7_`.*H]M#N'M(=SJJ*Y7_A
M/]*_Y][S_OA?_BJ/^$_TK_GWO/\`OA?_`(JCVT.X>TAW.JHKE?\`A/\`2O\`
MGWO/^^%_^*H_X3_2O^?>\_[X7_XJCVT.X>TAW.JHKE?^$_TK_GWO/^^%_P#B
MJ/\`A/\`2O\`GWO/^^%_^*H]M#N'M(=SJJ*Y7_A/]*_Y][S_`+X7_P"*H_X3
M_2O^?>\_[X7_`.*H]M#N'M(=SJJ*Y7_A/]*_Y][S_OA?_BJ/^$_TK_GWO/\`
MOA?_`(JCVT.X>TAW.JHKE?\`A/\`2O\`GWO/^^%_^*H_X3_2O^?>\_[X7_XJ
MCVT.X>TAW.JHKE?^$_TK_GWO/^^%_P#BJ/\`A/\`2O\`GWO/^^%_^*H]M#N'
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
M6J@]?@L:4J<E--G24445N=@4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%
M`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`
M%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
910`4444`%%%%`!1110`4444`%%%%`'__V44`
`

#End
