#Version 8
#BeginDescription
Consumes all markers and markerlines applied to the entity

/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: :kREntity
/// Type: Hsb_BeamEnt, Hsb_SheetEnt or HsbPanelEnt

version  value="1.4" date="03may19" author="thorsten.huck@hsbcad.com"
HSB-4878 supports all genbeam types



#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 4
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Consumes all markers and markerlines applied to the entity
/// </summary>

/// <remark Lang=en>
/// All Text properties only apply to markers. The appending of text to the cummulative dimension content
/// is not applicable if a markerline and a marker are combined such that the marker only displays the text. 
/// </property>

/// <insert Lang=en>
/// This tsl is only executed by the shopdraw engine and not to be inserted
/// in model.
/// To use it one needs to append it to the ruleset of a multipage style.
/// Category: :kREntity
/// Type: Hsb_BeamEnt, Hsb_SheetEnt or HsbPanelEnt
/// </insert>

/// History
///<version  value="1.4" date="03may19" author="thorsten.huck@hsbcad.com"> HSB-4878 supports all genbeam types </version>
///<version  value="1.3" date="10oct16" author="thorsten.huck@hsbcad.com"> main view directions corrected </version>
///<version  value="1.2" date="02mar15" author="th@hsbCAD.de"> view directions for markerlines enhanced </version>
///<version  value="1.1" date="31jan14" author="th@hsbCAD.de"> description enhanced </version>
///<version  value="1.0" date="26sep12" author="th@hsbCAD.de"> initial</version>

//region constants 
	U(1,"mm");	
	double dEps =U(.1);
	int nDoubleIndex, nStringIndex, nIntIndex;
	String sDoubleClick= "TslDoubleClick";
	int bDebug=_bOnDebug;
	// read a potential mapObject defined by hsbDebugController
	{ 
		MapObject mo("hsbTSLDev" ,"hsbTSLDebugController");
		if (mo.bIsValid()){Map m = mo.map(); for (int i=0;i<m.length();i++) if (m.getString(i)==scriptName()){bDebug = true;	break;}}
		if(bDebug)reportMessage("\n"+ scriptName() + " starting " + _ThisInst.handle());		
	}
	String sDefault =T("|_Default|");
	String sLastInserted =T("|_LastInserted|");	
	String category = T("|General|");
	String sNoYes[] = { T("|No|"), T("|Yes|")};
//end constants//endregion


	
	

// on insert
	if (_bOnInsert) {
		
		_GenBeam.append(getGenBeam());
		_Pt0 = getPoint("Select point near tool");
		return;
	}
//end on insert________________________________________________________________________________


// declare the options to be set through the Map
	// NOTE: the CustomMapSettings and CustomMapTypes need to have the same length !
	String sCustomMapSettings[] = {"StereotypeX","Color","FlipSide","TxtMode","ReverseX"};
	String sCustomMapTypes[] = {"string","int","int","int","int"};
	String sArNY[] = {T("|No|"),T("|Yes|")};
	String sArTxtMode[] = {T("|do not show|"),T("|marker text|"),T("|appendix to chain|"),T("|appendix to chain if marker text exists|")};
