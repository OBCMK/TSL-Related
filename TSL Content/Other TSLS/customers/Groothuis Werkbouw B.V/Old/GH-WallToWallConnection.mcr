#Version 7
#BeginDescription



#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
double dEps(0.1,"mm");

int nToolIndex;

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
		
	PrEntity ssEl(T("Select a set of elements"), ElementWallSF());
	if( ssEl.go() ){
		_Element.append(ssEl.elementSet());
	}
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

ElementWallSF arElSFThis[0];
ElementWallSF arElSFConnected[0];
Point3d arPtIntersect[0];

for( int e=0;e<_Element.length();e++ ){
	Element el = _Element[e];
	ElementWallSF elSF = (ElementWallSF)el;
	if( !elSF.bIsValid() )continue;
	
	//CoordSys
	CoordSys csSF = elSF.coordSys();
	Vector3d vx = csSF.vecX();
	Vector3d vy = csSF.vecY();
	Vector3d vz = csSF.vecZ();
	_Pt0 = csSF .ptOrg();

	//Draw diagonal
	Display dp(-1);  	
	LineSeg lnSegSF = elSF.segmentMinMax(); // get diagonal of multi element  	
	dp.draw(lnSegSF);
	
	//Points to drill (ideal situation)
	Point3d ptStartSF = lnSegSF.ptStart();
	Point3d ptMidSF = lnSegSF.ptMid();
	Point3d ptEndSF = lnSegSF.ptEnd();
	
	//Outline this wall
	PLine plElSF = elSF.plOutlineWall();
	Point3d arPtPl[] = plElSF.vertexPoints(TRUE);

	Element arElConnected[] = elSF.getConnectedElements();
	for( int i=0;i<arElConnected.length();i++ ){
		Element elConnected = arElConnected[i];
		ElementWallSF elSFConnected = (ElementWallSF)elConnected;
		if( !elSFConnected.bIsValid() )continue;
		
		//CoordSys
		CoordSys csSFConnected = elSFConnected.coordSys();
		Vector3d vxConnected = csSFConnected.vecX();
		Vector3d vyConnected = csSFConnected.vecY();
		Vector3d vzConnected = csSFConnected.vecZ();
		
		//Intersection point
		Line lnElSFConnected(elSFConnected.ptOrg() - vzConnected * .5 * elSFConnected.zone(0).dH(), vxConnected);
		Point3d ptIntersect = lnElSFConnected.intersect(Plane(elSF.ptOrg(), vz),0);

		//Outline other wall
		PLine plElSFConnected = elSFConnected.plOutlineWall();
		Point3d arPtPlConnected[] = plElSFConnected.vertexPoints(TRUE);
		
		int nNrOfPointsOnOutlineThisWall = 0;
		for( int j=0;j<arPtPlConnected.length();j++ ){
			Point3d pt = arPtPlConnected[j];
			pt.vis();
			if( plElSF.isOn(pt) ){
				nNrOfPointsOnOutlineThisWall++;
			}
		}
		int nNrOfPointsOnOutlineOtherWall = 0;
		for( int j=0;j<arPtPl.length();j++ ){
			Point3d pt = arPtPl[j];
			pt.vis();
			if( plElSFConnected.isOn(pt) ){
				nNrOfPointsOnOutlineOtherWall++;
			}
		}

		//Check if it is a valid connection		
		int bIsValidConnection = TRUE;
		int nIndexThis = arElSFThis.find(elSF);
		int nIndexConnected = arElSFConnected.find(elSF);
		if( nIndexThis > -1 ){
			if( arElSFConnected[nIndexThis] == elSFConnected ){
				bIsValidConnection = FALSE;
			}
		}
		if( nIndexConnected > -1 ){
			if( arElSFThis[nIndexConnected] == elSF ){
				bIsValidConnection = FALSE;
			}
		}
		if( !bIsValidConnection ){
			continue;
		}
		else{
			arElSFThis.append(elSF);
			arElSFConnected.append(elSFConnected);
			arPtIntersect.append(ptIntersect);
		}
		
		//Find type of connection
		// A: T-Connection
		// B: In-Line-Connection
		// C: Angled-Connection
		// D: Corner-Connection
		if( vzConnected.isParallelTo(vz) ){ //In-Line-Connection

		}
		else if( nNrOfPointsOnOutlineThisWall == 2 ){
			if( nNrOfPointsOnOutlineOtherWall == 2 ){//Angled-Connection
				
			}
			else{//T-Connection or Corner-Connection
				if( nNrOfPointsOnOutlineOtherWall == 1 ){//Corner-Connection
					
				}
				else{//T-Connection
					
				}
			}
		}
	}
}





#End
#BeginThumbnail


#End
