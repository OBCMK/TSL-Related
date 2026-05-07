#Version 7
#BeginDescription
Automatic generated on 09.08.2004
#End
#Type O
#NumBeamsReq 0
#NumPointsGrip 0
#DxaOut 1
#ImplInsert 0
#MajorVersion 0
#MinorVersion 0
#KeyWords 
#BeginContents
// The automatic generated contents;
String sArType [] = { "Ausschalter","Ausschalter Kontroll", "Dimmer", "Serienschalter", "Wechselschalter", "Kreuzschalter", 
		"Taster", "Taster beleuchtet", "Steckdose", "Steckdose 2-fach", "Motor", "Telefon", "Antenne", "Leuchte allgemein",
		"Raumthermostat", "Jalousiemotorschalter"};
PropString sType(0,sArType,"Typ");

PropDouble dAngle(0,30,T("Angle"));
Display dp(1);

Vector3d vxPoly = _XW;
Vector3d vyPoly = _YW;
Vector3d vzPoly = _ZW;
PLine plPoly( vzPoly);
PLine plPoly0( vzPoly);
PLine plPoly1( vzPoly);
PLine plPoly2( vzPoly);
PLine plPoly3( vzPoly);

CoordSys cs;
cs.	setToRotation(dAngle, _ZW, _Pt0);

if ( sType == sArType[0] || sType == sArType[1]) {
// Ausschalter
	Point3d plPoly_PT = _Pt0 + Point3d( U(-12.839861), U(-14.280429), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);
	plPoly.addVertex( plPoly_PT0, 1);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);
	plPoly.addVertex( plPoly_PT1, 1);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(-1.9116581), U(-3.352226), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(12.489619), U(21.632655), 0);
	plPoly0.addVertex( plPoly0_PT0);
	Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(4.330127), U(-2.5), 0);
	plPoly0.addVertex( plPoly0_PT1);
}

if ( sType == sArType[1]) {
// Ausschalter Kontrollleuchte
	Point3d plPoly1_PT = _Pt0 + Point3d( U(-11.568512), U(-4.623575), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(11.313708), U(-11.313708), 0);
	plPoly1.addVertex( plPoly1_PT0);
	Point3d plPoly2_PT = _Pt0 + Point3d( U(-11.568512), U(-15.937284), 0);
	plPoly2.addVertex( plPoly2_PT);
	Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(11.313708), U(11.313708), 0);
	plPoly2.addVertex( plPoly2_PT0);
}

if ( sType == sArType[2]) {
// Dimmer
	Point3d plPoly_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(-21.632655), U(-12.489619), 0);
	plPoly.addVertex( plPoly_PT0);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(13.856406), U(8), 0);
	plPoly0.addVertex( plPoly0_PT0, 1);
	Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(-13.856406), U(-8), 0);
	plPoly0.addVertex( plPoly0_PT1, 1);

	Point3d plPoly1_PT = _Pt0 + Point3d( U(6.9282032), U(4), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(21.632655), U(12.489619), 0);
	plPoly1.addVertex( plPoly1_PT0);

	Point3d plPoly2_PT = _Pt0 + Point3d( U(39.607156), U(22.867202), 0);
	plPoly2.addVertex( plPoly2_PT);
	Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(-12.710494), U(-3.4951113), 0);
	plPoly2.addVertex( plPoly2_PT0);
	Point3d plPoly2_PT1 = plPoly2_PT0 + Point3d( U(3.3283917), U(-5.7649434), 0);
	plPoly2.addVertex( plPoly2_PT1);
	Point3d plPoly2_PT2 = plPoly2_PT1 + Point3d( U(9.3821019), U(9.2600547), 0);
	plPoly2.addVertex( plPoly2_PT2);

	PlaneProfile pp0(plPoly2);
	pp0.transformBy(cs);
	dp.draw(pp0,_kDrawFilled);
}

