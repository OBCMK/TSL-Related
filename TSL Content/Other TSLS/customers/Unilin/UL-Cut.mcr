#Version 7
#BeginDescription




#End
#Type O
#NumBeamsReq 1
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents

for(int i=0;i<_Beam.length();i++){
  Beam bm = _Beam[i];
  if(i==0){
    Cut cut(_Pt0,_Beam0.vecX());
    bm.addTool(cut,1);
  }
  else{
    Cut cut(_Pt0,-_Beam0.vecX());
    bm.addTool(cut,1);
  }
}
//set marble diamter
setMarbleDiameter(U(1));
#End
#BeginThumbnail

#End