// on MapIO
	if (_bOnMapIO)
	{
	// define properties
		PropString StereotypeX(0,"*",T("|Stereotype|"));
		StereotypeX.setDescription(T("|Specifies the Stereotype|") + " " + T("|Stereotype needs to be set in the Layoutdefinition|"));		
		PropInt MarkingColor(0,1,T("|Color|"));
		MarkingColor.setDescription(T("|Specifies the color of the marking|") + " " + T("|A value <-2 suppresses the marking lines to be drawn.|"));		
		PropString FlipSide(1,sArNY,T("|Flip Side|"));
		FlipSide.setDescription(T("|Flips the side of the dimline|"));
		PropString ReverseX(2,sArNY,T("|Reverse X-Direction|"));
		ReverseX.setDescription(T("|Reverses the reference point.|"));
		PropString TxtMode(3,sArTxtMode,T("|Text Mode|"));
		TxtMode.setDescription(T("|Specifies how a potential marking text will be shown in the shopdrawing.|"));

	// make sure the offsets are not set to zero when called the first time
		int nIndex;
		if(!_Map.hasString(sCustomMapSettings[nIndex]))		_Map.setString(sCustomMapSettings[nIndex],"*");		nIndex++;
		if(!_Map.hasString(sCustomMapSettings[nIndex]))		_Map.setString(sCustomMapSettings[nIndex],"1");		nIndex++;
		if(!_Map.hasString(sCustomMapSettings[nIndex]))		_Map.setString(sCustomMapSettings[nIndex],sArNY.find(FlipSide));	nIndex++;
		if(!_Map.hasString(sCustomMapSettings[nIndex]))		_Map.setString(sCustomMapSettings[nIndex],sArNY.find(ReverseX));	nIndex++;
		if(!_Map.hasString(sCustomMapSettings[nIndex]))		_Map.setString(sCustomMapSettings[nIndex],sArTxtMode.find(TxtMode));	nIndex++;
												
	// find value in _Map, if found, change the property values
		nIndex=0;
		StereotypeX.set(_Map.getString(sCustomMapSettings[nIndex]).trimLeft().trimRight());		nIndex++;
		MarkingColor.set(_Map.getString(sCustomMapSettings[nIndex]).trimLeft().trimRight().atoi());		nIndex++;
		FlipSide.set(sArNY[_Map.getString(sCustomMapSettings[nIndex]).atoi()]);						nIndex++;	
		ReverseX.set(sArNY[_Map.getString(sCustomMapSettings[nIndex]).atoi()]);						nIndex++;
		TxtMode.set(sArTxtMode[_Map.getString(sCustomMapSettings[nIndex]).atoi()]);				nIndex++;	
							
		// show the dialog to the user
		showDialog("---"); // use "---" such that the set values are used, and not the last dialog values
		_Map = Map();

		int nInd;
		nIndex=0;
		// interpret the properties, and fill _Map
		_Map.setString(sCustomMapSettings[nIndex],StereotypeX.trimLeft().trimRight());	nIndex++;	
		_Map.setString(sCustomMapSettings[nIndex],MarkingColor);						nIndex++;
		_Map.setString(sCustomMapSettings[nIndex],sArNY.find(FlipSide));			nIndex++;
		_Map.setString(sCustomMapSettings[nIndex],sArNY.find(ReverseX));			nIndex++;
		_Map.setString(sCustomMapSettings[nIndex],sArTxtMode.find(TxtMode));		nIndex++;

		return;
	}	


// declare the map of options
	Map mapOption;
	
// append user defined map settings to the options map
	for (int s = 0;s<sCustomMapSettings.length();s++)	
	{
		for (int i = 0;i<_Map.length();i++)
		{
			if (_Map.keyAt(i).makeUpper()==sCustomMapSettings[s].makeUpper() && _Map.hasString(i))
			{
				if (sCustomMapTypes.length() < s)
					;
				else if (sCustomMapTypes[s] == "int")
					mapOption.setInt(sCustomMapSettings[s],_Map.getString(i).atoi()); 	
				else if (sCustomMapTypes[s] == "double")
					mapOption.setDouble(sCustomMapSettings[s],_Map.getString(i).atof()); 						
				else
					mapOption.setString(sCustomMapSettings[s],_Map.getString(i)); 
			}
		}
	}
	
// assign options to variables	
	String sStereotypeX="*";
	sStereotypeX= mapOption.getString(sCustomMapSettings[0]);	
	
	int nMarkingColor;
	nMarkingColor= mapOption.getInt(sCustomMapSettings[1]);	

	int bFlipSide;
	bFlipSide= mapOption.getInt(sCustomMapSettings[2]);	
	
	int bReverseX;
	bReverseX= mapOption.getInt(sCustomMapSettings[3]);
	
	int nTxtMode;
	nTxtMode= mapOption.getInt(sCustomMapSettings[4]);	

// the genbeam
	GenBeam gb;
	if (_GenBeam.length()>0)gb= _GenBeam[0]; // would be valid if added to a beam in the drawing
	if (!gb.bIsValid() && _Entity.length()>0)
		gb= (Beam)_Entity[0]; // when the shopdraw engine calls this Tsl, the _Entity array contains the Beam
	else
		bDebug =TRUE;
		
	if (!gb.bIsValid()) {
		reportMessage("\n"+scriptName() +": " + T("|No beam found. !Instance erased.|"));
		eraseInstance();
		return;
	}
	Body bd = gb.realBody();

// The parent key which is used in definition of a DimRequest is used to group all DimRequests.
	String strParentKey = String("Dim "+scriptName());

// constants
	double dGuidelineOffset = U(5);

// the vecs
	Vector3d vx=gb.vecX(),vy=gb.vecY(),vz=gb.vecZ();		//vx.vis(ptCen,1);vy.vis(ptCen,3);vz.vis(ptCen,150);
	Point3d ptCen = gb.ptCenSolid();
	
// collect some specific tools of this beam
	AnalysedTool tools[] = gb.analysedTools(_bOnDebug); // 2 means verbose reportNotice 
	// collect potential markers and marekr lines
	AnalysedMarker markers[]= AnalysedMarker ().filterToolsOfToolType(tools);
	AnalysedMarkerLine markerLines[]= AnalysedMarkerLine().filterToolsOfToolType(tools);

	if(bDebug)reportMessage("\n"+ scriptName() + " " + markers.length() + " AnalysedMarkers, " + markerLines.length() + " AnalysedMarkerLines, "  );
	


