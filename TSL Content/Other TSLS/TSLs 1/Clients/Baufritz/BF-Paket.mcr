#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/// <insert=de>
/// Das TSL erzeugt projizierte und ausgerichtete Hüllvolumen von Elementen
/// und stapelt diese für die verladung in einem Paket. Die Ausrichtung
/// der einzelnen Elemente kann mit üblichen AutoCAD Befehlen erfolgen
/// </insert>

/// History
/// Version 1.0   th@hsbCAD.de   18.08.2010
/// initial


// basics and props
	U(1,"mm");
	double dEps = U(0.1);
	int nDebug = false;
	String sArNY[] = {T("|No|"),T("|Yes|")};

// declare arrays for tsl cloning
	TslInst tslNew;
	Vector3d vUcsX = _XW;
	Vector3d vUcsY = _YW;
	GenBeam gbAr[0];
	Entity entAr[0];
	Point3d ptAr[1];
	int nArProps[0];
	double dArProps[0];
	String sArProps[0];
	Map mapTsl;
	String sScriptname = scriptName();
	
	//PropString sDimStyle(0, _DimStyles, T("|Dimstyle|"));	
	PropInt nColor(0, 1, T("|Color|"));	

	Group grPacket(T("|House|")+"\\Verladung");
	if (!grPacket.bExists()) grPacket.dbCreate();
			
// on insert
	if (_bOnInsert)
	{
		PropInt nPacketNumber(1, 1, T("|Packet Number|"));	
		PropString sCreateContainer(2, sArNY, T("|Create Container|"),1);
		PropString sHideZones(0,"",T("|Hide Zones|") + " " + T("|Separate multiple entries by|")+ "' ;'");
		PropInt nColor(0, 1, T("|Color|"));	
		if (insertCycleCount()>1) { eraseInstance(); return; }
		
	// search available packet number in packet group and collect packed elements
		int nNextFree=1;
		Entity entArPacket[0];
		Element elPacked[0];
		int nArPacketNumber[0];
		entArPacket = grPacket.collectEntities(true,TslInst(),_kModelSpace);
		for (int e=0; e<entArPacket.length();e++)	
		{
			TslInst tsl = (TslInst)entArPacket[e];
			Map map = tsl.map();
			if (map.getInt("Mode")==1)
			{
				Entity ent = map.getEntity("Element");
				elPacked.append((Element)ent);
				continue;
			}
			nArPacketNumber.append(tsl.propInt(1));
		}
		for (int e=0; e<nArPacketNumber.length();e++)					
			if (nArPacketNumber.find(nNextFree)>-1)
				nNextFree++;
				
		setPropValuesFromCatalog(T("|_LastInserted|"));	
		nPacketNumber.set(nNextFree);
		
		showDialog("---");
		
		nArProps.append(nColor);

		
		// selection of element		
		PrEntity ssEl(T("Select Element(s)"), Element());
		Element el[0];
  		if (ssEl.go())
	    	el = ssEl.elementSet();		
		_Pt0 = getPoint();

	// refuse duplicate packings
		Element elTmp[0];
		elTmp = el;
		el.setLength(0);
		for (int e=0; e<elTmp.length();e++)
			if (elPacked.find(elTmp[e])<0)
			{
				el.append(elTmp[e]);
			}
			else
			{
				reportNotice("\n" + T("|The element|") + " " + elTmp[e].number() + " " + T("|is already packed|"));
			}




	// create container
		TslInst tslContainer;
		if (sCreateContainer ==sArNY[1])
		{
			nArProps.append(nPacketNumber);
			ptAr[0] = _Pt0;
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance		
			if (tslNew.bIsValid())
				tslContainer=tslNew;			
		}
		else
		{
			Entity ent = getEntity(T("|Select Container|"));
			if (ent.bIsKindOf(TslInst()))
			{
				TslInst tsl= (TslInst)ent;
				if (tsl.scriptName() == scriptName() && tsl.map().getInt("Mode")==0)
					tslContainer =tsl;	
			}
		}
		if (!tslContainer.bIsValid())
		{
			eraseInstance();
			return;	
		}		

	// create element childs
		int nMyColor = nColor;
		double dZ;
		mapTsl.setInt("Mode",1);
		sArProps.append(sHideZones);
		for (int e=0; e<el.length();e++)
		{
			if (nMyColor>6)nMyColor = nColor;
			nMyColor++;
			nArProps.setLength(0);
			nArProps.append(nMyColor);
			entAr.setLength(0);
			entAr.append(el[e]);
			ptAr[0] = _Pt0 + _ZW * dZ;
			tslNew.dbCreate(sScriptname, vUcsX,vUcsY,gbAr, entAr, ptAr, 
				nArProps, dArProps, sArProps,_kModelSpace, mapTsl); // create new instance	
			if (tslNew.bIsValid())
			{
				dZ += tslNew.map().getDouble("dZ");	
			// append to container if valid
				if (tslContainer.bIsValid())
				{
					Map map = tslContainer.map();
					Map mapChilds = map.getMap("ChildElement[]");
					mapChilds.appendEntity("ChildElement",tslNew);
					map.setMap("ChildElement[]",mapChilds);
					tslContainer.setMap(map);
				}
			}
		}

		eraseInstance();
		return;
	}
