#Version 7
#BeginDescription
Erzeugt eine kollisionsfreie Nummerierung
Version 1.5   21.03.2007   th@hsbCAD.de
   - Auswahl der Stäbe und Schutzbereiche getrennt
   - automatische Gruppenzuordnung zur Gruppe 'Nummer' der jeweiligen Etage/Level
     Die Gruppenzuordnung wird aus dem zuerst gewählten Stab abgeleitet
Version 1.4   21.03.2007   th@hsbCAD.de
   - es kann über das Kontextmenü ein geschützter Bereich hinzugefügt werden
     Der geschütze Bereich wird als Polylinie generiert und in der Gruppe 'Haus\Hilfs-
     linien gezeichnet. Ist diese Gruppe bnicht vorhanden, so wird sie neu erzeugt.
Version 1.3   19.03.2007   th@hsbCAD.de
   - Elemente ergänzt
Version 1.2   02.03.2007   th@hsbCAD.de
   - Kollisionsprüfung erweitert
Version 1.1   01.03.2007   th@hsbCAD.de
   - Darstellung verbessert
Version 1.0   28.02.2007   th@hsbCAD.de





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 5
#KeyWords number;display;collision
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	//PropDouble dXX(0, U(50), T("X-Offset"));	
	//PropDouble dYY(1, U(50), T("Y-Offset"));	

	//PropString sAllowBm(1, sArNY, T("Allow number on beam"));			
	PropInt nColor(0, 7, T("Color"));
	PropInt nBackColor(1, -2, T("Background Color"));	

	PropString sDimStyle(0, _DimStyles, T("Dimstyle"));	
	
// on insert
	if (_bOnInsert)
	{
		showDialogOnce();	
		PrEntity ssE(T("Select beams"), Beam());
		Beam bm[0];
		if (ssE.go())
		{
			Entity ents[0];
			ents = ssE.set();
			for (int i = 0; i < ents.length(); i++)
				if (ents[i].bIsKindOf(Beam()))
					_Beam.append((Beam)ents[i]);
		}
		PrEntity ssE2(T("Select protected areas as closed plines"), EntPLine());
		if (ssE2.go())
		{
			Entity ents[0];
			ents = ssE2.set();
			for (int i = 0; i < ents.length(); i++)
				if (ents[i].bIsKindOf(EntPLine()))
					_Entity.append(ents[i]);
		}
		if (_Beam.length() < 1)
			eraseInstance();
		
		return;
	}	
//end on insert________________________________________________________________________________

// check beam length
	if (_Beam.length() < 1)
	{
		eraseInstance();
		return;
	}

	_Pt0 = _Beam[0].ptCen();
	_Pt0.setZ(U(20000));
	Plane pn(_Pt0,_ZW);

// add triggers
	String sTrigger[] = {T("Add protected area")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);

// trigger0: 
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		Point3d ptC[0];
		ptC.append(getPoint(T("|Pick first corner|")));
		while (1 && ptC.length() < 2) 
		{
		   PrPoint ssP("\n" + T("|Pick opposite corner|"),ptC[0]); 
		   if (ssP.go()==_kOk)
      			ptC.append(ssP.value()); // retrieve the selected point
	    }
		if (ptC.length() == 2)
		{
			PLine pl(_ZW);
			pl.createRectangle(LineSeg(ptC[0], ptC[1]),_XW, _YW);	
			EntPLine epl;
			epl.dbCreate(pl);
			epl.setColor(251);
			_Entity.append(epl);
			
			Group gr;
			gr.setName("Haus\\Hilfslinien");
			gr.addEntity(epl);
		}

	}
	
// ints
	//int nAllowBm = sArNY.find(sAllowBm);	
		
// Beam
	Beam bm[0];
	bm = _Beam;
	
// Display
	Display dp(nColor);	
	dp.dimStyle(sDimStyle);
	//dp.addViewDirection(_ZW);
	
	//dp.draw(scriptName(), _Pt0, _XW,_YW, 1,1);
	
//PlaneProfile
	PlaneProfile ppProtected;
	/*if (!nAllowBm)
	{	
		for (int i = 0; i < bm.length(); i++)
		{
			if (ppProtected.area() < U(10))
				ppProtected = bm[i].realBody().shadowProfile(pn);
			else
				ppProtected.unionWith(bm[i].realBody().shadowProfile(pn));		
		}
	}*/


		
