#Version 8
#BeginDescription
Version 2.1   30.05.2008   th@hsbCAD.de
- sequence of text in layout display corrected
Version 2.0   29.05.2008   th@hsbCAD.de
- sequence of text in layout display not reversed
Version 1.9   20.05.2008   th@hsbCAD.de
- sill and head height fixed
Version 1.8   20.05.2008   th@hsbCAD.de
- sill and head height are now relative to the world coordinate system and the floor height
Version 1.7   19.05.2008   th@hsbCAD.de
- sill and head height are now relative to the world coordinate system
Version 1.6   17.05.2008   th@hsbCAD.de
- new display 'hsbLayout' added to display symbols aligned with element plan view ucs 
Version 1.5   16.05.2008   th@hsbCAD.de
   - inserts TSL HeaderPack on execution if not present at the selected opening
   - TSL is drawn on the T-Layer
Version 1.4   16.05.2008   th@hsbCAD.de
- inserts a window sign to each opening of an element
- the displayed text can be selected individual per opening
- for a better readability of the drawing the window sign can
  replace the opening description. to turn off the default
  display of the opening text go to display manager and turn 
  off display text hsbCAD input of opeing
- openings will be numbered on insert.









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 2
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	String sArTxt[] = {T("|None|"),T("|Head Height|"),T("|Header Info|"),T("|Sill Height|"),T("|Header Length|"),T("|Opening Height|"),T("|Opening Description|"), T("|Width x Height|"),T("|Position Number|")};
	PropString sTxt1(1, sArTxt, T("|Text|") + " 1");	
	PropString sTxt2(2, sArTxt, T("|Text|") + " 2");	
	PropString sTxt3(3, sArTxt, T("|Text|") + " 3");		
	PropString sTxt4(4, sArTxt, T("|Text|") + " 4");	
	PropString sTxt5(5, "", T("|Free Text|"));	
	PropDouble dSize(0,U(300), T("|Radius|"));	
	PropInt nColor(0, 3, T("|Color|"));	
	nColor.setDescription(T("|The color of the symbol|"));
	PropString sShowGuideline(6, sArNY, T("|Show Guideline|"));
	PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));	
	sDimStyle.setDescription(T("|The dimstyle controls the size of the symbol|"));	
	
// on insert
	if (_bOnInsert)
	{
		// make sure insertion is only done once
		if (insertCycleCount()>1) { eraseInstance(); return; }
		showDialog();	
		
		// allow multiple insert
		// selection of element		
		PrEntity ssEl(T("Select Element(s)"), ElementWallSF());
		Element el[0];
  		if (ssEl.go())
    		el = ssEl.elementSet();


		// declare TSL Props
		TslInst tsl;
		Vector3d vUcsX;
		Vector3d vUcsY;
		Beam lstBeams[0];
		Entity lstEnts[1];
		Point3d lstPoints[1];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		
		
		// remove comments and add properties with correct enumeration
		//lstPoints.append(ptYourPoint);
		lstPropInt.append(nColor);
		lstPropString.append(sDimStyle);
		lstPropString.append(sTxt1);
		lstPropString.append(sTxt2);
		lstPropString.append(sTxt3);
		lstPropDouble.append(dSize);
		
		String sMyName = scriptName();
		sMyName.makeUpper();
		// create tsl for every selected element
		for (int e = 0; e < el.length(); e++)
		{
			// collect all window sign tsl's which are already attached to the element
			TslInst tslAttached[] = el[e].tslInst();
			for (int t = 0; t < tslAttached.length(); t++)
			{
				String sAttachedName = tslAttached[t].scriptName();
				sAttachedName.makeUpper();
				if (sAttachedName == sMyName)
				{
					tslAttached[t].dbErase();	
				}	
			}
			
			vUcsX = el[e].vecX();
			vUcsY = el[e].vecY();
			Opening op[] = el[e].opening();
			for (int o = 0; o < op.length(); o++)
			{
				Map mapTsl;
				mapTsl.setInt("number", o+1);
				lstEnts[0] = op[o];
				lstPoints[0] = op[o].coordSys().ptOrg() + op[o].coordSys().vecX()*op[o].width()*.5 
					+ el[e].vecZ() * el[e].dPosZOutlineBack();
				tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
					lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); 
			}		
		}

		// erase the caller instance
		eraseInstance();
		return;		
	}	
