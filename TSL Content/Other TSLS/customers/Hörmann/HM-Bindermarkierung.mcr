#Version 8
#BeginDescription
Version 1.1   th@hsbCAD.de   27.07.2009

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a marking on a beam at the intersection of a second beam. the plane of the marking location
/// is the closest plane of the real body. the markings are projected prependicular to the envelope
/// </summary>

/// <summary Lang=de>
/// Durch kreuzende Bauteile werden Markierungen an einem konisch geschnittenen Binder platziert. Die Bauteilachsen stehen senkrecht zueinander. 
/// Die Darstellung dieser Bearbeitung wird zum einen die Markierung auf dem Hüllkörper beinhalten, sowie eine grafische Entsprechung am realen Volumen.
/// Markierungen werden dabei so platziert, dass die tatsächliche 3D Lage der Markierung lotrecht auf die nächste Fläche des umschließenden Hüllkörpers projiziert wird.
/// Die 3D-Lage wird über die Kontaktfläche eines Schattenprofils ermittelt. Die Darstellung der Markierung auf dem Hüllkörper kann projektbezogen deaktiviert werden.

/// <insert>
/// Select beams to be marked, then select marking beams
/// </insert>

/// <remark>
/// This tsl and the resulting markings require user interaction in the Hundegger EKP software !
/// One has to use the Hundegger macro 33.49 to add the outline correction tool to the list of hundegger macros. After applying this
/// one has to use the key combination Ctrl+Shift+J to alter the face relavant toolings regarding to the outline correction
/// </remark>

/// History
/// Version 1.1   th@hsbCAD.de   27.07.2009
/// compatibilty 2009
/// Version 1.0   th@hsbCAD.de   27.07.2009
/// initial

// basics and props
	U(1,"mm");
	double dEps = U(0.1);

	PropString sPrefix(5,"",T("|Prefix|"));
	String sArAutoTxt[] = {T("|PosNum|"),T("|PosNum + Text|"), T("None")};
	PropString sAutoTxt(4,sArAutoTxt,T("|Autotext|"));
	String sArTextPosition[] = {T("|Bottom|"), T("|Center|"), T("|Top|")};
	PropString sTextPosition(3, sArTextPosition, T("|Text Position|"),1);
	String sArTextAlignment[] = {T("|Right|"), T("|Center|") ,T("|Left|")};
	PropString sTextAlignment(2, sArTextAlignment, T("|Text Alignment|"),2);
	String sArDirection[] = {T("|normal|"),T("|upside down|"),T("|back to front|"),T("|right vertical text|"),T("|front to back|"),T("|left vertical text|")};
	PropString sDirection(1, sArDirection, T("|Text Direction|"));
	PropString sDimStyle(0,_DimStyles, T("|Dimstyle|"));
	PropInt nColor(0,20,T("|Color|"));

	String propDesc = T("|Hundegger properties of text display|");
	sTextPosition.setDescription(propDesc );
	sTextAlignment.setDescription(propDesc );
	sDirection.setDescription(propDesc );
	
// on insert
	if(_bOnInsert)
	{
		showDialog();

		Beam bmMarked[0];
		PrEntity ssBm(T("|Select beams to be marked|"), Beam());
		if (ssBm.go())
			bmMarked= ssBm.beamSet();
					
		Beam bmMarker[0];
		PrEntity ssE(T("|Select marking beams|"), Beam());
		if (ssE.go())
			bmMarker= ssE.beamSet();


		
		// insert one instance per connection
		// declare tsl props
		TslInst tsl;
		String sScriptName = scriptName(); // name of the script
		Vector3d vecUcsX = _XU;
		Vector3d vecUcsY = _YU;
		Beam bmAr[2];
		Entity entAr[0];
		Point3d ptAr[1];
		int nArProps[0];
		double dArProps[0];
		String sArProps[0];	
		
		nArProps.append(nColor);

		sArProps.append(sDimStyle);			
		sArProps.append(sDirection);
		sArProps.append(sTextAlignment);
		sArProps.append(sTextPosition);
		sArProps.append(sAutoTxt);									
		sArProps.append(sPrefix);
				
		for (int j=0; j< bmMarker.length();j++)
		{
			bmAr[1] = bmMarker[j];			
			for (int i = 0; i < bmMarked.length(); i++)
			{
				// validate connection
				if (bmAr[1].vecX().isParallelTo(bmMarked[i].vecX()) || bmAr[1]==bmMarked[i])
					continue;
				bmAr[0] = bmMarked[i];
				ptAr[0] = Line(bmAr[0].ptCen(), bmAr[0].vecX()).intersect(Plane(bmAr[1].ptCen(),bmAr[1].vecD(bmAr[0].vecX())),0); 
		
				tsl.dbCreate(sScriptName, vecUcsX,vecUcsY,bmAr, entAr,ptAr,
							nArProps, dArProps,sArProps );
			}
		}
		eraseInstance();		
		return;	
	}// end on insert_____________________________________________________________________________________________________________
	
	
// validate
	if (_Beam.length()<2)
	{
		eraseInstance();
		return;	
	}	