if ( sType == sArType[3]) {
// Serienschalter
	Point3d plPoly_PT = _Pt0 + Point3d( U(-6.9282032), U(-14.280429), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);
	plPoly.addVertex( plPoly_PT0, 1);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);
	plPoly.addVertex( plPoly_PT1, 1);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(4), U(-3.352226), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(12.489619), U(21.632655), 0);
	plPoly0.addVertex( plPoly0_PT0);
	Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(4.330127), U(-2.5), 0);
	plPoly0.addVertex( plPoly0_PT1);

	Point3d plPoly1_PT = _Pt0 + Point3d( U(-4), U(-3.352226), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(-12.489619), U(21.632655), 0);
	plPoly1.addVertex( plPoly1_PT0);
	Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(-4.330127), U(-2.5), 0);
	plPoly1.addVertex( plPoly1_PT1);
}

if ( sType == sArType[4]) {
// Wechselschalter
	Point3d plPoly_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(-21.632655), U(-12.489619), 0);
	plPoly.addVertex( plPoly_PT0);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-2.5), U(4.330127), 0);
	plPoly.addVertex( plPoly_PT1);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(13.856406), U(8), 0);
	plPoly0.addVertex( plPoly0_PT0, 1);
	Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(-13.856406), U(-8), 0);	
	plPoly0.addVertex( plPoly0_PT1, 1);

	Point3d plPoly1_PT = _Pt0 + Point3d( U(6.9282032), U(4), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(21.632655), U(12.489619), 0);
	plPoly1.addVertex( plPoly1_PT0);
	Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(2.5), U(-4.330127), 0);
	plPoly1.addVertex( plPoly1_PT1);
}

if ( sType == sArType[5]) {
// Kreuzschalter
	Point3d plPoly_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(13.856406), U(8), 0);
	plPoly.addVertex( plPoly_PT0, 1);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-13.856406), U(-8), 0);
	plPoly.addVertex( plPoly_PT1, 1);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(-4), U(-6.9282032), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(-12.489619), U(-21.632655), 0);
	plPoly0.addVertex( plPoly0_PT0);
	Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(-4.330127), U(2.5), 0);
	plPoly0.addVertex( plPoly0_PT1);

	Point3d plPoly1_PT = _Pt0 + Point3d( U(4), U(-6.9282032), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(12.489619), U(-21.632655), 0);
	plPoly1.addVertex( plPoly1_PT0);
	Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(4.330127), U(2.5), 0);
	plPoly1.addVertex( plPoly1_PT1);

	Point3d plPoly2_PT = _Pt0 + Point3d( U(-4), U(6.9282032), 0);
	plPoly2.addVertex( plPoly2_PT);
	Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(-12.489619), U(21.632655), 0);
	plPoly2.addVertex( plPoly2_PT0);
	Point3d plPoly2_PT1 = plPoly2_PT0 + Point3d( U(-4.330127), U(-2.5), 0);
	plPoly2.addVertex( plPoly2_PT1);

	Point3d plPoly3_PT = _Pt0 + Point3d( U(4), U(6.9282032), 0);
	plPoly3.addVertex( plPoly3_PT);
	Point3d plPoly3_PT0 = plPoly3_PT + Point3d( U(12.489619), U(21.632655), 0);
	plPoly3.addVertex( plPoly3_PT0);
	Point3d plPoly3_PT1 = plPoly3_PT0 + Point3d( U(4.330127), U(-2.5), 0);
	plPoly3.addVertex( plPoly3_PT1);
}
if ( sType == sArType[6] || sType == sArType[7]) {
// Taster
	Point3d plPoly_PT = _Pt0 + Point3d( U(-13), 0, 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(26), 0, 0);
	plPoly.addVertex( plPoly_PT0, 1);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-26), 0, 0);
	plPoly.addVertex( plPoly_PT1, 1);
	
	Point3d plPoly0_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(13.856406), U(8), 0);
	plPoly0.addVertex( plPoly0_PT0, 1);	
	Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(-13.856406), U(-8), 0);
	plPoly0.addVertex( plPoly0_PT1, 1);
}
if ( sType == sArType[7]) {
// Taster beleuchtet
	Point3d plPoly1_PT = _Pt0 + Point3d( U(-5.6568542), U(5.6568542), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(11.313708), U(-11.313708), 0);
	plPoly1.addVertex( plPoly1_PT0);

	Point3d plPoly2_PT = _Pt0 + Point3d( U(-5.6568542), U(-5.6568542), 0);
	plPoly2.addVertex( plPoly2_PT);
	Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(11.313708), U(11.313708), 0);
	plPoly2.addVertex( plPoly2_PT0);
}

