#Version 8
#BeginDescription
Version 1.0   th@hsbCAD.de   26.04.2010
exports all selected entities in o a *.sat file
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#FileState 1
#MajorVersion 1
#MinorVersion 0
#KeyWords 
#BeginContents
if (_bOnInsert) {

   PrEntity ssE(T("\n|Select a set of entities|"),Entity());
   if (ssE.go()) { 
      Entity arEnt[] = ssE.set(); 
      Vector3d vec(1,1,1);
      String strDispRep = "";
      
      String strFile = _kPathDwg +"\\"+ scriptName(); // extension will be added automatically
      Entity().createRealBodySatFile(vec, strDispRep, arEnt, strFile);
   }
   eraseInstance();
   return;
}

#End
#BeginThumbnail

#End
