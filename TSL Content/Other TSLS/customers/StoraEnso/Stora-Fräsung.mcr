#Version 7
#BeginDescription
Version 1.1   26.10.2007   th@hsbCAD.de
   - bugFix: wenn zwei Griffe am gleichen Punkt liegen tritt kein Fehler mehr auf
   - neue Option um Bearbeitung zu visualisieren
   - Bearbeitung wird automatisch dem Werkzeuglayer des referenzierten Panels zugeordnet
Version 1.0   17.10.2007   th@hsbCAD.de
   - erzeugt eine Fräsung an einem CLT

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	String sArNY[] = { T("|No|"), T("|Yes|")};
	//PropInt nXX(0, 0, T("Int"));
	PropDouble dWidth(0, U(30), T("Width"));
	PropDouble dDepth(1, U(30), T("Depth"));
	PropDouble dOffset(2, U(30), T("Offset"));
	String sArSide[] = {"Bezugsseite", "Gegenseite"};
	PropString sSide(0, sArSide, T("Side"));	
	
	String sArAlign[] = {T("Left"), T("Center"), T("Right")};	
	PropString sAlign(1, sArAlign, T("Alignment"));		
	PropString sShowTool(2, sArNY, T("|Show Tool Shape|"),1);
// on insert
	if (_bOnInsert)
	{
		showDialogOnce();		
		_Sip.append(getSip("CLT wählen"));
		
		//  insertion point and direction of tool
		Point3d pts[0];
		PrPoint ssP("\n" + T("|Select start point|")); 
		while(1)
		{
			if (ssP.go()==_kOk)
			{
				pts.append(ssP.value());
				ssP = PrPoint("\n" +  T("|Select end point|"), pts[pts.length()-1]);
			}
			else
				break;
		}
		
		if (pts.length() < 2)
		{
			reportNotice("\n*****************************************************************\n" + 
			scriptName() + ": " + T("Incorrect user input.") + "\n" + 
			T("At least 2 points are required") + "\n" + 
			T("Tool will be deleted") + "\n" +
			"*****************************************************************");
			eraseInstance();
			return;			
		}
		else
		{
			_Pt0 = pts[0];
			for (int i = 0; i < pts.length()-1; i++)
				_PtG.append(pts[i+1]);
		}
		return;
	}	
//end on insert________________________________________________________________________________


// check sip
	if (_Sip.length() < 1)
	{
		eraseInstance();
		return;	
	}

	Sip sip = _Sip[0];
	Point3d ptOrg;
	Vector3d vx,vy,vz;
	ptOrg = sip .ptCen();	
	vx=sip .vecX();
	vy=sip .vecY();
	vz=sip .vecZ();
	
	vx.vis(ptOrg, 1);
	vy.vis(ptOrg, 3);
	vz.vis(ptOrg, 150);


// group assignment via entity
	if (1)// if you want to allow manual layer assignments replace <1> with <_bOnDbCreated>)
	{
		Entity ent = sip; // assign your entity here
		Group grEnt[0];
		grEnt = ent.groups();
		for (int g = 0; g < grEnt.length(); g++)	
			grEnt[g].addEntity(_ThisInst, false, ent.myZoneIndex(),'T');// define the sublayer by using 'T', 'D' etc
	}
	
// the refernce side
	int nArSide[] = {-1,1};
	int nSide = nArSide[sArSide.find(sSide)];	

	int nArAlign[] = {-1,0,1};
	int nAlign = nArAlign[sArAlign.find(sAlign)];	
		
// project points to center
	_Pt0 =  _Pt0  - vz * vz.dotProduct(_Pt0 - ptOrg);
	for (int i = 0; i < _PtG.length(); i++)
		_PtG[i] = _PtG[i]  - vz * vz.dotProduct(_PtG[i] - _Pt0);
	Point3d pt[0];
	pt.append(_Pt0);
	for (int i = 0; i < _PtG.length(); i++)
		pt.append(_PtG[i]);
		

	
// Beamcut and Body
	Body bd;
	for (int i = 0; i < pt.length()-1; i++)
	{
		Vector3d vxBc, vyBc, vzBc;
		vxBc = pt[i+1]-pt[i];	vxBc.normalize();
		vzBc = nSide * vz;
		vyBc = vxBc.crossProduct(-vzBc);
		double dMyLength = Vector3d(pt[i+1]-pt[i]).length();
		// make sure we are using the correct parameters
		if (dMyLength > 0 && dWidth > 0 && dDepth > 0)
		{
			BeamCut bc(pt[i], vxBc, vyBc, vzBc, dMyLength, dWidth, dDepth, 1,nAlign ,-1);
			bc.transformBy(vz * nSide * (0.5 * sip.dD(vz) - dOffset));
		
			Body bdTmp(pt[i], vxBc, vyBc, vzBc, dMyLength , dWidth, dDepth, 1,nAlign ,-1);
			bdTmp.transformBy(vz * nSide * (0.5 * sip.dD(vz) - dOffset));
			bd.addPart(bdTmp);
			//bc.cuttingBody().vis(6);
			sip.addTool(bc);
		}
	}

		
// Display
	PLine pl(vz);
	for (int i = 0; i < pt.length(); i++)
		pl.addVertex(pt[i]);
	Display dp(3);
	pl.transformBy(vz * nSide * 0.5 * sip.dD(vz));
	dp.draw(pl);		
	if (sArNY.find(sShowTool) == true)
		dp.draw(bd);
	

#End
#BeginThumbnail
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
*HHHH`****`/_V8HH
`


#End
