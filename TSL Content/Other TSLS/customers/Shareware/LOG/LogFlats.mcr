#Version 7
#BeginDescription
Creates a flat face on a round HSB beam. Grips to move flat, or flat edges, or flat depth, or reference end. Context menu function to create a dummy beam as a reference for other tools.

V0.1 _ 2APRIL2008__Initial idea from ILBA conference, Whitefish MT
V0.8_4APRIL2008__Initial release_cc
V0.9_4APRIL2008__Made dynamic link to dummy beam
V1.0_5APRIL2008__Added angle changes to Dummy link.
#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
/*
<>--<>--<>--<>--<>--<>--<>--<>____ Craig Colomb _____<>--<>--<>--<>--<>--<>--<>--<>

-------Creates a flat face on a round HSB beam. 
Grips to move flat, or flat edges, or flat depth, or reference end.
Context menu function to create a dummy beam as a reference for other tools.

V0.1 _ 2APRIL2008__Initial idea from ILBA conference, Whitefish MT
V0.8_4APRIL2008__Initial release_cc
V0.9_4APRIL2008__Made dynamic link to dummy beam
V1.0_5APRIL2008__Added angle changes to Dummy link.

_Pt0 = Location of flat, projected to beam axis
_PtG[0] = Reference point on end of beam
_PtG[1] = Depth control
_PtG[2] = Side 1 control
_PtG[3] = Side 2 control

                                                       cc@hsb-cad.com
<>--<>--<>--<>--<>--<>--<>--<>_____  craigcad.us  _____<>--<>--<>--<>--<>--<>--<>--<>
*/
Unit(1, "inch" ) ;
Display dp(-1) ;
PropDouble pdEndDist( 0, U(24), T("End distance"));
PropDouble pdFarLength(1, U(6), T("Far Side Length"));
PropDouble pdNearLength(2, U(6), T("Near Side Length"));
PropDouble pdOffsetAxis(3, U(4), T("Offset from beam axis"));
PropDouble pdFaceAngle(4, 0, T("Angle to Flat")); pdFaceAngle.setFormat( _kAngle);
PropDouble pdNearAngle(5, 45, T("Angle Far Side")); pdNearAngle.setFormat( _kAngle);
PropDouble pdFarAngle(6, 45, T("Angle Near Side")); pdFarAngle.setFormat( _kAngle);
String stYN[] = { T("No"), T("Yes") } ;
PropString psCutOpposite(0,stYN, T("Cut opposite face"));



//#######################_Insertion Routine_#########################
if ( _bOnInsert ) {
	
	_Beam.append(getBeam(T("Select log")));
	_Pt0 = getPoint( T("Select point for location reference"));
	
	return;
}
//#######################_End Insertion Routine_#########################



//######################_Initialize Grip array, variables_############################
Beam bm = _Beam0 ;
Vector3d vX =_X0;
if ( _PtG.length() > 0 ) 
{
	if ( (_PtG[0]- _Pt0).dotProduct(vX) < 0 ) vX = -vX;
}

Vector3d vUp;
if ( abs(vX.dotProduct(_ZW)) > .99 ) vUp = bm.vecZ() ;
else vUp = bm.vecD( _ZW);
Vector3d vFlatRef = - vUp;
CoordSys csRotate;
csRotate.setToRotation( pdFaceAngle, vX, _Pt0) ;
vFlatRef.transformBy( csRotate );
vFlatRef.vis(_Pt0);
Line lnAxis ( _Pt0, vX ) ;
//_Set dEndDist from closest beam to initialize grips on insertion
if (! _Map.hasInt( "iGripsSet") ) 
{
	while (_PtG.length() < 4) _PtG.append( _Pt0) ;
	Point3d ptMinBm = bm.ptRef() + bm.dLMin()*bm.vecX();
	Point3d ptMaxBm = bm.ptRef() + bm.dLMax()*bm.vecX();	
	double dDistMin = (ptMinBm - _Pt0).length();
	double dDistMax  = (ptMaxBm - _Pt0).length();
	
	if (dDistMin < dDistMax) 
	{
		pdEndDist.set(dDistMin) ;
		_PtG[0] = ptMinBm;
	}
	else 
	{
		pdEndDist.set( dDistMax) ;
		_PtG[0] = ptMaxBm ;
	}
	_Map.setPoint3d("ptEndRef", _PtG[0]);
	
	//_Build remaining points in Grip array	
	_PtG[1] = _Pt0 + vFlatRef * pdOffsetAxis ;
	_PtG[2] = _PtG[1] - vX * pdFarLength;
	_PtG[3] = _PtG[1] + vX * pdNearLength;
	
	_Map.setInt( "iGripsSet", TRUE) ;
}

