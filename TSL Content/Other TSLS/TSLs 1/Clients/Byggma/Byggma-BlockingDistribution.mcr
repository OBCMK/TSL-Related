#Version 8
#BeginDescription
Last modified by: Anno Sportel (anno.sportel@itwindustry.nl)
18.11.2009  -  version 1.3


























#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 3
#KeyWords 
#BeginContents
/// <summary Lang=en>
/// This tsl creates blocking between 2 beams. The distribution of these blocking pieces is based on a distribution point, a direction and spacing.
/// </summary>

/// <insert>
/// 1. Select an distribution point
/// 2. Select beam 1
/// 3. Select beam 2
/// 4. Repeat step 2 and 3
/// 5. Right-click to exit the insert
/// </insert>

/// <remark Lang=en>
/// 
/// </remark>

/// <version  value="1.03" date="18.11.2009"></version>

/// <history>
/// 1.00 - 13.11.2009 - 	Pilot version
/// 1.01 - 16.11.2009 - 	Create blocking; eraseInstance
/// 1.02 - 17.11.2009 - 	Only break if 0 beams are intersecting
/// 1.03 - 18.11.2009 - 	Set beamtype to 'Cantilever block'
/// </hsitory>

//Script uses mm
double dEps = U(.1,"mm");

PropDouble dSpacing(0, U(600), T("|Spacing|"));

String arSDirection[] = {T("|Horizontal|"), T("|Vertical|")};
PropString sDirection(0, arSDirection, T("|Direction of distribution|"));

PropString sProfileName(1, ExtrProfile().getAllEntryNames(), T("|Extrusion profile name|"));

if (_bOnDbCreated) setPropValuesFromCatalog(_kExecuteKey);

if( _bOnInsert ){
	if( insertCycleCount() > 1 ){
		eraseInstance();
		return;
	}
	
	//Showdialog
	if (_kExecuteKey=="")
		showDialog();
	
	_Pt0 = getPoint(T("|Select the distribution point|"));

	String strScriptName = "Byggma-BlockingDistribution"; // name of the script
	Vector3d vecUcsX(1,0,0);
	Vector3d vecUcsY(0,1,0);
	Beam lstBeams[2];
	Element lstElements[0];
	
	Point3d lstPoints[] = {_Pt0};
	int lstPropInt[0];
	double lstPropDouble[0];
	String lstPropString[0];
	Map mapTsl;
	mapTsl.setInt("MasterToSatellite", TRUE);
	setCatalogFromPropValues("MasterToSatellite");
	
	while( true ){
		Beam bm1 = getBeam(T("|Select first beam|"));
		if( !bm1.bIsValid() )
			break;
		Beam bm2 = getBeam(T("|Select second beam|"));
		if( !bm2.bIsValid() )
			break;
	
		// insert tsl with those 2 beams
		lstBeams[0] = bm1;
		lstBeams[1] = bm2;
			
		TslInst tsl;
		tsl.dbCreate(strScriptName, vecUcsX,vecUcsY,lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString, _kModelSpace, mapTsl);
	}
	
	eraseInstance();
	return;
}

if( _Map.hasInt("MasterToSatellite") ){
	int bMasterToSatellite = _Map.getInt("MasterToSatellite");
	if( bMasterToSatellite ){
		int bPropertiesSet = _ThisInst.setPropValuesFromCatalog("MasterToSatellite");
		_Map.removeAt("MasterToSatellite", TRUE);
	}
}

// check selected beams
if( _Beam.length() < 2 ){
	eraseInstance();
	return;
}

// resolve properties
int nDirection = arSDirection.find(sDirection,0);

// get selected beams
Beam bm1 = _Beam[0];
Beam bm2 = _Beam[1];

// get the element
Element el = bm1.element();
if( !el.bIsValid() )
	el = bm2.element();
if( !el.bIsValid() ){
	reportMessage(TN("|No valid element found!|"));
	eraseInstance();
	return;
}

// vectors at time of insert
Vector3d vx = _XU;
Vector3d vy = _YU;
Vector3d vz = _ZU;

// find input for plane
Point3d ptPn = (bm1.ptCen() + bm2.ptCen())/2;
Vector3d vxBm1 = bm1.vecX();
if( vxBm1.dotProduct(vx+vy) < 0 )
	vxBm1 *= -1;
Vector3d vxBm2 = bm2.vecX();
if( vxBm2.dotProduct(vx+vy) < 0 )
	vxBm2 *= -1;
Vector3d vPn = vxBm1 + vxBm2;
vPn.normalize();
Vector3d vPnNormal = vz.crossProduct(vPn);
// create plane
Plane pn(ptPn, vPnNormal);
pn.vis();

// coordsys for distribution
Plane pnZ(ptPn, vz);
_Pt0 = pnZ.closestPointTo(_Pt0);
CoordSys csDistribution(_Pt0, vx, vy, vz);
if( nDirection == 1 ){
	CoordSys cs90;
	cs90.setToRotation(90, vz, _Pt0);
	csDistribution.transformBy(cs90);
}
csDistribution.vis();
// start close to center point
csDistribution.transformBy(csDistribution.vecX() * dSpacing * int(csDistribution.vecX().dotProduct(ptPn - _Pt0)/dSpacing));
Point3d ptDistribution = csDistribution.ptOrg();
Vector3d vxDistribution = csDistribution.vecX();
Vector3d vyDistribution = csDistribution.vecY();
Vector3d vzDistribution = csDistribution.vecZ();

// check alignment of beams
if( abs(vPn.dotProduct(vyDistribution)) > .9 ){
//	eraseInstance();
	return;
}

// find valid points
Point3d arPtBlock[0];

// line used to find blocking points
Line ln(ptDistribution, vyDistribution);

// vectors in opposite directions
int arNSide[] = {
	-1,
	1
};
if( vxDistribution.dotProduct(ptPn - ptDistribution) < 0 )
	arNSide.swap(0,1);

// check in both directions
for( int i=0;i<arNSide.length();i++ ){
	int nSide = arNSide[i];
	
	Line lnThis = ln;	
	if( i>0 )
		lnThis.transformBy(vxDistribution * nSide * dSpacing);
	
	while( true ){
		Point3d pt = lnThis.intersect(pn,0);
		
		Beam arBm[] = Beam().filterBeamsHalfLineIntersectSort(_Beam, pt, vyDistribution);
		arBm.append(Beam().filterBeamsHalfLineIntersectSort(_Beam, pt, -vyDistribution));
		// needs to find two beams
		if( arBm.length() < 1 ){
			break;
		}
		else if( arBm.length() > 1 ){
			// add point
			arPtBlock.append(pt); pt.vis();
		}
		
		// move to next position
		lnThis.transformBy(vxDistribution * nSide * dSpacing);
	}
}

// create blocking
double dBmL = U(10);
double dBmW = el.dBeamHeight();
double dBmH = el.dBeamWidth();
for( int i=0;i<arPtBlock.length();i++ ){
	Point3d pt = arPtBlock[i];
	
	Beam bm;
	bm.dbCreate(pt, vyDistribution, vxDistribution, vzDistribution, dBmL, dBmW, dBmH, 0, 0, 0);
	bm.setColor(32);
	bm.setType(_kCantileverBlock);
	bm.assignToElementGroup(el, TRUE, 0, 'Z');
	bm.setExtrProfile(sProfileName);
	bm.stretchStaticTo(bm1, _kStretchOnInsert);
	bm.stretchStaticTo(bm2, _kStretchOnInsert);
}

// job done
eraseInstance();

#End
#BeginThumbnail


#End
