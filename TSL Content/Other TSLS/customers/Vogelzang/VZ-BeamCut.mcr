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

PropDouble dx(0, U(100), T("Length beamcut"));
PropDouble dy(1, U(50), T("Width beamcut"));
PropDouble dz(2, U(25), T("Height beamcut"));

PropInt nx(0, 0, T("Flag X"));
PropInt ny(1, 0, T("Flag Y"));
PropInt nz(2, 0, T("Flag Z"));

Vector3d vx;
Vector3d vy;
Vector3d vz;

int vxSet = FALSE;
int vySet = FALSE;
int vzSet = FALSE;

if( _Map.hasVector3d("vx") ){
	vx = _Map.getVector3d("vx");
	vxSet = TRUE;
}
if( _Map.hasVector3d("vy") ){
	vy = _Map.getVector3d("vy");
	vySet = TRUE;
}
if( _Map.hasVector3d("vz") ){
	vz = _Map.getVector3d("vz");
	vzSet = TRUE;
}

if( !vxSet || !vySet || !vzSet )return;

BeamCut bCut(_Pt0, vx, vy, vz, dx, dy, dz, nx, ny, nz);

int nNrOfBCuts = bCut.addMeToGenBeamsIntersect(_Beam);


#End
#BeginThumbnail



#End