//end on insert________________________________________________________________________________

// get the opening
	OpeningSF op;
	for (int i = 0; _Entity.length(); i++)
	{
		Entity ent = _Entity[i];
		if (ent.bIsKindOf(OpeningSF ()))
		{
			op = (OpeningSF )ent;
			break;		
		}
	}
	if (!op.bIsValid())
	{
		eraseInstance();
		return;	
	}	
	

// declare standards
	Element el = op.element();
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = el.ptOrg();	
	vx=el.vecX();
	vy=el.vecY();
	vz=el.vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);

	assignToElementGroup(el, TRUE,0, 'T');	

			
// relocate _Pt0
	_Pt0 = _Pt0 - vy*vy.dotProduct(_Pt0-ptOrg);
	

// 	vector
	Vector3d vzT = vz;
	Point3d ptNext = el.plOutlineWall().closestPointTo(_Pt0);
	if (vz.dotProduct(_Pt0-ptNext)<0)
		vzT *=-1;	
	vzT.vis(_Pt0,150);


// some ints
	int nTxt1 = sArTxt.find(sTxt1,0);
	int nTxt2 = sArTxt.find(sTxt2,0);
	int nTxt3 = sArTxt.find(sTxt3,0);	
	int nTxt4 = sArTxt.find(sTxt4,0);	
	
	int nShowGuideline = sArNY.find(sShowGuideline);

// collect all text properties
	String sAllTxt[] = {sTxt1,sTxt2,sTxt3,sTxt4};	
	
// collect the beams
	Beam bm[0];
	bm = el.beam();


			
// collect the text to be displayed	
	String sTxtList[0];
	String s;
	for (int i = 0; i<sAllTxt.length();i++)
	{
		
		int n = sArTxt.find(sAllTxt[i],0);
		if (n == 1)// head height
		{
			double dHeadHeight = op.headHeight();
			s.formatUnit(op.headHeight() -el.dFloorGroupHeight() , sDimStyle);
			sTxtList.append(s);
		}
		else if (n == 2)// header info
		{
			s=op.descrPlate();
			String s2= ElementWallSF().findDescriptionForDetCode(s); 
			if (s2 != "")	// if detail "translation" from detcode.dat is supported
				sTxtList.append(s2);			
			else
				sTxtList.append(s);
		}
		else if (n == 3)// sill height
		{
			s.formatUnit(op.sillHeight()-el.dFloorGroupHeight() , sDimStyle);
			sTxtList.append(s);
		}	
		else if (n == 4)// header length
		{
			
			Body bd(op.coordSys().ptOrg() + .5 * op.width() * op.coordSys().vecX(), vx, vy, vz, op.width(), U(10000), U(1000),0,1,0);
			for (int i = 0; i < bm.length(); i++)
				if (bm[i].type() == 18 && bm[i].envelopeBody().intersectWith(bd))
				{
					s.formatUnit(bm[i].dL(), sDimStyle);	
					break;
				}
			sTxtList.append(s);
		}		
		else if (n == 5)//  height
		{
			s.formatUnit(op.height(), sDimStyle);
			sTxtList.append(s);
		}			
		else if (n == 6)// description
		{
			s = op.description();
			sTxtList.append(s);
		}
		else if (n == 7)// width x height
		{
			s.formatUnit(op.width(), sDimStyle);
			String s2;
			s2.formatUnit(op.height(), sDimStyle);
			sTxtList.append(s + " x " + s2);
		}
		else if (n == 8)// position number
		{
			s = el.number() + "-" + _Map.getInt("number");
			sTxtList.append(s);
		}
	}
	if (sTxt5 != "")
		sTxtList.append(sTxt5);	
	

// Displays
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	
	Display dpPlanLayout(nColor);
	dpPlanLayout.dimStyle(sDimStyle);
	dpPlanLayout.showInDispRep("hsbLayout");	
	
	
// ref
	Point3d ptRef = _Pt0 + vzT*dSize;
	ptRef.vis(3);
	
// draw the circle
	PLine plCirc(vy);
	plCirc.createCircle(ptRef, vy, dSize);
	dp.draw(plCirc);
	dpPlanLayout.draw(plCirc);

