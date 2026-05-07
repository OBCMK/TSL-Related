#Version 8
#BeginDescription
KR: 18dec07: initial version 1.0


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
U (1,"mm");

if( _bOnInsert ){
	
	_Entity.append(getSlab(T("|Select one slab|")));
		
	PrEntity ssE(T("\n|Select a set of walls to attach to the slab|"),Wall());
	if (ssE.go()) { 
		Entity ents[0]; ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			Wall wll = (Wall)ents[i]; // cast the entity to a element 
			_Entity.append(wll);
		}
	}
	
	reportMessage(T("\n|Number of walls attached:| "+(_Entity.length()-1)));
	
	return;
		
}//end bOnInsert

if( _Entity.length()==0 || !_Entity[0].bIsValid()) {
	reportMessage("\nSome entities missing in Tsl: "+scriptName()+". Tsl erased.");
	eraseInstance();
	return;
}
Slab slab = (Slab)_Entity[0];
if( !slab.bIsValid()) {
	reportMessage("\nTsl link is not refering to a slab. Tsl erased.");
	eraseInstance();
	return;
}

String strAddWall = T("|Attach wall to the slab link|");
addRecalcTrigger(_kContext, strAddWall );
if (_kExecuteKey==strAddWall ) {
	PrEntity ssE(T("\n|Select a set of walls to attach to the slab|"),Wall());
	int nCounter = 0;
	if (ssE.go()) { 
		Entity ents[0]; ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			Wall wll = (Wall)ents[i]; // cast the entity to a element 
			_Entity.append(wll);
			nCounter ++;
		}
	}
	
	reportMessage(T("\n|Number of walls attached:| "+nCounter));
}

String strRemoveWall = T("|Remove wall from the slab link|");
addRecalcTrigger(_kContext, strRemoveWall );
if (_kExecuteKey==strRemoveWall ) {
	PrEntity ssE(T("\n|Select a set of walls to remove from the link|"),Wall());
	int nCounter = 0;
	if (ssE.go()) { 
		Entity ents[0]; ents = ssE.set(); 
		for (int i=0; i<ents.length(); i++) {
			Wall wll = (Wall)ents[i]; // cast the entity to a element 
			int nInd = _Entity.find(wll);
			if (nInd>=0) {
				_Entity[nInd] = Entity(); // just set to null entity
				nCounter ++;
			}
		}
	}
	
	reportMessage(T("\n|Number of walls removed:| "+nCounter));
}

// Slab 
Body bdSlab = slab.realBody();
CoordSys coordSlab = slab.coordSys() ;
Vector3d vxSlab = coordSlab.vecX();
Vector3d vySlab = coordSlab.vecY();
Vector3d vzSlab = coordSlab.vecZ();
Point3d ptCenSlab= bdSlab.ptCen();
bdSlab.vis(1);

Vector3d vecN = vySlab;
vecN.vis(ptCenSlab);

_Pt0 = ptCenSlab;

Point3d arPtWall[0];
double dDistMax = U(10);
for (int e=1; e<_Entity.length(); e++) {
	Wall wll = (Wall)_Entity[e];
	if (!wll.bIsValid())
		continue;
	LineSeg seg(wll.ptStart(),wll.ptEnd());
	Point3d ptClose = seg.closestPointTo(_Pt0);
	ptClose -= vecN.dotProduct(ptClose-_Pt0)*vecN;
	double dDist = Vector3d(ptClose-_Pt0).length();
	if (dDist>dDistMax)
		dDistMax = dDist;
	arPtWall.append(ptClose);
}

PLine plCir;
double dRad = dDistMax/4;
plCir.createCircle(_Pt0,vecN,dRad);

Display dp(-1);
dp.draw(plCir);

for (int p=0; p<arPtWall.length(); p++) {
	Vector3d vec = arPtWall[p]-_Pt0;
	Vector3d vec1 = vec;
	vec1.normalize();
	
	LineSeg seg(_Pt0+dRad*vec1, _Pt0+vec);
	dp.draw(seg);
}



#End
#BeginThumbnail



#End
