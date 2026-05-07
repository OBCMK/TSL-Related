#Version 7
#BeginDescription
Version 1.7   16.06.2008   th@hsbCAD.de
- additional top plate generation fixed
Version 1.6   16.06.2008   th@hsbCAD.de
- storage of beam data on creation fixed
Version 1.5   29.05.2008   th@hsbCAD.de
- stability on definition errors enhanced
- error message appended
- tolerance for detecting connecting top plates increased
Version 1.4   19.05.2008   th@hsbCAD.de
- supports now splitted top beams
- if the overlapping exceeds the size of the source beam overlapping will be adjusted. interferring source
  beam will be deletd. if the direction is swapped by the user and the source beam was deletd it will be 
  recreated
Version 1.3   14.05.2008   th@hsbCAD.de
- the connecting beams with the code 'A'  of two parallel elements will be stretched with the value given
  in the property 'overlap'
- the direction can be swapped using the custom command 'swap direction'
- the tsl is only visible if the display 'Japanese Symbols' is added to the object 'hsbCAD Tsl O-instance'
  in the selected configuration








#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 7
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	PropDouble dOverlap(0, U(455), T("|Overlap|"));
	dOverlap.setDescription(T("|The overlapping distance|"));
	//PropString sXX(0, "hsbCAD", T("|String|"));	
	PropInt nColor(0, 3, T("|Color|"));	
	nColor.setDescription(T("|The color of the symbol|"));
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
		Element lstEnts[1];
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		
		// remove comments and add properties with correct enumeration
		//lstPoints.append(ptYourPoint);
		lstPropInt.append(nColor);
		lstPropDouble.append(dOverlap);
		lstPropString.append(sDimStyle);


		// create tsl for every selected element
		for (int e = 0; e < el.length(); e++)
		{
			lstEnts[0] = el[e];
			vUcsX = el[e].vecX();
			vUcsY = el[e].vecY();
			tsl.dbCreate(scriptName(), vUcsX,vUcsY,lstBeams, lstEnts, lstPoints, 
				lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl ); 		
		}

		// erase the caller instance
		eraseInstance();
		return;		
	}	
//end on insert________________________________________________________________________________

// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}

// reloacte _Pt0	
	_Pt0 = _Element[0].ptOrg();
	Element el[0];
	Vector3d vx[0],vy[0],vz[0], vxRef;
	Point3d ptOrg[0];	
	el.append(_Element[0]);
	vxRef = el[0].vecX();

// add triggers
	String sTrigger[] = {T("|Swap Direction|")};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);
			
// collect connecting wall elements
	ElementWall elWall = (ElementWall) _Element[0];
	if (!elWall.bIsValid()) { 
		eraseInstance();
		return;
	}
	Element elConnected[] = elWall.getConnectedElements();

// filter connected elements to 1 possible connected element closed to _Pt0
	Element elTmp[0];
	for (int i = 0; i < elConnected.length(); i++)
		if (elConnected[i].vecX().isParallelTo(vxRef))
			elTmp.append(elConnected[i]);
	elConnected = elTmp;
	
// find an element which has points on element 0 with offset 0
	for (int i = 0; i < elConnected.length(); i++)
	{
		Point3d ptConnected[0];
		Point3d pt[] = elConnected[i].plOutlineWall().vertexPoints(TRUE);
		for (int p = 0; p < pt.length(); p++)
			if (_Element[0].plOutlineWall().isOn(pt[p]) && abs(vxRef.dotProduct(_Pt0-pt[p]))<= U(0.1))
				ptConnected.append(pt[p]);	
		if (ptConnected.length() > 1)
		{
			el.append(elConnected[i]);
			break; // only 1 possible	
		}
		
	}	
	
// if no conneceted element found delete me
	if (el.length() < 2)
	{
		eraseInstance();
		return;	
	}	


// standards	
	double dLength[0];
	for (int i=0; i<el.length(); i++)
	{
		_Entity.append(el[i]);
		setDependencyOnEntity(_Entity[_Entity.length()-1]);
		ptOrg.append(el[i].ptOrg());	
		vx.append(el[i].vecX());		vx[i].vis(ptOrg[i], 1);
		vy.append(el[i].vecY());		vy[i].vis(ptOrg[i], 3);
		vz.append(el[i].vecZ());		vz[i].vis(ptOrg[i], 150);	
		
		LineSeg ls = el[i].segmentMinMax();
		dLength.append( abs(vx[0].dotProduct(ls.ptStart()-ls.ptEnd())));
		assignToElementGroup(el[i], FALSE,0, 'E');
	}	


// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.showInDispRep("Japanese Symbols");
	//dp.draw(scriptName(),_Pt0, _XW,_YW,0,0,_kDeviceX);	
	
// ref point of the symbol
	double dSize = dp.textHeightForStyle("O",sDimStyle);
	Point3d ptRef = _Pt0 + vz[0] *( el[0].dPosZOutlineFront());
	_Pt0.vis(2);	
	
// direction
	int nDir = 1;	
	if (_Map.hasInt("Direction"))
		nDir = _Map.getInt("Direction");
	
// trigger0: swap direction
	if (_bOnRecalc && _kExecuteKey==sTrigger[0]) 
	{
		nDir *=-1;
		_Map.setInt("Direction", nDir);
	}	
	
// check valid length
	int nIndex = 0;
	double dMin = U(150);
	if (nDir == -1)
		nIndex =1;
	double dL = dLength[nIndex];	
	if (dL < 2*dOverlap)
	{
		reportNotice("\n" + scriptName() + T("|has adjusted the overlap for the connection|") + 
			" " + el[0].number() + " + " + el[1].number());
		dOverlap.set(dL/2);
	}
		
// pline for symbol
	PLine pl1(vy[0]);
	pl1.addVertex(ptRef - (vx[0]-vz[0])*dSize);
	pl1.addVertex(ptRef);
	pl1.addVertex(ptRef + (vx[0]+vz[0])*dSize);
	dp.draw(pl1);		
	
	PLine pl2(vy[0]);	
	pl2.addVertex(ptRef - (nDir * vx[0]-1.5*vz[0])*dSize);	
	pl2.addVertex(ptRef + (nDir * vx[0]+1.5*vz[0])*dSize);	
	pl2.addVertex(ptRef + (1.2*vz[0])*dSize);
	pl2.addVertex(ptRef + (nDir * vx[0]+1.5*vz[0])*dSize);	
	pl2.addVertex(ptRef + (1.8*vz[0])*dSize);
	dp.draw(pl2);		


// assign the standard details to the edges
	ElementWallSF elSF0 = (ElementWallSF)el[0];
	ElementWallSF elSF1 = (ElementWallSF)el[1];
	String sDetailAppend[] = {"E1P","E1M"};
	if (nDir == -1)
		sDetailAppend.swap(0,1);
	elSF0.setConstrDetailLeft(el[0].code()+sDetailAppend[0]);
	elSF1.setConstrDetailRight(el[1].code()+sDetailAppend[1]);
	String sDetailLeftElement0 = elSF0.constrDetailLeft();
	String sDetailRightElement1 = elSF1.constrDetailRight();
		//E1M / E1P

	
//	collect the top most beam on creation time
	if (_bOnDbCreated || _bOnElementConstructed)
	{
		Beam bm0[0], bm1[0];
		bm0 = el[0].beam();
		bm1 = el[1].beam();	
		Body bdInt(ptRef, vx[0],vy[0],vz[0], U(50), U(10000), U(1000),0,1,0);	
		for (int b = 0; b < bm0.length(); b++)
		{
			String sToken = bm0[b].name("beamcode").token(0);
			sToken.makeUpper();
			if (sToken == "A" && bdInt.hasIntersection(bm0[b].envelopeBody()))
			{
				_Map.setEntity("bm0", bm0[b]);
				_Map.setDouble("initialLength0", bm0[b].dL());
				_Map.setDouble("initialWidth0", bm0[b].dD(vz[0]));
				_Map.setDouble("initialHeight0", bm0[b].dD(vy[0]));				
				_Map.setPoint3d("ptCen0",bm0[b].ptCen());
				
				_Map.setInt("Color0", bm0[b].color());	
				_Map.setString("Beamcode0", bm0[b].beamCode());	
				_Map.setString("Label0", bm0[b].label());	
				_Map.setString("SubLabel0", bm0[b].subLabel());	
				break;
			}
		}
		for (int b = 0; b < bm1.length(); b++)
		{
			String sToken = bm1[b].name("beamcode").token(0);
			sToken.makeUpper();
			if (sToken == "A" && bdInt.hasIntersection(bm1[b].envelopeBody()))
			{
				_Map.setEntity("bm1", bm1[b]);
				_Map.setDouble("initialLength1", bm1[b].dL());	
				_Map.setDouble("initialWidth1", bm1[b].dD(vz[0]));
				_Map.setDouble("initialHeight1", bm1[b].dD(vy[0]));				
				_Map.setPoint3d("ptCen1",bm1[b].ptCen());	
				
				_Map.setInt("Color1", bm1[b].color());	
				_Map.setString("Beamcode1", bm1[b].beamCode());	
				_Map.setString("Label1", bm1[b].label());	
				_Map.setString("SubLabel1", bm1[b].subLabel());											
				break;
			}
		}
		if (!_Map.hasEntity("bm0") || !_Map.hasEntity("bm1"))
		{
			reportNotice("\n*****************************************************************\n" + 
				scriptName() + ": " + T("|Incorrect user input.|") + "\n" + 
				T("|Could not detect top plates with beamcode 'A'|") + "\n" + 
				T("|Please check corresponding detail and ensure that top\ntop plate has code 'A' and is not modified in length by detail|") + "\n" +
				T("|Tool will be deleted.|") + "\n" + 
				"*****************************************************************");
				eraseInstance();
			return;
			
		}
	}

