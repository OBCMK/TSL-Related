#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
14.06.2010  -  version 1.0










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
/// <summary Lang=en>
/// Change the width and the length of a sheet base on the envelope sheet that fit the most. Convert it to a beam after that.
/// </summary>

/// <insert>
/// Select an element
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.00" date="14.06.2010"></version>

/// <history>
/// AS - 1.00 - 14.06.2010 - Pilot version
/// </history>

//Script uses mm
double dEps = U(.001,"mm");

int arNZone[] = {1,2,3,4,5,6,7,8,9,10};
PropInt nZn(0, arNZone, T("|Zone to convert|"));


if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	if( _kExecuteKey == "" )
		showDialog();
	
	PrEntity ssE(T("Select a set of elements"), Element());
	
	if( ssE.go() ){
		Element arSelectedElement[] = ssE.elementSet();

		String strScriptName = "HSB-SheetToBeam"; // name of the script
		Vector3d vecUcsX(1,0,0);
		Vector3d vecUcsY(0,1,0);
		Beam lstBeams[0];
		Element lstElements[1];
		
		Point3d lstPoints[0];
		int lstPropInt[0];
		double lstPropDouble[0];
		String lstPropString[0];
		Map mapTsl;
		mapTsl.setInt("MasterToSatellite", TRUE);
		setCatalogFromPropValues("MasterToSatellite");
			
		for( int e=0;e<arSelectedElement.length();e++ ){
			Element el = arSelectedElement[e];
		
			lstElements[0] = el;
				
			// remove previously inserted tsls
			TslInst arTsl[] = el.tslInst();
			for( int i=0;i<arTsl.length();i++ ){
				TslInst tsl = arTsl[i];
				if( tsl.scriptName() == strScriptName ){
					tsl.dbErase();
				}
			}
			
			TslInst tsl;
			tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
		}
	}
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}


if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];

int nZone = nZn;
if( nZone > 5 )
	nZone = 5 - nZone;

Sheet shAll[] = el.sheet(nZone);

for (int k=0; k<shAll.length(); k++){
	Sheet sh=shAll[k];
	Vector3d vx=sh.vecX();
	Vector3d vy=sh.vecY(); 
	Vector3d vz=sh.vecZ();
	
	String sMaterial = sh.material();
	
	Point3d ptCenter=sh.ptCen();
	
	PLine plShEnvelope=sh.plEnvelope();
	PLine plShOpenings[]=sh.plOpenings();
	Point3d ptVertex[]=plShEnvelope.vertexPoints(FALSE);
	double dArea=plShEnvelope.area();
	dArea=dArea/U(1)*U(1);
	
	Point3d ptVertexToSort[0];
	ptVertexToSort.append(ptVertex);
	
	//Store all the posible areas and vectors to define the new orientation of the sheet
	double dValidAreas[0];
	double dSegmentLength[0];
	Vector3d vxNew[0];
	
	//Loop of the vertex Points to analize each segment
	for (int i=0; i<ptVertex.length()-1; i++)
	{
		//Declare of the new X and Y Direction using a pair of Vertex Points
		Vector3d vxSeg=ptVertex[i+1]-ptVertex[i];
		vxSeg.normalize();
		Vector3d vySeg=vxSeg.crossProduct(vz);

		//Lines to Sort the Point in the New X and Y Direction
		Line lnX (ptCenter, vxSeg);
		Line lnY (ptCenter, vySeg);
		
		//Sort the vertext Point in the new X direction and fine the bigest distance
		ptVertexToSort=lnX.orderPoints(ptVertexToSort);
		double dDistA=abs(vxSeg.dotProduct(ptVertexToSort[0]-ptVertexToSort[ptVertexToSort.length()-1]));
		
		//Sort the vertext Point in the new Y direction and fine the bigest distance
		ptVertexToSort=lnY.orderPoints(ptVertexToSort);
		double dDistB=abs(vySeg.dotProduct(ptVertexToSort[0]-ptVertexToSort[ptVertexToSort.length()-1]));
		
		double dNewArea=dDistA*dDistB;
		
		dValidAreas.append(dNewArea-dArea);
		dSegmentLength.append(abs(vxSeg.dotProduct(ptVertex[i+1]-ptVertex[i])));
		vxNew.append(vxSeg);
	}

	//Sort the arrays by Segment Length
	for (int i=0; i<dSegmentLength.length()-1; i++)
		for (int j=i+1; j<dSegmentLength.length(); j++)
			if( dSegmentLength[i] < dSegmentLength[j])
			{
				dValidAreas.swap(i, j);
				dSegmentLength.swap(i, j);
				vxNew.swap(i, j);
			}
	//Sort the arrays by Smallest Area
	for (int i=0; i<dValidAreas.length()-1; i++)
		for (int j=i+1; j<dValidAreas.length(); j++)
			if( dValidAreas[i] > dValidAreas[j])
			{
				dValidAreas.swap(i, j);
				dSegmentLength.swap(i, j);
				vxNew.swap(i, j);
			}

	//Create the New Sheet with the coordinate system of the vector found before
	//Declare the CoordSys for the new sheet
	Vector3d vyNew=vxNew[0].crossProduct(vz);
	CoordSys csNew (ptCenter, vxNew[0], vyNew, vz);
	
	PlaneProfile ppSheet(csNew);
	ppSheet.joinRing (plShEnvelope, FALSE);
	for (int i=0; i<plShOpenings.length(); i++)
		ppSheet.joinRing (plShOpenings[i], TRUE);
	
	//Element el=sh.element();
	
	//Create temporary sheet
	Sheet shNew;
	shNew.dbCreate(ppSheet, sh.dH());
	Body bdShNew = shNew.realBody();
	
	//Create beam
	Beam bmNew;
	bmNew.dbCreate(bdShNew, vxNew[0], vyNew, vz);
	bmNew.setType(sh.type());
	bmNew.setLabel(sh.label());
	bmNew.setSubLabel(sh.subLabel());
	bmNew.setSubLabel2(sh.subLabel2());
	bmNew.setGrade(sh.grade());
	bmNew.setInformation(sh.information());
	bmNew.setMaterial(sMaterial);
	bmNew.setBeamCode(sMaterial+";"+sMaterial+";;");
	bmNew.setName(sMaterial);
	bmNew.setModule(sh.module());
	bmNew.setHsbId(sh.hsbId());
	bmNew.setColor(sh.color());

	bmNew.assignToLayer(sh.layerName());
	//shNew.assignToElementGroup(el, nZnIndex, TRUE, 'Z');
	
	//Remove sheets
	shNew.dbErase();
	sh.dbErase();
}

eraseInstance();






#End
#BeginThumbnail







#End
