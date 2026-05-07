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

if (_bOnInsert) {
  
  Element el = getElement();
  TslInst arTsl[] = el.tslInstAttached();

  for (int t=0; t<arTsl.length(); t++) {
    reportMessage("\n"+arTsl[t].scriptName());arTsl[t].dbErase();
  }

  eraseInstance();
  return;
}



#End
#BeginThumbnail



#End
