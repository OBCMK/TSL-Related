#Version 8
#BeginDescription

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 1
#MinorVersion 5
#KeyWords 
#BeginContents
/// <history>
// #Versions
//1.5 25/01/2022 Changes to the materials assignment for these blocks for nailing to work correctly Author: Mick Kelly
//1.4 25/01/2022 Make sure blocking can be cutout Author: Robert Pol
//1.3 24/01/2022 Make sure it is executed on element construction Author: Robert Pol
//1.2 24/01/2022 Calculate bounds from center of element Author: Robert Pol
//1.1 10/01/2022 Make sure blocking is only added at a sheet joint Author: Robert Pol
//1.0 14/12/2021 First version based on wall blocking tsl Author: Robert Pol

/// </history>

U(1,"mm");	
double pointTolerance =U(.1);
double vectorTolerance = U(.01);
int nDoubleIndex, nStringIndex, nIntIndex;
String sDoubleClick= "TslDoubleClick";
int bDebug=_bOnDebug;
bDebug = (projectSpecial().makeUpper().find("DEBUGTSL",0)>-1?true:(projectSpecial().makeUpper().find(scriptName().makeUpper(),0)>-1?true:bDebug));	
String sDefault =T("|_Default|");
String sLastInserted =T("|_LastInserted|");	
String category = T("|General|");
String sNoYes[] = { T("|No|"), T("|Yes|")};
String executeKey = "ManualInsert";
String arOrientation[]={T("Flat"),T("Edge")};
String arAlignements[] = {T("|Bottom|"), T("|Center|"), T("|Top|") };
String sBmSubLabel2[]={"Standard","Shower Blocking", "Bath Blocking", "Towel Rail Blocking", "Toilet Roll Blocking", "Stair Flat Blocking", "Stair Sloped Blocking", "Handrail Blocking", "Roof Backing Blocking", "Strapping Blocking", "Drop Soffit Blocking","Seam Blocking", "Other"};


category = T("|Style|");

String sLumberItemKeys[0];
String sLumberItemNames[0];

// Calling dll to fill item lumber prop.
Map mapIn;
Map mapOut = _Map.getMap("mpInv");

_ThisInst.setSequenceNumber(999);

if(_bOnInsert || mapOut.length() ==0 || _bOnDebug)
{

	//Setting info
	String sCompanyPath = _kPathHsbCompany;
	mapIn.setString("CompanyPath", sCompanyPath);
	
	String sStickFramePath= _kPathHsbWallDetail;
	mapIn.setString("StickFramePath", sStickFramePath);
	
	String sInstallationPath			= 	_kPathHsbInstall;
	mapIn.setString("InstallationPath", sInstallationPath);
	
	String sAssemblyFolder			=	"\\Utilities\\hsbFramingDefaultsEditor";
	String sAssembly					=	"\\hsbFramingDefaults.Inventory.dll";
	String sAssemblyPath 			=	sInstallationPath+sAssemblyFolder+sAssembly;
	String sNameSpace				=	"hsbSoft.FramingDefaults.Inventory.Interfaces";
	String sClass						=	"InventoryAccessInTSL";
	String sClassName				=	sNameSpace+"."+sClass;
	String sFunction					=	"GetLumberItems";

	mapOut = callDotNetFunction2(sAssemblyPath, sClassName, sFunction, mapIn);
	_Map.setMap("mpInv", mapOut);
}

//Blocking choice list
String arName[0];
String arMat[0];
String arGrad[0];
double arDy[0];
double arDz[0];

// filling lumber items
for( int m=0; m<mapOut.length(); m++)
{
	String sKey= mapOut.keyAt(m);
	String sName= mapOut.getString(sKey+"\NAME");
	String sMaterial= mapOut.getString(sKey+"\HSB_MATERIAL");
	String sGrade= mapOut.getString(sKey+"\HSB_GRADE");
	double dWidth= mapOut.getDouble(sKey+"\WIDTH");
	double dHeight= mapOut.getDouble(sKey+"\HEIGHT");

	if( sKey!="" && sName!="")
	{
		sLumberItemKeys.append( sKey );
		sLumberItemNames.append("Blocking");
		arName.append(sName);
		arMat.append("DF No. 2");
		arGrad.append("");
		arDz.append(dWidth);
		arDy.append(dHeight);
	}
}