if ( (_PtG[0] - _Pt0).dotProduct( vX ) < 0 ) vX = -vX ;
Vector3d vY = vX.crossProduct( vFlatRef) ;
double dBmDiam; 
if ( bm.dH() > bm.dW() ) dBmDiam = bm.dH();
else dBmDiam = bm.dW();
double dBmRadius = dBmDiam/2;

//_Safety limit for angle settings
if ( pdNearAngle < 10 ) pdNearAngle.set( 10 ) ;
if ( pdFarAngle < 10 ) pdFarAngle.set( 10 ) ;
if ( pdNearAngle > 90 ) pdNearAngle.set( 90 ) ;
if ( pdFarAngle > 90 ) pdFarAngle.set( 90 ) ;

//######################_End initialize Grips_############################



//######################_Grip edit functions_############################
//  _Pt0 edited, need to reposition all but end reference
if ( _kNameLastChangedProp == "_Pt0" ) 
{
	_PtG[1] = _Pt0 + vFlatRef * pdOffsetAxis ;
	_PtG[2] = _PtG[1] - vX * pdFarLength;
	_PtG[3] = _PtG[1] + vX * pdNearLength;
	
	Point3d ptMinBm = bm.ptRef() + bm.dLMin()*bm.vecX();
	Point3d ptMaxBm = bm.ptRef() + bm.dLMax()*bm.vecX();	
	double dDistMin = (ptMinBm - _PtG[0]).length();
	double dDistMax  = (ptMaxBm - _PtG[0]).length();
	if( dDistMin < dDistMax) _PtG[0] = ptMinBm;
	else _PtG[0] = ptMaxBm ;
	_PtG[0] = _L0.closestPointTo( _PtG[0] ) ;
	
	double dNewDist = (_Pt0 - _PtG[0]).length();
	pdEndDist.set( dNewDist ) ;
}
	
//  _PtG[0] edited, revise direction vector vX, Angle property, no changes to tool geometry
if ( _kNameLastChangedProp == "_PtG0" ) 
{
	Point3d ptMinBm = bm.ptRef() + bm.dLMin()*bm.vecX();
	Point3d ptMaxBm = bm.ptRef() + bm.dLMax()*bm.vecX();	
	double dDistMin = (ptMinBm - _PtG[0]).length();
	double dDistMax  = (ptMaxBm - _PtG[0]).length();
	if( dDistMin < dDistMax) _PtG[0] = ptMinBm;
	else _PtG[0] = ptMaxBm ;
	_PtG[0] = _L0.closestPointTo( _PtG[0] ) ;
	
	double dNewDist = (_Pt0 - _PtG[0]).length();
	pdEndDist.set( dNewDist ) ;
	
	//_If location of reference point has changed flip properties 
	double dDistChanged = ( _PtG[0] - _Map.getPoint3d( "ptEndRef" ) ).length() ;
	if (dDistChanged > U(.1) ) 
	{
		CoordSys csFlip;
		csFlip.setToRotation( pdFaceAngle * 2, -vX, _Pt0);
		vFlatRef.transformBy( csFlip ) ;
		pdFaceAngle.set( 360 - pdFaceAngle) ;
		double dTemp = pdNearLength ;
		pdNearLength.set( pdFarLength ) ;
		pdFarLength.set( dTemp ) ;
		dTemp = pdNearAngle ;
		pdNearAngle.set( pdFarAngle ) ;
		pdFarAngle.set( dTemp ) ;
		Point3d ptTemp = _PtG[2] ;
		_PtG[2] = _PtG[3] ;
		_PtG[3] = ptTemp ;
		_PtG[1] = _Pt0 + vFlatRef * pdOffsetAxis ;
		_PtG[2] = _PtG[1] - vX * pdFarLength;
		_PtG[3] = _PtG[1] + vX * pdNearLength;
	}
}
	