// collect elements from beam
	Element el[0];
	for(int i = 0; i < bm.length(); i++)
	{
		// get group names of first selected beam
		if (i == 0)
		{
			Group gr[] = _Beam[0].groups();
			Group grInst;
			for (int g = 0; g < gr.length(); g++)
				if (gr[g].namePart(1) != "")
					grInst.setName(gr[g].namePart(0) + "\\" + gr[g].namePart(1) + "\\Nummer");
			if (grInst.name() != "")
				grInst.addEntity(_ThisInst);
		}	
		
		
		Element elTmp = bm[i].element();
		if (elTmp.bIsValid())
			if (el.find(elTmp) < 0)
				el.append(elTmp);	
	}	
	
	
// get ring around elements to protect detail desc
	for (int i = 0; i < el.length(); i++) 
	{
		PLine plOL = el[i].plEnvelope();
		plOL.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);
		PlaneProfile ppOuter(plOL);
		
		// get ring
		PlaneProfile ppInner(plOL);
		ppInner.shrink(U(100));
		ppOuter.subtractProfile(ppInner);
		
		if (ppProtected.area() < U(10))
			ppProtected = ppOuter;
		else
			ppProtected.unionWith(ppOuter);			
	}	
	
/*
// get ring around elements to protect detail desc
	for (int i = 0; i < _Element.length(); i++) 
	{
		PLine plOL = _Element[i].plEnvelope();
		plOL.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);
		PlaneProfile ppOuter(plOL);
		
		// guess number location
		if (_PtG.length() < i+1)
		{
			LineSeg ls =ppOuter.extentInDir(_Element[i].vecX());
			_PtG.append(ls.ptMid());
		}
		PLine plNumber(_ZW);
		_PtG[i].setZ(_Pt0.Z());
		plNumber.createRectangle(LineSeg(_PtG[i] - _XW * U(120) - _YW * U(120),_PtG[i] + _XW * U(120) + _YW * U(120)),_XW,_YW);
		//plNumber.createCircle(_PtG[i],_ZW, U(180));
		
		if (ppProtected.area() < U(10))
			ppProtected = PlaneProfile(plNumber);
		else
			ppProtected.unionWith(PlaneProfile(plNumber));
		
		dp.color(4);
		plNumber.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);
		dp.draw(plNumber);
		dp.color(nColor);
		
		// get ring
		PlaneProfile ppInner(plOL);
		ppInner.shrink(U(100));
		ppOuter.subtractProfile(ppInner);
		ppProtected.unionWith(ppOuter);	
	
	}	
*/	

// get protected plines
	for (int i = 0; i < _Entity.length(); i++) 
	{
		Entity ent = _Entity[i];
		if (ent.bIsKindOf(EntPLine()))
		{
			EntPLine epl = (EntPLine)ent;
  			PLine pl = epl.getPLine();
			if (ppProtected.area() < U(10))
				ppProtected = PlaneProfile(pl);
			else
				ppProtected.unionWith(PlaneProfile(pl));
		}
		
	}	
	ppProtected.vis(3);
	
// search string array for height
	String sArNames[] = {"pfette", "uz", "pfosten", "stütze"};	
	int nColors[] = {nColor,5,94,1,1};
	int nMyColor = 0;
	
