#Version 8
#BeginDescription


#End
#Type X
#NumBeamsReq 2
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble diepte(1,5);
BeamCut mainBeamCut(_Beam0.ptCen(), _Beam0.vecX(),_Beam0.vecY(),_Beam0.vecZ(),
_Beam0.dL(), _Beam0.dW()-2*diepte, _Beam0.dH());
_Beam0.ptCen().vis(1);
_PtMin.vis(3);

BeamCut sideLeftBeamCut(_PtMin+(_Beam0.dW()-diepte)*_Beam0.vecY(), _Beam0.vecZ(),
_Beam0.vecX(), _Beam0.vecY(), 1000, _Beam1.dW()-2*diepte,_Beam0.dW());


BeamCut sideRightBeamCut(_PtMin-(_Beam0.dW()-diepte)*_Beam0.vecY(), _Beam0.vecZ(),
_Beam0.vecX(), _Beam0.vecY(), 1000, _Beam1.dW()-2*diepte,_Beam0.dW());

_Beam0.addTool(sideLeftBeamCut);
_Beam0.addTool(sideRightBeamCut);

for (int i = 1; i < _Beam.length(); i++){
	_Beam[i].addTool(mainBeamCut);
}




#End
#BeginThumbnail


#End