if ( sType == sArType[8]) {
// Steckdose
	Point3d plPoly_PT = _Pt0 + Point3d( 0, U(20), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(-13.5), 0);
	plPoly.addVertex( plPoly_PT0);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-18), 0, 0);
	plPoly.addVertex( plPoly_PT1);
	Point3d plPoly_PT2 = plPoly_PT1 + Point3d( U(36), 0, 0);
	plPoly.addVertex( plPoly_PT2);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(-20.25), U(-13.75), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(40.5), 0, 0);
	plPoly0.addVertex( plPoly0_PT0, -1);
}

if ( sType == sArType[9]) {
// Steckdose 2-fach
	Point3d plPoly_PT = _Pt0 + Point3d( 0, U(20), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(-13.5), 0);
	plPoly.addVertex( plPoly_PT0);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-36.683397), 0, 0);
	plPoly.addVertex( plPoly_PT1);
	Point3d plPoly_PT2 = plPoly_PT1 + Point3d( U(73.366795), 0, 0);
	plPoly.addVertex( plPoly_PT2);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(-40.5), U(-13.75), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(40.5), 0, 0);
	plPoly0.addVertex( plPoly0_PT0, -1);

	Point3d plPoly1_PT = _Pt0 + Point3d( 0, U(-13.75), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(40.5), 0, 0);
	plPoly1.addVertex( plPoly1_PT0, -1);
}

if ( sType == sArType[10]) {
// Motor
	Point3d plPoly_PT = _Pt0 + Point3d( U(-25), 0, 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(50), 0, 0);
	plPoly.addVertex( plPoly_PT0, 1);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-50), 0, 0);
	plPoly.addVertex( plPoly_PT1, 1);

	dp.textHeight(U(35));
	dp.draw( "M",_Pt0, _XW, _YW,0,0);
}

if ( sType == sArType[11] || sType == sArType[12]) {
// Telefon
	Point3d plPoly_PT = _Pt0 + Point3d( 0, U(5), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(15), 0);
	plPoly.addVertex( plPoly_PT0);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(20), U(-20), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( 0, U(25), 0);
	plPoly0.addVertex( plPoly0_PT0);
	Point3d plPoly0_PT1 = plPoly0_PT0 + Point3d( U(-40), 0, 0);
	plPoly0.addVertex( plPoly0_PT1);
	Point3d plPoly0_PT2 = plPoly0_PT1 + Point3d( 0, U(-25), 0);
	plPoly0.addVertex( plPoly0_PT2);
}

if ( sType == sArType[12]) {
// Antenne
	Point3d plPoly_PT = _Pt0 + Point3d( U(10), U(-20), 0);
	plPoly1.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(15), 0);
	plPoly1.addVertex( plPoly_PT0);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-20), 0, 0);
	plPoly1.addVertex( plPoly_PT1);
	Point3d plPoly_PT2 = plPoly_PT1 + Point3d( 0, U(-15), 0);
	plPoly1.addVertex( plPoly_PT2);
}

if ( sType == sArType[13]) {
// Leuchte allgemein
	Point3d plPoly_PT = _Pt0 + Point3d( 0, U(20), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( 0, U(-26.364137), 0);
	plPoly.addVertex( plPoly_PT0);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(17.67767), U(17.67767), 0);
	plPoly.addVertex( plPoly_PT1);
	Point3d plPoly_PT2 = plPoly_PT1 + Point3d( U(-35.355339), U(-35.355339), 0);
	plPoly.addVertex( plPoly_PT2);
	Point3d plPoly_PT3 = plPoly_PT2 + Point3d( U(17.67767), U(17.67767), 0);
	plPoly.addVertex( plPoly_PT3);
	Point3d plPoly_PT4 = plPoly_PT3 + Point3d( U(17.67767), U(-17.67767), 0);
	plPoly.addVertex( plPoly_PT4);
	Point3d plPoly_PT5 = plPoly_PT4 + Point3d( U(-35.355339), U(35.355339), 0);
	plPoly.addVertex( plPoly_PT5);
}