// draw guideline
	Point3d ptOpMid = op.coordSys().ptOrg() + op.coordSys().vecX()*op.width()*.5 + vzT*U(500);
	ptOpMid = el.plOutlineWall().closestPointTo(ptOpMid);
	//ptOpMid.vis(4);
	Point3d ptGuide = plCirc.closestPointTo(ptOpMid);
	PLine plGuide(ptOpMid,ptGuide);
	if (nShowGuideline)
		dp.draw(plGuide);
	
// buidl read direction vectors
	Vector3d vxRead, vyRead;
	vxRead = vx;
	if (vxRead.isParallelTo(_YW) && !vxRead.isCodirectionalTo(_YW))
		vxRead = _YW;
	else if (vxRead.isParallelTo(_XW) && !vxRead.isCodirectionalTo(_XW))
		vxRead = _XW;
	else if (vxRead.dotProduct(_XW)<0)
		vxRead *=-1;
	vxRead.vis(_Pt0,1);	
	vyRead = vxRead.crossProduct(-_ZW);
	
// draw text
	double dTxtH = dp.textHeightForStyle("O", sDimStyle) * 1.5;
	int nNum=sTxtList.length();
	//double dFlag = 3 * nNum/2;
	double dOff = dTxtH * (nNum-1)/2;
	Point3d ptRefLayout = ptRef;	
	ptRefLayout.transformBy(-vz * dOff);	
	ptRef.transformBy(vyRead * dOff);

	ptRefLayout.vis(5);
	for (int i = 0; i < sTxtList.length(); i++)
	{
		dp.draw(sTxtList[i], ptRef, vxRead, vyRead, 0,0);
		dpPlanLayout.draw(sTxtList[i], ptRefLayout, vx, -vz, 0,0);
		// reverse display turned off 	TH 29.05.2008
		//dpPlanLayout.draw(sTxtList[sTxtList.length()-i-1], ptRef, vx, -vz, 0,0);		
		Point3d ptSep = ptRef - vx * .6 * dSize - vyRead * .5* dTxtH;
		PLine	plSep(ptSep,ptSep + vx * 1.2 * dSize);
		dp.draw(plSep);	
		dpPlanLayout.draw(plSep);	
		ptRef.transformBy(-vyRead * dTxtH);
		ptRefLayout .transformBy(vz * dTxtH);
		//dFlag = dFlag -4;
		//ptRef.vis(i);
		ptRefLayout .vis(i);
	}
	
// Add header pack
	if (1)
	{
		String sScriptname = "HeaderPack";
		
		// check if opening has header pack tsl
		int bHasHeaderPackTsl;
		TslInst tslAttached[] = el.tslInst();
		for (int i = 0; i < tslAttached.length(); i++)	
		{
			String sScriptAttached = tslAttached[i].scriptName();
			sScriptAttached.makeUpper();
			String sScript = sScriptname;
			sScript.makeUpper();
			Entity ents[] = tslAttached[i].entity();
			for (int e = 0; e < ents.length(); e++)
				if (ents[e] == op && sScriptAttached==sScript)
				{
					bHasHeaderPackTsl =true;
					break;	
				}	
		}	
		
		if (!bHasHeaderPackTsl)
		{
			// check if this opening has headers
			Beam bmHeader[0];
			Body bd(op.coordSys().ptOrg() + .5 * op.width() * op.coordSys().vecX(), vx, vy, vz, op.width(), U(10000), U(1000),0,1,0);
			for (int i = 0; i < bm.length(); i++)
				if (bm[i].type() == 18 && bm[i].envelopeBody().intersectWith(bd))	
					bmHeader.append(bm[i]);			
			
			// insert the header pack
			if (bmHeader.length() >0)
			{	
				// declare the tsl props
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
				
				ptAr.append(bmHeader[0].ptCen());
				bmAr.append(bmHeader);
				entAr.append(op);
				sArProps.append(T("|Yes|"));
				
				// create tsl
				tslNew.dbCreate(sScriptname, vUcsX,vUcsY,bmAr, entAr, ptAr, 
		      		nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
		
			}
		}
	}// end add header pack













#End
#BeginThumbnail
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
D`_S^5&WD`8Q[8_#%`!0`4`%`!0`=/;'X8H#;RL%`!0`4`?_9
`









#End
