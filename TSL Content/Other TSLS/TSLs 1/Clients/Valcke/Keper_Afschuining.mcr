#Version 8
#BeginDescription


#End
#Type E
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 0
#FileState 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
PropDouble afschuining(1,60);

Cut mainCut(_Pt0,_X0);

for (int i = 0; i < _Beam.length(); i++){
	Point3d ptInsert;
	ptInsert = _Beam[i].ptCen();
	Line centerLine(ptInsert, _Beam[i].vecX());
	ptInsert = centerLine.closestPointTo(_Pt0);
	Cut firstCut(ptInsert-0.5*_Beam[i].dH()*_Beam[i].vecZ()-afschuining*_X0,_X0-_Beam[i].vecZ());
	_Beam[i].addTool(mainCut,1);
	_Beam[i].addTool(firstCut,0);
}




#End
#BeginThumbnail


#End