// loop beams
	for (int i = 0; i < bm.length(); i++)
	{
		_Entity.append(bm[i]);
		setDependencyOnEntity(bm[i]);
		Vector3d vx = bm[i].vecX();
		Vector3d vy = _ZW.crossProduct(vx);

		double dHeight;
		String sName = bm[i].name();
		sName.makeLower();
		
		int bIsPlate = false;
		for (int b = 0; b < sArNames.length(); b++)
		{
			if ( sName.find(sArNames[b],0)>-1)
			{
				nMyColor = b+1;
				if (vx.isPerpendicularTo(_ZW))
				{
					dHeight = bm[i].ptCen().Z() + 0.5  * bm[i].dD(_ZW);
					bIsPlate = true;
					break;
				}
			}
			else
				nMyColor = 0;

		}
		
		// realign for posts
		if (vx.isParallelTo(_ZW))
		{
			vx = _XW;
			vy = _YW;	
			
		}			
		String sValHeight, sValLength;
		sValLength.formatUnit(bm[i].dL(),sDimStyle);
		if (bIsPlate)
		{
			sValHeight.formatUnit(dHeight ,sDimStyle);
			sValHeight= " H:" + sValHeight;
		}

		String sTxt = bm[i].posnum() + " " + sValLength + sValHeight;
		double dLNum = dp.textLengthForStyle(sTxt, sDimStyle) + U(20);
		double dHNum = dp.textHeightForStyle(sTxt, sDimStyle);		

		PLine plRec(_ZW);
		Vector3d  vxN, vyN;
		vxN = vx.crossProduct(_ZW).crossProduct(-_ZW);
		vxN.normalize();
		
		// realign to device
		if (vxN.dotProduct(_XW) == -1)
			vxN = _XW;
		vyN = _ZW.crossProduct(vxN);
		vxN.vis(bm[i].ptCen(),4);
		vyN.vis(bm[i].ptCen(),4);

		if ((vyN-vxN).dotProduct(_YW-_XW)<0)
		{
			vxN *=-1;	
			vyN *=-1;	
		}

		if (vxN.isParallelTo(_YW))
			if (!vxN.isCodirectionalTo(_YW))
			{
				vxN *=-1;	
				vyN *=-1;	
			}
		
		// get projected length
		double dLN = abs(vxN.dotProduct((bm[i].ptCen() - vx * 0.5 * bm[i].dL())-(bm[i].ptCen() + vx * 0.5 * bm[i].dL())));
		
		LineSeg ls(bm[i].ptCen() - 0.5 * (vxN * dLNum +  vyN * dHNum ),bm[i].ptCen() + 0.5 * (vxN * dLNum + vyN * dHNum ));
		//ls.transformBy(vxN * (dXX+U(20)) + vyN * dYY);
		plRec.createRectangle(ls, vxN, vyN);									plRec.vis(5);
		PlaneProfile  ppRec(plRec),ppRec2 ;
		ppRec.shrink(-U(10));
		

		Point3d ptTxt = ls.ptMid();
		/*if (ppProtected.area() < U(10))
		{
			ppProtected = ppRec;
		}
		else // try
		{*/
			PlaneProfile ppTry = ppProtected;
			ppTry.vis(5);
			ppRec2 = ppRec;
			ppRec2.transformBy(vyN * (dHNum+U(30)));
			ppTry.intersectWith(ppRec2);
			
			int nCnt, n, m=1;
			int nSgn = 1,nSgnM = 1;
			while (nCnt< 50 && ppTry.area() > U(10))
			{
				
				if (nSgn == 1) n++;
				double dIncr = nSgn  * n * (dLNum+U(25));
				if (dIncr< -0.5 * dLN + (dLNum-U(20)))//
				{
					if (nSgnM == 1) m++;
					nSgnM *=-1;
					n = 0;
					dIncr = 0;
				}
				ppRec2 = ppRec;
				ppRec2.transformBy(vxN * dIncr + m * vyN * nSgnM * (dHNum+U(30)));
				ppRec2.vis(nCnt);
				ppTry = ppProtected;
				ppTry.intersectWith(ppRec2);				
				
				nSgn *= -1;
				nCnt++;
				//dp.color(nCnt);
				//dp.draw(ppTry,_kDrawFilled);
				
				
			}	
			LineSeg lsRec = ppRec2.extentInDir(vxN);
			Vector3d vRec = lsRec.ptMid() - ptTxt ;
			ppRec2.coordSys().ptOrg().vis(6);
			ptTxt.transformBy(vRec);
			ppProtected.unionWith(ppRec2);
		//}
		
		
		//ppProtected.vis(3);
		
		// declare snap pline
		PLine pl(bm[i].ptCen() - bm[i].vecX() * 0.45 * bm[i].dL(),bm[i].ptCen() + bm[i].vecX() * 0.45 * bm[i].dL());
		if (!bm[i].vecX().isParallelTo(_ZW))
			pl.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);		
		pl.vis(i);
		ppRec2.shrink(U(5));
		
		// transform to display plane
		ppRec2.transformBy(_ZW * _ZW.dotProduct(_Pt0 - ppRec.coordSys().ptOrg()));
		if (nBackColor > -2)
		{
			dp.color(254);
			dp.draw(ppRec2,_kDrawFilled);
			dp.color(nColors[nMyColor]);
		}
		else
		{
			dp.color(nColors[nMyColor]);
			dp.draw(ppRec2,_kDrawAsShell);	
		}
		
		ptTxt.setZ(_Pt0.Z());
		ptTxt.vis(i);
		
		dp.draw(sTxt , ptTxt, vxN, vyN,0,0);
		
		// guideline
		PLine plGuide(_ZW);
		Point3d ptGuide = ptTxt - vxN * (0.5 * dLNum + U(5));
		plGuide.addVertex(ptGuide);
		plGuide.addVertex(ptGuide  - vxN * U(20));
		plGuide.addVertex(pl.closestPointTo(ptGuide - vxN * U(30)));
