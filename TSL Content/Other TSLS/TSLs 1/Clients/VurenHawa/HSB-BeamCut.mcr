#Version 7
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Display dp(-1);

Point3d ptBmCut;
Vector3d vx;
Vector3d vy;
Vector3d vz;
double dDX;
double dDY;
double dDZ;
int nFlagX;
int nFlagY;
int nFlagZ;

if( _Map.hasPoint3d(0) ){
	ptBmCut = _Map.getPoint3d(0);
}
else{
	reportWarning("\nPoint not found!");
}

if( _Map.hasVector3d(1) ){
	vx = _Map.getVector3d(1);
}
else{
	reportWarning("\nVector-X not found");
}
if( _Map.hasVector3d(2) ){
	vy = _Map.getVector3d(2);
}
else{
	reportWarning("\nVector-Y not found");
}
if( _Map.hasVector3d(3) ){
	vz = _Map.getVector3d(3);
}
else{
	reportWarning("\nVector-Z not found");
}

if( _Map.hasDouble(4) ){
	dDX = _Map.getDouble(4);
}
else{
	reportWarning("\ndDX not found");
}
if( _Map.hasDouble(5) ){
	dDY = _Map.getDouble(5);
}
else{
	reportWarning("\ndDY not found");
}
if( _Map.hasDouble(6) ){
	dDZ = _Map.getDouble(6);
}
else{
	reportWarning("\ndDZ not found");
}

if( _Map.hasInt(7) ){
	nFlagX = _Map.getInt(7);
}
else{
	reportWarning("\nFlagX not found");
}
if( _Map.hasInt(8) ){
	nFlagY = _Map.getInt(8);
}
else{
	reportWarning("\nFlagY not found");
}
if( _Map.hasInt(9) ){
	nFlagZ = _Map.getInt(9);
}
else{
	reportWarning("\nFlagZ not found");
}
_Pt0 = ptBmCut;
BeamCut bmCut(ptBmCut,vx,vy,vz,dDX,dDY,dDZ,nFlagX,nFlagY,nFlagZ);

Body bdBmCut = bmCut.cuttingBody();

GenBeam arGBm[0];
arGBm.append(_GenBeam);

int nNrOfBmCutsPlaced = 0;
GenBeam arGBmToBmCut[0];
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	if( gBm.myZoneIndex() == 4 ){
		if( bdBmCut.hasIntersection(gBm.realBody()) ){
			BeamCut bmCutZn04(ptBmCut,vx,vy,vz,2*dDX,dDY,dDZ,nFlagX,nFlagY,nFlagZ);
			gBm.addTool(bmCutZn04);
			nNrOfBmCutsPlaced++;
		}
	}
	else if( gBm.myZoneIndex() == 5 ){
		if( bdBmCut.hasIntersection(gBm.realBody()) ){
			BeamCut bmCutZn05(ptBmCut,vx,vy,vz,dDX,2*dDY,dDZ,nFlagX,nFlagY,nFlagZ);
			gBm.addTool(bmCutZn05);
			nNrOfBmCutsPlaced++;
		}
	}
	else{
		arGBmToBmCut.append(gBm);
	}
}

nNrOfBmCutsPlaced += bmCut.addMeToGenBeamsIntersect(arGBmToBmCut);

if( nNrOfBmCutsPlaced == 0 ){
	eraseInstance();
	return;
}


#End
#BeginThumbnail


#End
