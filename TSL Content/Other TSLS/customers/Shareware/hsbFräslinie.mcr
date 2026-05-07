#Version 7
#BeginDescription
DE erzeugt eine Element Fräslinie
EN creates element milling line
Version 1.2   18.08.2006  th@hsbcad.de
   - optionale Auswahl einer zu konvertierenden Polylinie möglich
Version 1.1   12.04.2006  th@hsbcad.de
   - der Ursprung ist nicht mehr auf den Ursprung des Elements fixiert
Version 1.0   15.02.2006  th@hsbcad.de
   - erzeugt eine Fräslinie in  der gewählten Zone eines Elements




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
// basics and props
	U(1,"mm");
	
	int nArZoneIndex[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(0,nArZoneIndex,T("Zone index"));
	PropDouble dDepth(0,U(10),T("Depth"));
	PropInt nToolingIndex(1,0,T("Tooling index"));

	String arSSide[]= {T("Left"),T("Right")};
	int arNSide[]={_kLeft, _kRight};
	PropString strSide(0,arSSide,T("Side"));
	int nSide = arNSide[arSSide.find(strSide,0)];

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(1,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	String sArShoot[]= {T("No"),T("Yes")};
	int nArShoot[]={_kNo, _kYes};
	PropString sShoot(2,sArShoot,T("Overshoot"));
	int nShoot = nArShoot[sArShoot.find(sShoot,0)];
	
	//PropDouble dAngle(1,30,T("Angle"));

// bOnInsert
	if(_bOnInsert){
		showDialog();		
		_Element.append(getElement());
		
		PLine pl[0];
		Entity ents[0];
		PrEntity ssE(T("Select polyline") + " " + T("(optional)"), EntPLine());
  		if (ssE.go())
    		ents = ssE.set();

		// Map
		Map map;
		for (int i = 0; i < ents.length(); i++)
		{
			EntPLine epl;
			epl = (EntPLine)ents[i];
			_Map.setPLine("pl"+i, epl.getPLine());
		}		
		
		
		_Pt0 = _Element[0].ptOrg();
		
		if (ents.length()<1)
		{
			_PtG.append(getPoint(T("Select insertion point")));
			_PtG.append(getPoint(T("Select next point")));
			 Point3d ptLast = _PtG[1];
			while (1) 
			{
				PrPoint ssP2("\n" + T("Select next point") + " " + T("(optional)"),ptLast); 
		   	if (ssP2.go()==_kOk) 
				{
		      	ptLast = ssP2.value(); // retrieve the selected point
		      	_PtG.append(ptLast); // append the selected points to the list of grippoints _PtG
		   	}
				else
  	    		break;
  			}// do while
		}
		return;
	}

// declare standards
	Element el = _Element[0];
	if (!el.bIsValid()) 
	{
		return;
		eraseInstance();
	}

	CoordSys cs;
	Point3d ptOrg;
	Vector3d vx,vy,vz;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();
	//_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// assigning
	assignToElementGroup(el,TRUE, nZoneIndex,'E');

// the pline

	
	
// get pline from map
	PLine plMap[0];
	for (int i = 0; i < _Map.length(); i++)
		if (_Map.hasPLine("pl"+i))
			plMap.append(_Map.getPLine("pl"+i));



		
// ElemSaw on Element
	/*if (nZoneIndex < 0){
		arNSide.swap(0,1);
		nSide = arNSide[arSSide.find(strSide,0)];	
	}*/
	
	if (plMap.length() < 1)
	{
		PLine plSaw(vz);
		for(int i = 0; i < _PtG.length(); i++){
			// relocate grips	
			_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] -_Pt0);
			plSaw.addVertex(_PtG[i]);
		
		}
		ElemMill elMill(nZoneIndex, plSaw,dDepth,nToolingIndex,nSide,nTurn,nShoot);
		el.addTool(elMill);
	}
	else
	{
		for(int i = 0; i < plMap.length(); i++){
			PLine plSaw = plMap[i];
			ElemMill elMill(nZoneIndex, plSaw,dDepth,nToolingIndex,nSide,nTurn,nShoot);
			el.addTool(elMill);
		}	
	}
		
	




#End
#BeginThumbnail



#End