//  _PtG[1] edited, project to align with other grips, update property depth of cut
if ( _kNameLastChangedProp == "_PtG1" ) 
{
	Line lnAxis (_Pt0, vFlatRef) ;
	_PtG[1] = lnAxis.closestPointTo( _PtG[1] ) ;
	pdOffsetAxis.set( (_Pt0 - _PtG[1]).length() ) ;
	
	Line lnGrips (_PtG[1], vX) ;
	_PtG[2] = lnGrips.closestPointTo( _PtG[2] ) ;
	_PtG[3] = lnGrips.closestPointTo( _PtG[3] ) ;
	
}

//  _PtG[2] edited, project to grip line, update length for this side
if ( _kNameLastChangedProp == "_PtG2" ) 
{
	Line lnGrips (_PtG[1], vX) ;
	_PtG[2] = lnGrips.closestPointTo( _PtG[2] ) ;
	pdFarLength.set( (_PtG[1] - _PtG[2]).length() ) ;
}

//  _PtG[3] edited, project to grip line, update length for this side
if ( _kNameLastChangedProp == "_PtG3" ) 
{
	Line lnGrips (_PtG[1], vX) ;
	_PtG[3] = lnGrips.closestPointTo( _PtG[3] ) ;
	pdNearLength.set( (_PtG[1] - _PtG[3]).length() ) ;
}
//######################_End Grip Edit functions_############################


//######################_OPM changed functions_###########################

if ( _kNameLastChangedProp == T("End distance") ) 
{
	_Pt0 = _PtG[0] + vX * pdEndDist ;
	_PtG[1] = _Pt0 + vFlatRef * pdOffsetAxis ;
	_PtG[2] = _PtG[1] - vX * pdFarLength;
	_PtG[3] = _PtG[1] + vX * pdNearLength;
}

if ( _kNameLastChangedProp == T("Far Side Length") ) 
{
	_PtG[2] = _PtG[1] - vX * pdFarLength;
}

if ( _kNameLastChangedProp == T("Near Side Length") ) 
{
	_PtG[3] = _PtG[1] + vX * pdNearLength;
}

if ( _kNameLastChangedProp == T("Angle to Flat") ) 
{
	//vFlatRef = - vUp;
	//csRotate.setToRotation( pdFaceAngle, vX, _Pt0) ;
	//vFlatRef.transformBy( csRotate );
	_PtG[1] = _Pt0 + vFlatRef * pdOffsetAxis ;
	_PtG[2] = _PtG[1] - vX * pdFarLength;
	_PtG[3] = _PtG[1] + vX * pdNearLength;
}

if ( _kNameLastChangedProp == T("Offset from beam axis") ) 
{
	_PtG[1] = _Pt0 + vFlatRef * pdOffsetAxis ;
	_PtG[2] = _PtG[1] - vX * pdFarLength;
	_PtG[3] = _PtG[1] + vX * pdNearLength;
}

//######################_End OPM  functions_###############################

//_Graphics for Script
vX.vis( _PtG[3]); vY.vis( _PtG[1]);
_PtG[3].vis(2);

PLine plHandle( _PtG[2], _PtG[3], _PtG[3] -vX + vY, _PtG[3] -vX -vY) ;
plHandle.addVertex( _PtG[3]);
plHandle.addVertex( _PtG[1] ) ;
plHandle.addVertex( _PtG[1] + vY * U(.5) ) ;
plHandle.addVertex( _PtG[1] - vY * U(.5) ) ;
dp.draw( plHandle ) ;

