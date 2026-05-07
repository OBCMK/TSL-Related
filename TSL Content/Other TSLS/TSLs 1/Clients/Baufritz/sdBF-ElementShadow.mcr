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
// basics and props
	U(1,"mm");
	double dEps = U(0.01);
	String sArNY[] = {T("|No|"),T("|Yes|")};	
	PropString sShowTable(1,sArNY,T("|Show PfoRie Table|"));	
	PropDouble dTxtH(0,U(75), T("|Text Height|"));	
	PropInt nColor (0,255,T("|Color|"));	
	PropString sDimStyle(0,_DimStyles,T("|Dimstyle|"));
		
// on insert
	if(_bOnInsert) 
	{
		showDialog();
		_Pt0 = getPoint(); // select point
		ShopDrawView sl = getShopDrawView();
		_Entity.append(sl);
		return;
	}
//end on insert________________________________________________________________________________

// ints

		
// the view		
	ShopDrawView sdv;
	for (int i=0; i<_Entity.length(); i++)
	{
		if (_Entity[i].bIsKindOf(ShopDrawView()))
		{
			sdv = (ShopDrawView)_Entity[i];
			break;	
		}
	}

// the display	
	Display dp(nColor);
	dp.addViewDirection(_ZW);
	dp.dimStyle(sDimStyle);
	dp.textHeight(dTxtH);
	
		
// check if it has an element entity
	Element el;;

// get view data		
	int bError = 0; // 0 means FALSE = no error
	CoordSys ms2ps,ps2ms;
	if (!bError && !sdv.bIsValid()) bError = 1;
   
// interprete the list of ViewData in my _Map
	ViewData arViewData[] = ViewData().convertFromSubMap( _Map, _kOnGenerateShopDrawing + "\\" + _kViewDataSets,0); // 2 means verbose
	int nIndFound = ViewData().findDataForViewport(arViewData, sdv);// find the viewData for my view
	if (!bError && nIndFound<0) bError = 2; // no viewData found

	if (!bError)
	{
		ViewData vwData = arViewData[nIndFound];
		ms2ps = vwData.coordSys(); // transformation to view

		// collect the entities of the view
			Entity entSdv[] = vwData.showSetDefineEntities();
		
			for (int i=0;i<entSdv.length();i++)
				if (entSdv[i].bIsKindOf(Element()))
				{
					el = (Element)entSdv[i];
					break;	
				}
	}	
	ps2ms = ms2ps;
	ps2ms.invert();
	
// viewing vec in model
	Vector3d  vViewModel = _ZW;
	vViewModel.transformBy(ps2ms);	
	
	
// ints
	int nShowTable = sArNY.find(sShowTable);
	
// show shadow
	if (nShowTable==0)
	{		
	// collect all beams
		Beam bm[0];
		bm = el.beam();
		for (int i=0;i<bm.length();i++)
		{
			dp.color(bm[i].color());
			PlaneProfile 	pp = bm[i].realBody().shadowProfile(Plane(el.ptOrg(),vViewModel));
			pp.transformBy(ms2ps);
			dp.draw(pp);
		}
	}
// show table
	Point3d ptTxt = _Pt0;
	if (nShowTable==1)
	{			
		// check if BF-PfostenRiegel is appended
		TslInst tsl[] = el.tslInst();
		TslInst tslThis;
		int nFound;
		for (int i=0;i<tsl.length();i++)
		{
			Entity ents[] = tsl[i].entity();
			if (tsl[i].scriptName().makeUpper() == "BF-PFOSTENRIEGEL")
			{
				tslThis = tsl[i];
				break;
			}
		}

		dp.draw("Maßstab",ptTxt, _XW ,_YW,1,1);
		ptTxt.transformBy(_YW*U(450));
		
		if (tslThis.bIsValid())
		{
			dp.draw(tslThis.propDoubleName(28),ptTxt, _XW ,_YW,1,1);
			dp.draw(tslThis.propDouble(28),ptTxt+_XW*U(950), _XW ,_YW,1,1);
			ptTxt.transformBy(_YW*U(150));
			
			for (int i = 11; i>5;i--)
			{
				dp.draw(tslThis.propStringName(i),ptTxt, _XW ,_YW,1,1);
				dp.draw(tslThis.propString(i),ptTxt+_XW*U(950), _XW ,_YW,1,1);
				ptTxt.transformBy(_YW*U(150));
			}
		}
			
		
	}
// center point of view
	
	//dp.draw(el.number(),el.ptOrg(),el.vecX(),el.vecY(),0,0);
		
	
	

#End
#BeginThumbnail

#End
