#Version 8
#BeginDescription
Last modified by: Anno Sportel (as@hsb-cad.com)
26.08.2009  -  version 1.5









#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// Change the width and the length of a sheet base on the envelope sheet that fit the most. Convert it to a beam after that.
/// </summary>

/// <insert>
/// Select an element
/// </insert>

/// <remark Lang=en>
/// Only particular materials are converted
/// </remark>

/// <version  value="1.05" date="26.08.2009"></version>

/// <history>
/// AJ - 1.00 - 21.01.2009 - Pilot version
/// AJ - 1.01 - 19.02.2009 - Add Filter by Zone
/// AS - 1.02 - 23.02.2009 - Remove filter and assign to same layer as original sheet
/// AS - 1.03 - 25.08.2009 - Convert to beam
/// AS - 1.04 - 26.08.2009 - Select elements instead of sheets. Add a filter on material
/// AS - 1.05 - 26.08.2009 - Set material as beamcode; used for filtering on randek
/// </history>

//Script uses mm
double dEps = U(.001,"mm");

//Insert
if( _bOnInsert ){
	//Erase after 1 cycle
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	_Element.append(getElement(T("|Select an element|")));
	
	return;
}//End bOnInsert

if (_Element.length()==0) return;

Element el = _Element[0];

Sheet shAll[] = el.sheet();

String arSMaterialToConvert[] = {
	"Sp.lat",
	"Spl.lat"
};

for (int k=0; k<shAll.length(); k++){
	Sheet sh=shAll[k];
	Vector3d vx=sh.vecX();
	Vector3d vy=sh.vecY(); 
	Vector3d vz=sh.vecZ();
	
	String sMaterial = sh.material();
	if( arSMaterialToConvert.find(sMaterial) == -1 )
		continue;
	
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