double dIconSize=U(100, .75);
double dBaseLnOff=0.25*dIconSize;
double dWallOffset=U(500, 4);

PropDouble minimumLength(nDoubleIndex++ ,U(100, 3),T("Minimum block length"));
minimumLength.setCategory(category);
PropDouble gap(nDoubleIndex++ ,U(5, 0),T("Gap between blocking"));
gap.setCategory(category);

//Start Properties
category = T("|Blocking|");
PropString name1(nStringIndex++,arName,T("Name"),0);
name1.setCategory(category);
PropString orientation1(nStringIndex++,arOrientation,T("On Flat or On Edge"),0);
orientation1.setCategory(category);
PropString alignement1(nStringIndex++,arAlignements,T("Alignment"),0);
alignement1.setCategory(category);
PropString subType1(nStringIndex++, sBmSubLabel2, T("Blocking SubType"));
subType1.setCategory(category);

// bOnInsert
if (_bOnInsert){
	
	if (insertCycleCount()>1) { eraseInstance(); return; }
		
	_Element.append(getElement( T("Select Wall")));
	showDialog();	
	_Map.setInt("ManualInserted", true);
}//END if (_bOnInsert)

//Security
if(_Element.length()!=1){
	reportMessage(T("\nMust have 1 element selected"));
	eraseInstance();
	return;
}

Element element = _Element[0];
CoordSys cs = element.coordSys();
Vector3d vecX = cs.vecX();
Vector3d vecY = cs.vecY();
Vector3d vecZ = cs.vecZ();
Point3d ptOrg = cs.ptOrg();
assignToElementGroup(element,false, 0,'E');// assign to element tool sublayer
_Pt0 = ptOrg;

TslInst arTslWall[]=element.tslInst();
Opening arOp[] = element.opening();

LineSeg elementMinMax = element.segmentMinMax();
Point3d elementMin = elementMinMax.ptStart();
Point3d elementMax = elementMinMax.ptEnd();
Point3d elementCenter = elementMinMax.ptMid();

Point3d frontPoint = ptOrg;
Point3d backPoint =ptOrg - vecZ * element.dBeamWidth();
Plane front(frontPoint, - vecZ);
//front.vis(1);
Plane back(backPoint, vecZ);
//back.vis(2);

Plane planeOnSide;
int isFront;

