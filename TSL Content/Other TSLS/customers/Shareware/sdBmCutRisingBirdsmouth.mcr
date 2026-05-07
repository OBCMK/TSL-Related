#Version 7
#BeginDescription
shopdraw consumes AnalysedBeamCut::Birdsmouth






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
Unit(1,"mm");
double dEps = U(0.1);

String strActiveToolSubType = _kABCRisingBirdsmouth;

if (_bOnInsert) {
	
	_Beam.append(getBeam());
	_Pt0 = getPoint("Select point near tool");
	return;
}

if ( _ThisInst.handle() != "") { 
	reportMessage( "\n reading Map from beam");
	Beam bmToUse = _Beam0;
	
	AnalysedTool tools[] = bmToUse.analysedTools( 1);
	AnalysedBeamCut aBmCuts[] = AnalysedBeamCut().filterToolsOfToolType( tools, strActiveToolSubType);
	int nIndTool = AnalysedBeamCut().findClosest( aBmCuts, _Pt0);
	
	if ( nIndTool >= 0){
		Map mpTool = AnalysedTool().convertToMap( aBmCuts[nIndTool]);
		_Map.setMap( "Analysed Tool",  mpTool);
	}
	else{
		reportMessage( "\nNo Rising Birdsmouth found - erase instance");
		eraseInstance();
		return;
	}
}

AnalysedTool tools[] = AnalysedTool().convertFromSubMap( _Map, "Analysed Tool", 1);
AnalysedBeamCut aBmCuts[] = AnalysedBeamCut().filterToolsOfToolType( tools, strActiveToolSubType);
int nToolInd = AnalysedBeamCut().findClosest( aBmCuts, _Pt0);
if ( nToolInd < 0){
	reportMessage( "\nNo Rising Birdsmouth found - erase instance");
	eraseInstance();
	return;
}

AnalysedBeamCut abcToUse = aBmCuts[ nToolInd];

Quader qdrGBm = abcToUse.genBeamQuader();
Quader qdrBC = abcToUse.quader();
qdrGBm.vis(4); qdrBC.vis(5);

CoordSys csQdrBC = qdrBC.coordSys();
csQdrBC.vis( 8);

Vector3d vecQdrZ = qdrBC.vecZ();
Vector3d vecQdrX1 = qdrBC.vecX();
Vector3d vecQdrX2 = -qdrBC.vecX();

Vector3d vecFace1 = qdrGBm.vecX().crossProduct( vecQdrZ);
Vector3d vecFace2 = qdrGBm.vecX().crossProduct(- vecQdrZ);
	//vecFace2.vis(csQdrBC.ptOrg(), 5);

String strParentKey = String(abcToUse.ptOrg()); // the ptOrg is a unique key for the tool
reportMessage("\n"+scriptName() +": Tool is accepted: "+abcToUse.toolSubType() + " with key: "+strParentKey);

Plane paLeft =  qdrGBm.plFaceD( vecFace1);	// left face
Plane paRight = qdrGBm.plFaceD( vecFace2);	// right face
Plane paTop = qdrGBm.plFaceD( qdrGBm.vecZ());	// top face
Plane paBottom = qdrGBm.plFaceD( -qdrGBm.vecZ());	// bottom face

Line liQdr[0];

Point3d ptQdrBot = qdrBC.pointAt( 0, -1, 1);
liQdr.append( Line( ptQdrBot, vecQdrX1));
Point3d ptQdrTop = qdrBC.pointAt( 0, 1, -1);
liQdr.append( Line( ptQdrTop, vecQdrX1));
Point3d ptQdrMid = qdrBC.pointAt( 0, -1, -1);
liQdr.append( Line( ptQdrMid, vecQdrX1));

{
	// left face
	Point3d ptOfLeft[0];
	Line liLeft[0];
	liLeft.append( liQdr[0]); liLeft.append( liQdr[1]);
	
	for ( int n = 0; n < liQdr.length(); n++){
		Line liLoop = liQdr[n];
		if ( liLoop.hasIntersection( paLeft)){
			ptOfLeft.append( liLoop.intersect( paLeft, 0));
		}
	}
	for ( int i = 0; i < ptOfLeft.length(); i++){
		Point3d ptLoop = ptOfLeft[i];
		ptLoop.vis(3);
				// compose a dimrequest
		DimRequestPoint dr( strParentKey, ptLoop, qdrGBm.vecX(), qdrGBm.vecZ());
		dr.setStereotype("BeamCut");
		dr.addAllowedView(vecFace1, TRUE); 
		//dr.vis(nDebugColorCounter++); // visualize for debugging 
		addDimRequest(dr); // append to shop draw engine collector
	}
	// obholz generation
	Line liObholz[0];
	Point3d ptOnLeft = liQdr[2].intersect( paLeft, 0);
	liObholz.append( Line( ptOnLeft, qdrGBm.vecZ()));
	liObholz.append( Line( ptOnLeft, _ZW));
	
	Point3d ptOnTop[0];
	for ( int i = 0; i < liObholz.length(); i++){
		Line liLoop = liObholz[i];
		if ( liLoop.hasIntersection( paTop)){
			ptOnTop.append( liLoop.intersect( paTop, 0));
		}
	}
}


{

}

#End
#BeginThumbnail


#End