//end on insert_________________________________________________________________________________

// Display
	Display dp(nColor);
	dp.textHeight(U(50));
	//dp.dimStyle(sDimStyle);
	double dX,dY,dZ;

// assign
	grPacket.addEntity(_ThisInst,true);

// this script has various modes
	// Mode = 0	container mode
	// Mode = 1 element mode
	int nMode=_Map.getInt("Mode");	

// container mode_______________________________________________________________________________
// the container is the parent packet entity

if (nMode ==0)
{
	setOPMKey("Container");
	setExecutionLoops(2);
	PropInt nPacketNumber(1, 1, T("|Packet Number|"));	
	
	
// collect childElements from map
	Map mapChilds = _Map.getMap("ChildElement[]");
	for (int m=0;m<mapChilds.length();m++)
	{
		Entity ent = mapChilds.getEntity(m);
		if (!ent.bIsValid()) continue;
		int n = _Entity.find(ent);
		if (n<0)
		{
			_Entity.append(ent);	
		}
		else
			setDependencyOnEntity(_Entity[n]);	
	}
	
	if (_Entity.length()<1)
	{
		dp.draw(T("|Empty Packet|") + " " + nPacketNumber, _Pt0,_XW,_YW,1,1,_kDevice);	
		return;		
	}

	
// collect bounds	
	Point3d ptExtr[0];
	PlaneProfile ppThis(CoordSys(_Pt0,_XW,_YW,_ZW));
	Body bdArChild[0];
	for (int g=0; g< _Entity.length(); g++)
	{
		Body bd = _Entity[g].realBody();
		bdArChild.append(bd);
		PlaneProfile pp = bd.shadowProfile(Plane(_Pt0,_ZW));
		
		pp.vis(2);
		pp.shrink(-dEps);
		PLine plRec(_ZW);
		LineSeg ls = pp.extentInDir(_YW);
		//ls.vis(0);
		plRec.createRectangle(ls,_XW,_YW);

		if (ppThis.area()<pow(dEps,2))
			ppThis = pp;
		else
		{
			ppThis.unionWith(pp);
		}
		Point3d pt[] = bd.extremeVertices(_ZW);
		ptExtr.append(pt);
		//ppThis.vis(0);
	}
	//ppThis.vis(3);
	ptExtr = Line(_Pt0,_ZW).orderPoints(ptExtr);		
	if (ptExtr.length()>1)
	{
		dZ = abs(_ZW.dotProduct(ptExtr[0]-ptExtr[ptExtr.length()-1]));	
	}	
	PLine plRec;
	LineSeg ls = ppThis.extentInDir(_YW);
	ls.vis(0);
	plRec.createRectangle(ls,_XW,_YW);
	plRec.transformBy(_ZW*_ZW.dotProduct(ptExtr[0]-plRec.coordSys().ptOrg()));	
	plRec.vis(1);

// order childs by Z
	for (int g=0; g< _Entity.length(); g++)
	{	
		Point3d pt1 = bdArChild[g].ptCen();		
		for (int i=0; i< _Entity.length()-1; i++)
		{
			Point3d pt2 = bdArChild[i].ptCen();	
			if (_ZW.dotProduct(pt2-pt1)>0)
			{
				_Entity.swap(g,i);
				bdArChild.swap(g,i);
			}
		}
	}


// the container body	
	Body bdContainer(plRec, _ZW*dZ,1);
	dp.draw(bdContainer);

// check interferences
	for (int i=0;i<bdArChild.length()-1;i++)
	{
		Body bd1 = 	bdArChild[i];		
		for (int j=i+1;j<bdArChild.length();j++)
		{
			Body bd2 = 	bdArChild[j];
			bd2.intersectWith(bd1);
			PlaneProfile ppInt = bd2.shadowProfile(Plane(bd2.ptCen(),_ZW));
			if (ppInt.area()>pow(U(50),2) && bd2.lengthInDirection(_ZW)>U(2))
				dp.draw(ppInt,_kDrawFilled);		
		}	
	}


// collect info of linked elements
	String sElementTxt;
	for (int g=0; g< _Entity.length(); g++)
		if (_Entity[g].bIsKindOf(TslInst()))
		{
			Entity ent = _Entity[g];
			TslInst tsl = (TslInst)ent;
			ent = tsl.map().getEntity("Element");
			Element el = (Element)ent;
			if (sElementTxt.length()<1)
				sElementTxt = el.number();			
			else
				sElementTxt = sElementTxt + " " + el.number();
		}
// diplay bounds
	Point3d ptTxt = _Pt0 - _YW*_YW.dotProduct(_Pt0-ls.ptStart());
	dX = bdContainer.lengthInDirection(_XW);
	dY = bdContainer.lengthInDirection(_YW);
	String sTxt, sDimTxt;
	sDimTxt.formatUnit(dX,2,0);
	sTxt = sDimTxt;
	sDimTxt.formatUnit(dY,2,0);
	sTxt = sTxt+"x"+sDimTxt;
	sDimTxt.formatUnit(dZ,2,0);
	sTxt = sTxt+"x"+sDimTxt;	
	dp.draw(T("|Packet|") + " " + nPacketNumber, ptTxt,_XW,_YW,1,-3,_kDevice);	
	dp.draw(sTxt,ptTxt, _XW,_YW,1,-6,_kDevice);	
	dp.draw(sElementTxt,ptTxt, _XW,_YW,1,-9,_kDevice);	
	
// draw thick border
	PlaneProfile ppBorder(plRec);
	ppBorder.shrink(-U(15));
	ppBorder.joinRing(plRec,_kSubtract);
	dp.draw(ppBorder,_kDrawFilled);	
	
}
// END container mode___________________________________________________________________________