//######################_Declare and apply tooling_############################
Vector3d vCutX =  (_PtG[2] - _PtG[3]) ;
double dCutLength = vCutX.length() ;
vCutX.normalize();

BeamCut bcFlat( _PtG[3], vCutX, vY, vFlatRef, dCutLength, dBmDiam, dBmRadius,  1, 0, 1);
bm.addTool( bcFlat) ;

//_Do opposite face when requested
CoordSys csMirror;
csMirror.setToMirroring( Plane(_Pt0, vFlatRef)) ;
if ( psCutOpposite == "Yes" ) 
{
	bcFlat.transformBy( csMirror ) ;
	bm.addTool( bcFlat) ;
}
	

BeamCut bcSide1, bcSide2;

//___________________Do shoulder cuts when necessary
if( pdNearAngle != 90 ) 
{
	CoordSys csSide;
	csSide.setToRotation( 90 -pdNearAngle, vY, _PtG[2] ) ;
	Vector3d vSideAway = -vCutX ;
	Vector3d vSideAlong = vFlatRef;
	vSideAway.transformBy( csSide ) ;
	vSideAlong.transformBy( csSide );
	BeamCut bcSide ( _PtG[2], vSideAlong,  vY, vSideAway, dBmRadius, dBmDiam, dBmRadius, 1, 0, 1) ;
	bm.addTool ( bcSide ) ;
	
	if ( psCutOpposite == T("Yes") ) 
	{
		bcSide.transformBy( csMirror ) ;
		bm.addTool( bcSide) ;
	}
}

if( pdFarAngle != 90 ) 
{
	CoordSys csSide;
	csSide.setToRotation( 90 -pdFarAngle, -vY, _PtG[3] ) ;
	Vector3d vSideAway = vCutX ;
	Vector3d vSideAlong = vFlatRef;
	vSideAway.transformBy( csSide ) ;
	vSideAlong.transformBy( csSide );
	BeamCut bcSide ( _PtG[3], vSideAlong,  vY, vSideAway, dBmRadius, dBmDiam, dBmRadius, 1, 0, 1) ;
	bm.addTool ( bcSide ) ;
	
	if ( psCutOpposite == T("Yes") ) 
	{
		bcSide.transformBy( csMirror ) ;
		bm.addTool( bcSide) ;
	}
}


//######################_End tooling routines_############################

//___Save reference point history 
_Map.setPoint3d("ptEndRef", _PtG[0]);

//__Context menu functions to create reference dummy.
addRecalcTrigger( _kContext, T("Create reference dummy beam"));

if ( _kExecuteKey == T("Create reference dummy beam") )
{
	if (_Entity.length() > 1) 
	{
		reportMessage ( T("\nDummy beam already exists")) ;
		return;
	}
	
	Body bdBeam(_PtG[3], vCutX, vY, vFlatRef, dCutLength, dBmDiam, pdOffsetAxis*2,  1, 0, -1);
	Beam bmDummy;
	bmDummy.dbCreate(bdBeam);
	bmDummy.setBIsDummy(TRUE);
	_Beam.append( bmDummy ) ;
	reportMessage( T("\nDummy beam created") ) ;
}

//_Update Dummy beam when script parameters change
if (_Beam.length() > 1) 
{
	Beam bmDummy = _Beam1;
	CoordSys csBeam (_Pt0, vX, vY, vFlatRef);
	bmDummy.setCoordSys(csBeam);
	bmDummy.setD( vFlatRef, pdOffsetAxis * 2 ) ;
	Cut ct1 ( _PtG[2], -vX ) ;
	Cut ct2 ( _PtG[3], vX ) ;
	
	bmDummy.addTool( ct1, _kStretchOnToolChange) ;
	bmDummy.addTool( ct2, _kStretchOnToolChange ) ;
	
	
}
	
	


#End
#BeginThumbnail

#End
