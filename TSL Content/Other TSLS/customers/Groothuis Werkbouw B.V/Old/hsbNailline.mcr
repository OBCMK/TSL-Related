#Version 7
#BeginDescription
v: 1.1, Date: 22/Dec/2006, Modify: Roberto Hallo (rh@hsb-cad.com)

v: 1.0 initial version Date: 23/02/2006 Author: Alberto Jena (aj@hsb-cad.com)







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
	
	int nArZoneIndex[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(0,nArZoneIndex,T("Zone index"));
	PropInt nToolingIndex(1,0,T("Tooling index"));
	PropDouble dSpacing(0,U(100),T("Spacing"));
	
// bOnInsert
	if(_bOnInsert){
		//showDialog();		
		_Element.append(getElement());
		_Pt0 = _Element[0].ptOrg();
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
	_Pt0 = ptOrg;
	vx=cs.vecX();
	vy=cs.vecY();
	vz=cs.vecZ();

// assigning
	assignToElementGroup(el,TRUE, nZoneIndex,'E');
		
// ElemNail on Element
	PLine plSaw(vz);
	for(int i = 0; i < _PtG.length(); i++)
	{
		// relocate grips	
		_PtG[i] = _PtG[i] - vz * vz.dotProduct(_PtG[i] -_Pt0);
		plSaw.addVertex(_PtG[i]);
	}
		
	//--------------------------------- spacing adjust-----------------------------
	double dBetPoits = abs((_PtG[0]-_PtG[1]).length());
	double dValue = dBetPoits/dSpacing;
	double dValueInc = dValue +1;
	int nValueInc = dValueInc ;
	
	int nNewSpacing;
	if((nValueInc - dValue ) <= U(0.5))
	{
		double dExtdSpacing = dBetPoits / nValueInc;
		nNewSpacing = dExtdSpacing;
	}
	else
	{
		int nExtra = dValue;
		if(nExtra == 0)
			nExtra = 1;
		
		double dExtdSpacing = dBetPoits  / nExtra;
		nNewSpacing = dExtdSpacing;
	}
	
	//ElemNail elMark(nZoneIndex, plSaw,dSpacing, nToolingIndex);
	ElemNail elMark(nZoneIndex, plSaw,nNewSpacing, nToolingIndex);
	el.addTool(elMark);






#End
#BeginThumbnail








#End
