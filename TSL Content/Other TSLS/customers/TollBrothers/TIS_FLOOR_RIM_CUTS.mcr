#Version 8
#BeginDescription


#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#FileState 0
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents

if(_bOnInsert){
	_Beam.append(getBeam("\nSelect a Beam"));
	return;
}

PropDouble dMaxRim(0,U(192),"Max Rim Length");

Beam bm=_Beam0;


if(bm.solidLength()>dMaxRim){
	
	int n=bm.solidLength()/dMaxRim;
	Point3d ptRef=bm.ptCen()-bm.solidLength()/2*_X0;
	Beam bmSplit=bm;
	
	for(int i=0;i<n;i++){
		ptRef.transformBy(dMaxRim*_X0);
		Beam bmNew=bmSplit.dbSplit(ptRef,ptRef);
		if(bmNew.dL()>bmSplit.dL())bmSplit=bmNew;
	}
}
	
eraseInstance();
return;

#End
#BeginThumbnail


#End