// element mode
else if (nMode ==1)
{
	PropDouble dExtraZ(0,0,T("|Extra Height|"));
	PropString sHideZones(0,"",T("|Hide Zones|") + " " + T("|Separate multiple entries by|")+ "' ;'");
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	Element el = _Element[0];
	Vector3d vx,vy,vz;
	vx = el.vecX();
	vy = el.vecY();
	vz = el.vecZ();
		
	_Pt0.vis(1);


// append hide zones
	int nArHideZone[0];
	for (int i = 0; i < 11; i++)
	{
		String sToken = sHideZones.token(i, ";")	;
		if (sToken != "")
		{
			sToken.trimLeft();
			sToken.trimRight();					
			int nZn = sToken.atoi();
			if (nZn > -6 && nZn < 6)
				nArHideZone.append(nZn);
		}
	}


// add triggers
	/*		
	String sTrigger[] = {T("|Change Packet|")};//,T("|Mirror|") + " X" ,T("|Mirror|") + " Y"};
	for (int i = 0; i < sTrigger.length(); i++)
		addRecalcTrigger(_kContext, sTrigger[i]);	




// trigger 0: Rotate 90°
	double dRotationAngle = _Map.getDouble("Angle");
	if (_bOnRecalc && _kExecuteKey==sTrigger[0])
	{
		dRotationAngle +=90;
		_Map.setDouble("Angle",dRotationAngle );
	}
// trigger 1: Mirror X
	int bMirrX = _Map.getInt("MirrX");
	if (_bOnRecalc && _kExecuteKey==sTrigger[1])
	{
		if (bMirrX)
			bMirrX=false;
		else
			bMirrX = true;
		_Map.setInt("MirrX",bMirrX);
	}
// trigger 2: Mirror Y
	int bMirrY = _Map.getInt("MirrY");
	if (_bOnRecalc && _kExecuteKey==sTrigger[2])
	{
		if (bMirrY)
			bMirrY=false;
		else
			bMirrY = true;
		_Map.setInt("MirrY",bMirrY);
	}
	*/


	
// collect zone bounds and offsets
	double dOffsetZ;	

// collect all genbeams of this element
	GenBeam gb[0];
	gb = el.genBeam();
	Point3d ptExtr[0];
	Body bdArGb[0];
	for (int g=0; g< gb.length(); g++)
	{

		Body bdGb = gb[g].realBody();
		Point3d pt[] = bdGb.extremeVertices(vz);
		ptExtr.append(pt);
		if (nArHideZone.find(gb[g].myZoneIndex())>-1)continue;		
		bdArGb.append(bdGb);
	}

	ptExtr = Line(el.ptOrg(),vz).orderPoints(ptExtr);
	if (ptExtr.length()>1)
	{
		dZ = abs(vz.dotProduct(ptExtr[0]-ptExtr[ptExtr.length()-1]));	
		dOffsetZ = vz.dotProduct(ptExtr[ptExtr.length()-1]-el.ptOrg());
	}

// the displaying body
	Body bd(el.plEnvelope(),vz*(dZ+dExtraZ),-1);
	bd.transformBy(vz*(dOffsetZ+dExtraZ));
	PlaneProfile ppEl(el.plEnvelope());	

// append those which extend element shape
	for (int g=0; g< bdArGb.length(); g++)	
	{	
		Body bdInt = bdArGb[g];
		PlaneProfile pp = bdInt.shadowProfile(Plane(el.ptOrg(),vz));
		// working with bodies caused some troube
		pp.subtractProfile(ppEl);
		if (pp.area()>pow(U(50),2))//bdInt.volume()>pow(U(50),3))
			bd.addPart(bdArGb[g]);	
	}
	//bd.vis(2);

// transformation to world
	CoordSys cs;
	cs.setToAlignCoordSys(el.ptOrg(), vx,vy,vz,_Pt0,_XU,_YU,_ZU);
	bd.transformBy(cs);

// get mirror and rotaion point
	Point3d ptCen = bd.shadowProfile(Plane(_Pt0,_ZW)).extentInDir(_XW).ptMid();
	ptCen.vis(2);

// rotate and mirr
	/*
	if(dRotationAngle>0)
	{
		cs.setToRotation(dRotationAngle,_ZW,ptCen);
		bd.transformBy(cs);
	}
	if (bMirrX)
	{
		cs.setToMirroring(Line(ptCen,_YW));
		bd.transformBy(cs);
	}
	if (bMirrY)
	{
		cs.setToMirroring(Line(ptCen,_XW));
		bd.transformBy(cs);
	}
	*/
	
// draw	

	dX = bd.lengthInDirection(_XE);
	dY = bd.lengthInDirection(_YE);
	Body bdEnvelope(_Pt0, _XE,_YE,_ZE,dX,dY,dZ,1,1,-1);
	bdEnvelope.transformBy(_ZE*(dOffsetZ+dExtraZ));	
	dp.color(251);
	dp.draw(bdEnvelope);
	dp.color(nColor);
	dp.draw(bd);	
	dp.draw(el.number(),ptCen,_XW,_YW,0,0);
	
	
	_Map.setDouble("dZ", dZ);
	_Map.setEntity("Element",el);	
	
}
// END element mode	
#End
#BeginThumbnail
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
M&%%"J68*H))Z`5V6@?#?6M8V2S1BTMFYWRG!(]A6J3D[)78''*K.P5%+,>@`
MR37:>'_AIJ^L*)KG%G;'O(/F8>P_R*]0T'P)HNA1HRVZW%P.LTHSS[#M73UW
M4L#)ZU-/(FYSWA_P;I/AY%-O`)+@#F:09.?;TKH:**]&G3A37+!6$%%%%6`4
M444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!11
M10`4444`%%%%`!1110`4444`%%%%`!1110`4444`(0&4JP!!&"#WKPOQSX7;
M0];\Z)#]EN&(4]L'C\QG^5>ZUD^(=$CUW2FM2560$-&Y&=I_PKCQN'=6%X_$
MMO\`(:9\VQV\LK;$0EO3I71Z5X*O[^2,,C)&XQD@@YZ\>O%>CV'@VSTB\6$H
MUW<=5+G`^OM@CW'/8CGJTTE2<D[$(!VJ`&!SD\CW_K7FT\-6J/72P[G+Z#\/
MK'3V$OE'.W[TW+9XY`[?GZ?CW=%%>Q1P\**:CU)N%%%%;`%%%%`!1110`444
M4`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110
M`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!
M1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%%%`!1110`4444`%%
5%%`!1110`4444`%%%%`!1110!__9
`

#End
