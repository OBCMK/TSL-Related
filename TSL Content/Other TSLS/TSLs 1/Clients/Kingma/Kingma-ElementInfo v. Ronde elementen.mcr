#Version 7
#BeginDescription
Als het soortelijk gewicht van het materiaal van een balk of plaat niet gevonden kan worden in de lijst boven in de code van de tsl, zal de standaard waarde van de zone waar de balk of plaat toe behoort worden overgenomen. Deze staat standaard op 500 kg/m3.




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
double dEps = U(0.1);

String arSMaterial[0];									double arDSpecificMassMaterial[0];
arSMaterial.append("Vuren"); 							arDSpecificMassMaterial.append(500);// Kg/m3 
arSMaterial.append("Red Ceder"); 						arDSpecificMassMaterial.append(400);// Kg/m3 
arSMaterial.append("Lariks"); 							arDSpecificMassMaterial.append(550);// Kg/m3 
arSMaterial.append("Pavatex"); 						arDSpecificMassMaterial.append(170);// Kg/m3 
arSMaterial.append("OSB"); 								arDSpecificMassMaterial.append(630);// Kg/m3
arSMaterial.append("OSB 11"); 							arDSpecificMassMaterial.append(630);// Kg/m3 
arSMaterial.append("Multiplex"); 						arDSpecificMassMaterial.append(500);// Kg/m3 
arSMaterial.append("Fermacell"); 						arDSpecificMassMaterial.append(430);// Kg/m3 
arSMaterial.append("Gips"); 							arDSpecificMassMaterial.append(400);// Kg/m3 
arSMaterial.append("Lenotec"); 						arDSpecificMassMaterial.append(500);// Kg/m3 
arSMaterial.append("Latten"); 							arDSpecificMassMaterial.append(500);// Kg/m3
arSMaterial.append("Polytex");							arDSpecificMassMaterial.append(0);// Kg/m3
arSMaterial.append("Pe-Folie");						arDSpecificMassMaterial.append(0);// Kg/m3

double dMassOpening = 15; //kg/m2
double dSpecificMassInsulation = 50; //kg/m3

double dSpecificMassZone00 = 500; //kg/m3
double dSpecificMassZone01 = 500; //kg/m3
double dSpecificMassZone02 = 500; //kg/m3
double dSpecificMassZone03 = 500; //kg/m3
double dSpecificMassZone04 = 500; //kg/m3
double dSpecificMassZone05 = 500; //kg/m3
double dSpecificMassZone06 = 500; //kg/m3
double dSpecificMassZone07 = 500; //kg/m3
double dSpecificMassZone08 = 500; //kg/m3
double dSpecificMassZone09 = 500; //kg/m3
double dSpecificMassZone10 = 500; //kg/m3

String arSWallType[0];									String arSRC[0];
arSWallType.append("A");								arSRC.append("2.2");
arSWallType.append("B");								arSRC.append("1.6");
arSWallType.append("C");								arSRC.append("1.6");
arSWallType.append("D");								arSRC.append("3.4");
arSWallType.append("E");								arSRC.append("?.?");
arSWallType.append("F");								arSRC.append("?.?");
arSWallType.append("G");								arSRC.append("?.?");
arSWallType.append("H");								arSRC.append("?.?");
arSWallType.append("I");								arSRC.append("?.?");
arSWallType.append("J");								arSRC.append("?.?");
arSWallType.append("K");								arSRC.append("?.?");
arSWallType.append("L");								arSRC.append("?.?");
arSWallType.append("M");								arSRC.append("?.?");
arSWallType.append("N");								arSRC.append("?.?");
arSWallType.append("O");								arSRC.append("?.?");
arSWallType.append("P");								arSRC.append("?.?");
arSWallType.append("Q");								arSRC.append("?.?");
arSWallType.append("R");								arSRC.append("?.?");
arSWallType.append("S");								arSRC.append("?.?");
arSWallType.append("T");								arSRC.append("?.?");
arSWallType.append("U");								arSRC.append("?.?");
arSWallType.append("V");								arSRC.append("?.?");
arSWallType.append("W");								arSRC.append("?.?");
arSWallType.append("X");								arSRC.append("?.?");
arSWallType.append("Y");								arSRC.append("?.?");
arSWallType.append("Z");								arSRC.append("?.?");

Body arBody[0];											int arNZoneIndex[0];
arBody.append(Body());									arNZoneIndex.append(0);
arBody.append(Body());									arNZoneIndex.append(1);
arBody.append(Body());									arNZoneIndex.append(2);	
arBody.append(Body());									arNZoneIndex.append(3);
arBody.append(Body());									arNZoneIndex.append(4);
arBody.append(Body());									arNZoneIndex.append(5);
arBody.append(Body());									arNZoneIndex.append(-1);
arBody.append(Body());									arNZoneIndex.append(-2);
arBody.append(Body());									arNZoneIndex.append(-3);
arBody.append(Body());									arNZoneIndex.append(-4);
arBody.append(Body());									arNZoneIndex.append(-5);

