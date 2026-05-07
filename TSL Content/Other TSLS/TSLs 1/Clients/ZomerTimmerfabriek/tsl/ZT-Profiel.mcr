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
PropDouble dA(0,U(20),T("Distance A"));
PropDouble dB(1,U(30),T("Distance B"));
PropDouble dC(2,U(60),T("Distance C"));


Unit (1,"mm");

if(_bOnInsert){
  // the constructor of PrEntity requires a type of entity. Here we use Beam()
  PrEntity ssE("\n"+T("Select a set of beams, at least two"),Beam());

  // let the prompt class do its job, keep requesting, until escpae
  // minimal selection is two beams
  while (ssE.go() && (ssE.set().length()>=2)) { 
    Entity ents[0]; // the PrEntity will return a list of entities, and not elements
    // copy the list of selected entities to a local array: for performance and readability
    ents = ssE.set(); 

    // turn the selected set into an array of beams
    for (int i=0; i<ents.length(); i++) {
        // The ents (but also the ssE.set() is an array of type Entity. A Beam is always an Entity, but an Entity is not necessarily a Beam.
        // So in order to append them to a list of beams, the entity needs to be turned into a beam. This is called casting. The entity,
        // if allowed, can be casted into a beam. To cast, you need to use the (type) operator.
        Beam bm = (Beam)ents[i]; // cast the entity to a beam    
        _Beam.append(bm);
      }
  }
  return;
}

if(_Beam.length()<2){
  reportNotice(T("You must select at least two beams!"));
  eraseInstance();
  return;
}

Beam arBm[0];
arBm.append(_Beam);

Point3d pt;
for(int i=0; i<arBm.length(); i++){
  pt = pt + arBm[i].ptCen();
}
pt = pt / arBm.length();
pt.vis();
_Pt0 = pt;

for(int i=0;i<arBm.length();i++){
  Vector3d vx = arBm[i].vecX();
  Vector3d vy = arBm[i].vecY();
  Vector3d vz = arBm[i].vecZ();
  
  if(vy.dotProduct(_Pt0 - arBm[i].ptCen())<0){
    vx = -vx;
    vy = -vy;
  }
  Point3d ptOrigin = arBm[i].ptCen() - vy * 0.5 * arBm[i].dW() - vz * 0.5 * arBm[i].dH();
  Point3d ptBCut = ptOrigin + vy * dA + vz * dB;
  BeamCut bCut(ptBCut, vx, vy, vz, 1.5 * arBm[i].dL(), 1.5 * dA, dC, 0, -1, 1);
  for(int j=0; j<arBm.length();j++){
    arBm[j].addTool(bCut);
  }  
}

#End
#BeginThumbnail

#End
