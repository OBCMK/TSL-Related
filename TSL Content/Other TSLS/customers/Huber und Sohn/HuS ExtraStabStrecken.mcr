#Version 7
#BeginDescription
Version 1.2   09.02.2006   th@hsbCAD.de
   - Stäbe mit Code 'E' werden gegen Stäbe mit Code 'S', 'R' oder 'M' gestreckt
   - die angegebene Reihenfolge entspricht der Priorität bei Mehrfachnennungen
Version 1.1   14.09.2005   th@hsbCAD.de
   - Mehrfacheinfügen unterbunden
Version 1.0   14.09.2005   th@hsbCAD.de
   - streckt alle vertilkalen Stäbe eines Elements mit dem Stabcode 'E' gegen Stäbe
     mit Code 'M' und 'P'



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};
	PropString sFreeze(1,sArNY,T("Frozen"));
	
	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,226,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		
		//avoid multiple insertions
		TslInst tsl[0];
		tsl = _Element[0].tslInstAttached();
		for (int i = 0; i < tsl.length(); i++){
			String sTslName = tsl[i].scriptName();
			if (sTslName == _ThisInst.scriptName() && tsl[i].handle() != _ThisInst.handle() )
				eraseInstance();
				return;
		}
		
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);




// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	_Pt0 = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// on elemConstr
	if (_bOnElementConstructed)
		sFreeze.set(sArNY[0]);
	
// do only if not frozen
	Display dp(nColor);
	if (sFreeze == sArNY[0]){
		Beam bm[0], bmV[0], bmE[0], bmM[0], bmP[0], bmS[0];
		bm = el.beam();
		bmV = vx.filterBeamsPerpendicularSort(bm);
		
		// find beams with code E
		for (int i = 0; i < bmV.length(); i++)
			if (bmV[i].name("beamcode").token(0) == "E")
				bmE.append(bmV[i]);
		_Beam = bmE;
	
		// find beams with code P or M
		for (int i = 0; i < bm.length(); i++){
			String sToken = bm[i].name("beamcode").token(0);
			sToken.makeUpper();
			if (sToken  == "M")
				bmM.append(bm[i]);
			else if (sToken  == "R")
				bmP.append(bm[i]);	
			else if (sToken  == "S")
				bmS.append(bm[i]);
		}			

		// loop over all E-Beams and stretch to M and P
		for (int i = 0; i < bmE.length(); i++){
			int bStretched = FALSE;
			Body bdE(bmE[i].ptCen(), vy, vx, vz, U(20000), 	bmE[i].dD(vx), bmE[i].dD(vz), 0,0,0);
			for (int p = 0; p < bmP.length();p++)
				if (bdE.hasIntersection(bmP[p].realBody())){
					bmE[i].stretchDynamicTo(bmP[p]);
					bStretched = TRUE;
				}
			for (int m = 0; m < bmM.length();m++)
				if (bdE.hasIntersection(bmM[m].realBody())){
					bmE[i].stretchDynamicTo(bmM[m]);		
					bStretched = TRUE;
				}	
			for (int m = 0; m < bmS.length();m++)
				if (bdE.hasIntersection(bmS[m].realBody())){
					bmE[i].stretchDynamicTo(bmS[m]);		
					bStretched = TRUE;
				}	
			if (bStretched)
				dp.draw(PLine(bmE[i].ptCen() - 0.5 * bmE[i].vecX() * bmE[i].dL()	, bmE[i].ptCen() + 0.5 * bmE[i].vecX() * bmE[i].dL()));						
		}
		
		// unfreeze
		sFreeze.set(sArNY[1]);
		
		
		if (_bOnDebug){
			Display dpDebug(-1);
			Beam bmDebug[0];
			bmDebug = el.beam();
			Sheet shDebug[0];
			shDebug = el.sheet(-1);

			dpDebug.color(40);
			for (int i = 0; i < shDebug .length(); i++){
				Body bdDebug = shDebug [i].realBody();
				dpDebug.draw(bdDebug);
			}

			
			for (int i = 0; i < bmDebug.length(); i++) {
				dpDebug.color(bmDebug[i].color());	
				Body bdDebug = bmDebug[i].realBody();
				dpDebug.draw(bdDebug);
			}
		}
		
	}
	else{
		dp.textHeight(U(3));
		dp.draw(scriptName() + " " + T("frozen"), _Pt0, _XW, _YW, 0,-5, _kDevice);

	}


#End
#BeginThumbnail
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
`


#End
