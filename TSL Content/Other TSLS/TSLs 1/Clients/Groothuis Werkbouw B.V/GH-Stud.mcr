#Version 7
#BeginDescription
Deze tsl plaatst een extra stijl op de aangegeven positie

		--------------------------------------------------------------------------------
			Version: 	1.2
			Date: 	15.05.2009
			Author: 	as@hsb-cad.com
		--------------------------------------------------------------------------------


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 2
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates a stud and inserts the integrate stud tsl.
/// </summary>

/// <insert>
/// Select an element and an insertion point.
/// </insert>

/// <remark Lang=en>
/// Tsl will be erased when the job is done
/// </remark>

/// <version  value="1.01" date="14.04.2009"></version>

/// <history>
/// AS - 1.00 - 14.04.2009 - Pilot version
/// AS - 1.01 - 14.04.2009 - Remove stud when overlapping with existing beam
/// AS - 1.02 - 15.05.2009 - Add property for offset in vecZ direction
/// </history>

PropDouble dOffsetZ(0, U(0), T("|Offset|"));

PropString sBmCode(0, "A", T("|Beam code|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	_Pt0 = getPoint(T("|Select an insertion point|"));
	
	if (_kExecuteKey=="")
		showDialog();
	
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}
//Selected element
Element el = _Element[0];

//Coordinate system
CoordSys csEl = el.coordSys();
Point3d ptEl = csEl.ptOrg();
Vector3d vxEl = csEl.vecX();
Vector3d vyEl = csEl.vecY();
Vector3d vzEl = csEl.vecZ();

//Line through ptEl in vxEl direction
Line lnElX(ptEl - vzEl * dOffsetZ, vxEl);

//Project _Pt0 onto this line
_Pt0 = lnElX.closestPointTo(_Pt0);
//Offset insertion point 200 in elY direction
Point3d ptStud = _Pt0 + vyEl * U(200);

//Beams
Beam arBm[] = el.beam();

//Create a small stud
Beam bmStud;
double dBmW = el.dBeamHeight();
double dBmH = el.dBeamWidth();
if( _Map.hasDouble("Height") )
	dBmH = _Map.getDouble("Height");

bmStud.dbCreate(ptStud, vyEl, vxEl, vzEl, U(100), dBmW, dBmH, 1, 0, -1);
bmStud.assignToElementGroup(el, TRUE, 0, 'Z');
bmStud.setColor(32);
bmStud.setBeamCode(sBmCode);

//Find possible intersections
Point3d arPtIntersect[0];
Beam arBmIntersect[0];
for( int i=0;i<arBm.length();i++ ){
	Beam bm = arBm[i];
	
	//CoordSys
	CoordSys csBm = bm.coordSys();
	Point3d ptBm = csBm.ptOrg();
	Vector3d vxBm = csBm.vecX();
	Vector3d vyBm = csBm.vecY();
	Vector3d vzBm = csBm.vecZ();
	
	//Line bmX
	Line lnBmX(ptBm, vxBm);
	
	//Skip the vertical beams but first check if it has intersection with the new stud
	if( vxBm.isParallelTo(vyEl) ){
		Body bdBm = bm.realBody();
		Body bdStud = bmStud.realBody();
		
		int nSide = 1;
		if( vxEl.dotProduct(bdBm.ptCen() - bdStud.ptCen()) < 0 )
			nSide = -1;
		
		//Has it intersection..?
		if( bdBm.hasIntersection(bdStud) ){
			bdBm.intersectWith(bdStud);
			double dIntersection = bdBm.lengthInDirection(vxEl);
			if( abs(dIntersection - el.dBeamHeight()) < U(5) ){
				bmStud.dbErase();
			}
			else{
				bm.transformBy(vxEl * nSide * dIntersection);	
			}
		}
		
		//Move this beam
		
		
		//Go to the next beam
		continue;
	}
	
	//Extremes of this beam
	Point3d ptBmMin = bm.ptRef() + vxBm * bm.dLMin();
	Point3d ptBmMax = bm.ptRef() + vxBm * bm.dLMax();
	
	//Is ptStud between the extremes
	if( (vxEl.dotProduct(ptBmMin - ptStud) * vxEl.dotProduct(ptBmMax - ptStud)) > 0 )
		continue;
	
	//Intersection
	Point3d ptIntersect = lnBmX.intersect(Plane(ptStud, vxEl), 0);
	arPtIntersect.append(ptIntersect);
	arBmIntersect.append(bm);
}

//Order the points and beams
for(int s1=1;s1<arPtIntersect.length();s1++){
	int s11 = s1;
	for(int s2=s1-1;s2>=0;s2--){
		if( vyEl.dotProduct(arPtIntersect[s11] - arPtIntersect[s2]) < 0 ){
			arPtIntersect.swap(s2, s11);
			arBmIntersect.swap(s2, s11);
						
			s11=s2;
		}
	}
}

//Find the top and bottom beam
Beam bmTop;
Beam bmBottom;
for( int i=0;i<(arPtIntersect.length() - 1);i++ ){
	Point3d ptThis = arPtIntersect[i];
	Point3d ptNext = arPtIntersect[i+1];
	
	if( (vyEl.dotProduct(ptThis - ptStud) * vyEl.dotProduct(ptNext - ptStud)) < 0 ){
		bmBottom = arBmIntersect[i];
		bmTop = arBmIntersect[i+1];
		break;
	}
}

//Integrate in top and bottom plate
String strScriptName = "GH-IntegrateStuds-Cut"; // name of the script that is inserted by this tsl.
Vector3d vecUcsX(1,0,0);
Vector3d vecUcsY(0,1,0);
Beam lstBeams[0];
Element lstElements[0];
Point3d lstPoints[0];
int lstPropInt[0];
double lstPropDouble[0];
String lstPropString[0];
if( bmTop.bIsValid() ){
	bmStud.stretchDynamicTo(bmTop);
	
	//integrate extra stud
	//align vectors
	vecUcsX = vyEl;
	vecUcsY = vzEl.crossProduct(vecUcsX);
	//beams for T-Connection
	lstBeams.setLength(0);
	lstBeams.append(bmStud);
	lstBeams.append(bmTop);
	// create new instance
	TslInst tslCut;
	tslCut.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
}
if( bmBottom.bIsValid() ){
	bmStud.stretchDynamicTo(bmBottom);

	//integrate extra stud
	//align vectors
	vecUcsX = -vyEl;
	vecUcsY = vzEl.crossProduct(vecUcsX);
	//beams for T-Connection
	lstBeams.setLength(0);
	lstBeams.append(bmStud);
	lstBeams.append(bmBottom);
	// create new instance
	TslInst tslCut;
	tslCut.dbCreate( strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString ); 
}

//Erase instance
eraseInstance();






#End
#BeginThumbnail


#End
