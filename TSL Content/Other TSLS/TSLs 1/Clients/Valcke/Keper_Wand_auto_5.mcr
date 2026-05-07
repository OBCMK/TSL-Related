#Version 8
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble diepte(1,5);

if (_bOnInsert){
	_Beam.append(getBeam());
	_Element.append(getElement());
	_Beam.append(_Element[0].beam());
	return;
}

if (!_Beam0.bIsValid()) eraseInstance();
if (_Element.length() == 0)  eraseInstance();

ElemZone zn = _Element[0].zone(0);
Plane planeCenter(zn.ptOrg()+zn.dH()*zn.vecZ()*0.5, zn.vecZ());
_Pt0 = Line(_Beam0.ptCen(), _Beam0.vecX()).intersect(planeCenter,0);


BeamCut mainBeamCut(_Beam0.ptCen(), _Beam0.vecX(),_Beam0.vecY(),_Beam0.vecZ(),
_Beam0.dL(), _Beam0.dW()-2*diepte, _Beam0.dH());
_Beam0.ptCen().vis(1);
_Pt0.vis(3);

BeamCut sideLeftBeamCut(_Pt0+(_Beam0.dW()-diepte)*_Beam0.vecY(), _Beam0.vecZ(),
_Beam0.vecX(), _Beam0.vecY(), 1000, _Beam1.dW()-2*diepte,_Beam0.dW());


BeamCut sideRightBeamCut(_Pt0-(_Beam0.dW()-diepte)*_Beam0.vecY(), _Beam0.vecZ(),
_Beam0.vecX(), _Beam0.vecY(), 1000, _Beam1.dW()-2*diepte,_Beam0.dW());

_Beam0.addTool(sideLeftBeamCut);
_Beam0.addTool(sideRightBeamCut);

	Body bd0 = _Beam0.envelopeBody();
	Beam arBeam[] = _Element[0].beam();
	//Beam arBeam[0]; arBeam = _Beam;
	int i;
	for (i=0; i< arBeam.length(); i++){
		Body bdi = arBeam[i].envelopeBody();
		if (bd0.hasIntersection(bdi)) arBeam[i].addTool(mainBeamCut) ;
	}






#End
#BeginThumbnail




#End
