#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	PropString sTxt1(1,"",T("Text") + " " + T("Line") + " 1");
	PropString sTxt2(2,"",T("Text") + " " + T("Line") + " 2");
	PropString sTxt3(3,"",T("Text") + " " + T("Line") + " 3");
	PropString sTxt4(4,"",T("Text") + " " + T("Line") + " 4");		

	PropString sDimStyle(0,_DimStyles,T("Dimstyle"));
	PropInt nColor (0,171,T("Color"));

// bOnInsert
	if(_bOnInsert){
		_Element.append(getElement());
		_Pt0 = _Element[0].coordSys().ptOrg();
		showDialog();
		return;
	}

// restrict color index
	if (nColor > 255 || nColor < -1) nColor.set(171);

// make up an array with all txt props which have any content
	String sAllTxt[0];
	if (sTxt1 != "")
		sAllTxt.append(sTxt1);
	if (sTxt2 != "")
		sAllTxt.append(sTxt2);
	if (sTxt3 != "")
		sAllTxt.append(sTxt3);	
	if (sTxt4 != "")
		sAllTxt.append(sTxt4);		



// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) return;
	assignToElementGroup(el,TRUE,0,'E');

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();
	
// relocate _Pt0 zto xy-plane of element
	_Pt0 = _Pt0 - vz * vz.dotProduct(_Pt0 - ptOrg);

// Display
	Display dp(nColor);
	dp.dimStyle(sDimStyle);
	dp.showInDispRep("ModelTsl");

// declare boundaries of bounding box
	double dBoxHeight, dBoxWidth, dEdgeOffset = U(50);
	dBoxHeight = dp.textHeightForStyle("O", sDimStyle) * (sAllTxt.length()+1) + dEdgeOffset ;
	
// get max width of text
	for(int i = 0; i < sAllTxt.length(); i++)
	{
		double dTextLength = dp.textLengthForStyle(sAllTxt[i], sDimStyle);
		if (dBoxWidth < dTextLength )
			dBoxWidth = dTextLength ;
	}
	
	dBoxWidth+=dEdgeOffset; // is same as: dBoxWidth = dBoxWidth + dEdgeOffset;
	
// draw box around
	PLine plBox(_ZW);
	plBox.addVertex(_Pt0);
	plBox.addVertex(_Pt0 + _XW * dBoxWidth);
	plBox.addVertex(_Pt0 + _XW * dBoxWidth + _YW * dBoxHeight);
	plBox.addVertex(_Pt0+ _YW * dBoxHeight);
	plBox.close();
	plBox.transformBy(-_XW * 0.5 * dEdgeOffset);
	dp.addViewDirection(_ZW);
	//dp.draw(plBox);	// drawing a pline	
	dp.color(254);
	dp.draw(PlaneProfile(plBox),_kDrawFilled);	// drawing a planeprofile
	// long way of writing, but easy to read
		//PlaneProfile ppBox(plBox);
		//dp.draw(ppBox,_kDrawFilled);
	
// draw text
	dp.color(nColor);
	for(int i = 0; i < sAllTxt.length(); i++)
	{
		_Map.setString("Txt"+i, sAllTxt[i]);
		dp.draw(sAllTxt[i],_Pt0, _XW, _YW, 1,1.5+i*3,_kDeviceX);	
	}

						

#End
#BeginThumbnail

#End
