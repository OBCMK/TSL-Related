#Version 7
#BeginDescription
Deze tsl toont algemene informatie over het element

 - De oppervlakte wordt berekend op basis van de balklaag. Platen die buiten zone 0, de balklaag, uitsteken worden dus NIET meegenomen in de berekening.
 - Het gewicht wordt berekend op basis van de specifieke massa per zone. De waardes hiervoor kunnen in de tsl gewijzigd worden via de edit functie van de tsl in de dialog "tsl-manager".
 - DE RC waarde is vastgesteld per project. Voor elk wandtype kan de RC waarde ingevuld worden via de edit functie van de tsl in de dialog "tsl-manager".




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

String arSWallType[0];		String arSRC[0];
arSWallType.append("A");		arSRC.append("2.2");
arSWallType.append("B");		arSRC.append("1.6");
arSWallType.append("C");		arSRC.append("1.6");
arSWallType.append("D");		arSRC.append("3.4");
arSWallType.append("E");		arSRC.append("?.?");
arSWallType.append("F");		arSRC.append("?.?");
arSWallType.append("G");		arSRC.append("?.?");
arSWallType.append("H");		arSRC.append("?.?");
arSWallType.append("I");		arSRC.append("?.?");
arSWallType.append("J");		arSRC.append("?.?");
arSWallType.append("K");		arSRC.append("?.?");
arSWallType.append("L");		arSRC.append("?.?");
arSWallType.append("M");		arSRC.append("?.?");
arSWallType.append("N");		arSRC.append("?.?");
arSWallType.append("O");		arSRC.append("?.?");
arSWallType.append("P");		arSRC.append("?.?");
arSWallType.append("Q");		arSRC.append("?.?");
arSWallType.append("R");		arSRC.append("?.?");
arSWallType.append("S");		arSRC.append("?.?");
arSWallType.append("T");		arSRC.append("?.?");
arSWallType.append("U");		arSRC.append("?.?");
arSWallType.append("V");		arSRC.append("?.?");
arSWallType.append("W");		arSRC.append("?.?");
arSWallType.append("X");		arSRC.append("?.?");
arSWallType.append("Y");		arSRC.append("?.?");
arSWallType.append("Z");		arSRC.append("?.?");

double dMassOpening = 15; //kg/m2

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

Body arBody[0];				int arNZoneIndex[0];
arBody.append(Body());		arNZoneIndex.append(0);
arBody.append(Body());		arNZoneIndex.append(1);
arBody.append(Body());		arNZoneIndex.append(2);	
arBody.append(Body());		arNZoneIndex.append(3);
arBody.append(Body());		arNZoneIndex.append(4);
arBody.append(Body());		arNZoneIndex.append(5);
arBody.append(Body());		arNZoneIndex.append(-1);
arBody.append(Body());		arNZoneIndex.append(-2);
arBody.append(Body());		arNZoneIndex.append(-3);
arBody.append(Body());		arNZoneIndex.append(-4);
arBody.append(Body());		arNZoneIndex.append(-5);

double arDSpecificMass[0];							double arDVolume[0];
arDSpecificMass.append(dSpecificMassZone00);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone01);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone02);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone03);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone04);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone05);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone06);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone07);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone08);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone09);		arDVolume.append(0);
arDSpecificMass.append(dSpecificMassZone10);		arDVolume.append(0);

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
Element el = vp.element();
if( !el.bIsValid() )return;

CoordSys ms2ps = vp.coordSys();
CoordSys ps2ms = ms2ps; ps2ms.invert();
CoordSys csEl = el.coordSys();

assignToElementGroup(el, TRUE, 0, 'I');

GenBeam arGBm[] = el.genBeam();
	
double dWeight = 0;

for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	int nThisIndex = arNZoneIndex.find(gBm.myZoneIndex());
	if( nThisIndex == -1 )return;
		
	Body bd(gBm.realBody());bd.vis(i);
	arDVolume[nThisIndex] = arDVolume[nThisIndex] + bd.volume();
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

PlaneProfile plEnv = el.profBrutto(0);
plEnv.transformBy(ms2ps);
plEnv.vis(3);

String sArea;
sArea.formatUnit(el.profBrutto(0).area()/1000000,2,1);
dp.draw("Oppervlakte element:", _Pt0, _XW, _YW, 1, -1);
dp.draw(sArea, _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, -1, -1);
dp.draw(" m2", _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, 1, -1);
String sWeight;
sWeight.formatUnit(dWeight,2,0);
dp.draw("Gewicht element:", _Pt0, _XW, _YW, 1, -4);
dp.draw(sWeight, _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, -1, -4);
dp.draw(" kg", _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, 1, -4);
//String sRC = arSRC[arSWallType.find(el.code())];
//dp.draw("RC-waarde element:", _Pt0, _XW, _YW, 1, -7);
//dp.draw(sRC, _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, -1, -7);
//dp.draw(" m2.K/W", _Pt0 + _XW * 1.4*dp. textLengthForStyle("Oppervlakte element:", sDimStyle), _XW, _YW, 1, -7);


#End
#BeginThumbnail




#End
