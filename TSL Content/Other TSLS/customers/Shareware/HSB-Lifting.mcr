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
double dEps = Unit(0.01,"mm");

PropDouble dDistFromTop(0, U(250), T("|Height from top|"));
PropDouble dDiam(1, U(10), T("|Diamter|"));
PropDouble dDepth(2, U(100), T("|Depth|"));

PropString sZone(0, "0;1;2;3;4;5;6;7;8;9;10", T("|Allowed zones|"));
String sAllowedZones = sZone + ";";
int arNZone[0];
int nIndexZone = 0; 
int sIndexZone = 0;
while(sIndexZone < sAllowedZones.length()-1){
	String sToken = sAllowedZones.token(nIndexZone);
	nIndexZone++;
	if(sToken.length()==0){
		sIndexZone++;
		continue;
	}
	sIndexZone = sAllowedZones.find(sToken,0);
	int nZone = sToken.atoi();
	if( nZone>-1 && nZone<11 ){
		if( nZone > 5 ) nZone = -nZone + 5;
		arNZone.append(nZone);
	}
}

//insert
if( _bOnInsert ){
	_Element.append(getElement(T("|Select an element|")));
	
	showDialogOnce("|_Default|");
	return;
}

if( _Element.length() == 0 ){
	eraseInstance();
	return;
}

Element el = _Element[0];
CoordSys csEl = el.coordSys();

_Pt0 = el.ptOrg();

Beam arBm[] = el.beam();
Beam arBmStud[] = csEl.vecX().filterBeamsPerpendicularSort(arBm);

if( arBmStud.length() < 2 )return;

Beam bmLeft = arBmStud[0];
Beam bmRight = arBmStud[arBmStud.length() - 1];

Body bdBmLeft = bmLeft.realBody();
Body bdBmRight = bmRight.realBody();

double dDistToFront;
for( int i=1;i<6;i++ ){
	dDistToFront += el.zone(i).dH();
}

Point3d ptDrillLeft = bdBmLeft.ptCen() + csEl.vecY() * (.5 * bdBmLeft.lengthInDirection(csEl.vecY()) - dDistFromTop) + 
	csEl.vecZ() * (csEl.vecZ().dotProduct(el.ptOrg() - bdBmLeft.ptCen()) + dDistToFront + dEps);
Point3d ptDrillRight = bdBmRight.ptCen() + csEl.vecY() * (.5 * bdBmRight.lengthInDirection(csEl.vecY()) - dDistFromTop) + 
	csEl.vecZ() * (csEl.vecZ().dotProduct(el.ptOrg() - bdBmRight.ptCen()) + dDistToFront + dEps);

Drill drillLeft(ptDrillLeft, ptDrillLeft - csEl.vecZ() * dDepth, .5 * dDiam);
Drill drillRight(ptDrillRight, ptDrillRight - csEl.vecZ() * dDepth, .5 * dDiam);

GenBeam arGBm[] = el.genBeam();
GenBeam arAllowedGBm[0];
for( int i=0;i<arGBm.length();i++ ){
	GenBeam gBm = arGBm[i];
	if( arNZone.find(gBm.myZoneIndex()) != -1 ){
		arAllowedGBm.append(gBm);
	}
}

int nNrOfGBmDrilledLeft = drillLeft.addMeToGenBeamsIntersect(arAllowedGBm);
int nNrOfGBmDrilledRight = drillRight.addMeToGenBeamsIntersect(arAllowedGBm);

#End
#BeginThumbnail

#End
