#Version 7
#BeginDescription
Auteur : H.D. van Aarsen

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
Unit(1,"mm");

String sHoek[] = {"Inwendig","Uitwendig"};
PropString BalkC	(0,"","Balk Code");
PropString Hoek	(1,sHoek,"Hoek Type",0);
PropInt Lengte		(2,70,"Verlenging by Uitwendige hoek");
PropInt Marble		(4,10,"Grootte van de marker");

setMarbleDiameter(Marble);

if (_bOnInsert){
  _Element.append(getElement("Selecteer Element"));
  showDialog();
  return;
}

if (_Element.length()==0){eraseInstance();return;}
if (BalkC == ""){eraseInstance();return;}

Element el = _Element[0];
Beam arBms[] = el.beam();

Vector3d VecElX = el.vecX();
Vector3d VecElY = el.vecY();
Vector3d VecElZ = el.vecZ();
if (Hoek == "Uitwendig"){
  _Pt0 = el.ptOrg();
}
else {
  _Pt0 = el.ptOrg() + (250 * VecElX);
}

Beam codeBeam[0];
Beam horBeam[0];
Beam verBeam[0];
Beam conBeam[0];
int proceed ;

for (int b=0; b<arBms.length(); b++) {
  proceed = 0;
  if (BalkC == arBms[b].beamCode()){ proceed = 1;}
  if (proceed == 1){
    codeBeam.append(arBms[b]);
//    arBms[b].setColor(50);
  }
}

verBeam = VecElX.filterBeamsPerpendicular(codeBeam);
horBeam = VecElY.filterBeamsPerpendicular(codeBeam);

//Connect Uitwendig
if (Hoek == "Uitwendig"){
  for (int v=0; v<verBeam.length(); v++) {
    if (verBeam[v].beamCode() == BalkC && verBeam[v].label() != "Verlengd"){
      Point3d BmCutBegin = verBeam[v].ptCen() + (((0.5 * verBeam[v].dL()) + Lengte ) * verBeam[v].vecX());
      Point3d BmCutEnd    = verBeam[v].ptCen() - (((0.5 * verBeam[v].dL()) + Lengte )  * verBeam[v].vecX());
      Cut cutBmBegin(BmCutBegin, verBeam[v].vecX());
      Cut cutBmEnd(BmCutEnd, (-1 * verBeam[v].vecX()));
      if (_bOnElementConstructed) {
        verBeam[v].setLabel("Verlengd");
        verBeam[v].setSubLabel(verBeam[v].dL());
        verBeam[v].setSubLabel2(2 * Lengte);
        verBeam[v].addTool(cutBmBegin,2);
        verBeam[v].addTool(cutBmEnd,2);
        verBeam[v].setColor(50);
      }
    }
  }
}

//Connect inwendig
if (Hoek == "Inwendig"){
  for (int h=0; h<horBeam.length(); h++) {
    if (horBeam[h].beamCode() == BalkC){
      conBeam= horBeam[h].filterBeamsTConnection(verBeam,100,1);
      if (conBeam.length()>0){
        for (int v=0; v<conBeam.length(); v++) {
//          conBeam[v].setColor(1);
          horBeam[h].setColor(50);
          horBeam[h].stretchDynamicTo(conBeam[v]); 
        }
      }
    }
  }
}

assignToElementGroup(el);

#End
#BeginThumbnail

#End
