#Version 8
#BeginDescription
/// Version 1.0   th@hsbCAD.de   05.11.2009

/// Dieses TSL erzeugt eine Schattenabbildung der Decke. Die Decke wird ermittelt, wenn deren Gruppenzuordnung der Namenskonvention
/// mit den Teilinhalten <Etagengruppenname Wandelement> und 'Decke' entspricht.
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
/// <summary Lang=de>
/// Dieses TSL erzeugt eine Schattenabbildung der Decke. Die Decke wird ermittelt, wenn deren Gruppenzuordnung der Namenskonvention
/// mit den Teilinhalten <Etagengruppenname Wandelement> und 'Decke' entspricht.
/// </summary>

/// <property Farbe>
/// Die Farbe -1 stellt alle Objekte in ihrer Originalfarbe dar. Größere Werte stellen alle Objekte in der gewählten Farbe dar.
/// </property>

/// <property Zonen>
/// Es kann eine oder mehrere Zone gewählt werden. Mehrfachzonen müssen mit einem Semikolon getrennt werden. Bei Leereingabe werden alle 
/// Objekte dargestellt.
/// </property>


/// <remark Lang=en>
/// Lux Haus  design copyright applies
/// </remark>

/// History
/// Version 1.0   th@hsbCAD.de   05.11.2009

//basics and props
	Unit(1,"mm"); // script uses mm
	double dEps=U(.1);
	
	PropString sZones(0, "0", T("|Zones|") + " " +  T("|Separate multiple entries by|")+ "' ;'");
	PropInt nColor(0, -1, T("|Color|"));
	
	
	if (_bOnInsert) {
		
		Viewport vp = getViewport(T("|Select a viewport|")); // select viewport
  		_Viewport.append(vp);
		_Pt0 = vp.ptCenPS(); // select point
		showDialog(T("|_Default|"));
		return;
	}	

// set the diameter of the 3 circles, shown during dragging
	setMarbleDiameter(U(4));
		
// do something for the last appended viewport only
	if (_Viewport.length()==0) return; // _Viewport array has some elements
	Viewport vp = _Viewport[_Viewport.length()-1]; // take last element of array
	_Viewport[0] = vp; // make sure the connection to the first one is lost

// check if the viewport has hsb data
	if (!vp.element().bIsValid()) return;

	CoordSys ms2ps = vp.coordSys();
	CoordSys ps2ms = ms2ps; ps2ms.invert(); // take the inverse of ms2ps
	Element el = vp.element();	
	setDependencyOnEntity(el);

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

	vx.vis(_Pt0,1);		

// ints
	int nZones[0];
	// append multi zones
	for (int i = 0; i < 11; i++)
	{
		String sToken = sZones.token(i, ";")	;
		if (sToken != "")
		{
			sToken.trimLeft();
			sToken.trimRight();					
			int nZn = sToken.atoi();
			if (nZn > -6 && nZn < 6)
				nZones.append(nZn);
		}
	}	

	
// get the floor name
	String sFloorName = el.elementGroup().namePart(1);
	
// find the floor which contains the same substring and 'Decke' as floor substring
	Group grAll[] = Group().allElementGroups();
	String floorName;
	for (int g=0;g<grAll.length();g++)
	{
		String s = grAll[g].namePart(1);
		s.makeUpper();
		if 	(s.find(sFloorName.makeUpper(),0)>-1 && s.find("DECKE",0)>0)
		{
			floorName = grAll[g].namePart(0) + "\\" + grAll[g].namePart(1);
			break;	
		}
	}

// get the size of the viewport
	PLine plVP;
	Vector3d vecVP = _XW*.5*vp.widthPS()+_YW*.5*vp.heightPS();
	plVP.createRectangle(LineSeg(vp.ptCenPS()-vecVP,vp.ptCenPS()+vecVP),_XW,_YW);
	PlaneProfile ppVp(plVP);
	//ppVp.vis(5);

	
// get all beams of this floor
	PlaneProfile ppShadow[0],ppOutline;
	if (el.bIsKindOf(ElementWall()))
		ppOutline=PlaneProfile(el.plOutlineWall());

	int nCol[0];
	Vector3d vxAxis[0];
	Vector3d vzView = _ZW;
	vzView.transformBy(ps2ms);
	
	Entity ents[] = Group(floorName).collectEntities(true,Beam(),_kModelSpace);
	for (int e=0;e<ents.length();e++)		
		if (nZones.find(ents[e].myZoneIndex())>-1 || sZones=="")
		{
			// collect only entities which intersect the element outline
			PlaneProfile pp=ents[e].realBody().shadowProfile(Plane(ptOrg,vy));
			pp.intersectWith(ppOutline);
			if(pp.area()<pow(dEps,2)) continue;
			ppShadow.append(ents[e].realBody().shadowProfile(Plane(ptOrg,vzView)));
			nCol.append(ents[e].color());
			if (ents[e].bIsKindOf(GenBeam()))
			{
				GenBeam gb = (GenBeam)ents[e];
				Vector3d vec =gb.vecX();
				vec.transformBy(ms2ps);
				vxAxis.append(vec);	
			}
			else
				vxAxis.append(_XW);
		}
	
// draw
	Display dp(nColor);		
	for (int b=0;b<ppShadow.length();b++)
	{
		ppShadow[b].transformBy(ms2ps);	
		ppShadow[b].intersectWith(ppVp);
		if (nColor<0)
			dp.color(nCol[b]);
		
		if (vxAxis[b].isParallelTo(_ZW))	
		{
			Hatch hatch("Ansi31",U(10));
			dp.draw(ppShadow[b]);
			dp.draw(ppShadow[b],hatch);//_kDrawFilled;			
		
		}
		else
			dp.draw(ppShadow[b]);	
	}		

	
	
		
	
#End
#BeginThumbnail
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
G`HHHH`****`"BBB@`HHHH`****`"BBB@`HHHH`****`"BBB@#__9
`

#End