if(abs(vecZ.dotProduct(_Pt0-frontPoint)) < abs(vecZ.dotProduct(_Pt0-backPoint)))
{

	planeOnSide = front;
	vecZ *= -1;
	isFront = true;
}
else
{
	planeOnSide = back;
}

	
if(_bOnElementConstructed || _Map.getInt("ManualInserted"))
{
	//TODO See if it needs to be joined to another TSL	

	//Get the beams points of the wall per blocking
	Beam allBeams[]=element.beam();

	Point3d studPoints[0];
	for(int ab =0; ab<allBeams.length(); ab++)
	{
		Beam beam = allBeams[ab];
		if (beam.dD(vecZ) < element.dBeamWidth() - vectorTolerance) continue; //Expand the check, by using the elementWidth - vectorTolerance to check if the beam should be used as endpoint for the blocking.
		PlaneProfile beamProfile = beam.envelopeBody().extractContactFaceInPlane(planeOnSide, U(10, 0.1));
		beamProfile.shrink(- pointTolerance);
		if (abs(beam.vecX().dotProduct(vecY)) > 1 - vectorTolerance)
		{
			beamProfile.shrink(pointTolerance);
			studPoints.append(beamProfile.getGripVertexPoints());
		}
	}
	
	Point3d studPointsPtG0[0];
	Point3d studPointsPtG1[0];
	
	Vector3d insertLineVector = vecX;
	
	for (int index=0;index<studPoints.length();index++) 
	{ 
		Point3d studPoint = studPoints[index]; 
		studPoint.vis();
		if (insertLineVector.dotProduct(studPoint - elementCenter) < 0)
		{
			studPointsPtG0.append(studPoint);
//			studPoint.vis(1);
		}
		else if (insertLineVector.dotProduct(studPoint - elementCenter) > 0)
		{
			studPointsPtG1.append(studPoint);
//			studPoint.vis(2);			
		}		 
	}
	
 	studPointsPtG0 = Line(elementMin, - insertLineVector).orderPoints(studPointsPtG0);
	studPointsPtG1 = Line(elementMax, insertLineVector).orderPoints(studPointsPtG1);
	
	if (studPointsPtG0.length() < 1 || studPointsPtG1.length() < 1)
	{
		reportMessage("No studpoints found|");
		eraseInstance();
		return;
	}

	Plane planeLeft(studPointsPtG0[studPointsPtG0.length() -1], vecX);
	Plane planeRight(studPointsPtG1[studPointsPtG1.length() -1], vecX);		
	
	double startHeights[0];
	double endHeights[0];
	String names[0];
	String alignements[0];
	String orientations[0];
	String subTypes[0];
	Point3d allSheetVertexPoints[0];
	Sheet sheets[] = element.sheet(1);
	LineSeg sheetSegments[0];
	for (int s = 0; s < sheets.length(); s++)
	{
		Sheet sheet = sheets[s];
		PLine sheetEnvelope = sheet.plEnvelope();
		Point3d sheetEnvelopeVerteces[] = sheetEnvelope.vertexPoints(true);
		allSheetVertexPoints.append(sheetEnvelopeVerteces);
		sheetEnvelopeVerteces = sheetEnvelope.vertexPoints(false);
		for (int v = 0; v < sheetEnvelopeVerteces.length() -1; v++)
		{
			Point3d thisPoint = sheetEnvelopeVerteces[v];
			Point3d nextPoint = sheetEnvelopeVerteces[v + 1];
			Vector3d edgeVector(nextPoint - thisPoint);
			edgeVector.normalize();
			if (abs(vecX.dotProduct(edgeVector)) < 1 - vectorTolerance) continue; 
			
			sheetSegments.append(LineSeg(thisPoint, nextPoint));
		}
	}
	allSheetVertexPoints = Line(ptOrg, vecY).projectPoints(allSheetVertexPoints);
	allSheetVertexPoints = Line(ptOrg, vecY).orderPoints(allSheetVertexPoints);
	
	for (int sh=1;sh<allSheetVertexPoints.length() -1;sh++)
	{
		Point3d vertexPoint = allSheetVertexPoints[sh];
		Point3d nextVertexPoint = allSheetVertexPoints[sh + 1];
		
		if (vecY.dotProduct(nextVertexPoint - vertexPoint) < U(50, 1))
		{
			startHeights.append(vecY.dotProduct((nextVertexPoint + vertexPoint) / 2 - ptOrg));
			endHeights.append(vecY.dotProduct((nextVertexPoint + vertexPoint) / 2 - ptOrg));
			names.append(name1);
			alignements.append(alignement1);
			orientations.append(orientation1);
			subTypes.append(subType1);
			
			sh++;
			continue;
		}
	}
	
	for (int index=0;index<startHeights.length();index++) 
	{ 
		
		double startHeight = startHeights[index]; 
		double endHeight = endHeights[index]; 
		if (startHeight < pointTolerance && endHeight < pointTolerance) continue;
		String name = names[index];
		String orientation = orientations[index];
		String subType = subTypes[index];
		String alignement = alignements[index];
		
		double width = orientation == T("Edge") ? arDz[arName.find(name)] : arDy[arName.find(name)];
		double height = orientation == T("Edge") ? arDy[arName.find(name)] : arDz[arName.find(name)];
		String material = arMat[arName.find(name)];
		String grade = arGrad[arName.find(name)];		
		
		PlaneProfile noBlockingProfile(cs);
		noBlockingProfile.project(planeOnSide, vecZ, pointTolerance);
		double w = width;
		for(int ab =0; ab<allBeams.length(); ab++)
		{
			Beam beam = allBeams[ab];
			double t = beam.dD(vecZ);
			
			//Check if the stud is bigger than the blocking, if bigger ingnore the stud. And check if the stud is smaller than the element beam width.
			if (beam.dD(vecZ) > width + pointTolerance && beam.dD(vecZ) < element.dBeamWidth() - pointTolerance) continue;
			//Check if the blocking is bigger than the stud, if bigger ignore the stud. And check if the stud is smaller than the element beam width.
			if (width > beam.dD(vecZ) + pointTolerance && beam.dD(vecZ) < element.dBeamWidth() - pointTolerance) continue;
			PlaneProfile beamProfile = beam.envelopeBody().extractContactFaceInPlane(planeOnSide, U(10, 0.1));
			beamProfile.shrink(- pointTolerance);
			noBlockingProfile.unionWith(beamProfile);
		}
		
		for (int index=0;index<arOp.length();index++) 
		{
			Opening opening = arOp[index]; 
			PlaneProfile openingProfile(opening.plShape());
			openingProfile.shrink(- pointTolerance);
			noBlockingProfile.unionWith(openingProfile);
		}
		
		noBlockingProfile.shrink(pointTolerance);
//		noBlockingProfile.vis(1);
				
		String hsbId = "413";
		String beamCode = "TB;;;;;;;;;";
		int beamType = _kCantileverBlock;
		int color = 171;
		name = "Seam Blocking";

		
		Point3d startPoint = elementMin + vecY * vecY.dotProduct((ptOrg + vecY * startHeight) - elementMin) + vecZ * vecZ.dotProduct(ptOrg - elementMin);
//		startPoint.vis();
		Point3d endPoint = elementMax + vecY * vecY.dotProduct((ptOrg + vecY * endHeight) - elementMax) + vecZ * vecZ.dotProduct(ptOrg - elementMax);
//		endPoint.vis();
		Vector3d blockingLineVector(endPoint - startPoint);
		blockingLineVector.normalize();
		Vector3d blokingLineNormal = blockingLineVector.crossProduct(vecZ);
		Vector3d blockingNormal = blokingLineNormal.dotProduct(vecY) > 0 ? blokingLineNormal : - blokingLineNormal;
		
		double positiveFactorForAlignment = alignement == T("|Center|") ? 0.5 : alignement == T("|Bottom|") ? 1 : 0;
		double negativeFactorForAlignment = alignement == T("|Center|") ? 0.5 : alignement == T("|Bottom|") ? 0 : 1;
		
		Point3d topLeft = startPoint + blockingNormal * positiveFactorForAlignment * height;
		topLeft = topLeft.projectPoint(planeLeft, U(0, 0), blockingLineVector);
		Point3d topRight = endPoint + blockingNormal * positiveFactorForAlignment * height;
		topRight = topRight.projectPoint(planeRight, U(0, 0), blockingLineVector);
		Point3d bottomRight = endPoint - blockingNormal * negativeFactorForAlignment * height;
		bottomRight = bottomRight.projectPoint(planeRight, U(0, 0), blockingLineVector);
		Point3d bottomLeft = startPoint - blockingNormal * negativeFactorForAlignment * height;
		bottomLeft = bottomLeft.projectPoint(planeLeft, U(0, 0), blockingLineVector);
		
		PLine pline(vecZ);
		pline.addVertex(topLeft);
		pline.addVertex(topRight);
		pline.addVertex(bottomRight);
		pline.addVertex(bottomLeft);
		
		pline.close();
		
		PlaneProfile blockingProfile(pline);
//		blockingProfile.vis(2);
		
		blockingProfile.subtractProfile(noBlockingProfile);
//		blockingProfile.vis(3);
		PLine allRings[] = blockingProfile.allRings();
		
		for (int index2 = 0; index2 < allRings.length(); index2++)
		{
			PLine ring = allRings[index2];
			PlaneProfile singleBlockingProfile(ring);
			int amountOfIntersectingSheetEdges = 0;
			for (int ss = 0; ss < sheetSegments.length(); ss++)
			{
				LineSeg sheetSegment = sheetSegments[ss];
				if (singleBlockingProfile.splitSegments(sheetSegments, true).length() < 1) continue;
				amountOfIntersectingSheetEdges ++;
			}
			if (amountOfIntersectingSheetEdges < 2) continue; //not a sheet joint
			Body blockingBody(ring, vecZ * width);
			if (blockingBody.lengthInDirection(blokingLineNormal) < height - pointTolerance) continue;
			if (blockingBody.lengthInDirection(vecX) < minimumLength) continue;
			Point3d blockingBodyVertices[] = blockingBody.allVertices();
			blockingBodyVertices = Line(blockingBody.ptCen(), blockingLineVector).orderPoints(blockingBodyVertices);
			
			Point3d blockingEndPoint = blockingBodyVertices[blockingBodyVertices.length() - 1];
			Point3d blockingStartPoint = blockingBodyVertices[0];
			
			Vector3d blockingEndVectorForCut = blockingLineVector.dotProduct(vecX) > 0 ? vecX : - vecX;
			Vector3d blockingStartVectorForCut = blockingLineVector.dotProduct(vecX) > 0 ? - vecX : vecX;
			
			blockingEndPoint -= blockingEndVectorForCut * gap;
			blockingStartPoint -= blockingStartVectorForCut * gap;
			
			//			blockingEndPoint.vis();
			
			blockingBody.vis(2);
			//if (blockingBody.filterGenBeamsIntersect(allBeams).length() > 0) continue;
			
			Beam blocking;
			blocking.dbCreate(blockingBody, blockingLineVector, blokingLineNormal, vecZ, true);
			blocking.setMaterial(material);
			blocking.setName(name);
			blocking.setGrade(grade);
			blocking.setType(beamType);
			blocking.setSubLabel2(subType);
			blocking.setBeamCode(beamCode);
			blocking.assignToElementGroup(element, TRUE, 0, 'Z');
			blocking.setHsbId(hsbId);
			blocking.setColor(171);
			
			for (int b = 0; b < allBeams.length(); b++)
			{
				Beam beam = allBeams[b];
				Body beamBody = beam.envelopeBody();
				//				beamBody.vis(1);
				//				blockingBody.vis(2);
				if (beamBody.hasIntersection(blockingBody))
				{
					BeamCut beamCut(beam.ptCen(), beam.vecX(), beam.vecY(), beam.vecZ(), beam.solidLength() + pointTolerance, beam.solidWidth() + pointTolerance, beam.solidHeight() + pointTolerance);
					blocking.addToolStatic(beamCut);
					blocking.setLabel(T("|Machined|"));
				}
			}
			
			if (gap > 0)
			{
				Map map;
				map.setInt("nReduce", true);
				blocking.setSubMap("mpReduce", map);
			}
		}
	}
	
	eraseInstance();
	return;
}










