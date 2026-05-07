#Version 7
#BeginDescription
Skanska-Beams to Floor-House Group
-----------------------------------------------------
This tsl assigns beams with beamcode MM to the floor group and beams with beamcode PM to the house level.

#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 1
#MajorVersion 1
#MinorVersion 1
#KeyWords 
#BeginContents
double dEps = U(0.01,"mm");

// filter beams with beamcode
PropString sBeamCodeFloor(0,"",T("Beams with beamcode to floorgroup (; - separated list)"));
String sBCFloor = sBeamCodeFloor + ";";
String arSBCFloor[0];
int nIndexBC = 0; 
int sIndexBC = 0;
while(sIndexBC < sBCFloor.length()-1){
  String sTokenBC = sBCFloor.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sBCFloor.find(sTokenBC,0);

  arSBCFloor.append(sTokenBC);
}

// filter beams with beamcode
PropString sBeamCodeHouse(1,"",T("Beams with beamcode to houselevel (; - separated list)"));
String sBCHouse = sBeamCodeHouse + ";";
String arSBCHouse[0];
nIndexBC = 0; 
sIndexBC = 0;
while(sIndexBC < sBCHouse.length()-1){
  String sTokenBC = sBCHouse.token(nIndexBC);
  nIndexBC++;
  if(sTokenBC.length()==0){
    sIndexBC++;
    continue;
  }
  sIndexBC = sBCHouse.find(sTokenBC,0);

  arSBCHouse.append(sTokenBC);
}

// filter GenBeams with label
PropString sLabelFloor(2,"MM",T("Beams/sheets with label/name to floorgroup (; - separated list)"));
String sLblFloor = sLabelFloor + ";";
String arSLabelFloor[0];
int nIndexLabel = 0; 
int sIndexLabel = 0;
while(sIndexLabel < sLblFloor.length()-1){
  String sTokenLabel = sLblFloor.token(nIndexLabel);
  nIndexLabel++;
  if(sTokenLabel.length()==0){
    sIndexLabel++;
    continue;
  }
  sIndexLabel = sLblFloor.find(sTokenLabel,0);

  arSLabelFloor.append(sTokenLabel);
}

// filter GenBeams with label
PropString sLabelHouse(3,"PM",T("Beams/sheets with label/name to houselevel (; - separated list)"));
String sLblHouse = sLabelHouse + ";";
String arSLabelHouse[0];
nIndexLabel = 0; 
sIndexLabel = 0;
while(sIndexLabel < sLblHouse.length()-1){
  String sTokenLabel = sLblHouse.token(nIndexLabel);
  nIndexLabel++;
  if(sTokenLabel.length()==0){
    sIndexLabel++;
    continue;
  }
  sIndexLabel = sLblHouse.find(sTokenLabel,0);

  arSLabelHouse.append(sTokenLabel);
}

//Insert
if( _bOnInsert ){
	if( insertCycleCount()>1 ){eraseInstance(); return;}
	
	PrEntity ssE(T("\nSelect a set of elements"),Element());
	
	if( ssE.go() ){
		_Element.append(ssE.elementSet());
	}
	
	showDialogOnce();
	return;
};

//Check if there is an element selected.
if( _Element.length() == 0 ){eraseInstance(); return; }

for( int e=0;e<_Element.length();e++ ){
	if( _Element[e].bIsKindOf(ERoofPlane()) )continue;
	//Assign selected element to el
	Element el = _Element[e];
	
	Group grpElement = el.elementGroup();
	Group grpFloor(grpElement.namePart(0)+"\\"+grpElement.namePart(1));
	Group grpHouse(grpElement.namePart(0));
	
	GenBeam arGBm[] = el.genBeam();
	
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		
		String sBmName = gBm.name();
		String sBmLabel = gBm.label();
		String sBmCode = "This is a sheet, not a beam";
		Beam bm = (Beam)gBm;
		if( bm.bIsValid() ){
			sBmCode = bm.name("beamCode").token(0);
		}
		if( arSLabelFloor.find(sBmName) != -1 || arSLabelFloor.find(sBmLabel) != -1 || arSBCFloor.find(sBmCode) != -1){
			grpFloor.addEntity(gBm,TRUE);
		}
		else if( arSLabelHouse.find(sBmName) != -1 || arSLabelHouse.find(sBmLabel) != -1 || arSBCHouse.find(sBmCode) != -1){
			grpHouse.addEntity(gBm,TRUE);
		}
	}
}
eraseInstance();

#End
#BeginThumbnail


#End