//		plGuide.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);
		dp.draw(plGuide);

		// draw seperators
		PLine plSep1(_ZW);
		plSep1.addVertex(ptTxt - vyN * 0.5 * (dHNum + U(10)));
		plSep1.addVertex(ptTxt + vyN * 0.5 * (dHNum + U(10)));
		plSep1.projectPointsToPlane(Plane(_Pt0,_ZW),_ZW);
		plSep1.transformBy(vxN * (U(20) + dp.textLengthForStyle(bm[i].posnum(),sDimStyle)-0.5 * dLNum ));
		dp.draw(plSep1);
		if (bIsPlate)
		{
			plSep1.transformBy(vxN * (U(20) + dp.textLengthForStyle(sValLength,sDimStyle)));
			dp.draw(plSep1);
		}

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
M"`&3`6@#`1$``A$!`Q$!_]H`#`,!``(1`Q$`/P"E0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`%S[$!UDY[X%`!]B7_GH?R_
M^O0`?8E_YZ'\O_KT`'V)?^>A_+_Z]`!]B7_GH?R_^O0`?8E_YZ'\O_KT`'V)
M?^>A_+_Z]`!]B7_GH?R_^O0`?8E_YZ'\O_KT`'V)?^>A_+_Z]`!]B'_/0_E_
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
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`*>WTH`2@`H`*`"@`H`*`"@`H
M`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"
M@`H`*`"@`H`*`"@`H`*`"@`H`5NM#`2@`H`*`"@`H`*`"@`H`*`"@`H`*`"@
M`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*
M`"@`H`*`"@`'6@!6^\:&`E`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`&
M#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&
M#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&
M#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&
M#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`&#Z4`4/.E_P">C_\`?1K0
M`\Z7_GH__?1H`/.E_P">C_\`?1H`/.E_YZ/_`-]&@`\Z7_GH_P#WT:`#SI?^
M>C_]]&@`\Z7_`)Z/_P!]&@`\Z7_GH_\`WT:`#SI?^>C_`/?1H`/.E_YZ/_WT
M:`#SI?\`GH__`'T:`#SI?^>C_P#?1H`/.E_YZ/\`]]&@`\Z7_GH__?1H`/.E
M_P">C_\`?1H`/.E_YZ/_`-]&@`\Z7_GH_P#WT:`#SI?^>C_]]&@`\Z7_`)Z/
M_P!]&@`\Z7_GH_\`WT:`#SI?^>C_`/?1H`/.E_YZ/_WT:`#SI?\`GH__`'T:
M`#SI?^>C_P#?1H`/.E_YZ/\`]]&@`\Z7_GH__?1H`/.E_P">C_\`?1H`/.E_
MYZ/_`-]&@`\Z7_GH_P#WT:`#SI?^>C_]]&@`\Z7_`)Z/_P!]&@`\Z7_GH_\`
MWT:`#SI?^>C_`/?1H`/.E_YZ/_WT:`#SI?\`GH__`'T:`#SI?^>C_P#?1H`/
M.E_YZ/\`]]&@`\Z7_GH__?1H`/.E_P">C_\`?1H`/.E_YZ/_`-]&@`\Z7_GH
M_P#WT:`#SI?^>C_]]&@`\Z7_`)Z/_P!]&@`\Z7_GH_\`WT:`#SI?^>C_`/?1
MH`90`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
M%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0
M`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%
M`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`
M4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`
M!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4
M`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!
M0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`%`!0`4`
$%`#_V0!0
`


#End
