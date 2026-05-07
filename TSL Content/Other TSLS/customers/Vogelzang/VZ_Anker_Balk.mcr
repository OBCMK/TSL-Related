#Version 7
#BeginDescription
Versie 1.0.2
geschikt gemaakt om haak of vorkankers in te voegen
Versie 1.01 (24-02-2004) as@hsb-cad.com
Eerste werkende versie.
versie 1.00 EZ  23-02-04
test voor invoegen van ankers





#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 0
#ImplInsert 1
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
Unit (1,"mm");
PropDouble dAfstand1(0,U(150),"startpunt");
PropDouble dAfstand2(1,U(150),"eindpunt");

if(_bOnInsert){
  _Beam.append(getBeam("Selecteer een balk."));
  _Pt0 = getPoint("Selecteer een punt");
  showDialog();

  Beam bm = _Beam[0];
  Point3d ptIns = bm.ptCen() - (0.5*bm.dL() - dAfstand1)*bm.vecX();
  if (bm.vecY().isParallelTo(_YW) ) { _HF0 = bm.dW(); } else { _HF0 = bm.dH(); }
  double dTussen = U(1000);
  int nAantal =  (bm.dL()-(dAfstand1 + dAfstand2))/dTussen;
  double dAantal =  (bm.dL()-(dAfstand1 + dAfstand2))/dTussen;
  if (dAantal - nAantal >= 0.5) nAantal++;									// bepalen van de afronding
  double dTussenMaat = (bm.dL()-(dAfstand1 + dAfstand2))/nAantal;		// uitzetten van de tussenmaat van het anker
  double dTotaal = (bm.dL()-(dAfstand1 + dAfstand2));					// totale afstand tussen de buitenste twee ankers

  String strScriptName;
  if (_HF0 < 120) { strScriptName = "VZ_Anker_Vork"; } else { strScriptName = "VZ_Anker_Haak"; }

  Vector3d vecUcsX = bm.vecX();
  Vector3d vecUcsY = bm.vecY();
  Beam lstBeams[0];
  Element lstElements[0];
  Point3d lstPoints[0];
  int lstPropInt[0];
  double lstPropDouble[0];
  String lstPropString[0];

  lstBeams.append(bm);
  
  Point3d ptInsert = ptIns;
  for(double i = 0; i<=dTotaal; i = i+dTussenMaat){
    lstPoints.setLength(0);
    lstPoints.append(_Pt0);
    ptInsert = ptIns + i*bm.vecX();
    lstPoints.append(ptInsert);
    
    TslInst tsl;
    tsl.dbCreate(strScriptName, vecUcsX, vecUcsY, lstBeams, lstElements, lstPoints, lstPropInt, lstPropDouble, lstPropString);
  }
  eraseInstance();
}

#End
#BeginThumbnail

#End
