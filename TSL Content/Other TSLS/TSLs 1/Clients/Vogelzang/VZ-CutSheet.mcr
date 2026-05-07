#Version 7
#BeginDescription




#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"mm");

if(_bOnInsert){
  _Element.append(getElement("Select an element"));

  _Pt0 = getPoint("Select an insertion point");
  return;
}

if(_Element.length() == 0)return;
Element el = _Element[0];
assignToElementGroup(el);

Cut ct(_Pt0, -el.vecY());

Sheet arSh[] = el.sheet();
for(int i=0;i<arSh.length();i++){
  Sheet sh = arSh[i];
  if( sh.myZoneIndex() != -1 ) continue;
  if( sh.label() == "KREUPELE STIJL-BINNENPLAAT" ) continue;
  //Sheet is in zone -1.
  sh.addTool(ct);
};




#End
#BeginThumbnail




#End