#End
#BeginThumbnail






#End
#BeginMapX
<?xml version="1.0" encoding="utf-16"?>
<Hsb_Map>
  <lst nm="TslIDESettings">
    <lst nm="HOSTSETTINGS">
      <dbl nm="PREVIEWTEXTHEIGHT" ut="L" vl="0.03937008" />
    </lst>
    <lst nm="{E1BE2767-6E4B-4299-BBF2-FB3E14445A54}">
      <lst nm="BREAKPOINTS" />
    </lst>
  </lst>
  <lst nm="VersionHistory[]">
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Make sure blocking can be cutout" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="4" />
      <str nm="DATE" vl="1/25/2022 11:43:35 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Make sure it is executed on element construction" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="3" />
      <str nm="DATE" vl="1/24/2022 1:51:55 PM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Calculate bounds from center of element" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="2" />
      <str nm="DATE" vl="1/24/2022 10:03:06 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="Make sure blocking is only added at a sheet joint" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="1" />
      <str nm="DATE" vl="1/10/2022 9:54:14 AM" />
    </lst>
    <lst nm="VERSION">
      <str nm="COMMENT" vl="First version based on wall blocking tsl" />
      <int nm="MAJORVERSION" vl="1" />
      <int nm="MINORVERSION" vl="0" />
      <str nm="DATE" vl="12/14/2021 1:08:15 PM" />
    </lst>
  </lst>
  <unit ut="L" uv="inches" />
  <unit ut="A" uv="radian" />
</Hsb_Map>
#End