// standards	
	Beam bm[0];
	bm.append(_Beam[0]);
	bm.append(_Beam[1]);
	
	_Pt0 = Line(bm[0].ptCen(), bm[0].vecX()).intersect(Plane(bm[1].ptCen(),bm[1].vecD(bm[0].vecX())),0); 		
	_Pt0.vis(1);		

	Point3d pt1 = Line(bm[1].ptCen(),bm[1].vecX()).closestPointTo(_Pt0);
	pt1.vis(3);
	
	Vector3d  vx,vy,vz;
	vx = bm[1].vecX();	
	vz = pt1-_Pt0;
	if (vz.length()< dEps)
	{
		eraseInstance();
		return;	
	}	
	vz = bm[0].vecD(vz);
	vz.normalize();	
	vy = vx.crossProduct(-vz);
	
	vx.vis(_Pt0,1);
	vy.vis(_Pt0,3);
	vz.vis(_Pt0,150);	
	
// int
	int nDirection= sArDirection.find(sDirection,0);
	int nAutoTxt= sArAutoTxt.find(sAutoTxt,0);
	int nTextPosition = sArTextPosition.find(sTextPosition) - 1;
	int nTextAlignment = sArTextAlignment.find(sTextAlignment) - 1;	
	
	
// the envelope
	PlaneProfile ppEnv = bm[0].envelopeBody().shadowProfile(Plane(bm[0].ptCen(), bm[0].vecD(vx)));
	ppEnv.vis(2);

// the real
	PlaneProfile ppReal = bm[0].realBody().shadowProfile(Plane(bm[0].ptCen(), bm[0].vecD(vx)));
	ppReal.vis(3);

// declare the display
	Display dp(nColor);
	

// the normal of the mark
	Vector3d vzMark = bm[1].vecD(vz);
	
	
// ref point and plane on real surface
	Point3d ptRef = 	ppReal.closestPointTo(pt1);
	Plane pn(ptRef, vzMark);
	ptRef.vis(1);
	
	
// get realMarking points
	Point3d ptMarkReal[0];
	Point3d ptMarkEnv[0];
	
	Line ln1(pt1+.5*bm[1].vecD(vy)*bm[1].dD(vy),vzMark);
	ptMarkReal.append(ln1.intersect(pn,0));
	Line ln2(pt1-.5*bm[1].vecD(vy)*bm[1].dD(vy),vzMark);
	ptMarkReal.append(ln2.intersect(pn,0));	

	for (int i = 0; i < ptMarkReal.length(); i++)	
	{
		ptMarkReal[i].vis(i);
		PLine pl;
		Plane pn0(ptMarkReal[i], bm[0].vecD(vx));
		pl.addVertex(Line(ptMarkReal[i], vx).intersect(pn0,.5*bm[0].dD(vx)));
		pl.addVertex(Line(ptMarkReal[i], vx).intersect(pn0,-.5*bm[0].dD(vx)));
		dp.draw(pl);
		
		PLine plMark;
		plMark.addVertex(ptMarkReal[i]+(vz+vy)*U(3));
		plMark.addVertex(ptMarkReal[i]);
		plMark.addVertex(ptMarkReal[i]+(vz-vy)*U(3));
				dp.draw(plMark);
		
		Point3d ptRefEnv = ppEnv.closestPointTo(ptMarkReal[i]);
		ptMarkEnv.append(ptRefEnv);	
		
		// could well be a markerline	
		/*Point3d ptMarkerLine[0];
		ptMarkerLine.append(Line(ptRefEnv , vx).intersect(pn0,.5*bm[0].dD(vx)));
		ptMarkerLine.append(Line(ptRefEnv , vx).intersect(pn0,-.5*bm[0].dD(vx)));
		MarkerLine mrkLine(ptMarkerLine[0],ptMarkerLine[1], vz);
		PLine (ptMarkerLine[0],ptMarkerLine[1]).vis(4);
		bm[0].addTool(mrkLine);*/
	}
	

// string builder
	String sTxt;
	sTxt = sPrefix;
	if (sTxt.length()>0) sTxt = sTxt + " ";
	if ((_kNameLastChangedProp == T("|Prefix|") || _bOnDbCreated) && sTxt != ""  && nAutoTxt == 2)	
	{
		sAutoTxt.set(sArAutoTxt[0]);
		nAutoTxt = 0;	
	}
	
	if (nAutoTxt == 0)
		sTxt = sTxt + bm[1].posnum();
	if (nAutoTxt == 1)
		sTxt = sTxt + bm[1].name("posnumandtext") ;	

// add marking tool for text / inkjet data
	if (sTxt.length()>0)
	{
		dp.draw(sTxt,ptRef, vx,vy,0,0);
		
	
	}

// add a mark on the envelope
	Mark mrk(ptMarkEnv[0], ptMarkEnv[1],vz,sTxt);
	//mrk.suppressLine();	
	mrk.setTextPosition(nTextPosition,nTextAlignment,nDirection);
	bm[0].addTool(mrk);	
	
	
	
	
	
	
	
	
		
			

#End
#BeginThumbnail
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
)R$G^%)E)H__9
`


#End