// check valid lenngth again against initialLength
	// this check is required as the top plate might be split by other tools or t-wall connection
	double d1 = _Map.getDouble("initialLength0");
	if (nDir==0 && _Map.getDouble("initialLength1")<=dOverlap)
	{
		dOverlap.set(_Map.getDouble("initialLength1"));
		if (_Map.getEntity("bm1").bIsValid())
			_Map.getEntity("bm1").dbErase();		
	}
	else if (nDir==1 && _Map.getDouble("initialLength0")<=dOverlap)
	{
		dOverlap.set(_Map.getDouble("initialLength0"));
		if (_Map.getEntity("bm0").bIsValid())
			_Map.getEntity("bm0").dbErase();
	}

// the cuts
	Point3d ptCut = _Pt0 + nDir * vx[0] * dOverlap;
	ptCut.vis(5);
	Cut ct0(ptCut, -vx[0]);	
	Cut ct1(ptCut, vx[0]);	

// recollect beams
	Beam bm0, bm1;
	if (_Map.getEntity("bm0").bIsValid())
	{
		Entity ent = _Map.getEntity("bm0");
		bm0 = (Beam)ent;			
	}
	else if (nDir == -1 && dOverlap > 0)// expects a beam
	{
		double dL, dW, dH;
		dL = _Map.getDouble("initialLength0");
		dW = _Map.getDouble("initialWidth0");
		dH = _Map.getDouble("initialHeight0");
		if ((dL>0 && dH >0 && dW>0) &&(_bOnRecalc && _kExecuteKey==sTrigger[0]) )
		{		
			bm0.dbCreate(_Map.getPoint3d("ptCen0"),vx[0],vz[0], vy[0], 
				dL,dW,dH,0,0,0);
			bm0.setBeamCode(_Map.getString("BeamCode0"));
			bm0.setColor(_Map.getInt("Color0"));
			bm0.setLabel(_Map.getString("Label0"));
			bm0.setSubLabel(_Map.getString("SubLabel0"));		
			bm0.assignToElementGroup(el[0], true,0,'Z');
			bm0.addTool(ct0,2);
			 _Map.setEntity("bm0",bm0);
		}
	}
	if (_Map.getEntity("bm1").bIsValid())
	{
		Entity ent = _Map.getEntity("bm1");
		bm1 = (Beam)ent;
	}
	else if (nDir == 1 && dOverlap > 0)// expects a beam
	{
		double dL, dW, dH;
		dL = _Map.getDouble("initialLength1");
		dW = _Map.getDouble("initialWidth1");
		dH = _Map.getDouble("initialHeight1");
		if ((dL>0 && dH >0 && dW>0) && (_bOnRecalc && _kExecuteKey==sTrigger[0]) )
		{
			bm1.dbCreate(_Map.getPoint3d("ptCen1"),vx[0],vz[0], vy[0], 
				dL,dW,dH,0,0,0);
			bm1.setBeamCode(_Map.getString("BeamCode1"));
			bm1.setColor(_Map.getInt("Color1"));
			bm1.setLabel(_Map.getString("Label1"));
			bm1.setSubLabel(_Map.getString("SubLabel1"));		
			bm1.assignToElementGroup(el[1], true,0,'Z');
			bm1.addTool(ct1,2);
			 _Map.setEntity("bm1",bm1);
		}
	}		
// apply cuts
	if (bm0.bIsValid())	bm0.addTool(ct0,1);	
	if (bm1.bIsValid())	bm1.addTool(ct1,1);		



#End
#BeginThumbnail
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
GP!T]OTZ4?H'Z!0`4`%`!_G\J-O(/T#I[?I1MY6#;R"@`H`*`/__9
`








#End