if ( sType == sArType[14]) {
// Raumthermostat
	Point3d plPoly_PT = _Pt0 + Point3d( U(8.4492814), U(-19.46036), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(-4.4953814), U(10.087548), 0);
	plPoly.addVertex( plPoly_PT0, 0.35697826);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-7.2586367), U(6.0515765), 0);
	plPoly.addVertex( plPoly_PT1, -0.075857485);
	Point3d plPoly_PT2 = plPoly_PT1 + Point3d( U(-4.3706478), U(19.484362), 0);
	plPoly.addVertex( plPoly_PT2, -0.18011404);
	Point3d plPoly_PT3 = plPoly_PT2 + Point3d( U(11.600416), U(1.2835066), 0);
	plPoly.addVertex( plPoly_PT3, -0.66083267);
	Point3d plPoly_PT4 = plPoly_PT3 + Point3d( U(-2.2653249), U(-36.906994), 0);
	plPoly.addVertex( plPoly_PT4, -0.11281855);
	Point3d plPoly_PT5 = plPoly_PT4 + Point3d( U(-7.5179345), U(12.641746), 0);
	plPoly.addVertex( plPoly_PT5);
	Point3d plPoly_PT6 = plPoly_PT5 + Point3d( U(-7.4448578), U(-12.641746), 0);
	plPoly.addVertex( plPoly_PT6);
}

if ( sType == sArType[15]) {
// Jalousiemotorschalter
	Point3d plPoly_PT = _Pt0 + Point3d( U(-39.607156), U(-22.867202), 0);
	plPoly.addVertex( plPoly_PT);
	Point3d plPoly_PT0 = plPoly_PT + Point3d( U(12.710494), U(3.4951113), 0);
	plPoly.addVertex( plPoly_PT0);
	Point3d plPoly_PT1 = plPoly_PT0 + Point3d( U(-3.3283917), U(5.7649434), 0);
	plPoly.addVertex( plPoly_PT1);
	Point3d plPoly_PT2 = plPoly_PT1 + Point3d( U(-9.3821019), U(-9.2600547), 0);
	plPoly.addVertex( plPoly_PT2);

	Point3d plPoly0_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly0.addVertex( plPoly0_PT);
	Point3d plPoly0_PT0 = plPoly0_PT + Point3d( U(-21.632655), U(-12.489619), 0);
	plPoly0.addVertex( plPoly0_PT0);

	Point3d plPoly1_PT = _Pt0 + Point3d( U(-6.9282032), U(-4), 0);
	plPoly1.addVertex( plPoly1_PT);
	Point3d plPoly1_PT0 = plPoly1_PT + Point3d( U(13.856406), U(8), 0);
	plPoly1.addVertex( plPoly1_PT0, 1);
	Point3d plPoly1_PT1 = plPoly1_PT0 + Point3d( U(-13.856406), U(-8), 0);
	plPoly1.addVertex( plPoly1_PT1, 1);

	Point3d plPoly2_PT = _Pt0 + Point3d( U(6.9282032), U(4), 0);
	plPoly2.addVertex( plPoly2_PT);
	Point3d plPoly2_PT0 = plPoly2_PT + Point3d( U(21.632655), U(12.489619), 0);
	plPoly2.addVertex( plPoly2_PT0);

	Point3d plPoly3_PT = _Pt0 + Point3d( U(39.607156), U(22.867202), 0);
	plPoly3.addVertex( plPoly3_PT);
	Point3d plPoly3_PT0 = plPoly3_PT + Point3d( U(-12.710494), U(-3.4951113), 0);
	plPoly3.addVertex( plPoly3_PT0);
	Point3d plPoly3_PT1 = plPoly3_PT0 + Point3d( U(3.3283917), U(-5.7649434), 0);
	plPoly3.addVertex( plPoly3_PT1);
	Point3d plPoly3_PT2 = plPoly3_PT1 + Point3d( U(9.3821019), U(9.2600547), 0);
	plPoly3.addVertex( plPoly3_PT2);

}


plPoly.transformBy(cs);
plPoly0.transformBy(cs);
plPoly1.transformBy(cs);
plPoly2.transformBy(cs);
plPoly3.transformBy(cs);
dp.draw(plPoly);
dp.draw(plPoly0);
dp.draw(plPoly1);
dp.draw(plPoly2);
dp.draw(plPoly3);


#End
#BeginThumbnail

#End