double arDSpecificMassZn[0];
arDSpecificMassZn.append(dSpecificMassZone00);
arDSpecificMassZn.append(dSpecificMassZone01);
arDSpecificMassZn.append(dSpecificMassZone02);
arDSpecificMassZn.append(dSpecificMassZone03);
arDSpecificMassZn.append(dSpecificMassZone04);
arDSpecificMassZn.append(dSpecificMassZone05);
arDSpecificMassZn.append(dSpecificMassZone06);
arDSpecificMassZn.append(dSpecificMassZone07);
arDSpecificMassZn.append(dSpecificMassZone08);
arDSpecificMassZn.append(dSpecificMassZone09);
arDSpecificMassZn.append(dSpecificMassZone10);

PropString sDimStyle(0, _DimStyles, T("Dimension style"));

//Insert
if( _bOnInsert ){
	_Viewport.append(getViewport(T("Selecteer een viewport")));
	_Pt0 = getPoint(T("Selecteer de rechterbovenhoek voor de element informatie"));
	
	return;
}

if( _Viewport.length() == 0 ){eraseInstance(); return;}

Display dp(-1);
dp.dimStyle(sDimStyle);

Viewport vp = _Viewport[0];
Element elVp = vp.element();
if( !elVp.bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
CoordSys csEl = elVp.coordSys();

assignToElementGroup(elVp, TRUE, 0, 'I');

Group grpElement = elVp.elementGroup();
Group grpFloor(grpElement.namePart(0)+"\\"+grpElement.namePart(1));
Entity arEnt[] = grpFloor.collectEntities(TRUE, ElementWallSF(), _kModelSpace);
Element arEl[0];
for( int i=0;i<arEnt.length();i++ ){
	Element el = (Element)arEnt[i];
	if( el.bIsValid() ){
		arEl.append(el);
	}
}

double dWeight = 0;
double dArea = 0;
String sRC;
for( int e=0;e<arEl.length();e++ ){
	Element el = arEl[e];
	
	GenBeam arGBm[] = el.genBeam();
	
	double arDVolume[0];
	double arDSpecificMass[0];
	
	for( int i=0;i<arGBm.length();i++ ){
		GenBeam gBm = arGBm[i];
		int nThisIndex = arNZoneIndex.find(gBm.myZoneIndex());
		if( nThisIndex == -1 )return;
			
		Body bd(gBm.realBody());bd.vis(i);
		arDVolume.append(bd.volume());
		
		int nIndexMaterial = arSMaterial.find(gBm.material());
		if( nIndexMaterial != -1 ){
			arDSpecificMass.append(arDSpecificMassMaterial[nIndexMaterial]);
		}
		else{
			arDSpecificMass.append(arDSpecificMassZn[nThisIndex]);
		}
	}	
	
	//Calculate weigth of zones
	double arDWeight[0];
	for( int i=0;i<arDVolume.length();i++ ){
		if( arDVolume[i] == 0 )continue;
			
		arDVolume[i] = arDVolume[i]/1000000000;
		arDWeight.append(arDVolume[i] * arDSpecificMass[i]);
	}
	//Calculate weight of openings
	Opening arOp[] = el.opening();
	for( int i=0;i<arOp.length();i++ ){
		Opening op = arOp[i];
		double dWOpening = PlaneProfile(op.plShape()).area()/1000000 * dMassOpening;
			
		arDWeight.append(dWOpening);
	}
	//Calculate THE weight of the element
	for( int i=0;i<arDWeight.length();i++ ){
		dWeight += arDWeight[i];		
	}
	
	//Add weight of insulation
	
	//Thickness of the insulation
	//double dInsulationThick=U(100);
	double dInsulationThick=el.dBeamWidth();
	
	PlaneProfile plEnv = el.profNetto(0);
	//plEnv.transformBy(ms2ps);
	//plEnv.vis(3);
	
	Plane pl (csEl.ptOrg(), csEl.vecZ());
	
	Beam bmArr[]=el.beam();
	
	for(int i=0; i<bmArr.length(); i++)
	{
		Beam bm=bmArr[i];
		PlaneProfile ppBeam=bm.envelopeBody(TRUE, TRUE).shadowProfile(pl);
		plEnv.subtractProfile(ppBeam);
	}	

	double dInsuArea=plEnv.area();
	double dInsuVol=dInsuArea*dInsulationThick;
	
	dInsuVol=dInsuVol/1000000000;

	double dWeigthInsulation=dSpecificMassInsulation*dInsuVol;
	dWeight+=dWeigthInsulation;
	
	//Area
	dArea += el.profBrutto(0).area()/1000000;
	
	//RC
	sRC = arSRC[arSWallType.find(el.code())];
}
////////
String sArea;
sArea.formatUnit(dArea,2,1);
dp.draw("Oppervlakte element:", _Pt0, _XW, _YW, 1, -1);
dp.draw(sArea, _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, -1, -1);
dp.draw(" m2", _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, 1, -1);
String sWeight;
sWeight.formatUnit(dWeight,2,0);
dp.draw("Gewicht element:", _Pt0, _XW, _YW, 1, -4);
dp.draw(sWeight, _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, -1, -4);
dp.draw(" kg", _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, 1, -4);

dp.draw("RC-waarde element:", _Pt0, _XW, _YW, 1, -7);
dp.draw(sRC, _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, -1, -7);
dp.draw(" m2.K/W", _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, 1, -7);

//dp.draw(plEnv);


#End
#BeginThumbnail





#End