// declare a map for the multipage and store values
	Map mapMultipage;
	
	PLine plOutline; // the outline in viewing direction. required to achieve a contour where guidelines can snap to
	Point3d ptExtr[0]; // the extremes in vecX of the beam
		
// get multipage entity
	Map mapGenerator = _Map.getMap("Generation");
	Entity entCollector = mapGenerator.getEntity("entCollector");


// view directions (front,top)
	Vector3d vxArView[]={vx, vx,  vx};//, -vx, -vx, -vx}; // version 1.3
	Vector3d vyArView[]={vz, vy,  -vy};//, vz, vy, -vy};
	

// loop views
	for (int v=0; v<vxArView.length(); v++) 
	{
		Vector3d vxView = vxArView[v];
		Vector3d vyView = vyArView[v];
		Vector3d vzView = vxView.crossProduct(vyView);

		Vector3d vxDimline = vxView ;
		Vector3d vyDimline = vyView ;	
		if (bFlipSide)vyDimline*=-1;
		
	// read/write shared information to multipage
		// writing the outline and the points once to the entCollector increases performance
		if (entCollector.bIsValid()) 
		{
		// store the outline in the requested view
			if (!mapMultipage.hasPLine("outline_"+vzView))
			{	
			// the body
				Body bd = gb.realBody();	
						
			// the contour
				PlaneProfile ppShadow = bd.shadowProfile(Plane(ptCen,vzView));
				
			// get offseted outline
				PlaneProfile ppDimOutline = ppShadow;
				ppDimOutline.shrink(-U(5));
				PLine plRings[] =ppDimOutline.allRings();;
				int bIsOp[] = ppDimOutline.ringIsOpening();
				
				for (int r=0; r<plRings.length(); r++) 
					if (!bIsOp[r] && plOutline.area()<plRings[r].area())
						plOutline = plRings[r];
				//plOutline.vis(6); 
				mapMultipage.setPLine("outline_"+vzView,plOutline);			
			}
		// read the outline in the requested view	
			else
			{
				plOutline=mapMultipage.getPLine("outline_"+vzView);	
			}
			
		// extreme points in X-Direction
			if (!mapMultipage.hasPoint3dArray("ptExtrX"))
			{
				ptExtr=bd.extremeVertices(vxDimline);
				mapMultipage.setPoint3dArray("ptExtrX",ptExtr);	
			}
			else
				ptExtr=mapMultipage.getPoint3dArray("ptExtrX");
				
			entCollector.setSubMap("mapMultipage",mapMultipage);
		}
		//END if (entCollector.bIsValid()) 		
		

	// declare dimpoints	and its potential text content
		Point3d ptDim[0];
		ptDim=ptExtr;
		String sCumTexts[]={" ", ""};// spaces suppress 0

	// process all markers_______________________________________markers
		for (int m=0;m<markers.length();m++)
		{
			AnalysedMarker marker = markers[m];
			CoordSys csMarker = marker .coordSys();
			if (!csMarker.vecZ().isCodirectionalTo(vzView))continue;
			
			Point3d ptOrg = marker .ptOrg();
			Vector3d vxMarker = csMarker .vecX();
			Vector3d vyMarker = csMarker .vecY();
			double dX=marker.dX();
			double dY=marker.dY();	
				
			String sMarkerTxt = marker.strText().trimLeft().trimRight();	
			Point3d pts[0];
			
			if(marker.iLinesToShow()>1)
			{
				pts.append(ptOrg-.5*vxMarker*dX);	
				pts.append(ptOrg+.5*vxMarker*dX);				
			}
			else if(marker.iLinesToShow()>0)
				pts.append(ptOrg);	


		//show as marker text
			if (nTxtMode==1)
			{
				Vector3d vecTextDirection = vxView;
				int nTO = marker.textOrientation();
				if (nTO ==_kTOYP)
					vecTextDirection = vyView;			
				//_kTOXP, _kTOYP, _kTOXN, _kTOYN
				Vector3d vecTextOffsetDirection=vxView+vyView;

				DimRequestText drTxt(strParentKey, sMarkerTxt , ptOrg, vecTextDirection , vecTextOffsetDirection);
				drTxt.setShowLeaderLine(false);
				drTxt.addAllowedView(vzView, true);	 
				addDimRequest(drTxt); // append to shop draw engine collector				
			}


		// add point and pline request if not just text
			for (int p=0;p<pts.length();p++)
			{	
			//build cummulative appendix
				if ((nTxtMode==2 || nTxtMode==3) && sMarkerTxt.length()>0)			sCumTexts.append("<>"+": "+sMarkerTxt) ;
			// do not show marking and text in mode 3 if no text is defined
				else if (nTxtMode==3)	{continue;}
				else							sCumTexts.append("<>");		

			// redraw markingline in SD
				if (nMarkingColor>-2)
				{
					PLine plShape(pts[p]-.5*vyMarker *dY,pts[p]+.5*vyMarker *dY);
					DimRequestPLine drpl(strParentKey, plShape, nMarkingColor); 
					drpl.addAllowedView(vzView, true);
					addDimRequest(drpl);
				}
				ptDim.append(pts[p]);
			}
			
		}// next m marker	________________________________________marker

	// dimRequests for all markers
	// all dimpoints and cumtexts are collected		
		if (ptDim.length()>2)
		{
		
		// order dimpoints and cumTexts accordingly
			Vector3d vxOrder=vxDimline;
			if (bReverseX)vxOrder*=-1;
			for (int p=0;p<ptDim.length()-1;p++)
				for (int q=0;q<ptDim.length()-1;q++)
				{
					double d1 = vxOrder.dotProduct(ptDim[q]-_Pt0);
					double d2 = vxOrder.dotProduct(ptDim[q+1]-_Pt0);
					if (d2<d1)
					{
						ptDim.swap(q,q+1);
						sCumTexts.swap(q,q+1);		
					}	
				}
			
		// add dimrequests
			for (int p=0;p<ptDim.length();p++)
			{
			// snap to outline contour
				Point3d pt = ptDim[p];
				Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
				ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
				if (ptNext.length()>0)	pt=ptNext[0];	
				pt.vis(p);
							
				DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);
				dr.setStereotype(sStereotypeX);//
				dr.addAllowedView(vzView, true);	
				dr.setNodeTextCumm(sCumTexts[p]);
				addDimRequest(dr);
							
			}// next p ptDim	

		}

	// process all markerline_______________________________________markerline
		ptDim=ptExtr;
		Line lnX(_Pt0,vxDimline);
		for (int m=0;m<markerLines.length();m++)
		{
			AnalysedMarkerLine marker = markerLines[m];
			Vector3d vzMarker =  marker.vecSide();
			if (vzMarker .dotProduct(vzView) < 0.99) continue;

			Point3d ptOrg = marker.pt1();
			Vector3d vxMarker = marker.pt2()- marker.pt1(); vxMarker .normalize();	
			Vector3d vyMarker = vxMarker.crossProduct(-vzMarker);

			Point3d pts[0];		
			pts.append(marker.pt1());
			pts.append(marker.pt2());				
			pts= lnX.orderPoints(lnX.projectPoints(pts));//reduce if on same X

		// add point and pline request if not just text
			for (int p=0;p<pts.length();p++)
			{	
			// redraw markingline in SD
				if (nMarkingColor>-2)
				{
					PLine plShape(marker.pt1(),marker.pt2());
					DimRequestPLine drpl(strParentKey, plShape, nMarkingColor); 
					drpl.addAllowedView(vzView, true);
					drpl.setStereotype("*");
					addDimRequest(drpl);
				}
			}
			ptDim.append(pts);
		}// next m markerline	________________________________________markerline

	// order dimpoints	
		if (bReverseX)
			ptDim= Line(_Pt0,-vxDimline).orderPoints(ptDim);
		else
			ptDim= lnX.orderPoints(ptDim);


	// add dimrequests
		if(bDebug)reportMessage("\n"+ scriptName() +": " + ptDim.length() +  " points collected in view " +v);
		
		for (int p=0;p<ptDim.length();p++)
		{
			if(p==0)vzView.vis(_Pt0,150);
		// snap to outline contour
			Point3d pt = ptDim[p];
			Point3d ptNext[] = plOutline.intersectPoints(Plane(pt,vxDimline));
			ptNext = Line(pt,-vyDimline).orderPoints(ptNext);
			if (ptNext.length()>0)	pt=ptNext[0];	
			pt.vis(p);
						
			DimRequestPoint dr(strParentKey , pt, vxDimline, vyDimline);
			dr.setStereotype(sStereotypeX);//
			dr.addAllowedView(vzView, true);	
			if (p==0)dr.setNodeTextCumm(" ");
			else dr.setNodeTextCumm("<>");		
			dr.vis(p);
			addDimRequest(dr);
						
		}// next p ptDim	

	}// next v view	








#End
#BeginThumbnail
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
(245.1*Y"8((`

#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HostSettings">
      <dbl nm="PreviewTextHeight" ut="L" vl="1" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BreakPoints" />
    </lst>
  </lst>
  <lst nm="TslInfo" />
  <unit ut="L" uv="millimeter" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End