#Version 7
#BeginDescription
Version 1.0   28.02.2007   th@hsbCAD.de
   - ersetzt Sägelinien an Öffnungen durch TSL's vom Typ
     'hsbSägelinie'
   - benötigt das TSL 'hsbSägelinie' in der Zeichnung
   - über den Parameter 'Länge' kann die Länge der Sägelinie
     beidseitig verändert werden

   - die Seite der Sägelinie fällt immer auf die linke Seite einer
     gedachten Linie zwischen STart- und Endpunkt der Ursprungssägelinie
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
// // ########################################################################
// Script			:  
// Description	: 
// Author		: 
// Date			: 
// ------------------------------------------------------------------------------------------------------------------------------------
// Changes:
// ---------------
// Date		Change By		Description
// ------------------------------------------------------------------------------------------------------------------------------------
//
//
// #########################################################################
// basics and props
	U(1,"mm");
	String sArNY[] = { T("No"), T("Yes")};

	
	PropDouble dLength(0, U(50), T("Length"));
	
	int nArZoneIndex[] = {-5,-4,-3,-2,-1,1,2,3,4,5};
	PropInt nZoneIndex(0,nArZoneIndex,T("Zone index"));
	PropDouble dDepth(2,U(10),T("Depth"));
	PropInt nToolingIndex(1,0,T("Tooling index"));

	String sArTurn[]= {T("Against course"),T("With course")};
	int nArTurn[]={_kTurnAgainstCourse, _kTurnWithCourse};
	PropString sTurn(1,sArTurn,T("Turning direction"));
	int nTurn = nArTurn[sArTurn.find(sTurn,0)];

	PropDouble dAngle(1,30,T("Angle"));
	
// on insert
	if (_bOnInsert){
		showDialog();


		// selection of element		
		Entity ents[0];
		PrEntity ssEnt(T("|Select saw lines|"), Entity());
  		if (ssEnt.go())
    		ents = ssEnt.set();

		for (int i = 0; i < ents.length(); i++)
			if(ents[i].typeDxfName() == "HSBEELEMENTSAW")
				_Entity.append(ents[i]);

		if (_Entity.length() < 2)
		{
			eraseInstance();
			return;
		}
		
		// get the element
		Element el = _Entity[0].element();
		//reportNotice("\n" + el.number());

		if (el.bIsValid())
			_Element.append(el);
		else
		{
			eraseInstance();
			return;
		}
	}// end on insert
	
// declare standards
	if (_Element.length() < 1)
	{
		eraseInstance();
		return;
	}
	
	Element el = _Element[0];

	CoordSys cs;
	Point3d ptOrg;

	cs = el.coordSys();
	ptOrg = cs.ptOrg();	
	_Pt0 = ptOrg;


	assignToElementGroup(el, TRUE,0, 'E');	
	
	// collect points
	Point3d pt1[0], pt2[0];
	Vector3d vx[0];
	for (int i = 0; i < _Entity.length();i++)
	{
		Point3d pt[] = _Entity[i].gripPoints();
		if (pt.length() == 2 && _Entity[i].typeDxfName() == "HSBEELEMENTSAW")
		{
			vx.append(pt[1]-pt[0]);
			vx[vx.length()-1].normalize();
			pt1.append(pt[0]);
			pt2.append(pt[1]);
		}
	}
		
		
// find intersections
	for (int i = 0; i < pt1.length();i++)
	{
		for (int j = 0; j < pt2.length();j++)
			if (i!=j && Vector3d(pt1[i]-pt2[j]).length() < dLength)
			{
				pt1[i].transformBy(-vx[i] * dLength);
				pt2[j].transformBy(vx[j] * dLength);	
				break;
			}
	}

// send saw line
	// declare tsl props
	TslInst tsl;
	Vector3d vecUcsX = el.vecX();
	Vector3d vecUcsY = el.vecY();
	Entity lstEnts[1];
	Beam lstBeams[0];
	Point3d lstPoints[0];
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];	
	
	lstEnts[0] = el;
	
	lstPropInt.append(nZoneIndex);
	lstPropInt.append(nToolingIndex);

	lstPropDouble.append(dDepth);
	lstPropDouble.append(dAngle);

	lstPropString.append(T("Left"));
	lstPropString.append(sTurn);
	lstPropString.append(T("No"));
						
	for (int i = 0; i < pt1.length();i++)
	{
		lstPoints.setLength(0);
		lstPoints.append((pt1[i]+pt2[i])/2);
		lstPoints.append(pt1[i]);
		lstPoints.append(pt2[i]);
		
		tsl.dbCreate("hsbSägelinie", vecUcsX,vecUcsY,lstBeams, lstEnts,lstPoints,
			lstPropInt, lstPropDouble,lstPropString);	
			
		PLine pl(pt1[i],pt2[i])	;
		pl.vis(i);		
		pt1[i].vis(i);
		pt2[i].vis(i);		
	}
		
// erase source sawline	
	for (int i = 0; i < _Entity.length();i++)
	{
		Point3d pt[] = _Entity[i].gripPoints();
		if (pt.length() == 2 && _Entity[i].typeDxfName() == "HSBEELEMENTSAW")
		{
			_Entity[i].dbErase();
		}
	}	
// kill me	
	eraseInstance();		
	
	
	
	

#End
#BeginThumbnail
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
;`H`*`"@`H`*`"@`H`*`"@`H`*`"@`H`*`/_9
`

#End
