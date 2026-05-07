#Version 7
#BeginDescription
Version: 1.0, Author: Roberto Hallo, rh@hsb-cad.com, 2007/Jun/26
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
//Units
U(1,"mm");

PropDouble dBW (0, U(100), T("Base Piece Width"));
PropDouble dBD (1, U(30), T("Base Piece Depth"));
PropDouble dBH (2, U(100), T("Base Piece Height for Bottom"));

PropDouble dMW (3, U(0), T("Mid Piece Width"));
PropDouble dMD (4, U(0), T("Mid Piece Depth"));
PropDouble dMH (5, U(0), T("Mid Piece Height for Bottom"));
PropDouble dMOff (6, U(0), T("Mid Piece Offset"));

PropDouble dDTW (7, U(40), T("Dove Tail Piece Width"));
PropDouble dDTD (8, U(20), T("Dove Tail Piece Depth"));
PropDouble dDTH (9, U(80), T("Dove Tail Piece Height for Bottom"));
PropDouble dDTOff (10, U(0), T("Dove Tail Piece Offset"));
PropInt nDTAngle (0, 0, T("Dove Tail Angle"));

// bOnInsert
	if(_bOnInsert)
	{
		_Element.append(getElement("\n"+T("Select the Female Wall")));
		_Element.append(getElement("\n"+T("Select the Male Wall")));
		

		if (_Element.length() == 2){
			if(_Element[0].coordSys().vecX().isParallelTo(_Element[1].coordSys().vecX())){
				reportMessage("\n" + T("Invalid Selection of Elements"));
				eraseInstance();
			}
		}
		else
		{
			reportMessage("\n" + T("Please select only two walls"));
			eraseInstance();			
			
		}

		showDialog();


	}
		
	ElementLog elAll [0];
	//elAll = _Element;

	if (_Element.length()==0) return;

	
	for(int i= 0; i <_Element.length(); i++)
		elAll.append((ElementLog) _Element[i]);
	
	
	if(elAll.length() <2) return;
		
	_Pt0 = elAll[0].ptOrg();
	
	//Coordinate Systems
	//Female vec
	Vector3d vxF = elAll[0].vecX();
	Vector3d vyF = elAll[0].vecY();
	Vector3d vzF = elAll[0].vecZ();
	//Male vec
	Vector3d vxM = elAll[1].vecX();
	Vector3d vyM = elAll[1].vecY();
	Vector3d vzM = elAll[1].vecZ();

	//Female Beams
	Beam arBmF [] = elAll[0].beam();
	//Male Beams
	Beam arBmM [] = elAll[1].beam();

	//Project Points
	PLine plFemale = elAll[0].plOutlineWall();
	
	PLine plMale = elAll[1].plOutlineWall();
		
	Point3d ptPlVertexMale [] = plMale.vertexPoints(TRUE);
	LineSeg ln (plMale.ptStart(), plMale.ptMid());
	Point3d ptMaleCen = ln.ptMid();
	ptMaleCen.vis();
	
	double dDistFtoM = abs(vyF.dotProduct(elAll[0].ptOrg() - ptPlVertexMale [0]));
	plFemale.transformBy(vyF*U(dDistFtoM));
	
	Point3d ptCom [0];

	for(int i = 0; i < ptPlVertexMale.length(); i++)
		{
		
			if(plFemale.isOn(ptPlVertexMale[i])) 
			{
				ptCom.append(ptPlVertexMale[i]);
				//ptPlVertexMale[i].vis(1);
			}
		}
	
	if(ptCom.length() <1)
	{
		reportMessage("\n"+T("The Walls are not joined"));
		eraseInstance();
		return;
	}
	
	_Pt0 =ptCom [0];
	
	//Body to intersect
	Body bdInter (ptCom[0], vxM, vyM, vzM, U(200), U(3000),U(200), 0,1,0);
	//bdInter.vis();

	//Intersect Beams
	Beam arBmFemale [] = bdInter.filterGenBeamsIntersect(arBmF);
	Beam arBmMale [] = bdInter.filterGenBeamsIntersect(arBmM);
	
	//Sort Beams in vy
	arBmFemale = vyF.filterBeamsPerpendicularSort(arBmFemale);
	arBmMale = vyM.filterBeamsPerpendicularSort(arBmMale);
	
	//Remove similar beams
	for(int i =0; i<arBmMale.length()-1; i++)
	{
		if(arBmMale [i] == arBmMale [i+1]) 
		{
			arBmMale.removeAt(i+1);
			i--;
		}
	}
	
	for(int i =0; i<arBmFemale.length()-1; i++)
	{
		if(arBmFemale [i] == arBmFemale [i+1]) 
		{
			arBmFemale.removeAt(i+1);
			i--;
		}
	}

	//Remove tiny beams
	for(int i =0; i<arBmFemale.length(); i++)
	{
		if(arBmFemale[i].dD(vyF)<U(15))
		{
			arBmFemale.removeAt(i);
			i--;
		}
	}
	
	for(int i =0; i<arBmMale.length(); i++)
	{
		if(arBmMale [i].dD(vyF)<U(15))
		{
			arBmMale.removeAt(i);
			i--;
		}
	}

	
	
	LineSeg lnToMid (ptCom[0], ptCom[1]);
	
	//Vector point to Connection
	Vector3d vecToCon (lnToMid.ptMid() - ptMaleCen);
	vecToCon.normalize();
	vecToCon.vis(ptMaleCen,3);
	
	Vector3d vecToConX = vyM.crossProduct(vecToCon);
	vecToConX.normalize();
	vecToConX.vis(ptMaleCen,3);
	
	vyM.vis(ptMaleCen,3);
	//double dBaseM = arBmMale [0].dD(vyF);
	
	double dBase, dMid, dDove;
	Point3d ptToDoveM  = lnToMid.ptMid() + vyM*(arBmFemale[0].dD(vyF)); 
	ptToDoveM.vis(2);
	for(int i =0; i<arBmMale.length(); i++)
	{	
		if(i>0)
		{
			ptToDoveM = ptToDoveM+vyM*(arBmMale[i].dD(vyM));
			dBase = U(500);
			dMid = U(500);
			dDove = U(500);
				
		}
		else if(i==0)
		{
			dBase = dBH;
			dMid = dMH;
			dDove = dDTH;

		}
		
			Cut ct (ptToDoveM +vecToCon*(dDTD+ dMD+ dBD),vecToCon);
			arBmMale [i].addTool(ct,2);
		
			//Male
			HousedDove hdMale (ptToDoveM, vecToConX, vyM, vecToCon, dBW, dBase ,dBD , dMW, dMid , dMD, dMOff, dDTW, dDove , dDTD, dDTOff, nDTAngle, _kMaleEnd);
			arBmMale [i].addTool(hdMale);
	}
	
	//Female
	Point3d ptToDoveF  = lnToMid.ptMid() + vyM*(arBmFemale[0].dD(vyF)); 
	ptToDoveF.vis(2);
	for(int i =0; i<arBmFemale.length(); i++)
	{	
		if(i>0)
		{
			ptToDoveF = ptToDoveF+vyF*(arBmFemale[i].dD(vyF));
			ptToDoveF.vis();
			dBase = U(500);
			dMid = U(500);
			dDove = U(500);
			
		}
		else if(i==0)
		{
			
			dBase = dBH;
			dMid = dMH;
			dDove = dDTH;

		}
							
			//Female
			HousedDove hdFemale (ptToDoveF, vecToConX, vyM, vecToCon, dBW, dBase ,dBD , dMW, dMid , dMD, dMOff, dDTW, dDove , dDTD, dDTOff, nDTAngle, _kFemaleSide);
			arBmFemale [i].addTool(hdFemale);
	}

	
Display dp(-1);
PLine plDisp (vyF);
plDisp.addVertex( lnToMid.ptMid());
plDisp.addVertex( lnToMid.ptMid() + vecToCon*U(40));
plDisp.addVertex( lnToMid.ptMid() + vecToConX*U(50));
plDisp.addVertex( lnToMid.ptMid() - vecToConX*U(50));
plDisp.addVertex( lnToMid.ptMid() + vecToCon*U(40));

dp.draw(plDisp);



#End
#BeginThumbnail

#End
